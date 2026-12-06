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

static __device__ uint2  sobolSeed_0(uint address_0, uint variable_0)
{
    uint _S464 = variable_0 & 2147483647U;
    bool _S465 = _S464 == 4U;
    bool _S466;
    if(_S465)
    {
        _S466 = true;
    }
    else
    {
        _S466 = _S464 == 8U;
    }
    uint _S467 = address_0 & 4194303U;
    uint _S468 = _slang_select(_S465, 5U,3U);
    uint _S469 = _slang_select(_S466, _S468,_S464);
    uint _S470 = stream(_S467, _S469);
    bool _S471 = (variable_0 & 2147483648U) != 0U;
    uint _S472 = _slang_select(_S471, 1U,0U);
    uint _S473 = _slang_select(_S466, 2U,_S472);
    return make_uint2 (_S470, _S473);
}

static __device__ uint reversed_0(uint x_14)
{
    return (U32_reversebits((x_14)));
}

static __device__ uint owen_0(uint x_15, uint seed_4)
{
    uint _S474 = reversed_0(x_15);
    uint v_2 = _S474 + seed_4;
    uint v_3 = v_2 ^ (v_2 * 1817228412U);
    uint v_4 = v_3 ^ (v_3 * 3090095698U);
    uint v_5 = v_4 ^ (v_4 * 3350193720U);
    uint v_6 = v_5 ^ (v_5 * 2367878886U);
    uint _S475 = reversed_0(v_6);
    return _S475;
}

__device__ static const FixedArray<uint, 9>  SOBOL_1_0 = { {
    2147483648U, 3221225472U, 2684354560U, 4026531840U, 2281701376U, 3422552064U, 2852126720U, 4278190080U, 2155872256U
} };
__device__ static const FixedArray<uint, 9>  SOBOL_2_0 = { {
    2147483648U, 3221225472U, 1610612736U, 2415919104U, 3892314112U, 1543503872U, 2382364672U, 3305111552U, 1753219072U
} };
static __device__ uint sobol_0(uint i_7, uint d_0)
{
    bool _S476 = d_0 == 0U;
    if(_S476)
    {
        uint _S477 = reversed_0(i_7);
        return _S477;
    }
    uint j_2 = 0U;
    uint r_3 = 0U;
    for(;;)
    {
        if(j_2 < 9U)
        {
        }
        else
        {
            break;
        }
        uint _S478 = j_2;
        uint _S479 = j_2;
        bool _S480 = d_0 == 2U;
        uint _S481 = _slang_select(_S480, SOBOL_2_0[_S479],SOBOL_1_0[_S478]);
        bool _S482 = ((i_7 >> j_2) & 1U) != 0U;
        uint _S483 = _slang_select(_S482, _S481,0U);
        uint r_4 = r_3 ^ _S483;
        uint j_3 = j_2 + 1U;
        j_2 = j_3;
        r_3 = r_4;
    }
    return r_3;
}

static __device__ float sobolValue_0(uint seed_5, uint i_8, uint d_1)
{
    uint _S484 = sobol_0(i_8, d_1);
    uint _S485 = hash(seed_5 + d_1);
    uint _S486 = owen_0(_S484, _S485);
    return (float(_S486 >> 8U) + 0.5f) / 1.6777216e+07f;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_1, uint variable_1)
{
    uint _S487 = address_1 >> 23U;
    uint _S488 = _S487 / 32U;
    uint _S489 = (fkBlueNoiseSize());
    uint _S490 = variable_1 & 2147483647U;
    uint _S491 = stream(_S488, _S490);
    uint2  _S492 = make_uint2 (address_1 & 2047U, (address_1 >> 11U) & 2047U);
    uint2  _S493 = noiseOffset(_S490, _S489);
    uint2  _S494 = _S492 + _S493;
    uint2  _S495 = noiseOffset(4096U + _S488, _S489);
    uint2  _S496 = (_S494 + _S495 + make_uint2 (_S491, _S491 >> 16U)) & make_uint2 (_S489 - 1U);
    uint _S497 = (fkBlueNoise((_S496.x), (_S496.y), ((_S487 + ((_S488 * 2654435769U) >> 27U)) % 32U)));
    return _S497;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S498;
    (&_S498)->state = state_0;
    (&_S498)->value = value_0;
    return _S498;
}

__device__ Random pcg(uint state_1)
{
    uint _S499 = hash(state_1);
    float value_1 = float(_S499 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S499, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_2, uint variable_2)
{
    bool _S500 = (address_2 & 4194304U) != 0U;
    if(_S500)
    {
        uint2  _S501 = sobolSeed_0(address_2, variable_2);
        uint _S502 = _S501.x;
        uint _S503 = owen_0(address_2 >> 23U, _S502);
        uint _S504 = _S503 & 511U;
        float _S505 = sobolValue_0(_S502, _S504, 0U);
        float _S506 = sobolValue_0(_S502, _S504, 1U);
        return make_float2 (_S505, _S506);
    }
    uint _S507 = noiseTexel_0(address_2, variable_2);
    bool _S508 = _S507 == 4294967295U;
    if(_S508)
    {
        uint _S509 = stream(address_2, variable_2);
        Random _S510 = pcg(_S509);
        Random _S511 = pcg(_S510.state);
        return make_float2 (_S510.value, _S511.value);
    }
    float _S512 = noiseValue_0(_S507);
    float _S513 = noiseValue_0(_S507 >> 16U);
    return make_float2 (_S512, _S513);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S514;
    (&_S514)->dir = dir_6;
    (&_S514)->radiance = radiance_0;
    (&_S514)->color = color_0;
    (&_S514)->random_state = random_state_2;
    return _S514;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S515 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S516 = (U32_min((uint(_S515)), (79U)));
    uint _S517 = 3U * _S516;
    float3  _S518 = make_float3 (SPECTRAL_PRIMARIES_0[_S517], SPECTRAL_PRIMARIES_0[_S517 + 1U], SPECTRAL_PRIMARIES_0[_S517 + 2U]);
    float3  _S519 = make_float3 (SPECTRAL_PRIMARIES_0[_S517 + 3U], SPECTRAL_PRIMARIES_0[_S517 + 4U], SPECTRAL_PRIMARIES_0[_S517 + 5U]);
    return dot_0(rgb_0, _S518 + (_S519 - _S518) * make_float3 (_S515 - float(_S516)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S520 = upsample(material_0.albedo, wavelength_1);
    float3  _S521 = make_float3 (_S520);
    (&at_0)->albedo = _S521;
    float _S522 = upsample(material_0.emissive, wavelength_1);
    float3  _S523 = make_float3 (_S522);
    (&at_0)->emissive = _S523;
    float _S524 = upsample(material_0.absorption, wavelength_1);
    float3  _S525 = make_float3 (_S524);
    (&at_0)->absorption = _S525;
    float _S526 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S527 = make_float3 (_S526);
    (&at_0)->specular_tint = _S527;
    float _S528 = upsample(material_0.translucent, wavelength_1);
    float3  _S529 = make_float3 (_S528);
    (&at_0)->translucent = _S529;
    float _S530 = upsample(material_0.sheen, wavelength_1);
    float3  _S531 = make_float3 (_S530);
    (&at_0)->sheen = _S531;
    float _S532 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S533 = make_float3 (_S532);
    (&at_0)->coat_tint = _S533;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S534 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S534)
    {
        BSDFMaterial _S535 = atWavelength(material_1, wavelength_2);
        at_1 = _S535;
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
    float _S536 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S536;
    float _S537 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S537;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_16)
{
    return - x_16;
}

static __device__ float sign_0(float e_0)
{
    bool _S538 = e_0 < 0.0f;
    float _S539 = _slang_select(_S538, -1.0f,0.0f);
    bool _S540 = e_0 > 0.0f;
    float _S541 = _slang_select(_S540, 1.0f,_S539);
    return _S541;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S542;
    (&_S542)->tangent = tangent_0;
    (&_S542)->alphas = alphas_0;
    return _S542;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S543;
    float _S544 = material_3.roughness;
    float _S545 = _S544 * _S544;
    bool _S546 = (material_3.anisotropy) == 0.0f;
    bool _S547;
    if(_S546)
    {
        _S547 = true;
    }
    else
    {
        _S547 = !(_S545 > 0.0f);
    }
    if(_S547)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S548 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S549 = (dot_0(_S548, _S548)) > 0.0f;
        if(_S549)
        {
            float3  _S550 = ((((_S548)) * make_float3(rnorm3df(((_S548)).x, ((_S548)).y, ((_S548)).z))));
            _S543 = _S550;
            break;
        }
        float3  _S551 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S552 = ((((_S551)) * make_float3(rnorm3df(((_S551)).x, ((_S551)).y, ((_S551)).z))));
        _S543 = _S552;
        break;
    }
    float _S553 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S554 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S555 = 1.0f / _S554;
    bool _S556 = (material_3.anisotropy) < 0.0f;
    float _S557 = _slang_select(_S556, _S555,_S554);
    return AnisotropicFrame_x24init_0(_S543 * make_float3 ((F32_cos((_S553)))) + cross_0(n_i_0, _S543) * make_float3 ((F32_sin((_S553)))), make_float2 (_S545 / _S557, _S545 * _S557));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_7, float3  n_4)
{
    return make_float3 (dot_0(w_0, t_7), dot_0(w_0, cross_0(n_4, t_7)), dot_0(w_0, n_4));
}

static __device__ float unshared_0(float x_17)
{
    return x_17;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S558 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S559 = ((((_S558)) * make_float3(rnorm3df(((_S558)).x, ((_S558)).y, ((_S558)).z))));
    float _S560 = _S559.x;
    float _S561 = _S559.y;
    float _S562 = _S560 * _S560 + _S561 * _S561;
    float3  _S563 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S564 = make_float3 (- _S561, _S560, 0.0f);
    float _S565 = (rsqrtf((_S562)));
    float3  _S566 = _S564 * make_float3 (_S565);
    bool _S567 = _S562 > 0.0f;
    float3  _S568 = _slang_select(_S567, _S566,_S563);
    float3  _S569 = cross_0(_S559, _S568);
    float _S570 = (F32_sqrt((U1_0)));
    float _S571 = 6.28318548202514648f * U2_0;
    float _S572 = _S570 * (F32_cos((_S571)));
    float t2_0 = _S570 * (F32_sin((_S571)));
    float _S573 = 0.5f * (1.0f + _S559.z);
    float t2_1 = (1.0f - _S573) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S572 * _S572)))))) + _S573 * t2_0;
    float3  _S574 = make_float3 (_S572) * _S568 + make_float3 (t2_1) * _S569;
    float _S575 = unshared_0(_S572);
    float _S576 = unshared_0(_S572);
    float3  _S577 = _S574 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S575 * _S576 - t2_1 * t2_1))))))) * _S559;
    float3  _S578 = make_float3 (alpha_0 * _S577.x, alpha_0 * _S577.y, (F32_max((0.0f), (_S577.z))));
    float3  _S579 = ((((_S578)) * make_float3(rnorm3df(((_S578)).x, ((_S578)).y, ((_S578)).z))));
    return _S579;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_7, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S580 = drawPair(*random_state_3, first_1);
    bool _S581 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S581)
    {
        float3  a_4 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S582 = (F32_abs((dot_0(n_i_1, a_4)))) > 0.9999847412109375f;
        if(_S582)
        {
            float3  _S583 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S583;
        }
        else
        {
            tangent_1 = a_4;
        }
        float3  _S584 = cross_0(n_i_1, tangent_1);
        float3  _S585 = ((((_S584)) * make_float3(rnorm3df(((_S584)).x, ((_S584)).y, ((_S584)).z))));
        float2  _S586 = make_float2 (alpha_1);
        tangent_1 = _S585;
        alphas_1 = _S586;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S587 = anisotropicLocal(v_7, tangent_1, n_i_1);
    float _S588 = alphas_1.x;
    float _S589 = alphas_1.y;
    float3  _S590 = sampleGGXVNDF(make_float3 (_S588 * _S587.x, _S589 * _S587.y, _S587.z), 1.0f, _S580.x, _S580.y);
    float3  _S591 = make_float3 (_S588 * _S590.x, _S589 * _S590.y, _S590.z);
    float3  _S592 = ((((_S591)) * make_float3(rnorm3df(((_S591)).x, ((_S591)).y, ((_S591)).z))));
    return make_float3 (_S592.x) * tangent_1 + make_float3 (_S592.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S592.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S593;
    (&_S593)->normal = normal_3;
    (&_S593)->alpha = alpha_2;
    (&_S593)->ior = ior_0;
    return _S593;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_5)
{
    CoatFrame _S594 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S595 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S595)
    {
        float3  _S596 = material_4.coat_normal;
        bool _S597 = (dot_0(_S596, _S596)) > 0.0f;
        float3  n_c_0;
        if(_S597)
        {
            float3  _S598 = material_4.coat_normal;
            float3  _S599 = ((((_S598)) * make_float3(rnorm3df(((_S598)).x, ((_S598)).y, ((_S598)).z))));
            n_c_0 = _S599;
        }
        else
        {
            n_c_0 = n_5;
        }
        float _S600 = sign_0(dot_0(n_c_0, n_5));
        float _S601 = material_4.coat_roughness;
        CoatFrame _S602 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S600), _S601 * _S601, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S602;
    }
    else
    {
        frame_1 = _S594;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_8, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S603 = !((dot_0(coat_frame_0.normal, v_8)) > 0.0f);
    if(_S603)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S604 = sampleHalfVector(v_8, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S604;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S605;
    (&_S605)->h = h_0;
    (&_S605)->coat_h = coat_h_0;
    return _S605;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_6, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S606 = negate_0(in_dir_0);
    float _S607 = sign_0(dot_0(n_6, _S606));
    float3  _S608 = n_6 * make_float3 (_S607);
    uint state_3 = random_state_5;
    float _S609 = material_5.roughness;
    float _S610 = _S609 * _S609;
    AnisotropicFrame _S611 = anisotropicFrame(material_5, _S608);
    float3  _S612 = sampleHalfVector(_S606, _S608, _S610, _S611, &state_3, 0U);
    CoatFrame _S613 = coatFrame(material_5, _S608);
    float3  _S614 = coatHalf(_S606, _S613, random_state_5);
    return Facets_x24init_0(_S612, _S614);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S615;
    (&_S615)->on = on_0;
    (&_S615)->albedo = albedo_0;
    return _S615;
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
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_9, float3  n_i_2, BSDFMaterial material_6)
{
    SheenProfile _S616 = SheenProfile_x24init_0(false, 0.0f);
    float _S617 = rgb_to_greyscale(material_6.sheen);
    bool _S618 = _S617 > 0.0f;
    SheenProfile profile_0;
    if(_S618)
    {
        float _S619 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_9)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S620 = (U32_min((uint(_S619)), (22U)));
        float _S621 = (F32_sqrt((0.05000000074505806f)));
        float _S622 = (F32_sqrt((0.00999999977648258f)));
        bool _S623 = (material_6.velvet) > 0.0f;
        float _S624 = _slang_select(_S623, _S622,_S621);
        float _S625 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S624, 1.0f) - _S624) / (1.0f - _S624) * 23.0f;
        uint _S626 = (U32_min((uint(_S625)), (22U)));
        uint _S627 = _S620 * 24U + _S626;
        float _S628 = _S619 - float(_S620);
        float _S629 = _S625 - float(_S626);
        if(_S623)
        {
            uint _S630 = _S627 + 24U;
            float _S631 = VELVET_ALBEDO_0[_S627] + (VELVET_ALBEDO_0[_S630] - VELVET_ALBEDO_0[_S627]) * _S628;
            uint _S632 = _S627 + 1U;
            float _S633 = VELVET_ALBEDO_0[_S632] + (VELVET_ALBEDO_0[_S630 + 1U] - VELVET_ALBEDO_0[_S632]) * _S628;
            SheenProfile _S634 = SheenProfile_x24init_0(true, _S631 + (_S633 - _S631) * _S629);
            profile_0 = _S634;
        }
        else
        {
            uint _S635 = _S627 + 24U;
            float _S636 = SHEEN_ALBEDO_0[_S627] + (SHEEN_ALBEDO_0[_S635] - SHEEN_ALBEDO_0[_S627]) * _S628;
            uint _S637 = _S627 + 1U;
            float _S638 = SHEEN_ALBEDO_0[_S637] + (SHEEN_ALBEDO_0[_S635 + 1U] - SHEEN_ALBEDO_0[_S637]) * _S628;
            SheenProfile _S639 = SheenProfile_x24init_0(true, (F32_exp((_S636 + (_S638 - _S636) * _S629))));
            profile_0 = _S639;
        }
    }
    else
    {
        profile_0 = _S616;
    }
    return profile_0;
}

static __device__ float3  max_0(float3  x_18, float3  y_4)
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
        *_slang_vector_get_element_ptr(&result_7, i_9) = (F32_max((_slang_vector_get_element(x_18, i_9)), (_slang_vector_get_element(y_4, i_9))));
        i_9 = i_9 + int(1);
    }
    return result_7;
}

static __device__ float3  min_1(float3  x_19, float3  y_5)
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
        *_slang_vector_get_element_ptr(&result_8, i_10) = (F32_min((_slang_vector_get_element(x_19, i_10)), (_slang_vector_get_element(y_5, i_10))));
        i_10 = i_10 + int(1);
    }
    return result_8;
}

static __device__ float3  clamp_1(float3  x_20, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_20, minBound_1), maxBound_1);
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_1, BSDFMaterial material_7)
{
    float3  _S640 = make_float3 (0.0f);
    bool _S641 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S641)
    {
        float _S642 = coat_frame_1.ior * coat_frame_1.ior;
        float _S643 = _S642 * _S642;
        float _S644 = coat_frame_1.ior - 1.0f;
        float _S645 = coat_frame_1.ior + 1.0f;
        float _S646 = _S642 - 1.0f;
        float _S647 = _S642 + 1.0f;
        float _S648 = _S643 - 1.0f;
        float _S649 = _S647 * _S648;
        float _S650 = 0.5f + _S644 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S645 * _S645) + _S642 * _S646 * _S646 / (_S647 * _S647 * _S647) * (F32_log((_S644 / _S645))) - 2.0f * _S642 * coat_frame_1.ior * (_S642 + 2.0f * coat_frame_1.ior - 1.0f) / _S649 + 8.0f * _S643 * (_S643 + 1.0f) / (_S649 * _S648) * (F32_log((coat_frame_1.ior)));
        float _S651 = 1.0f - (1.0f - _S650) / _S642;
        float3  _S652 = make_float3 (1.0f) - material_7.albedo;
        float3  _S653 = clamp_1(material_7.albedo + _S652 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S652 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S640, make_float3 (1.0f));
        float3  _S654 = mix_0(material_7.albedo, _S653, material_7.metallic);
        float3  _S655 = material_7.coat_tint;
        float3  _S656 = _S655 * _S655 * make_float3 (1.0f - _S651) / (make_float3 (1.0f) - _S654 * make_float3 (_S651));
        series_0 = _S656;
    }
    else
    {
        series_0 = _S640;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S657 = negate_0(in_dir_1);
    float3  _S658 = _S657 + out_dir_0;
    float3  _S659 = ((((_S658)) * make_float3(rnorm3df(((_S658)).x, ((_S658)).y, ((_S658)).z))));
    return _S659;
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
    float _S660 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S661 = eta_i_0 / eta_o_0 * _S660;
    bool _S662 = _S661 < 1.0f;
    float kr_0;
    if(_S662)
    {
        float _S663 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S661 * _S661))))));
        bool _S664 = eta_i_0 == eta_o_0;
        float _S665 = _slang_select(_S664, cos_theta_0,_S663);
        float _S666 = eta_o_0 * cos_theta_0;
        float _S667 = eta_i_0 * _S665;
        float _S668 = (_S666 - _S667) / (_S666 + _S667);
        float _S669 = eta_i_0 * cos_theta_0;
        float _S670 = eta_o_0 * _S665;
        float _S671 = (_S669 - _S670) / (_S669 + _S670);
        float _S672 = (_S668 * _S668 + _S671 * _S671) / 2.0f;
        kr_0 = _S672;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_11, float3  n_7, float eta_0)
{
    float _S673 = dot_0(n_7, i_11);
    float _S674 = 1.0f - eta_0 * eta_0 * (1.0f - _S673 * _S673);
    if(_S674 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_11 - make_float3 (eta_0 * _S673 + (F32_sqrt((_S674)))) * n_7;
}

static __device__ float3  reflect_0(float3  i_12, float3  n_8)
{
    return i_12 - make_float3 (2.0f * dot_0(n_8, i_12)) * n_8;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S675 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S675 / (_S675 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S675)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S676 = !(alpha_3 > 0.0f);
    if(_S676)
    {
        return 1.0f;
    }
    float _S677 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S677 + (1.0f - _S677) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S678 = (frame_2.alphas.x) > 0.0f;
    if(_S678)
    {
        float3  _S679 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S680 = anisotropicG1(_S679, frame_2.alphas);
        return _S680;
    }
    float _S681 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S681;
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
    HalfTerms_0 _S682;
    (&_S682)->v_dot_h_0 = v_dot_h_1;
    (&_S682)->refracted_1 = refracted_2;
    (&_S682)->F_dielectric_0 = F_dielectric_1;
    (&_S682)->G1_l_0 = G1_l_1;
    return _S682;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S683;
    (&_S683)->coat_0 = coat_1;
    (&_S683)->up_0 = up_1;
    (&_S683)->through_0 = through_1;
    return _S683;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_10, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S684 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S685 = (F32_abs((dot_0(v_10, coat_h_1))));
    float _S686 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S685 * _S685), (0.0f))))));
    float _S687 = (F32_sqrt(((F32_max((1.0f - _S686 * _S686), (0.0f))))));
    float _S688 = _slang_select(behind_0, _S687,_S685);
    float _S689 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S690 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S691 = fresnel(_S688, _S689, _S690);
    float _S692 = smithG1(coat_frame_2.alpha, _S684);
    float _S693 = _S691 * _S692;
    bool _S694 = _S684 > 0.0f;
    float _S695 = _slang_select(_S694, _S693,0.0f);
    return _S695;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S696;
    (&_S696)->v_dot_h = v_dot_h_2;
    (&_S696)->refracted = refracted_3;
    (&_S696)->F = F_0;
    (&_S696)->reflect_weight = reflect_weight_0;
    (&_S696)->diffuse_weight = diffuse_weight_0;
    (&_S696)->refract_weight = refract_weight_0;
    (&_S696)->p_diffuse = p_diffuse_0;
    (&_S696)->p_reflect = p_reflect_0;
    (&_S696)->p_refract = p_refract_0;
    (&_S696)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S696)->p_toon = p_toon_0;
    (&_S696)->sheen = sheen_0;
    (&_S696)->toon = toon_0;
    (&_S696)->coat = coat_2;
    (&_S696)->p_coat = p_coat_0;
    (&_S696)->translucent_share = translucent_share_0;
    return _S696;
}

static __device__ bool any_1(bool3  x_21)
{
    bool result_9 = false;
    int i_13 = int(0);
    for(;;)
    {
        if(i_13 < int(3))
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
            result_9 = (bool((_slang_vector_get_element(x_21, i_13))));
        }
        i_13 = i_13 + int(1);
    }
    return result_9;
}

__device__ float translucentShare(BSDFMaterial material_8)
{
    float _S697 = rgb_to_greyscale(material_8.translucent);
    float _S698 = rgb_to_greyscale(material_8.albedo);
    float _S699 = _S697 / (_S698 + _S697);
    bool _S700 = _S697 > 0.0f;
    float _S701 = _slang_select(_S700, _S699,0.0f);
    return _S701;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_11, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S702 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S703 = _S702 * _S702;
    float _S704 = (1.0f + _S702) / (1.0f - _S702);
    float3  _S705 = make_float3 (1.0f);
    float3  _S706 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S707 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S708 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S707);
        float _S709 = rgb_to_greyscale(material_9.sheen);
        float _S710 = _S709 * _S707;
        float3  _S711 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S710;
        sheen_1 = _S711;
        scale_1 = _S708;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S706;
        scale_1 = _S705;
    }
    float _S712 = (F32_abs((material_9.toon.x)));
    bool _S713 = _S712 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S713)
    {
        float _S714 = (F32_min((_S712), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S714);
        float _S715 = rgb_to_greyscale(material_9.albedo);
        float _S716 = _S714 * _S715;
        float3  _S717 = make_float3 (_S714) * material_9.albedo;
        toon_component_0 = _S716;
        toon_1 = _S717;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S706;
    }
    bool _S718 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S718)
    {
        float _S719 = frame_3.alphas.x;
        float _S720 = (F32_sqrt(((F32_min((_S719), (frame_3.alphas.y))))));
        bool _S721 = _S719 > 0.0f;
        float _S722 = _slang_select(_S721, _S720,material_9.roughness);
        float _S723 = _S722 * _S722;
        float _S724 = (F32_pow((_S723), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S723) / (1.0f + 1.28094995021820068f * _S723);
        bool _S725 = _S723 > 0.0f;
        float _S726 = _slang_select(_S725, _S724,0.0f);
        float _S727 = clamp_0(dot_0(n_i_4, v_11), 0.0f, 1.0f);
        float _S728 = _S723 * _S722;
        float _S729 = (F32_min((1.00064504146575928f - _S722 * (0.00375499995425344f + _S727 * (-0.04133399948477745f + _S727 * (-0.90938502550125122f + _S727 * 0.35275399684906006f))) - _S723 * (0.27602800726890564f + _S727 * (1.27023398876190186f + _S727 * 0.04740000143647194f)) - _S728 * (0.31452900171279907f - _S727 * 0.34830701351165771f) + _S728 * _S722 * 0.27229699492454529f), (1.0f)));
        float3  _S730 = make_float3 (1.0f) - material_9.albedo;
        float3  _S731 = clamp_1(material_9.albedo + _S730 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S730 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S706, _S705);
        float3  _S732 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S731 * make_float3 (_S726)), make_float3 (1.0f / (F32_max((_S729), (0.0000152587890625f)))));
        rebounce_0 = _S732;
    }
    else
    {
        rebounce_0 = _S705;
    }
    float _S733 = dot_0(h_1, v_11);
    float _S734 = (F32_abs((_S733)));
    bool _S735 = eta_i_2 > eta_o_1;
    float _S736 = _slang_select(_S735, _S704,1.0f);
    float _S737 = _slang_select(_S735, 1.0f,_S704);
    float _S738 = fresnel(_S734, _S736, _S737);
    float _S739 = eta_i_2 * eta_i_2;
    float _S740 = eta_o_1 * eta_o_1;
    bool _S741 = (_S739 * (1.0f - _S733 * _S733)) >= _S740;
    float3  _S742 = material_9.specular_tint * make_float3 (_S703);
    float3  _S743 = make_float3 (1.0f) - _S742;
    float _S744 = 1.0f - _S703;
    float3  _S745 = _S742 + _S743 * make_float3 (_S738 - _S703) / make_float3 (_S744);
    float3  _S746 = _slang_select(_S741, _S705,_S745);
    bool _S747 = (material_9.transmission) > 0.0f;
    bool _S748;
    if(_S747)
    {
        _S748 = !_S741;
    }
    else
    {
        _S748 = false;
    }
    float3  refracted_4;
    if(_S748)
    {
        float _S749 = eta_i_2 / eta_o_1;
        float3  _S750 = refract_0(in_dir_3, h_1, _S749);
        float3  _S751 = ((((_S750)) * make_float3(rnorm3df(((_S750)).x, ((_S750)).y, ((_S750)).z))));
        refracted_4 = _S751;
    }
    else
    {
        refracted_4 = _S706;
    }
    float _S752 = 1.0f - material_9.metallic;
    float _S753 = (1.0f - material_9.transmission) * _S752;
    bool _S754 = _S753 > 0.0f;
    float G1_l_2;
    if(_S754)
    {
        float _S755 = material_9.roughness;
        float _S756 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S755 * _S755, frame_3);
        G1_l_2 = _S756;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S757 = HalfTerms_x24init_0(_S733, refracted_4, _S746, G1_l_2);
    CoatLayer_0 _S758 = CoatLayer_x24init_0(_S706, _S705, _S705);
    bool _S759 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S759)
    {
        float _S760 = coatFresnel(in_dir_3, v_11, coat_h_2, coat_frame_3, eta_i_2, _S735);
        float _S761 = material_9.coat * _S760;
        float3  _S762 = material_9.coat_tint;
        float3  _S763 = _S762 * _S762;
        float3  _S764 = _slang_select(_S735, _S763,_S705);
        float3  _S765 = make_float3 (_S761) * _S764;
        float _S766 = 1.0f - _S760;
        bool _S767 = !_S735;
        float3  _S768 = _slang_select(_S767, coat_series_0,_S705);
        float3  _S769 = mix_0(_S705, make_float3 (_S766) * _S768, material_9.coat);
        float3  _S770 = mix_0(_S705, make_float3 (_S766) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S771 = CoatLayer_x24init_0(_S765, _S769, _S770);
        layer_0 = _S771;
    }
    else
    {
        layer_0 = _S758;
    }
    float3  _S772 = scale_1 * layer_0.coat_0;
    float _S773 = rgb_to_greyscale(_S772);
    float3  F_metal_0;
    if(_S718)
    {
        float _S774 = (F32_min(((F32_abs((_S757.v_dot_h_0)))), (1.0f)));
        float _S775 = 1.0f - _S774;
        float _S776 = _S775 * _S775;
        float3  _S777 = make_float3 (1.0f) - material_9.albedo;
        float3  _S778 = material_9.albedo + _S777 * make_float3 (0.46266436576843262f);
        float3  _S779 = clamp_1(material_9.albedo + _S777 * make_float3 (_S776) * make_float3 (_S776) * make_float3 (_S775) - (make_float3 (1.0f) - material_9.specular_tint) * _S778 * make_float3 (_S774) * make_float3 (_S776) * make_float3 (_S776) * make_float3 (_S776) * make_float3 (17.65138435363769531f), _S706, _S705);
        F_metal_0 = _S779;
    }
    else
    {
        F_metal_0 = _S706;
    }
    float3  _S780 = mix_0(_S757.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S781 = layer_0;
    float3  F_1 = _S780 * scale_1 * layer_0.up_0;
    float _S782 = rgb_to_greyscale(F_1);
    float3  _S783 = make_float3 (_S753) * (make_float3 (1.0f) - _S757.F_dielectric_0 * make_float3 (_S757.G1_l_0)) * scale_1;
    float3  _S784 = _S783 * _S781.up_0;
    float _S785 = material_9.transmission * _S752;
    float3  _S786 = make_float3 (_S785) * (make_float3 (1.0f) - _S757.F_dielectric_0) * scale_1;
    CoatLayer_0 _S787 = layer_0;
    float3  _S788 = _S786 * layer_0.through_0;
    float _S789 = (F32_max((_S782), (0.0f)));
    float _S790 = rgb_to_greyscale(_S784);
    float _S791 = (F32_max((_S790), (0.0f)));
    float _S792 = rgb_to_greyscale(_S788);
    float _S793 = length_0(_S757.refracted_1);
    float _S794 = sign_0(_S793);
    float _S795 = (F32_max((_S792 * _S794), (0.0f)));
    float _S796 = _S789 + _S791 + _S795 + toon_component_0 + _S773;
    float _S797 = (F32_min((sheen_component_0), (1.0f)));
    bool _S798 = sheen_component_0 > 0.0f;
    if(_S798)
    {
        _S748 = !(_S796 > 0.0f);
    }
    else
    {
        _S748 = false;
    }
    float _S799 = _slang_select(_S748, 1.0f,_S797);
    float _S800 = (1.0f - _S799) / (F32_max((_S796), (0.0000152587890625f)));
    float _S801 = _S791 * _S800;
    float _S802 = _S789 * _S800;
    float _S803 = _S795 * _S800;
    Weights _S804 = Weights_x24init_0(_S757.v_dot_h_0, _S757.refracted_1, F_1, 1.0f, _S784, _S788, _S801, _S802, _S803, _S799, toon_component_0 * _S800, sheen_1, toon_1, _S772, _S773 * _S800, 0.0f);
    bool _S805 = any_1(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S805)
    {
        float _S806 = dot_0(ggx_n_0, v_11);
        float _S807 = (F32_abs((_S806)));
        float _S808 = _slang_select(_S735, _S704,1.0f);
        float _S809 = _slang_select(_S735, 1.0f,_S704);
        float _S810 = fresnel(_S807, _S808, _S809);
        bool _S811 = (_S739 * (1.0f - _S806 * _S806)) >= _S740;
        float3  _S812 = _S742 + _S743 * make_float3 (_S810 - _S703) / make_float3 (_S744);
        float3  _S813 = _slang_select(_S811, _S705,_S812);
        if(_S747)
        {
            _S748 = !_S811;
        }
        else
        {
            _S748 = false;
        }
        if(_S748)
        {
            float _S814 = eta_i_2 / eta_o_1;
            float3  _S815 = refract_0(in_dir_3, ggx_n_0, _S814);
            float3  _S816 = ((((_S815)) * make_float3(rnorm3df(((_S815)).x, ((_S815)).y, ((_S815)).z))));
            refracted_4 = _S816;
        }
        else
        {
            refracted_4 = _S706;
        }
        if(_S754)
        {
            float _S817 = material_9.roughness;
            float _S818 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S817 * _S817, frame_3);
            G1_l_2 = _S818;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S819 = HalfTerms_x24init_0(_S806, refracted_4, _S813, G1_l_2);
        float _S820 = rgb_to_greyscale(_S772);
        if(_S718)
        {
            float _S821 = (F32_min(((F32_abs((_S819.v_dot_h_0)))), (1.0f)));
            float _S822 = 1.0f - _S821;
            float _S823 = _S822 * _S822;
            float3  _S824 = make_float3 (1.0f) - material_9.albedo;
            float3  _S825 = material_9.albedo + _S824 * make_float3 (0.46266436576843262f);
            float3  _S826 = clamp_1(material_9.albedo + _S824 * make_float3 (_S823) * make_float3 (_S823) * make_float3 (_S822) - (make_float3 (1.0f) - material_9.specular_tint) * _S825 * make_float3 (_S821) * make_float3 (_S823) * make_float3 (_S823) * make_float3 (_S823) * make_float3 (17.65138435363769531f), _S706, _S705);
            F_metal_0 = _S826;
        }
        else
        {
            F_metal_0 = _S706;
        }
        float3  _S827 = mix_0(_S819.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S827 * scale_1 * _S781.up_0;
        float _S828 = rgb_to_greyscale(F_2);
        float3  _S829 = make_float3 (_S753) * (make_float3 (1.0f) - _S819.F_dielectric_0 * make_float3 (_S819.G1_l_0)) * scale_1 * _S781.up_0;
        float3  _S830 = make_float3 (_S785) * (make_float3 (1.0f) - _S819.F_dielectric_0) * scale_1 * _S787.through_0;
        float _S831 = (F32_max((_S828), (0.0f)));
        float _S832 = rgb_to_greyscale(_S829);
        float _S833 = (F32_max((_S832), (0.0f)));
        float _S834 = rgb_to_greyscale(_S830);
        float _S835 = sign_0(length_0(_S819.refracted_1));
        float _S836 = (F32_max((_S834 * _S835), (0.0f)));
        float _S837 = _S831 + _S833 + _S836 + toon_component_0 + _S820;
        if(_S798)
        {
            _S748 = !(_S837 > 0.0f);
        }
        else
        {
            _S748 = false;
        }
        float _S838 = _slang_select(_S748, 1.0f,_S797);
        float _S839 = (1.0f - _S838) / (F32_max((_S837), (0.0000152587890625f)));
        float _S840 = _S833 * _S839;
        float _S841 = _S831 * _S839;
        float _S842 = _S836 * _S839;
        Weights _S843 = Weights_x24init_0(_S819.v_dot_h_0, _S819.refracted_1, F_2, 1.0f, _S829, _S830, _S840, _S841, _S842, _S838, toon_component_0 * _S839, sheen_1, toon_1, _S772, _S820 * _S839, 0.0f);
        leaving_0 = _S843;
    }
    else
    {
        leaving_0 = _S804;
    }
    bool _S844 = any_1(coat_n_0 != coat_h_2);
    if(_S844)
    {
        _S748 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S748 = false;
    }
    Weights coated_0;
    if(_S748)
    {
        bool _S845 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S845)
        {
            float _S846 = coatFresnel(in_dir_3, v_11, coat_n_0, coat_frame_3, eta_i_2, _S735);
            float _S847 = material_9.coat * _S846;
            float3  _S848 = material_9.coat_tint;
            float3  _S849 = _S848 * _S848;
            float3  _S850 = _slang_select(_S735, _S849,_S705);
            float3  _S851 = make_float3 (_S847) * _S850;
            float _S852 = 1.0f - _S846;
            bool _S853 = !_S735;
            float3  _S854 = _slang_select(_S853, coat_series_0,_S705);
            float3  _S855 = mix_0(_S705, make_float3 (_S852) * _S854, material_9.coat);
            float3  _S856 = mix_0(_S705, make_float3 (_S852) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S857 = CoatLayer_x24init_0(_S851, _S855, _S856);
            layer_0 = _S857;
        }
        else
        {
            layer_0 = _S758;
        }
        float3  _S858 = scale_1 * layer_0.coat_0;
        float _S859 = rgb_to_greyscale(_S858);
        if(_S718)
        {
            float _S860 = (F32_min(((F32_abs((_S757.v_dot_h_0)))), (1.0f)));
            float _S861 = 1.0f - _S860;
            float _S862 = _S861 * _S861;
            float3  _S863 = make_float3 (1.0f) - material_9.albedo;
            float3  _S864 = material_9.albedo + _S863 * make_float3 (0.46266436576843262f);
            float3  _S865 = clamp_1(material_9.albedo + _S863 * make_float3 (_S862) * make_float3 (_S862) * make_float3 (_S861) - (make_float3 (1.0f) - material_9.specular_tint) * _S864 * make_float3 (_S860) * make_float3 (_S862) * make_float3 (_S862) * make_float3 (_S862) * make_float3 (17.65138435363769531f), _S706, _S705);
            F_metal_0 = _S865;
        }
        else
        {
            F_metal_0 = _S706;
        }
        float3  _S866 = mix_0(_S757.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S867 = layer_0;
        float3  F_3 = _S866 * scale_1 * layer_0.up_0;
        float _S868 = rgb_to_greyscale(F_3);
        float3  _S869 = _S783 * _S867.up_0;
        float3  _S870 = _S786 * layer_0.through_0;
        float _S871 = (F32_max((_S868), (0.0f)));
        float _S872 = rgb_to_greyscale(_S869);
        float _S873 = (F32_max((_S872), (0.0f)));
        float _S874 = rgb_to_greyscale(_S870);
        float _S875 = sign_0(_S793);
        float _S876 = (F32_max((_S874 * _S875), (0.0f)));
        float _S877 = _S871 + _S873 + _S876 + toon_component_0 + _S859;
        if(_S798)
        {
            _S748 = !(_S877 > 0.0f);
        }
        else
        {
            _S748 = false;
        }
        float _S878 = _slang_select(_S748, 1.0f,_S797);
        float _S879 = (1.0f - _S878) / (F32_max((_S877), (0.0000152587890625f)));
        float _S880 = _S873 * _S879;
        float _S881 = _S871 * _S879;
        float _S882 = _S876 * _S879;
        Weights _S883 = Weights_x24init_0(_S757.v_dot_h_0, _S757.refracted_1, F_3, 1.0f, _S869, _S870, _S880, _S881, _S882, _S878, toon_component_0 * _S879, sheen_1, toon_1, _S858, _S859 * _S879, 0.0f);
        coated_0 = _S883;
    }
    else
    {
        coated_0 = _S804;
    }
    float _S884 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S804.diffuse_weight, leaving_0.refract_weight, _S804.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S804.p_sheen_velvet, _S804.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S884);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S885 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S886 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S887 = 1.0f - w_2.translucent_share;
    bool _S888 = n_i_dot_l_0 < 0.0f;
    float _S889 = _slang_select(_S888, w_2.translucent_share,_S887);
    float _S890 = _S886 * _S889;
    bool _S891 = (w_2.translucent_share) > 0.0f;
    float _S892 = _slang_select(_S891, _S890,_S885);
    bool _S893 = n_i_dot_v_0 > 0.0f;
    float _S894 = _slang_select(_S893, _S892,0.0f);
    return _S894;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S895 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S896 = _slang_select(_S895, material_11.translucent,material_11.albedo);
    float _S897 = 1.0f - w_3.translucent_share;
    float _S898 = _slang_select(_S895, w_3.translucent_share,_S897);
    float3  _S899 = _S896 / make_float3 (_S898);
    bool _S900 = (w_3.translucent_share) > 0.0f;
    float3  _S901 = _slang_select(_S900, _S899,material_11.albedo);
    return w_3.diffuse_weight * _S901 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S902 = alphas_3.x;
    float _S903 = h_2.x / _S902;
    float _S904 = alphas_3.y;
    float _S905 = h_2.y / _S904;
    float _S906 = h_2.z;
    float _S907 = _S903 * _S903 + _S905 * _S905 + _S906 * _S906;
    return 1.0f / (F32_max((3.14159274101257324f * _S902 * _S904 * _S907 * _S907), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S908 = alpha_5 * alpha_5;
    float _S909 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S908 * n_dot_h_0 * n_dot_h_0;
    return _S908 / (F32_max((3.14159274101257324f * _S909 * _S909), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_12, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S910 = dot_0(n_i_6, h_3);
    bool _S911 = (frame_4.alphas.x) > 0.0f;
    bool _S912;
    if(_S911)
    {
        float3  _S913 = anisotropicLocal(v_12, frame_4.tangent, n_i_6);
        float _S914 = anisotropicG1(_S913, frame_4.alphas);
        float3  _S915 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S916 = anisotropicD(_S915, frame_4.alphas);
        float _S917 = _S914 * _S916;
        float _S918 = _S917 * v_dot_h_3 / n_i_dot_v_1;
        bool _S919 = v_dot_h_3 > 0.0f;
        if(_S919)
        {
            _S912 = _S910 > 0.0f;
        }
        else
        {
            _S912 = false;
        }
        if(_S912)
        {
            _S912 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S912 = false;
        }
        float _S920 = _slang_select(_S912, _S918,0.0f);
        return _S920;
    }
    float _S921 = smithG1(alpha_6, n_i_dot_v_1);
    float _S922 = _S921 * v_dot_h_3;
    float _S923 = trowbridgeReitz(alpha_6, _S910);
    float _S924 = _S922 * _S923 / n_i_dot_v_1;
    bool _S925 = alpha_6 > 0.0f;
    if(_S925)
    {
        _S912 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S912 = false;
    }
    if(_S912)
    {
        _S912 = _S910 > 0.0f;
    }
    else
    {
        _S912 = false;
    }
    if(_S912)
    {
        _S912 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S912 = false;
    }
    float _S926 = _slang_select(_S912, _S924,0.0f);
    return _S926;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S927 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S928 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S927 * _S927);
    bool _S929 = eta_i_3 != eta_o_2;
    bool _S930;
    if(_S929)
    {
        _S930 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S930 = false;
    }
    float _S931 = _slang_select(_S930, _S928,0.0f);
    return _S931;
}

static __device__ float3  sqrt_1(float3  x_22)
{
    float3  result_10;
    int i_14 = int(0);
    for(;;)
    {
        if(i_14 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_10, i_14) = (F32_sqrt((_slang_vector_get_element(x_22, i_14))));
        i_14 = i_14 + int(1);
    }
    return result_10;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_12, Weights w_5)
{
    bool _S932 = (material_12.ior) == 1.0f;
    float _S933 = _slang_select(_S932, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S933) * sqrt_1(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S934 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S935 = pdf_h_1 > 0.0f;
    float _S936 = _slang_select(_S935, _S934,0.0f);
    return _S936;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S937 = make_float3 (0.0f);
    float3  _S938 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S939 = (w_7.p_reflect) > 0.0f;
    float3  _S940 = _slang_select(_S939, _S938,_S937);
    return _S940;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S941 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S942 = n_i_dot_l_1 > 0.0f;
    bool _S943;
    if(_S942)
    {
        _S943 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S943 = false;
    }
    float _S944 = _slang_select(_S943, _S941,0.0f);
    return _S944;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_13, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S945 = dot_0(n_i_7, h_4);
    float _S946 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S947 = (F32_max((dot_0(n_i_7, v_13)), (0.0f)));
    bool _S948 = (material_13.velvet) > 0.0f;
    float f_1;
    if(_S948)
    {
        float _S949 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S950 = _S949 * _S949;
        float _S951 = (F32_max((1.0f - _S945 * _S945), (0.0000152587890625f)));
        float _S952 = (F32_exp((- _S945 * _S945 / (_S951 * _S950)))) / (3.14159274101257324f * _S950 * _S951 * _S951) * (F32_min((1.0f), (2.0f * _S945 * (F32_min((_S946), (_S947))) / (F32_max(((F32_abs((dot_0(h_4, v_13))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S946 * _S947), (0.0000152587890625f)));
        f_1 = _S952;
    }
    else
    {
        float _S953 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S954 = (2.0f + _S953) * (F32_pow(((F32_max((1.0f - _S945 * _S945), (0.0f)))), (0.5f * _S953))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S946 + _S947 - _S946 * _S947)), (0.0000152587890625f)));
        f_1 = _S954;
    }
    return w_9.sheen * make_float3 (f_1 * _S946 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S955 = (F32_max((1.0f - (t_8 - a_5) / (F32_max((s_1), (0.0000152587890625f)))), (0.0f)));
    bool _S956 = t_8 < a_5;
    float _S957 = _slang_select(_S956, 1.0f,_S955);
    return _S957;
}

__device__ __forceinline__ float toonIntegral(float t_9, float a_6, float s_2, bool glossy_0)
{
    float _S958 = (F32_min((t_9), (a_6)));
    float _S959 = (F32_sin((_S958)));
    float _S960 = _S959 * _S959 / 2.0f;
    float _S961 = 1.0f - (F32_cos((_S958)));
    float _S962 = _slang_select(glossy_0, _S961,_S960);
    bool _S963 = t_9 > a_6;
    bool _S964;
    if(_S963)
    {
        _S964 = s_2 > 0.0f;
    }
    else
    {
        _S964 = false;
    }
    float integral_0;
    if(_S964)
    {
        if(glossy_0)
        {
            float _S965 = (F32_cos((a_6)));
            float _S966 = (F32_cos((t_9)));
            float integral_1 = _S962 + ((1.0f + a_6 / s_2) * (_S965 - _S966) - ((F32_sin((t_9))) - t_9 * _S966 - ((F32_sin((a_6))) - a_6 * _S965)) / s_2);
            integral_0 = integral_1;
        }
        else
        {
            float _S967 = 2.0f * a_6;
            float _S968 = (F32_cos((_S967)));
            float _S969 = 2.0f * t_9;
            float _S970 = (F32_cos((_S969)));
            float integral_2 = _S962 + ((1.0f + a_6 / s_2) * (_S968 - _S970) / 4.0f - ((F32_sin((_S969))) / 8.0f - t_9 * _S970 / 4.0f - ((F32_sin((_S967))) / 8.0f - a_6 * _S968 / 4.0f)) / s_2);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S962;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_7, float s_3, float b_2, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S971;
    (&_S971)->glossy = glossy_1;
    (&_S971)->a = a_7;
    (&_S971)->s = s_3;
    (&_S971)->b = b_2;
    (&_S971)->norm = norm_0;
    (&_S971)->view = view_0;
    (&_S971)->axis = axis_0;
    return _S971;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_14, float3  n_i_8, BSDFMaterial material_14)
{
    float _S972 = material_14.toon.x;
    bool _S973 = _S972 < 0.0f;
    float _S974 = clamp_0(material_14.toon.y / _S972, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S975 = clamp_0(material_14.toon.z / _S972, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S976 = (F32_min((_S974 + _S975), (1.57079637050628662f)));
    float _S977 = dot_0(n_i_8, v_14);
    float _S978 = toonP((F32_acos(((F32_min((_S977), (1.0f)))))), _S974, _S975);
    float3  axis_1;
    if(_S973)
    {
        float3  _S979 = make_float3 (2.0f * _S977) * n_i_8 - v_14;
        float3  _S980 = ((((_S979)) * make_float3(rnorm3df(((_S979)).x, ((_S979)).y, ((_S979)).z))));
        axis_1 = _S980;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S981 = toonIntegral(_S976, _S974, _S975, _S973);
    return ToonProfile_x24init_0(_S973, _S974, _S975, _S976, 6.28318548202514648f * _S981, _S978, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S982 = dot_0(n_i_9, l_3);
    float _S983 = dot_0(l_3, profile_1.axis);
    float _S984 = _slang_select(profile_1.glossy, _S983,_S982);
    float _S985 = (F32_acos((clamp_0(_S984, -1.0f, 1.0f))));
    float _S986 = toonP(_S985, profile_1.a, profile_1.s);
    float _S987 = w_10.p_toon * _S986;
    float _S988 = _slang_select(profile_1.glossy, 1.0f,_S982);
    float _S989 = _S987 * _S988 / profile_1.norm;
    bool _S990;
    if(profile_1.glossy)
    {
        _S990 = true;
    }
    else
    {
        _S990 = _S982 > 0.0f;
    }
    float _S991 = _slang_select(_S990, _S989,0.0f);
    return _S991;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S992 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S993 = _slang_select(profile_2.glossy, _S992,profile_2.view);
    return w_11.toon * make_float3 (_S993) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_15, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S994 = !((coat_frame_4.alpha) > 0.0f);
    if(_S994)
    {
        return 0.0f;
    }
    float _S995 = dot_0(coat_frame_4.normal, v_15);
    float _S996 = smithG1(coat_frame_4.alpha, _S995);
    float _S997 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S996 * _S997 / (4.0f * _S995));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_9, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S998 = negate_0(in_dir_4);
    float _S999 = dot_0(n_9, _S998);
    float _S1000 = sign_0(_S999);
    float3  _S1001 = n_9 * make_float3 (_S1000);
    float _S1002 = dot_0(_S1001, out_dir_1);
    float _S1003 = material_15.roughness;
    float _S1004 = _S1003 * _S1003;
    AnisotropicFrame _S1005 = anisotropicFrame(material_15, _S1001);
    SheenProfile _S1006 = sheenProfile(_S998, _S1001, material_15);
    CoatFrame _S1007 = coatFrame(material_15, _S1001);
    float3  _S1008 = coatSeries(_S1007, material_15);
    float _S1009 = rgb_to_greyscale(material_15.translucent);
    bool _S1010 = _S1009 > 0.0f;
    bool _S1011 = (dot_0(n_9, out_dir_1) * _S999) < 0.0f;
    bool _S1012 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S1013 = facets_0.coat_h;
    bool _S1014 = (dot_0(_S1013, _S1013)) > 0.0f;
    bool _S1015;
    if(_S1010)
    {
        _S1015 = _S1011;
    }
    else
    {
        _S1015 = false;
    }
    bool _S1016 = _S1015 == refracted_5;
    bool _S1017 = !refracted_5;
    if(_S1017)
    {
        _S1015 = _S1012;
    }
    else
    {
        _S1015 = false;
    }
    bool _S1018;
    if(_S1017)
    {
        _S1018 = _S1014;
    }
    else
    {
        _S1018 = false;
    }
    float3  _S1019 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S1020 = negate_0(make_float3 (eta_i_4) * _S998 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S1021 = ((((_S1020)) * make_float3(rnorm3df(((_S1020)).x, ((_S1020)).y, ((_S1020)).z))));
        float _S1022 = sign_0(dot_0(_S1021, _S1001));
        float3  _S1023 = _S1021 * make_float3 (_S1022);
        ggx_n_1 = _S1023;
    }
    else
    {
        float3  _S1024 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S1024;
    }
    float3  _S1025 = _slang_select(_S1018, ggx_n_1,_S1019);
    Weights _S1026 = lobeWeights(in_dir_4, _S998, _S1001, facets_0.h, facets_0.coat_h, ggx_n_1, _S1025, _S1005, _S1006, _S1007, _S1008, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S1027 = { { _S1019, _S1019, _S1019, _S1019, _S1019, _S1019 } };
    (*throughputs_0)[int(0)] = _S1019;
    (*throughputs_0)[int(1)] = _S1019;
    (*throughputs_0)[int(2)] = _S1019;
    (*throughputs_0)[int(3)] = _S1019;
    (*throughputs_0)[int(4)] = _S1019;
    (*throughputs_0)[int(5)] = _S1019;
    FixedArray<float, 6>  _S1028 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S1029;
    if(_S1016)
    {
        _S1029 = (_S1026.p_diffuse) > 0.0f;
    }
    else
    {
        _S1029 = false;
    }
    if(_S1029)
    {
        float _S1030 = diffusePDF(_S1002, (F32_abs((_S999))), material_15, _S1026);
        (*pdfs_0)[int(0)] = _S1030;
        float3  _S1031 = diffuseBSDF(out_dir_1, _S1001, material_15, _S1026);
        (*throughputs_0)[int(0)] = _S1031;
    }
    float _S1032 = _slang_select(refracted_5, _S1026.p_refract,_S1026.p_reflect);
    bool _S1033 = _S1032 > 0.0f;
    if(_S1033)
    {
        float _S1034 = vndfPDF(_S998, ggx_n_1, _S1001, (F32_abs((_S999))), _S1004, _S1005, _S1026.v_dot_h);
        if(refracted_5)
        {
            float _S1035 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S1034, _S1026, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S1035;
            float _S1036 = maskingG1(out_dir_1, _S1001, -1.0f, _S1004, _S1005);
            float3  _S1037 = refractBSDF(_S1036, material_15, _S1026);
            (*throughputs_0)[int(1)] = _S1037;
        }
        else
        {
            float _S1038 = reflectPDF(_S1034, _S1026);
            (*pdfs_0)[int(2)] = _S1038;
            float _S1039 = maskingG1(out_dir_1, _S1001, 1.0f, _S1004, _S1005);
            float3  _S1040 = reflectBSDF(_S1039, _S1026);
            (*throughputs_0)[int(2)] = _S1040;
        }
    }
    if(_S1017)
    {
        _S1029 = (_S1026.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S1029 = false;
    }
    if(_S1029)
    {
        float _S1041 = sheenVelvetPDF(_S1002, (F32_abs((_S999))), _S1026);
        (*pdfs_0)[int(3)] = _S1041;
        float3  _S1042 = sheenVelvetBSDF(out_dir_1, _S998, ggx_n_1, _S1001, material_15, _S1026);
        (*throughputs_0)[int(3)] = _S1042;
    }
    if(_S1015)
    {
        _S1015 = (_S1026.p_toon) > 0.0f;
    }
    else
    {
        _S1015 = false;
    }
    if(_S1015)
    {
        ToonProfile _S1043 = toonProfile(_S998, _S1001, material_15);
        float _S1044 = toonPDF(out_dir_1, _S1001, _S1043, _S1026);
        (*pdfs_0)[int(4)] = _S1044;
        float3  _S1045 = toonBSDF(out_dir_1, _S1001, _S1043, _S1026);
        (*throughputs_0)[int(4)] = _S1045;
    }
    if(_S1018)
    {
        _S1015 = (_S1026.p_coat) > 0.0f;
    }
    else
    {
        _S1015 = false;
    }
    if(_S1015)
    {
        float _S1046 = coatPDF(_S998, _S1025, _S1007, _S1026);
        (*pdfs_0)[int(5)] = _S1046;
        float3  _S1047 = coatBSDF(_S1026);
        (*throughputs_0)[int(5)] = _S1047;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S1048 = mask_0 & 4294967293U;
    bool _S1049 = (material_16.ior) == 1.0f;
    uint _S1050 = _slang_select(_S1049, _S1048,mask_0);
    return _S1050;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S1051 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S1051;
    uint i_15 = 0U;
    float3  color_1 = _S1051;
    for(;;)
    {
        if(i_15 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1052 = ((*pdfs_1)[i_15]) > 0.0f;
        if(_S1052)
        {
            bool _S1053 = (fcptWorldReadsPath());
            bool _S1054;
            if(_S1053)
            {
                _S1054 = true;
            }
            else
            {
                _S1054 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S1054)
            {
                bool _S1055 = i_15 == 5U;
                uint _S1056 = _slang_select(_S1055, 5U,i_15);
                bool _S1057 = i_15 == 4U;
                uint _S1058 = _slang_select(_S1057, 6U,_S1056);
                bool _S1059 = i_15 == 3U;
                uint _S1060 = _slang_select(_S1059, 4U,_S1058);
                float3  _S1061 = (fcptEnvMapSample((dir_7), (depth_1), (_S1060)));
                world_2 = _S1061;
                shaded_1 = true;
            }
            else
            {
                world_2 = world_1;
                shaded_1 = shaded_0;
            }
            float3  color_2 = color_1 + (*terms_0)[i_15] * world_2;
            shaded_0 = shaded_1;
            world_1 = world_2;
            color_1 = color_2;
        }
        uint i_16 = i_15 + 1U;
        i_15 = i_16;
    }
    return color_1;
}

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_0, uint count_1, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, uint depth_2)
{
    float3  _S1062;
    uint i_17;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S1063 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S1064 = make_float3 (0.0f);
        _S1062 = _S1064;
        FixedArray<float3 , 6>  _S1065 = { { _S1064, _S1064, _S1064, _S1064, _S1064, _S1064 } };
        terms_1[int(0)] = _S1064;
        terms_1[int(1)] = _S1064;
        terms_1[int(2)] = _S1064;
        terms_1[int(3)] = _S1064;
        terms_1[int(4)] = _S1064;
        terms_1[int(5)] = _S1064;
        FixedArray<float, 6>  _S1066 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1067 = (fkClosureWeight((offset_0), (k_1)));
            float total_1 = total_0 + _S1067;
            uint k_2 = k_1 + 1U;
            k_1 = k_2;
            total_0 = total_1;
        }
        bool _S1068 = !(total_0 > 0.0f);
        if(_S1068)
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
            BSDFMaterial _S1069 = (fkClosureMaterial((offset_0), (k_1)));
            BSDFMaterial _S1070 = pathMaterial(_S1069, wavelength_3);
            BSDFMaterial _S1071 = blurred(_S1070, blur_1);
            Facets _S1072 = drawFacets(in_dir_5, smooth_n_2, _S1071, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S1071, eta_i_5, eta_o_4, _S1063, _S1072, &throughputs_1, &lp_0);
            float _S1073 = (fkClosureWeight((offset_0), (k_1)));
            uint _S1074 = droppedLobes(mask_1, _S1071);
            i_17 = 0U;
            density_0 = density_1;
            for(;;)
            {
                if(i_17 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1075 = (lp_0[i_17]) > 0.0f;
                if(_S1075)
                {
                    float3  _S1076 = make_float3 (_S1073) * throughputs_1[i_17] * make_float3 (lp_0[i_17]);
                    bool _S1077 = ((_S1074 >> i_17) & 1U) == 1U;
                    float3  _S1078 = _slang_select(_S1077, _S1064,_S1076);
                    float3  _S1079 = terms_1[i_17] + _S1078;
                    terms_1[i_17] = _S1079;
                    float _S1080 = _S1073 / total_0 * lp_0[i_17];
                    float _S1081 = pdfs_2[i_17] + _S1080;
                    pdfs_2[i_17] = _S1081;
                    float density_2 = density_0 + _S1080;
                    density_0 = density_2;
                }
                else
                {
                }
                uint i_18 = i_17 + 1U;
                i_17 = i_18;
            }
            uint k_3 = k_1 + 1U;
            k_1 = k_3;
            density_1 = density_0;
        }
        density_0 = density_1;
        break;
    }
    i_17 = 0U;
    float3  f_2 = _S1062;
    for(;;)
    {
        if(i_17 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1082 = (pdfs_2[i_17]) > 0.0f;
        if(_S1082)
        {
            float3  _S1083 = terms_1[i_17] / make_float3 (density_0 + pdf_1);
            terms_1[i_17] = _S1083;
            float3  f_3 = f_2 + terms_1[i_17];
            f_2 = f_3;
        }
        uint i_19 = i_17 + 1U;
        i_17 = i_19;
    }
    bool _S1084 = (fcptWorldReadsPath());
    bool _S1085;
    if(_S1084)
    {
        _S1085 = !all_1(f_2 == _S1062);
    }
    else
    {
        _S1085 = false;
    }
    if(_S1085)
    {
        FixedArray<float3 , 6>  _S1086 = terms_1;
        FixedArray<float, 6>  _S1087 = pdfs_2;
        float3  _S1088 = skyColor_0(dir_8, &_S1086, &_S1087, depth_2);
        return _S1088;
    }
    return f_2;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S1089 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S1089, *facets_1, terms_2, pdfs_3);
    float3  _S1090 = make_float3 (0.0f);
    uint _S1091 = droppedLobes(mask_2, *material_17);
    uint i_20 = 0U;
    float3  f_4 = _S1090;
    for(;;)
    {
        if(i_20 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1092 = ((*pdfs_3)[i_20]) > 0.0f;
        if(_S1092)
        {
            float3  _S1093 = (*terms_2)[i_20] * make_float3 ((*pdfs_3)[i_20]) / make_float3 ((*pdfs_3)[i_20] + pdf_2);
            bool _S1094 = ((_S1091 >> i_20) & 1U) == 1U;
            float3  _S1095 = _slang_select(_S1094, _S1090,_S1093);
            (*terms_2)[i_20] = _S1095;
            float3  f_5 = f_4 + (*terms_2)[i_20];
            f_4 = f_5;
        }
        uint i_21 = i_20 + 1U;
        i_20 = i_21;
    }
    return f_4;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float blur_2, uint mask_3, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, ShadowContext * context_2)
{
    uint2  _S1096 = (fcptEnvironmentCdfSize());
    uint2  _S1097 = make_uint2 (1U, 0U);
    uint2  _S1098 = _S1096 - _S1097;
    float2  _S1099 = drawPair(init_random_state_0, 6U);
    float2  _S1100 = drawPair(init_random_state_0, 7U);
    uint _S1101 = _S1098.x;
    uint _S1102 = searchCDF_0(make_uint2 (_S1101, 0U), make_uint2 (0U, 1U), _S1098.y, _S1099.x);
    uint _S1103 = searchCDF_0(make_uint2 (0U, _S1102), _S1097, _S1101, _S1099.y);
    float2  _S1104 = make_float2 ((float)_S1098.x, (float)_S1098.y);
    float2  _S1105 = (make_float2 (float(_S1103), float(_S1102)) + _S1100) / _S1104 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S1106 = _S1105.y;
    float _S1107 = (F32_sin((_S1106)));
    float _S1108 = _S1105.x;
    float3  _S1109 = skyFrame_0(make_float3 (_S1107 * (F32_cos((_S1108))), (F32_cos((_S1106))), _S1107 * (F32_sin((_S1108)))));
    float _S1110 = environmentPdf_0(_S1109);
    bool _S1111 = !(_S1110 > 0.0f);
    if(_S1111)
    {
        float3  _S1112 = make_float3 (0.0f);
        return SkySample_x24init_0(_S1109, _S1112, _S1112, init_random_state_0);
    }
    uint _S1113 = surface_2->closure_count;
    bool _S1114 = (surface_2->closure_count) >= 2U;
    float3  seen_0;
    if(_S1114)
    {
        float3  _S1115 = closuresSky_0(ray_0->unit_direction, _S1109, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S1113, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S1110, context_2->depth + 1U);
        seen_0 = _S1115;
    }
    else
    {
        BSDFMaterial _S1116 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S1117 = _S1116;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S1118 = skyLobes_0(ray_0->unit_direction, _S1109, surface_2, &_S1117, eta_2, is_inside_4, facets_2, _S1110, mask_3, &terms_3, &pdfs_4);
        bool _S1119 = (fcptWorldReadsPath());
        bool _S1120;
        if(_S1119)
        {
            _S1120 = !all_1(_S1118 == make_float3 (0.0f));
        }
        else
        {
            _S1120 = false;
        }
        if(_S1120)
        {
            uint _S1121 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S1122 = terms_3;
            FixedArray<float, 6>  _S1123 = pdfs_4;
            float3  _S1124 = skyColor_0(_S1109, &_S1122, &_S1123, _S1121);
            seen_0 = _S1124;
        }
        else
        {
            seen_0 = _S1118;
        }
    }
    float3  _S1125 = make_float3 (0.0f);
    bool _S1126 = all_1(seen_0 == _S1125);
    if(_S1126)
    {
        return SkySample_x24init_0(_S1109, _S1125, _S1125, init_random_state_0);
    }
    float3  _S1127 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S1109, context_2, init_random_state_0);
    return SkySample_x24init_0(_S1109, _S1127, seen_0 * _S1127, init_random_state_0);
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
    SampleBSDF _S1128 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S1129 = _S1128.throughput * make_float3 (_S1128.pdf);
    float _S1130 = light_1->density;
    float _S1131 = 1.0f + _S1128.pdf * _S1128.pdf / (light_1->density * light_1->density);
    bool _S1132;
    if(competing_0)
    {
        _S1132 = _S1130 > 0.0f;
    }
    else
    {
        _S1132 = false;
    }
    float _S1133 = _slang_select(_S1132, _S1131,1.0f);
    return _S1129 / make_float3 (_S1133) * light_1->radiance;
}

static __device__ float sobolDraw_0(uint address_3, uint variable_3)
{
    uint2  _S1134 = sobolSeed_0(address_3, variable_3);
    uint _S1135 = _S1134.x;
    uint _S1136 = owen_0(address_3 >> 23U, _S1135);
    float _S1137 = sobolValue_0(_S1135, _S1136 & 511U, _S1134.y);
    return _S1137;
}

__device__ __noinline__ Random draw(uint address_4, uint variable_4)
{
    bool _S1138 = (address_4 & 4194304U) != 0U;
    if(_S1138)
    {
        float _S1139 = sobolDraw_0(address_4, variable_4);
        return Random_x24init_0(address_4, _S1139);
    }
    uint _S1140 = noiseTexel_0(address_4, variable_4);
    bool _S1141 = (variable_4 & 2147483648U) != 0U;
    bool _S1142 = _S1140 == 4294967295U;
    if(_S1142)
    {
        uint _S1143 = stream(address_4, variable_4 & 2147483647U);
        Random _S1144 = pcg(_S1143);
        if(_S1141)
        {
            Random _S1145 = pcg(_S1144.state);
            return Random_x24init_0(address_4, _S1145.value);
        }
        return Random_x24init_0(address_4, _S1144.value);
    }
    uint _S1146 = _slang_select(_S1141, 16U,0U);
    float _S1147 = noiseValue_0(_S1140 >> _S1146);
    return Random_x24init_0(address_4, _S1147);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S1148;
    (&_S1148)->dir = dir_10;
    (&_S1148)->radiance = radiance_1;
    (&_S1148)->density = density_3;
    (&_S1148)->random_state = random_state_7;
    return _S1148;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_17, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S1149 = importance(first_2, p_17, normal_4);
    float _S1150 = importance(second_1, p_17, normal_4);
    float2  _S1151 = make_float2 (_S1149, _S1150);
    bool _S1152 = _S1149 == 0.0f;
    bool _S1153;
    if(_S1152)
    {
        _S1153 = _S1150 == 0.0f;
    }
    else
    {
        _S1153 = false;
    }
    if(_S1153)
    {
        return 2U;
    }
    float _S1154 = _S1149 + _S1150;
    bool _S1155 = _S1150 > 0.0f;
    if(_S1155)
    {
        _S1153 = (*pick_0 * _S1154) >= _S1149;
    }
    else
    {
        _S1153 = false;
    }
    uint _S1156 = uint(_S1153);
    float _S1157 = (F32_min(((*pick_0 * _S1154 - float(_S1156) * _S1149) / _slang_vector_get_element(_S1151, _S1156)), (0.99999994039535522f)));
    *pick_0 = _S1157;
    float _S1158 = *probability_3 * (_slang_vector_get_element(_S1151, _S1156) / _S1154);
    *probability_3 = _S1158;
    return _S1156;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_18, float u1_0, float u2_0)
{
    float3  _S1159 = center_1 - p_18;
    float _S1160 = radius_1 * radius_1 / dot_0(_S1159, _S1159);
    float _S1161 = u1_0 * _S1160 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S1160), (0.0f)))))));
    float _S1162 = 2.0f * u1_0;
    bool _S1163 = _S1160 >= 1.0f;
    float _S1164 = _slang_select(_S1163, _S1162,_S1161);
    float _S1165 = (F32_sqrt(((F32_max((_S1164 * (2.0f - _S1164)), (0.0f))))));
    float _S1166 = 6.28318548202514648f * u2_0;
    float3  _S1167 = make_float3 (_S1165 * (F32_cos((_S1166))), 1.0f - _S1164, _S1165 * (F32_sin((_S1166))));
    float3  _S1168 = ((((_S1159)) * make_float3(rnorm3df(((_S1159)).x, ((_S1159)).y, ((_S1159)).z))));
    float3  _S1169 = tangentToWorld(_S1167, _S1168);
    return _S1169;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S1170 = center_2 - ray_1->origin;
    float3  _S1171 = ray_1->unit_direction;
    float _S1172 = dot_0(_S1170, ray_1->unit_direction);
    float3  _S1173 = _S1170 - make_float3 (_S1172) * _S1171;
    float _S1174 = dot_0(_S1173, _S1173);
    float _S1175 = radius_3 * radius_3;
    bool _S1176 = _S1174 > _S1175;
    if(_S1176)
    {
        return 4.294967296e+09f;
    }
    float _S1177 = (F32_sqrt((_S1175 - _S1174)));
    float _S1178 = _S1172 - _S1177;
    float _S1179 = _S1172 + _S1177;
    bool _S1180 = _S1178 > 0.0000152587890625f;
    bool _S1181;
    if(_S1180)
    {
        _S1181 = _S1178 < max_len_0;
    }
    else
    {
        _S1181 = false;
    }
    if(_S1181)
    {
        return _S1178;
    }
    bool _S1182 = _S1179 > 0.0000152587890625f;
    if(_S1182)
    {
        _S1181 = _S1179 < max_len_0;
    }
    else
    {
        _S1181 = false;
    }
    if(_S1181)
    {
        return _S1179;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_2, Matrix<float, 3, 3>  right_1)
{
    float3  result_11;
    int j_4 = int(0);
    for(;;)
    {
        if(j_4 < int(3))
        {
        }
        else
        {
            break;
        }
        int i_22 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_22 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_2, i_22) * _slang_vector_get_element(right_1.rows[i_22], j_4);
            i_22 = i_22 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_11, j_4) = sum_0;
        j_4 = j_4 + int(1);
    }
    return result_11;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_10)
{
    float _S1183 = sign_0(dot_0(- dir_11, n_10));
    float3  _S1184 = emissive_0 * make_float3 ((F32_max((_S1183), (0.0f))));
    bool _S1185 = ((true));
    float3  _S1186 = _slang_select(_S1185, emissive_0,_S1184);
    return _S1186;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S1187 = draw(init_random_state_1, 4U);
    float3  _S1188 = make_float3 (0.0f);
    TreeSample _S1189 = TreeSample_x24init_0(_S1188, _S1188, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S1189;
    float3  _S1190 = _slang_select(sided_0, _S1188,smooth_n_3);
    float3  _S1191 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S1187.value;
    float probability_4 = 1.0f;
    bool _S1192 = distributed_0();
    uint n_11;
    bool _S1193;
    if(_S1192)
    {
        uint _S1194 = distributionSearch_0(pick_1);
        uint _S1195 = (fcptDistributionSlot((_S1194)));
        uint _S1196 = trailLeaf_0(_S1195);
        float _S1197 = (fcptDistributionShare((_S1195)));
        probability_4 = _S1197;
        n_11 = _S1196;
    }
    else
    {
        n_11 = 0U;
        for(;;)
        {
            uint4  _S1198 = (fcptLightNode((n_11)));
            if((_S1198.x) == 0U)
            {
            }
            else
            {
                break;
            }
            uint _S1199 = (fcptLightSecond((n_11)));
            uint _S1200 = n_11 + 1U;
            LightNode _S1201 = (fcptLightBounds((_S1200)));
            LightNode _S1202 = (fcptLightBounds((_S1199)));
            uint _S1203 = pickChild(_S1201, _S1202, origin_4, _S1190, &pick_1, &probability_4);
            bool _S1204 = _S1203 > 1U;
            if(_S1204)
            {
                return sample_0;
            }
            bool _S1205 = _S1203 == 1U;
            uint _S1206 = _slang_select(_S1205, _S1199,_S1200);
            n_11 = _S1206;
        }
        bool _S1207 = n_11 == 0U;
        if(_S1207)
        {
            LightNode _S1208 = (fcptLightBounds((0U)));
            float _S1209 = importance(_S1208, origin_4, _S1190);
            _S1193 = !(_S1209 > 0.0f);
        }
        else
        {
            _S1193 = false;
        }
        if(_S1193)
        {
            return sample_0;
        }
    }
    uint4  _S1210 = (fcptLightNode((n_11)));
    bool _S1211 = (fcptLampsUsed());
    if(_S1211)
    {
        _S1193 = (_S1210.x) == 2U;
    }
    else
    {
        _S1193 = false;
    }
    uint _S1212 = _S1210.w;
    bool _S1213 = (fcptLampsUsed());
    uint _S1214 = _slang_select(_S1213, _S1212,0U);
    float2  _S1215 = make_float2 (0.0f);
    FKHit _S1216 = Hit_x24init_0(_S1215, 4294967295U, 0U, 0U, 0.0f);
    bool _S1217;
    if(_S1193)
    {
        _S1217 = _S1214 == 0U;
    }
    else
    {
        _S1217 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S1217)
    {
        uint _S1218 = _S1210.y;
        FKLight _S1219 = (fcptLight((_S1218)));
        if(sided_0)
        {
            float _S1220 = sign_0(dot_0(geometry_n_2, _S1219.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S1220);
            float3  _S1221 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S1221;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S1191;
            lift_n_0 = smooth_n_3;
        }
        bool _S1222 = (_S1219.variance) == 0.0f;
        if(_S1222)
        {
            float3  _S1223 = _S1219.position - start_4;
            float3  _S1224 = ((((_S1223)) * make_float3(rnorm3df(((_S1223)).x, ((_S1223)).y, ((_S1223)).z))));
            (&sample_0)->dir = _S1224;
            float3  _S1225 = _S1219.color * make_float3 (_S1219.intensity) / make_float3 (dot_0(_S1223, _S1223) * probability_4);
            (&sample_0)->radiance = _S1225;
            shadow_1 = _S1223;
            emitter_0 = _S1216;
            emitter_point_0 = _S1188;
        }
        else
        {
            float2  _S1226 = drawPair(init_random_state_1, 5U);
            float3  _S1227 = sampleSphere(_S1219.position, _S1219.variance, start_4, _S1226.x, _S1226.y);
            (&sample_0)->dir = _S1227;
            float _S1228 = sphereDensity(_S1219.position, _S1219.variance, start_4);
            float _S1229 = probability_4 * _S1228;
            (&sample_0)->density = _S1229;
            float3  _S1230 = pointLightRadiance(_S1219.color, _S1219.intensity, _S1219.variance);
            float3  _S1231 = _S1230 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S1231;
            FKRay _S1232 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S1233 = raySphere_0(_S1219.position, _S1219.variance, &_S1232, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S1233);
            FKHit _S1234 = Hit_x24init_0(_S1215, _S1218, 0U, 1U, 0.0f);
            float3  _S1235 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S1234;
            emitter_point_0 = _S1235;
        }
    }
    else
    {
        bool _S1236 = !_S1193;
        uint triangle_index_3;
        if(_S1236)
        {
            uint _S1237 = (fcptTriangleOffset((_S1210.y)));
            uint _S1238 = _S1237 + _S1210.z;
            triangle_index_3 = _S1238;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S1239 = _S1214 == 3U;
        if(_S1239)
        {
            _S1217 = sided_0;
        }
        else
        {
            _S1217 = false;
        }
        if(_S1217)
        {
            FKLight _S1240 = (fcptLight((_S1210.y)));
            float _S1241 = sign_0(dot_0(geometry_n_2, _S1240.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S1241);
            float3  _S1242 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S1242;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_4 = _S1191;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S1243 = lightShape_0(_S1210, triangle_index_3, _S1214, start_4);
        float2  _S1244 = drawPair(init_random_state_1, 5U);
        float _S1245 = (F32_sqrt((_S1244.x)));
        float _S1246 = _S1244.y;
        float2  _S1247 = make_float2 (_S1245 * (1.0f - _S1246), _S1245 * _S1246);
        bool _S1248 = _S1214 == 1U;
        float2  uv_1;
        if(_S1248)
        {
            float2  _S1249 = make_float2 (2.0f) * _S1244 - make_float2 (1.0f);
            uv_1 = _S1249;
        }
        else
        {
            bool _S1250 = _S1214 >= 2U;
            if(_S1250)
            {
                float _S1251 = 6.28318548202514648f * _S1246;
                float2  _S1252 = make_float2 (_S1245) * make_float2 ((F32_cos((_S1251))), (F32_sin((_S1251))));
                uv_1 = _S1252;
            }
            else
            {
                uv_1 = _S1247;
            }
        }
        float _S1253 = 1.0f - uv_1.x - uv_1.y;
        float _S1254 = 1.0f - _S1245;
        bool _S1255 = _S1214 == 0U;
        float _S1256 = _slang_select(_S1255, _S1254,_S1253);
        float3  _S1257 = mul_0(make_float3 (_S1256, uv_1.x, uv_1.y), _S1243);
        bool _S1258 = !sided_0;
        if(_S1258)
        {
            _S1217 = true;
        }
        else
        {
            _S1217 = geometry_offset_1 == 0.0f;
        }
        if(_S1217)
        {
            _S1217 = true;
        }
        else
        {
            bool _S1259 = oneSide_0(origin_4, smooth_n_3, _S1243, _S1193);
            _S1217 = _S1259;
        }
        bool _S1260;
        if(_S1193)
        {
            _S1260 = _S1248;
        }
        else
        {
            _S1260 = false;
        }
        if(_S1260)
        {
            _S1260 = _S1217;
        }
        else
        {
            _S1260 = false;
        }
        bool _S1261;
        if(sided_0)
        {
            _S1261 = _S1217;
        }
        else
        {
            _S1261 = false;
        }
        if(_S1261)
        {
            if(_S1260)
            {
                _S1261 = true;
            }
            else
            {
                if(_S1236)
                {
                    _S1261 = _S1255;
                }
                else
                {
                    _S1261 = false;
                }
            }
        }
        else
        {
            _S1261 = false;
        }
        if(_S1261)
        {
            float3  _S1262 = (_S1243.rows[int(0)] + _S1243.rows[int(1)] + _S1243.rows[int(2)]) / make_float3 (3.0f);
            float3  _S1263 = _slang_select(_S1236, _S1262,_S1243.rows[int(0)]);
            float _S1264 = sign_0(dot_0(geometry_n_2, _S1263 - origin_4));
            float3  lift_n_3 = smooth_n_3 * make_float3 (_S1264);
            float3  _S1265 = origin_4 + make_float3 (geometry_offset_1) * lift_n_3;
            start_4 = _S1265;
            lift_n_0 = lift_n_3;
        }
        if(_S1236)
        {
            _S1261 = _S1255;
        }
        else
        {
            _S1261 = false;
        }
        if(_S1261)
        {
        }
        else
        {
            _S1217 = false;
        }
        if(_S1217)
        {
            bool _S1266 = triangleSpherical_0(start_4, _S1243);
            _S1217 = _S1266;
        }
        else
        {
            _S1217 = false;
        }
        float4  _S1267 = make_float4 (0.0f);
        float4  angle_0 = _S1267;
        if(_S1260)
        {
            float3  _S1268 = _S1243.rows[int(1)] - _S1243.rows[int(0)];
            float3  _S1269 = _S1243.rows[int(2)] - _S1243.rows[int(0)];
            float4  _S1270 = rectSolidAngle_0(start_4, _S1243.rows[int(0)], _S1268, _S1269, _S1244, true);
            angle_0 = _S1270;
            float4  _S1271 = angle_0;
            float3  point_1 = float3 {_S1271.x, _S1271.y, _S1271.z};
            float3  _S1272 = point_1 - _S1243.rows[int(0)];
            float2  _S1273 = make_float2 (dot_0(_S1272, _S1268) / dot_0(_S1268, _S1268), dot_0(_S1272, _S1269) / dot_0(_S1269, _S1269));
            shadow_1 = point_1;
            uv_1 = _S1273;
        }
        else
        {
            if(_S1217)
            {
                float4  _S1274 = sphericalTriangle_0(start_4, _S1243, _S1244);
                float3  _S1275 = _S1243.rows[int(1)] - _S1243.rows[int(0)];
                float3  _S1276 = _S1243.rows[int(2)] - _S1243.rows[int(0)];
                float3  _S1277 = cross_0(_S1275, _S1276);
                float3  _S1278 = float3 {_S1274.x, _S1274.y, _S1274.z};
                float _S1279 = dot_0(_S1277, _S1243.rows[int(0)] - start_4);
                float _S1280 = dot_0(_S1277, _S1278);
                float3  point_2 = start_4 + _S1278 * make_float3 (_S1279 / _S1280);
                float _S1281 = _S1274.w;
                float _S1282 = 1.0f / _S1281;
                *&((&angle_0)->w) = _S1282;
                float3  _S1283 = point_2 - _S1243.rows[int(0)];
                float _S1284 = dot_0(_S1275, _S1275);
                float _S1285 = dot_0(_S1276, _S1276);
                float _S1286 = dot_0(_S1275, _S1276);
                float _S1287 = _S1284 * _S1285 - _S1286 * _S1286;
                float _S1288 = dot_0(_S1283, _S1275);
                float _S1289 = dot_0(_S1283, _S1276);
                float2  _S1290 = make_float2 (_S1285 * _S1288 - _S1286 * _S1289, _S1284 * _S1289 - _S1286 * _S1288) / make_float2 (_S1287);
                bool _S1291 = !(_S1281 > 0.0f);
                if(_S1291)
                {
                    _S1261 = true;
                }
                else
                {
                    _S1261 = !((_S1279 / _S1280) > 0.0f);
                }
                if(_S1261)
                {
                    return sample_0;
                }
                shadow_1 = point_2;
                uv_1 = _S1290;
            }
            else
            {
                shadow_1 = _S1257;
            }
        }
        float3  _S1292 = cross_0(_S1243.rows[int(1)] - _S1243.rows[int(0)], _S1243.rows[int(2)] - _S1243.rows[int(0)]);
        if(_S1193)
        {
            _S1261 = !((dot_0(_S1292, shadow_1 - origin_4)) > 0.0f);
        }
        else
        {
            _S1261 = false;
        }
        if(_S1261)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1293 = sign_0(dot_0(geometry_n_2, shadow_1 - origin_4));
            float3  _S1294 = smooth_n_3 * make_float3 (_S1293);
            if(_S1239)
            {
                _S1261 = true;
            }
            else
            {
                if(_S1260)
                {
                    _S1261 = true;
                }
                else
                {
                    _S1261 = _S1217;
                }
                if(_S1261)
                {
                    _S1261 = geometry_offset_1 > 0.0f;
                }
                else
                {
                    _S1261 = false;
                }
            }
            float3  _S1295 = _slang_select(_S1261, lift_n_0,_S1294);
            float3  _S1296 = origin_4 + make_float3 (geometry_offset_1) * _S1295;
            start_4 = _S1296;
            lift_n_0 = _S1295;
        }
        else
        {
            bool _S1297 = !((dot_0(smooth_n_3, shadow_1 - origin_4)) > 0.0f);
            if(_S1297)
            {
                return sample_0;
            }
        }
        FKHit _S1298 = Hit_x24init_0(uv_1, _S1210.y, triangle_index_3, uint(_S1193), 0.0f);
        float3  _S1299 = shadow_1 - start_4;
        float3  _S1300 = ((((_S1299)) * make_float3(rnorm3df(((_S1299)).x, ((_S1299)).y, ((_S1299)).z))));
        (&sample_0)->dir = _S1300;
        float _S1301 = probability_4;
        float _S1302 = _slang_select(_S1248, 8.0f,1.0f);
        bool _S1303 = _S1214 >= 2U;
        float _S1304 = _slang_select(_S1303, 6.28318548202514648f,_S1302);
        float _S1305 = solidAngle(_S1301, _S1292 * make_float3 (_S1304), _S1299);
        float _S1306 = probability_4 * angle_0.w;
        if(_S1260)
        {
            _S1193 = true;
        }
        else
        {
            _S1193 = _S1217;
        }
        float _S1307 = _slang_select(_S1193, _S1306,_S1305);
        (&sample_0)->density = _S1307;
        float3  _S1308 = shadow_1;
        shadow_1 = _S1299;
        emitter_0 = _S1298;
        emitter_point_0 = _S1308;
    }
    FKHit _S1309 = emitter_0;
    float3  _S1310 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1309);
    bool _S1311 = (emitter_0.instance_index) != 4294967295U;
    if(_S1311)
    {
        bool _S1312 = (fcptShadowFirst());
        bool _S1313 = !_S1312;
        if(_S1313)
        {
            _S1193 = true;
        }
        else
        {
            _S1193 = !all_1(_S1310 == _S1188);
        }
    }
    else
    {
        _S1193 = false;
    }
    if(_S1193)
    {
        FKSurface _S1314 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1314.random_state;
        float3  _S1315 = emitted_0(_S1314.material.emissive, (&sample_0)->dir, _S1314.smooth_n);
        float3  _S1316 = _slang_select(_S1314.skip, _S1188,_S1315);
        float3  _S1317 = _S1316 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1317;
    }
    if(_S1311)
    {
        bool _S1318 = (fcptLightShadowless((emitter_0)));
        _S1193 = _S1318;
    }
    else
    {
        _S1193 = false;
    }
    if(_S1193)
    {
        (&sample_0)->density = 0.0f;
    }
    float3  _S1319 = (&sample_0)->radiance * _S1310;
    bool _S1320 = all_1(_S1310 == _S1188);
    float3  _S1321 = _slang_select(_S1320, _S1188,_S1319);
    (&sample_0)->radiance = _S1321;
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
    float _S1322 = 1.0f / (1.0f + b_3 / a_8 * (b_3 / a_8));
    bool _S1323 = b_3 > 0.0f;
    float _S1324 = _slang_select(_S1323, _S1322,1.0f);
    return _S1324;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S1325 = vertex_0->none;
    if(_S1325)
    {
        return 1.0f;
    }
    bool _S1326 = (fcptLightShadowless((*hit_1)));
    if(_S1326)
    {
        return 0.0f;
    }
    uint _S1327 = (fcptLightSlot((*hit_1)));
    float _S1328 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1327, light_point_1);
    float _S1329 = powerHeuristic(vertex_0->pdf, _S1328);
    return _S1329;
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
    bool _S1330 = wavelength_5 > 0.0f;
    if(_S1330)
    {
        float _S1331 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1331);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_1, uint offset_1, uint count_2)
{
    return (e_1 >> offset_1) & ((1U << count_2) - 1U);
}

__device__ float3  safeDivide(float3  a_9, float3  b_4)
{
    float3  _S1332 = a_9 / b_4;
    float3  _S1333 = make_float3 (0.0f);
    bool3  _S1334 = b_4 == _S1333;
    float3  _S1335 = _slang_select(_S1334, _S1333,_S1332);
    return _S1335;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_2, uint count_3)
{
    uint _S1336 = (1U << count_3) - 1U;
    return (e_2 & (~(_S1336 << offset_2))) | ((newbits_0 & _S1336) << offset_2);
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1337 = (counts_0 & 545392672U) >> 5U;
    uint _S1338 = _slang_select(escaped_0, _S1337,0U);
    uint _S1339 = (counts_0 & 3749574623U) - _S1338 - before_0;
    uint _S1340 = extractBits_0(before_0, 24U, 5U);
    uint _S1341 = insertBits_0(_S1339, _S1340, 24U, 5U);
    uint _S1342 = _slang_select(blurs_0, 1U,0U);
    uint _S1343 = insertBits_0(_S1341, _S1342, 31U, 1U);
    return _S1343;
}

__device__ Reservoir withEnd(Reservoir r_5, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_5;
    uint _S1344 = insertBits_0(r_5.path, end_0, 0U, 5U);
    uint _S1345 = insertBits_0(_S1344, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1345;
    (&candidate_0)->f = f_7;
    uint _S1346 = counts_1 & 8255455U;
    bool _S1347 = end_type_0 == 1U;
    bool _S1348;
    if(_S1347)
    {
        _S1348 = true;
    }
    else
    {
        _S1348 = end_type_0 == 2U;
    }
    if(_S1348)
    {
        _S1348 = true;
    }
    else
    {
        _S1348 = end_type_0 == 3U;
    }
    bool _S1349 = _S1346 == 0U;
    if(_S1349)
    {
        _S1348 = true;
    }
    else
    {
        if(_S1348)
        {
            _S1348 = (_S1346 & 4294700990U) == 0U;
        }
        else
        {
            _S1348 = false;
        }
        if(_S1348)
        {
            _S1348 = (_S1346 & (_S1346 - 1U)) == 0U;
        }
        else
        {
            _S1348 = false;
        }
    }
    uint _S1350 = _slang_select(_S1348, 1U,0U);
    uint _S1351 = insertBits_0(r_5.bounces, _S1350, 30U, 1U);
    (&candidate_0)->bounces = _S1351;
    return candidate_0;
}

static __device__ float3  abs_0(float3  x_23)
{
    float3  result_12;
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
        *_slang_vector_get_element_ptr(&result_12, i_23) = (F32_abs((_slang_vector_get_element(x_23, i_23))));
        i_23 = i_23 + int(1);
    }
    return result_12;
}

__device__ float resamplingTarget(float3  f_8)
{
    float _S1352 = rgb_to_greyscale(abs_0(f_8));
    return _S1352;
}

static __device__ bool3  isfinite_0(float3  x_24)
{
    bool3  result_13;
    int i_24 = int(0);
    for(;;)
    {
        if(i_24 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_13, i_24) = (F32_isfinite((_slang_vector_get_element(x_24, i_24))));
        i_24 = i_24 + int(1);
    }
    return result_13;
}

__device__ float3  clampContribution(float3  color_4, float clamp_2)
{
    float3  _S1353 = make_float3 (0.0f);
    bool3  _S1354 = isfinite_0(color_4);
    float3  _S1355 = _slang_select(_S1354, color_4,_S1353);
    float _S1356 = (F32_abs((_S1355.x))) + (F32_abs((_S1355.y))) + (F32_abs((_S1355.z)));
    float _S1357 = 3.0f * clamp_2;
    float _S1358 = _S1357 / _S1356;
    bool _S1359 = clamp_2 > 0.0f;
    bool _S1360;
    if(_S1359)
    {
        _S1360 = _S1356 > _S1357;
    }
    else
    {
        _S1360 = false;
    }
    float _S1361 = _slang_select(_S1360, _S1358,1.0f);
    return _S1355 * make_float3 (_S1361);
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1362 = resamplingTarget(weight_1);
    bool _S1363 = _S1362 > 0.0f;
    bool _S1364;
    if(_S1363)
    {
        _S1364 = _S1362 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1364 = false;
    }
    bool _S1365 = !_S1364;
    if(_S1365)
    {
        return;
    }
    uint _S1366 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1367 = _S1366 == 1U;
    float _S1368 = sel_2->clamps.y;
    float _S1369 = sel_2->clamps.x;
    float _S1370 = _slang_select(_S1367, _S1369,_S1368);
    float3  clamped_0 = clampContribution(weight_1, _S1370);
    bool _S1371 = sel_2->sums;
    if(_S1371)
    {
        float3  _S1372 = sel_2->color + clamped_0;
        sel_2->color = _S1372;
        return;
    }
    float _S1373 = sel_2->w_sum + _S1362;
    sel_2->w_sum = _S1373;
    float3  _S1374 = sel_2->color + clamped_0;
    sel_2->color = _S1374;
    Random _S1375 = pcg(sel_2->random_state);
    sel_2->random_state = _S1375.state;
    bool _S1376 = (_S1375.value * sel_2->w_sum) <= _S1362;
    if(_S1376)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_6, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_5, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_3)
{
    Shift _S1377 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1378 = !nee_vertex_0->none;
    float _S1379 = _slang_select(_S1378, sky_pdf_0,0.0f);
    float3  _S1380 = ray_2->unit_direction;
    float _S1381 = escapeWeight_0(_S1379, ray_2->unit_direction);
    uint _S1382 = prev_0->lobe;
    bool _S1383 = (fcptFlagsEscapes());
    float3  _S1384 = environment_0(_S1380, b_5, (prev_0->lobe) | _slang_select(_S1383, 8U,0U));
    float3  _S1385 = pathColor(throughput_0 * _S1384, spectral_weight_0, wavelength_6);
    if(replay_1)
    {
        bool _S1386 = b_5 == stop_0;
        bool _S1387;
        if(_S1386)
        {
            _S1387 = rc_0 == 3U;
        }
        else
        {
            _S1387 = false;
        }
        if(_S1387)
        {
            return Shift_x24init_0(_S1385 * make_float3 (_S1381) / make_float3 (r_6->jac), density_4 / r_6->jac);
        }
        bool _S1388 = rc_0 == 0U;
        if(_S1388)
        {
            _S1387 = end_type_1 == 3U;
        }
        else
        {
            _S1387 = false;
        }
        if(_S1387)
        {
            _S1387 = b_5 == end_1;
        }
        else
        {
            _S1387 = false;
        }
        if(_S1387)
        {
            _S1387 = !prev_0->rough;
        }
        else
        {
            _S1387 = false;
        }
        if(_S1387)
        {
            return Shift_x24init_0(_S1385 * make_float3 (_S1381), 1.0f);
        }
        return _S1377;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1389 = chain_0->path;
    uint _S1390 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1391 = _S1390 == 1U;
    if(_S1391)
    {
        uint _S1392 = extractBits_0(_S1389, 5U, 5U);
        bool _S1393 = _S1392 == b_5;
        float _S1394 = _slang_select(_S1393, 1.0f,_S1381);
        float3  _S1395 = safeDivide(_S1385 * make_float3 (_S1394), chain_throughput_0);
        (&candidate_2)->radiance = _S1395;
        uint _S1396 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1396;
    }
    else
    {
        bool _S1397 = prev_0->rough;
        if(_S1397)
        {
            uint _S1398 = insertBits_0(strata_0, b_5 + 1U, 5U, 5U);
            uint _S1399 = insertBits_0(_S1398, 3U, 10U, 2U);
            uint _S1400 = insertBits_0(_S1399, _S1382, 15U, 3U);
            bool _S1401 = prev_0->inside;
            uint _S1402 = _slang_select(_S1401, 1U,0U);
            uint _S1403 = insertBits_0(_S1400, _S1402, 22U, 1U);
            (&candidate_2)->path = _S1403;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1380;
        }
    }
    float3  _S1404 = _S1385 * make_float3 (_S1381);
    Reservoir _S1405 = withEnd(candidate_2, 3U, b_5, _S1404, counts_2);
    offer(sel_3, _S1405, _S1404 * make_float3 (scale_3) / make_float3 (density_4));
    return _S1377;
}

static __device__ float4  asfloat_0(uint4  x_25)
{
    float4  result_14;
    int i_25 = int(0);
    for(;;)
    {
        if(i_25 < int(4))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_14, i_25) = (U32_asfloat((_slang_vector_get_element(x_25, i_25))));
        i_25 = i_25 + int(1);
    }
    return result_14;
}

__device__ void offerShifted(Selection * sel_4, Reservoir r_7, Shift shifted_0, float mis_0)
{
    Reservoir candidate_3 = r_7;
    float3  _S1406 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1406;
    float _S1407 = r_7.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1407;
    float2  _S1408 = sel_4->clamps;
    float2  _S1409 = _S1408 * make_float2 (mis_0);
    sel_4->clamps = _S1409;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_7.w));
    sel_4->clamps = _S1408;
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_3)
{
    Reservoir r_8 = sel_5.r;
    float _S1410 = resamplingTarget((&r_8)->f);
    float _S1411 = sel_5.w_sum / _S1410;
    bool _S1412 = _S1410 > 0.0f;
    float _S1413 = _slang_select(_S1412, _S1411,0.0f);
    (&r_8)->w = _S1413;
    (&r_8)->c = c_3;
    return r_8;
}

static __device__ uint2  asuint_0(float2  x_26)
{
    uint2  result_15;
    int i_26 = int(0);
    for(;;)
    {
        if(i_26 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_15, i_26) = (F32_asuint((_slang_vector_get_element(x_26, i_26))));
        i_26 = i_26 + int(1);
    }
    return result_15;
}

static __device__ void restir_spatial_0(uint3  global_invocation_id_0)
{
    uint2  _S1414 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1415 = make_int2 ((int)_S1414.x, (int)_S1414.y);
    float3  _S1416 = make_float3 (0.0f);
    float2  _S1417 = make_float2 (0.0f);
    FKHit _S1418 = Hit_x24init_0(_S1417, 0U, 0U, 0U, 0.0f);
    Domain _S1419 = Domain_x24init_0(_S1416, _S1416, &_S1418, 0.0f, 0.0f, _S1417);
    Domain dom_5 = _S1419;
    bool _S1420 = (fcptCurrentDomain((_S1415), (&dom_5)));
    bool _S1421 = !_S1420;
    if(_S1421)
    {
        Reservoir _S1422 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1415), (_S1422), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1423 = (fcptLoadReservoirTemporal((_S1415)));
    FixedArray<int2 , 3>  partners_0;
    FixedArray<float, 3>  c_n_0;
    uint t_10 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S1423.c;
    for(;;)
    {
        uint _S1424 = (fcptRestirNeighbours());
        if(t_10 < _S1424)
        {
        }
        else
        {
            break;
        }
        int2  _S1425 = partner_0(_S1415, t_10);
        partners_0[t_10] = _S1425;
        Domain neighbor_0 = _S1419;
        bool _S1426 = (fcptCurrentDomain((_S1425), (&neighbor_0)));
        if(_S1426)
        {
            uint domains_1 = domains_0 | (1U << t_10);
            float count_5 = count_4 + 1.0f;
            uint4  _S1427 = (fcptReservoirTemporal((_S1425), (0U)));
            float _S1428 = (U32_asfloat((_S1427.w)));
            c_n_0[t_10] = _S1428;
            float c_sum_1 = c_sum_0 + c_n_0[t_10];
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_11 = t_10 + 1U;
        t_10 = t_11;
    }
    float _S1429 = _S1423.c / (F32_max((count_4), (1.0f)));
    float _S1430 = resamplingTarget(_S1423.f);
    bool _S1431 = count_4 == 0.0f;
    float _S1432 = _slang_select(_S1431, 1.0f,0.0f);
    Selection _S1433 = (Selection{});
    Selection sel_6 = _S1433;
    uint _S1434 = (fcptFrame());
    uint _S1435 = hash(_S1434);
    uint _S1436 = global_invocation_id_0.x;
    uint2  _S1437 = (fcptRenderSize());
    uint _S1438 = stream(_S1435, _S1436 + _S1437.x * global_invocation_id_0.y);
    uint _S1439 = stream(_S1438, 195U);
    (&sel_6)->random_state = _S1439;
    float _S1440 = (fcptClampDirect());
    float _S1441 = (fcptClampIndirect());
    float2  _S1442 = make_float2 (_S1440, _S1441);
    (&sel_6)->clamps = _S1442;
    t_10 = 0U;
    float canonical_mis_0 = _S1432;
    for(;;)
    {
        uint _S1443 = (fcptRestirNeighbours());
        if(t_10 < _S1443)
        {
        }
        else
        {
            break;
        }
        int2  _S1444 = partners_0[t_10];
        bool _S1445 = ((domains_0 >> t_10) & 1U) != 0U;
        if(_S1445)
        {
            float _S1446 = (c_n_0[t_10] + _S1429) / c_sum_0;
            bool _S1447 = _S1430 > 0.0f;
            float canonical_mis_1;
            if(_S1447)
            {
                uint4  _S1448 = (fcptShiftData((_S1415), (t_10)));
                float4  _S1449 = asfloat_0(_S1448);
                float _S1450 = _S1446 * _S1429 * _S1430;
                float _S1451 = _S1429 * _S1430;
                float _S1452 = resamplingTarget(float3 {_S1449.x, _S1449.y, _S1449.z});
                float canonical_mis_2 = canonical_mis_0 + _S1450 / (_S1451 + c_n_0[t_10] * _S1452);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            uint4  _S1453 = (fcptShiftData((_S1444), (t_10)));
            float4  _S1454 = asfloat_0(_S1453);
            float3  _S1455 = float3 {_S1454.x, _S1454.y, _S1454.z};
            bool _S1456 = any_1(_S1455 != _S1416);
            bool _S1457;
            if(_S1456)
            {
                _S1457 = (c_n_0[t_10]) > 0.0f;
            }
            else
            {
                _S1457 = false;
            }
            if(_S1457)
            {
                Reservoir _S1458 = (fcptLoadReservoirTemporal((_S1444)));
                float _S1459 = resamplingTarget(_S1458.f);
                Shift _S1460 = Shift_x24init_0(_S1455, _S1454.w);
                float _S1461 = _S1446 * c_n_0[t_10] * _S1459;
                float _S1462 = c_n_0[t_10] * _S1459;
                float _S1463 = resamplingTarget(_S1455);
                offerShifted(&sel_6, _S1458, _S1460, _S1461 / (_S1462 + _S1429 * _S1463));
            }
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_12 = t_10 + 1U;
        t_10 = t_12;
    }
    offerShifted(&sel_6, _S1423, Shift_x24init_0(_S1423.f, 1.0f), canonical_mis_0);
    Reservoir _S1464 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1415), (_S1464), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1415), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1415), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_27)
{
    uint3  result_16;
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
        *_slang_vector_get_element_ptr(&result_16, i_27) = (F32_asuint((_slang_vector_get_element(x_27, i_27))));
        i_27 = i_27 + int(1);
    }
    return result_16;
}

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_1)
{
    uint _S1465 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1466 = _S1465 != 4294967295U;
    if(_S1466)
    {
        uint2  _S1467 = make_uint2 (_S1465, _S1465 >> 14U) & make_uint2 (16383U);
        int2  _S1468 = make_int2 ((int)_S1467.x, (int)_S1467.y);
        ShiftJob _S1469 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1469;
        Shift _S1470 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1471 = _S1465 >> 28U;
        bool _S1472 = spatialJob_0(_S1468, _S1471, &shift_job_0, true);
        Shift shifted_1;
        if(_S1472)
        {
            Domain _S1473 = (&shift_job_0)->dom;
            Reservoir _S1474 = (&shift_job_0)->r;
            Shift _S1475 = passShift_0(&_S1473, &_S1474);
            shifted_1 = _S1475;
        }
        else
        {
            shifted_1 = _S1470;
        }
        fcptStoreShiftData((_S1468), (_S1471), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1476 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1477 = _S1476 != 4294967295U;
    if(_S1477)
    {
        uint2  _S1478 = make_uint2 (_S1476, _S1476 >> 14U) & make_uint2 (16383U);
        int2  _S1479 = make_int2 ((int)_S1478.x, (int)_S1478.y);
        int2  _S1480 = storedNeighbor_0(_S1479);
        uint _S1481 = _S1476 >> 28U;
        Shift _S1482 = temporalShiftAt_0(_S1479, _S1480, _S1481);
        fcptStoreTemporalShift((_S1479), (_S1481), (make_uint4 (asuint_1(_S1482.f).x, asuint_1(_S1482.f).y, asuint_1(_S1482.f).z, (F32_asuint((_S1482.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_10, float b_6, float t_13)
{
    return a_10 + (b_6 - a_10) * t_13;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1483 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1484 = make_int2 ((int)_S1483.x, (int)_S1483.y);
    float3  _S1485 = make_float3 (0.0f);
    float2  _S1486 = make_float2 (0.0f);
    FKHit _S1487 = Hit_x24init_0(_S1486, 0U, 0U, 0U, 0.0f);
    Domain _S1488 = Domain_x24init_0(_S1485, _S1485, &_S1487, 0.0f, 0.0f, _S1486);
    Domain dom_6 = _S1488;
    bool _S1489 = (fcptCurrentDomain((_S1484), (&dom_6)));
    bool _S1490 = !_S1489;
    if(_S1490)
    {
        Reservoir _S1491 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1484), (_S1491), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1492 = (fcptLoadReservoirInitial((_S1484)));
    bool _S1493 = (fcptTemporalQueued());
    bool _S1494 = (fcptSceneUnchanged());
    bool _S1495;
    if(_S1494)
    {
        _S1495 = true;
    }
    else
    {
        _S1495 = !_S1493;
    }
    int2  q_3;
    if(_S1495)
    {
        int2  _S1496 = sampleNeighbor_0(_S1484, _S1492.seed);
        q_3 = _S1496;
    }
    else
    {
        int2  _S1497 = storedNeighbor_0(_S1484);
        q_3 = _S1497;
    }
    bool _S1498 = (q_3.x) >= int(0);
    Reservoir r_9;
    if(_S1498)
    {
        Reservoir _S1499 = (fcptLoadReservoirPrevious((q_3)));
        float _S1500 = (F32_min((_S1499.c), (20.0f)));
        uint _S1501 = (fcptRestirDecorrelation());
        bool _S1502 = _S1501 == 1U;
        float c_t_0;
        if(_S1502)
        {
            uint4  _S1503 = (fcptDuplication((q_3)));
            float _S1504 = (U32_asfloat((_S1503.x)));
            float _S1505 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1504), (0.10000000149011612f))));
            float _S1506 = (F32_min((_S1499.c), (_S1505)));
            c_t_0 = _S1506;
        }
        else
        {
            c_t_0 = _S1500;
        }
        bool _S1507 = (fcptSceneUnchanged());
        float4  _S1508 = make_float4 (_S1499.f.x, _S1499.f.y, _S1499.f.z, 1.0f);
        bool _S1509 = !_S1507;
        if(_S1509)
        {
            _S1495 = _S1493;
        }
        else
        {
            _S1495 = false;
        }
        float4  to_current_0;
        if(_S1495)
        {
            uint4  _S1510 = (fcptTemporalShift((_S1484), (0U)));
            float4  _S1511 = asfloat_0(_S1510);
            to_current_0 = _S1511;
        }
        else
        {
            if(_S1509)
            {
                _S1495 = !_S1493;
            }
            else
            {
                _S1495 = false;
            }
            if(_S1495)
            {
                Shift _S1512 = temporalShiftAt_0(_S1484, q_3, 0U);
                float4  _S1513 = make_float4 (_S1512.f.x, _S1512.f.y, _S1512.f.z, _S1512.jac);
                to_current_0 = _S1513;
            }
            else
            {
                to_current_0 = _S1508;
            }
        }
        Domain own_1 = _S1488;
        if(_S1507)
        {
            _S1495 = true;
        }
        else
        {
            bool _S1514 = (fcptPreviousScenes());
            bool _S1515 = !_S1514;
            if(_S1515)
            {
                _S1495 = (_S1492.w) > 0.0f;
            }
            else
            {
                _S1495 = false;
            }
            if(_S1495)
            {
                bool _S1516 = (fcptStoredDomainInitial((_S1484), (_S1492.seed), (&own_1)));
                _S1495 = _S1516;
            }
            else
            {
                _S1495 = false;
            }
            if(_S1495)
            {
                Domain _S1517 = (fcptPreviousDomain((q_3), (_S1492.seed)));
                Domain _S1518 = _S1517;
                Domain _S1519 = own_1;
                bool _S1520 = sameDomain_0(&_S1518, &_S1519);
                _S1495 = _S1520;
            }
            else
            {
                _S1495 = false;
            }
        }
        float4  _S1521 = make_float4 (_S1492.f.x, _S1492.f.y, _S1492.f.z, 1.0f);
        bool _S1522 = !_S1495;
        if(_S1522)
        {
            _S1495 = _S1493;
        }
        else
        {
            _S1495 = false;
        }
        float4  to_previous_0;
        if(_S1495)
        {
            uint4  _S1523 = (fcptTemporalShift((_S1484), (1U)));
            float4  _S1524 = asfloat_0(_S1523);
            to_previous_0 = _S1524;
        }
        else
        {
            if(_S1522)
            {
                _S1495 = !_S1493;
            }
            else
            {
                _S1495 = false;
            }
            if(_S1495)
            {
                Shift _S1525 = temporalShiftAt_0(_S1484, q_3, 1U);
                float4  _S1526 = make_float4 (_S1525.f.x, _S1525.f.y, _S1525.f.z, _S1525.jac);
                to_previous_0 = _S1526;
            }
            else
            {
                to_previous_0 = _S1521;
            }
        }
        float _S1527 = resamplingTarget(_S1492.f);
        float _S1528 = resamplingTarget(_S1499.f);
        Selection _S1529 = (Selection{});
        Selection sel_7 = _S1529;
        uint _S1530 = (fcptFrame());
        uint _S1531 = hash(_S1530);
        uint _S1532 = global_invocation_id_1.x;
        uint2  _S1533 = (fcptRenderSize());
        uint _S1534 = stream(_S1531, _S1532 + _S1533.x * global_invocation_id_1.y);
        uint _S1535 = stream(_S1534, 194U);
        (&sel_7)->random_state = _S1535;
        float _S1536 = _S1492.c * _S1527;
        float4  _S1537 = to_previous_0;
        float _S1538 = resamplingTarget(float3 {_S1537.x, _S1537.y, _S1537.z});
        float _S1539 = _S1536 / (_S1536 + c_t_0 * _S1538);
        float _S1540 = c_t_0 * _S1528;
        float4  _S1541 = to_current_0;
        float3  _S1542 = float3 {_S1541.x, _S1541.y, _S1541.z};
        float _S1543 = resamplingTarget(_S1542);
        float _S1544 = _S1540 / (_S1540 + _S1492.c * _S1543);
        float2  _S1545 = make_float2 (_S1539, _S1544);
        offerShifted(&sel_7, _S1492, Shift_x24init_0(_S1492.f, 1.0f), _S1539);
        offerShifted(&sel_7, _S1499, Shift_x24init_0(_S1542, to_current_0.w), _S1544);
        Reservoir _S1546 = finalize(sel_7, _S1492.c + c_t_0);
        r_9 = _S1546;
    }
    else
    {
        r_9 = _S1492;
    }
    fcptStoreReservoirTemporal((_S1484), (r_9), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_19, uint k_4)
{
    uint _S1547 = ((p_19.x) >> 11U) | (((p_19.y) >> 11U) << 4U);
    uint _S1548 = 8192U + (k_4 >> 9U) + (_S1547 << 20U);
    uint _S1549 = (fkBlueNoiseSize());
    uint2  _S1550 = noiseOffset(_S1548, _S1549);
    uint2  _S1551 = (p_19 + _S1550) & make_uint2 (2047U);
    return ((_S1551.x) | ((_S1551.y) << 11U)) | ((k_4 & 511U) << 23U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_12)
{
    uint _S1552 = stream(pixel_0, 512U);
    return (_S1552 + n_12 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1553 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1554 = make_int2 ((int)_S1553.x, (int)_S1553.y);
    float3  _S1555 = make_float3 (0.0f);
    float2  _S1556 = make_float2 (0.0f);
    FKHit _S1557 = Hit_x24init_0(_S1556, 0U, 0U, 0U, 0.0f);
    Domain _S1558 = Domain_x24init_0(_S1555, _S1555, &_S1557, 0.0f, 0.0f, _S1556);
    Domain dom_7 = _S1558;
    bool _S1559 = (fcptCurrentDomain((_S1554), (&dom_7)));
    bool _S1560 = !_S1559;
    if(_S1560)
    {
        Reservoir _S1561 = (Reservoir{});
        fcptStoreReservoirInitial((_S1554), (_S1561), ((&dom_7)->hit));
        return;
    }
    uint _S1562 = global_invocation_id_2.x;
    uint2  _S1563 = (fcptRenderSize());
    uint _S1564 = _S1562 + _S1563.x * global_invocation_id_2.y;
    uint _S1565 = (fcptFrame());
    uint _S1566 = hash(_S1565);
    uint _S1567 = stream(_S1566, _S1564);
    Selection _S1568 = (Selection{});
    Selection initial_0 = _S1568;
    uint _S1569 = stream(_S1567, 193U);
    (&initial_0)->random_state = _S1569;
    bool _S1570 = (fcptRestirUsed());
    bool _S1571 = !_S1570;
    (&initial_0)->sums = _S1571;
    float _S1572 = (fcptClampDirect());
    float _S1573 = (fcptClampIndirect());
    float2  _S1574 = make_float2 (_S1572, _S1573);
    uint _S1575 = (fcptSamples());
    float2  _S1576 = _S1574 / make_float2 (float(_S1575));
    (&initial_0)->clamps = _S1576;
    uint _S1577 = stream(_S1567, 0U);
    (&(&initial_0)->r)->seed = _S1577;
    FKHit _S1578 = (&dom_7)->hit;
    uint _S1579 = (fcptSamples());
    float _S1580 = 1.0f / float(_S1579);
    FKHit hit_2 = _S1578;
    uint i_28 = 0U;
    float3  seen_1 = _S1555;
    for(;;)
    {
        uint _S1581 = (fcptSamples());
        if(i_28 < _S1581)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1582 = (Reservoir{});
        Reservoir r_10 = _S1582;
        uint _S1583 = (fcptFrame());
        uint _S1584 = (fcptSamples());
        uint _S1585 = _S1583 * _S1584 + i_28;
        uint _S1586 = noiseOrigin(_S1553, _S1585);
        (&r_10)->seed = _S1586;
        uint _S1587 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1588 = wavelengthStratum(_S1564, _S1585);
        uint _S1589 = insertBits_0(_S1587, _S1588, 25U, 7U);
        (&r_10)->path = _S1589;
        Domain path_0 = dom_7;
        bool _S1590 = seedDomain_0(_S1554, (&r_10)->seed, &path_0);
        bool _S1591 = !_S1590;
        if(_S1591)
        {
            float3  _S1592 = (fcptMissed((_S1554), (path_0), (_S1580)));
            float3  seen_2 = seen_1 + _S1592;
            seen_1 = seen_2;
            uint i_29 = i_28 + 1U;
            i_28 = i_29;
            continue;
        }
        Domain _S1593 = path_0;
        Reservoir _S1594 = r_10;
        Shift _S1595 = passWalk_0(&_S1593, &_S1594, false, _S1580, &initial_0);
        bool _S1596 = ((&(&initial_0)->r)->seed) == ((&r_10)->seed);
        FKHit hit_3;
        if(_S1596)
        {
            FKHit _S1597 = (&path_0)->hit;
            hit_3 = _S1597;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_29 = i_28 + 1U;
        i_28 = i_29;
    }
    uint _S1598 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1598));
    float3  _S1599 = seen_3 + (&initial_0)->color;
    bool _S1600 = (&initial_0)->sums;
    float3  _S1601 = _slang_select(_S1600, _S1599,seen_3);
    fcptAddColor((_S1554), (make_float4 (_S1601.x, _S1601.y, _S1601.z, 1.0f)));
    Reservoir _S1602 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1554), (_S1602), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_5)
{
    NEEVertex _S1603;
    (&_S1603)->none = none_0;
    (&_S1603)->pdf = pdf_3;
    (&_S1603)->origin = origin_5;
    (&_S1603)->smooth_n = smooth_n_4;
    (&_S1603)->start = start_5;
    return _S1603;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1604;
    (&_S1604)->rough = rough_1;
    (&_S1604)->lobe = lobe_1;
    (&_S1604)->pdf = pdf_4;
    (&_S1604)->cos = cos_0;
    (&_S1604)->inside = inside_0;
    return _S1604;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1605 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1606 = 64U + bounce_0 * 17U;
    uint _S1607 = (fkBlueNoiseSize());
    uint2  _S1608 = noiseOffset(_S1606, _S1607);
    uint2  _S1609 = (_S1605 + _S1608) & make_uint2 (2047U);
    uint _S1610 = ((_S1609.x) | ((_S1609.y) << 11U)) | ((origin_6 >> 23U) << 23U);
    bool _S1611 = bounce_0 == 0U;
    uint _S1612 = _slang_select(_S1611, 4194304U,0U);
    return _S1610 | _S1612;
}

__device__ bool withinLimits(uint counts_3, uint limits_0)
{
    return (((limits_0 | 545392672U) - (counts_3 & 3749574623U)) & 545392672U) == 545392672U;
}

static __device__ float3  exp_0(float3  x_28)
{
    float3  result_17;
    int i_30 = int(0);
    for(;;)
    {
        if(i_30 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_17, i_30) = (F32_exp((_slang_vector_get_element(x_28, i_30))));
        i_30 = i_30 + int(1);
    }
    return result_17;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_2, bool scatters_0)
{
    float3  _S1613 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1614 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1615 = _S1614 / make_float3 (_S1613.x + _S1613.y + _S1613.z);
    float3  _S1616 = scatter_0 * _S1614 / make_float3 (dot_0(scatter_0, _S1613));
    float3  _S1617 = _slang_select(scatters_0, _S1616,_S1615);
    return _S1617;
}

static __device__ uint arrivalLobe_0(uint b_7, uint prev_lobe_0)
{
    bool _S1618 = b_7 > 0U;
    uint _S1619 = _slang_select(_S1618, prev_lobe_0,3U);
    return _S1619;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1620;
    (&_S1620)->extinction_behind = extinction_behind_0;
    (&_S1620)->extinction_front = extinction_front_0;
    (&_S1620)->fillings = fillings_0;
    (&_S1620)->side = side_1;
    (&_S1620)->depth = depth_3;
    (&_S1620)->lobe = lobe_2;
    (&_S1620)->surface = surface_4;
    (&_S1620)->length = length_2;
    (&_S1620)->width = width_1;
    (&_S1620)->own = *own_2;
    (&_S1620)->fiber = fiber_0;
    return _S1620;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1621 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1621)
    {
        return 0.07957746833562851f;
    }
    float _S1622 = g_0 * g_0;
    float _S1623 = 1.0f + _S1622 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1622) * 0.25f * 0.31830987334251404f / (_S1623 * (F32_sqrt((_S1623))));
}

__device__ bool blurs(float filter_0, float min_pdf_0)
{
    bool _S1624 = filter_0 < 4.294967296e+09f;
    bool _S1625;
    if(_S1624)
    {
        _S1625 = (filter_0 * min_pdf_0) < 1.0f;
    }
    else
    {
        _S1625 = false;
    }
    return _S1625;
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1626 = drawPair(random_state_8, 11U);
    float _S1627 = 1.0f - 2.0f * _S1626.x;
    float _S1628 = (F32_sqrt(((F32_max((1.0f - _S1627 * _S1627), (0.0f))))));
    float _S1629 = 6.28318548202514648f * _S1626.y;
    return make_float3 (_S1628 * (F32_cos((_S1629))), _S1628 * (F32_sin((_S1629))), _S1627);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1630 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1630)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1631 = isotropic_0(random_state_9);
        return _S1631;
    }
    float2  _S1632 = drawPair(random_state_9, 11U);
    float _S1633 = g_1 * g_1;
    float _S1634 = 2.0f * g_1;
    float _S1635 = (1.0f - _S1633) / (1.0f - g_1 + _S1634 * _S1632.x);
    float _S1636 = clamp_0((1.0f + _S1633 - _S1635 * _S1635) / _S1634, -1.0f, 1.0f);
    float _S1637 = (F32_sqrt(((F32_max((1.0f - _S1636 * _S1636), (0.0f))))));
    float _S1638 = 6.28318548202514648f * _S1632.y;
    float _S1639 = phaseHG_0(g_1, _S1636);
    *pdf_5 = _S1639;
    float3  _S1640 = tangentToWorld(make_float3 (_S1637 * (F32_cos((_S1638))), _S1636, _S1637 * (F32_sin((_S1638)))), dir_12);
    float3  _S1641 = ((((_S1640)) * make_float3(rnorm3df(((_S1640)).x, ((_S1640)).y, ((_S1640)).z))));
    return _S1641;
}

__device__ uint counted(uint counts_4, uint kind_0)
{
    uint _S1642 = 1U << kind_0;
    uint _S1643 = extractBits_0(counts_4, kind_0, 5U);
    bool _S1644 = _S1643 < 31U;
    uint _S1645 = _slang_select(_S1644, _S1642,0U);
    return counts_4 + _S1645;
}

__device__ uint taken(uint counts_5, uint kind_1)
{
    uint _S1646 = counted(counts_5 & 3749574623U, kind_1);
    return _S1646 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1647;
    (&_S1647)->albedo = albedo_1;
    (&_S1647)->emissive = emissive_1;
    (&_S1647)->roughness = roughness_0;
    (&_S1647)->metallic = metallic_0;
    (&_S1647)->transmission = transmission_0;
    (&_S1647)->ior = ior_1;
    (&_S1647)->absorption = absorption_0;
    (&_S1647)->specular_tint = specular_tint_0;
    (&_S1647)->specular_level = specular_level_0;
    (&_S1647)->translucent = translucent_0;
    (&_S1647)->sheen = sheen_2;
    (&_S1647)->sheen_roughness = sheen_roughness_0;
    (&_S1647)->anisotropy = anisotropy_0;
    (&_S1647)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1647)->tangent = tangent_2;
    (&_S1647)->velvet = velvet_0;
    (&_S1647)->toon = toon_2;
    (&_S1647)->dispersion = dispersion_0;
    (&_S1647)->coat = coat_3;
    (&_S1647)->coat_roughness = coat_roughness_0;
    (&_S1647)->coat_ior = coat_ior_0;
    (&_S1647)->coat_tint = coat_tint_0;
    (&_S1647)->coat_normal = coat_normal_0;
    return _S1647;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1648;
    (&_S1648)->scatter = scatter_1;
    (&_S1648)->extinction = extinction_1;
    (&_S1648)->g = g_2;
    return _S1648;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1649;
    (&_S1649)->smooth_n = smooth_n_5;
    (&_S1649)->geometry_n = geometry_n_3;
    (&_S1649)->geometry_offset = geometry_offset_2;
    (&_S1649)->material = *material_18;
    (&_S1649)->skip = skip_0;
    (&_S1649)->random_state = random_state_10;
    (&_S1649)->coverage = coverage_0;
    (&_S1649)->encloses = encloses_0;
    (&_S1649)->volume = *volume_0;
    (&_S1649)->fills = fills_0;
    (&_S1649)->hair = hair_0;
    (&_S1649)->closure_offset = closure_offset_0;
    (&_S1649)->closure_count = closure_count_0;
    return _S1649;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_2)
{
    float _S1650 = surface_5->coverage;
    bool _S1651 = u_2 < _S1650;
    if(_S1651)
    {
        return *surface_5;
    }
    float3  _S1652 = make_float3 (0.0f);
    float3  _S1653 = make_float3 (1.0f);
    BSDFMaterial _S1654 = Material_x24init_0(_S1652, _S1652, 0.0f, 0.0f, 0.0f, 0.0f, _S1652, _S1653, 1.0f, _S1652, _S1652, 0.5f, 0.0f, 0.0f, _S1652, 0.0f, _S1652, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1653, _S1652);
    BSDFMaterial material_19 = _S1654;
    (&material_19)->albedo = _S1653;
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
    bool _S1655 = transmission_1 > 0.0f;
    bool _S1656;
    if(_S1655)
    {
        _S1656 = true;
    }
    else
    {
        _S1656 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1657 = _slang_select(_S1656, 1.0f,-1.0f);
    return _S1657;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_13)
{
    return (dot_0(dir_13, n_13)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1658 = surface_6->geometry_n;
    float _S1659 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1660 = surface_6->smooth_n * make_float3 (_S1659);
    (&faced_0)->smooth_n = _S1660;
    float3  _S1661 = _S1658 * make_float3 (_S1659);
    (&faced_0)->geometry_n = _S1661;
    return faced_0;
}

static __device__ float3  log_0(float3  x_29)
{
    float3  result_18;
    int i_31 = int(0);
    for(;;)
    {
        if(i_31 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_18, i_31) = (F32_log((_slang_vector_get_element(x_29, i_31))));
        i_31 = i_31 + int(1);
    }
    return result_18;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1662 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1662));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1663 = (material_20.dispersion) > 0.0f;
    bool _S1664;
    if(_S1663)
    {
        _S1664 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1664 = false;
    }
    return _S1664;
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
        uint _S1665 = (low_2 + high_2 + 1U) / 2U;
        bool _S1666 = (WAVELENGTH_CDF_0[_S1665]) <= u_3;
        if(_S1666)
        {
            low_2 = _S1665;
        }
        else
        {
            uint _S1667 = _S1665 - 1U;
            high_2 = _S1667;
        }
    }
    uint _S1668 = low_2;
    float _S1669 = WAVELENGTH_CDF_0[low_2 + 1U] - WAVELENGTH_CDF_0[low_2];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_2) + (u_3 - WAVELENGTH_CDF_0[_S1668]) / _S1669), _S1669 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1670 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1671 = (U32_min((uint(_S1670)), (79U)));
    uint _S1672 = 3U * _S1671;
    float3  _S1673 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1672], WAVELENGTH_WEIGHTS_0[_S1672 + 1U], WAVELENGTH_WEIGHTS_0[_S1672 + 2U]);
    float3  _S1674 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1672 + 3U], WAVELENGTH_WEIGHTS_0[_S1672 + 4U], WAVELENGTH_WEIGHTS_0[_S1672 + 5U]);
    return _S1673 + (_S1674 - _S1673) * make_float3 (_S1670 - float(_S1671));
}

__device__ float blurOf(float filter_1, float min_pdf_1)
{
    float _S1675 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_1))) * 0.5f)));
    bool _S1676 = blurs(filter_1, min_pdf_1);
    float _S1677 = _slang_select(_S1676, _S1675,0.0f);
    return _S1677;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1678 = rgb_to_greyscale(material_21->translucent);
    return _S1678 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1679 = !(dispersion_1 > 0.0f);
    if(_S1679)
    {
        return ior_2;
    }
    float _S1680 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1680 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1681 = n_dot_v_0 < 0.0f;
    float _S1682 = _slang_select(_S1681, material_22.ior,1.0f);
    float _S1683 = _slang_select(_S1681, 1.0f,material_22.ior);
    return make_float2 (_S1682, _S1683);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1684 = wavelength_9 > 0.0f;
    if(_S1684)
    {
        float _S1685 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1685;
    }
    float2  _S1686 = vertexEta(refractive_0, n_dot_v_1);
    return _S1686;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1687 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1688 = mix_0(make_float3 (_S1687), material_24.albedo, material_24.metallic);
    float _S1689 = rgb_to_greyscale(_S1688);
    float _S1690 = (F32_max(((1.0f - _S1689) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1691 = _S1690 > 0.03999999910593033f;
    bool _S1692;
    if(_S1691)
    {
        _S1692 = true;
    }
    else
    {
        _S1692 = (material_24.roughness) > 0.0f;
    }
    return _S1692;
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
            BSDFMaterial _S1693 = (fkClosureMaterial((offset_3), (k_5)));
            BSDFMaterial _S1694 = pathMaterial(_S1693, wavelength_10);
            BSDFMaterial _S1695 = blurred(_S1694, blur_3);
            bool _S1696 = neeDecision(_S1695, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1696;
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
    MediumSides _S1697;
    (&_S1697)->behind = *behind_1;
    (&_S1697)->front = *front_0;
    (&_S1697)->fillings = fillings_1;
    (&_S1697)->face = face_1;
    return _S1697;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1698 = surface_7->geometry_n;
    MediumSides _S1699 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1699;
    bool _S1700 = surface_7->encloses;
    if(_S1700)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1701 = (dot_0(dir_15, _S1698)) > 0.0f;
        if(_S1701)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1702 = surface_8->geometry_n;
    ShadowContext _S1703 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1704 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1704)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1705 = - _S1702;
        float3  _S1706 = _slang_select(turned_0, _S1705,_S1702);
        (&faced_1)->geometry_n = _S1706;
        FKMedium _S1707 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1708 = faced_1;
        FKMedium _S1709 = _S1707;
        MediumSides _S1710 = mediumSides_0(&_S1708, &_S1709, filling_1, dir_16, outside_1);
        ShadowContext _S1711 = ShadowContext_x24init_0(_S1710.behind.extinction, _S1710.front.extinction, _S1710.fillings, _S1702, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1712 = _S1710.fillings;
            ShadowContext _S1713 = ShadowContext_x24init_0(_S1710.front.extinction, _S1710.behind.extinction, uint2 {_S1712.y, _S1712.x}, _S1702, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1713;
        }
        else
        {
            context_4 = _S1711;
        }
    }
    else
    {
        context_4 = _S1703;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_14, uint offset_4, uint count_7, float wavelength_11, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1714;
    uint i_32;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1715 = make_float3 (0.0f);
        _S1714 = _S1715;
        FixedArray<float3 , 6>  _S1716 = { { _S1715, _S1715, _S1715, _S1715, _S1715, _S1715 } };
        terms_4[int(0)] = _S1715;
        terms_4[int(1)] = _S1715;
        terms_4[int(2)] = _S1715;
        terms_4[int(3)] = _S1715;
        terms_4[int(4)] = _S1715;
        terms_4[int(5)] = _S1715;
        FixedArray<float, 6>  _S1717 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1718 = (fkClosureWeight((offset_4), (k_7)));
            float total_3 = total_2 + _S1718;
            uint k_8 = k_7 + 1U;
            k_7 = k_8;
            total_2 = total_3;
        }
        bool _S1719 = !(total_2 > 0.0f);
        if(_S1719)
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
            BSDFMaterial _S1720 = (fkClosureMaterial((offset_4), (k_7)));
            BSDFMaterial _S1721 = pathMaterial(_S1720, wavelength_11);
            BSDFMaterial _S1722 = blurred(_S1721, blur_4);
            Facets _S1723 = drawFacets(in_dir_8, n_14, _S1722, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_14, _S1722, eta_i_8, eta_o_7, refracted_6, _S1723, &throughputs_2, &lp_1);
            float _S1724 = (fkClosureWeight((offset_4), (k_7)));
            uint _S1725 = droppedLobes(mask_4, _S1722);
            i_32 = 0U;
            for(;;)
            {
                if(i_32 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1726 = (lp_1[i_32]) > 0.0f;
                if(_S1726)
                {
                    float3  _S1727 = make_float3 (_S1724) * throughputs_2[i_32] * make_float3 (lp_1[i_32]);
                    bool _S1728 = ((_S1725 >> i_32) & 1U) == 1U;
                    float3  _S1729 = _slang_select(_S1728, _S1715,_S1727);
                    float3  _S1730 = terms_4[i_32] + _S1729;
                    terms_4[i_32] = _S1730;
                    float _S1731 = _S1724 / total_2 * lp_1[i_32];
                    float _S1732 = pdfs_5[i_32] + _S1731;
                    pdfs_5[i_32] = _S1732;
                    float _S1733 = *density_6 + _S1731;
                    *density_6 = _S1733;
                }
                else
                {
                }
                uint i_33 = i_32 + 1U;
                i_32 = i_33;
            }
            uint k_9 = k_7 + 1U;
            k_7 = k_9;
        }
        break;
    }
    i_32 = 0U;
    float3  f_9 = _S1714;
    for(;;)
    {
        if(i_32 < 6U)
        {
        }
        else
        {
            break;
        }
        float3  f_10 = f_9 + terms_4[i_32];
        uint i_34 = i_32 + 1U;
        i_32 = i_34;
        f_9 = f_10;
    }
    return f_9;
}

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float blur_5, uint mask_5, float2  eta_3, bool competing_1)
{
    float3  _S1734 = light_2->dir;
    bool _S1735 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1736 = closuresBSDF(in_dir_9, _S1734, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, blur_5, mask_5, eta_3.x, eta_3.y, _S1735, surface_9->random_state, &density_7);
    bool _S1737;
    if(competing_1)
    {
        _S1737 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1737 = false;
    }
    float3  _S1738 = _S1736 * light_2->radiance;
    float _S1739 = light_2->density * light_2->density;
    float _S1740 = _S1739 / (_S1739 + density_7 * density_7);
    float _S1741 = _slang_select(_S1737, _S1740,1.0f);
    return _S1738 * make_float3 (_S1741);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_2, Facets * facets_3, uint mask_6)
{
    float3  _S1742 = light_3->dir;
    bool _S1743 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1742, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1743, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1744;
    if(competing_2)
    {
        _S1744 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1744 = false;
    }
    float3  _S1745 = make_float3 (0.0f);
    uint _S1746 = droppedLobes(mask_6, *material_25);
    uint i_35 = 0U;
    float3  f_11 = _S1745;
    for(;;)
    {
        if(i_35 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1747 = (pdfs_6[i_35]) > 0.0f;
        bool _S1748;
        if(_S1747)
        {
            _S1748 = ((_S1746 >> i_35) & 1U) == 0U;
        }
        else
        {
            _S1748 = false;
        }
        if(_S1748)
        {
            float3  f_12;
            if(_S1744)
            {
                float _S1749 = light_3->density;
                float _S1750 = pdfs_6[i_35] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_35] * make_float3 (pdfs_6[i_35]) / make_float3 (_S1749 * (1.0f + _S1750 * _S1750));
                f_12 = f_13;
            }
            else
            {
                float3  f_14 = f_11 + throughputs_3[i_35] * make_float3 (pdfs_6[i_35]);
                f_12 = f_14;
            }
            f_11 = f_12;
        }
        uint i_36 = i_35 + 1U;
        i_35 = i_36;
    }
    float3  _S1751 = f_11 * light_3->radiance;
    float3  _S1752 = _S1751 * make_float3 (light_3->density);
    float3  _S1753 = _slang_select(_S1744, _S1752,_S1751);
    return _S1753;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1754;
    (&_S1754)->unit_direction = unit_direction_1;
    (&_S1754)->throughput = throughput_2;
    (&_S1754)->random_state = random_state_12;
    (&_S1754)->refracted = refracted_7;
    (&_S1754)->lobe = lobe_4;
    (&_S1754)->pdf = pdf_6;
    return _S1754;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1755;
    (&_S1755)->material_26 = *material_27;
    (&_S1755)->facets_4 = *facets_5;
    (&_S1755)->total_4 = total_5;
    return _S1755;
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
        float _S1756 = (fkClosureWeight((offset_5), (k_10)));
        float total_7 = total_6 + _S1756;
        uint k_11 = k_10 + 1U;
        k_10 = k_11;
        total_6 = total_7;
    }
    float3  _S1757 = make_float3 (0.0f);
    float3  _S1758 = make_float3 (1.0f);
    Facets _S1759 = Facets_x24init_0(_S1757, _S1757);
    BSDFMaterial _S1760 = Material_x24init_0(_S1757, _S1757, 0.0f, 0.0f, 0.0f, 0.0f, _S1757, _S1758, 1.0f, _S1757, _S1757, 0.5f, 0.0f, 0.0f, _S1757, 0.0f, _S1757, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1758, _S1757);
    Facets _S1761 = _S1759;
    ClosurePick_0 _S1762 = ClosurePick_x24init_0(&_S1760, &_S1761, 0.0f);
    ClosurePick_0 picked_0 = _S1762;
    (&picked_0)->total_4 = total_6;
    bool _S1763 = !(total_6 > 0.0f);
    if(_S1763)
    {
        return picked_0;
    }
    Random _S1764 = draw(random_state_13, 2147483650U);
    float _S1765 = _S1764.value * total_6;
    uint pick_2 = 0U;
    float u_4 = _S1765;
    for(;;)
    {
        uint _S1766 = pick_2 + 1U;
        if(_S1766 < count_8)
        {
        }
        else
        {
            break;
        }
        float _S1767 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1768 = !(u_4 >= _S1767);
        if(_S1768)
        {
            break;
        }
        float u_5 = u_4 - _S1767;
        pick_2 = _S1766;
        u_4 = u_5;
    }
    BSDFMaterial _S1769 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1770 = pathMaterial(_S1769, wavelength_13);
    BSDFMaterial _S1771 = blurred(_S1770, blur_6);
    (&picked_0)->material_26 = _S1771;
    Facets _S1772 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1772;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_16, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_14, uint random_state_14)
{
    float2  _S1773 = drawPair(random_state_14, 3U);
    float _S1774 = _S1773.x;
    float _S1775 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1774 * _S1774))))));
    float _S1776 = 6.28318548202514648f * _S1773.y;
    float3  _S1777 = tangentToWorld(make_float3 (_S1775 * (F32_cos((_S1776))), _S1774, _S1775 * (F32_sin((_S1776)))), n_i_11);
    float3  _S1778 = _S1777 + v_16;
    float3  _S1779 = ((((_S1778)) * make_float3(rnorm3df(((_S1778)).x, ((_S1778)).y, ((_S1778)).z))));
    float3  _S1780 = sheenVelvetBSDF(_S1777, v_16, _S1779, n_i_11, material_28, w_14);
    float _S1781 = sheenVelvetPDF(_S1774, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1777, _S1780, random_state_14, false, 4U, _S1781);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_17, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1782 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1783 = ((((_S1782)) * make_float3(rnorm3df(((_S1782)).x, ((_S1782)).y, ((_S1782)).z))));
    float3  _S1784 = coatBSDF(w_15);
    float _S1785 = coatPDF(v_17, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1783, _S1784, random_state_15, false, 5U, _S1785);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1786 = (F32_sqrt((random_1_0)));
    float _S1787 = 6.28318548202514648f * random_2_0;
    float _S1788 = _S1786 * (F32_cos((_S1787)));
    float _S1789 = _S1786 * (F32_sin((_S1787)));
    float _S1790 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1788 * _S1788 - _S1789 * _S1789))))));
    return make_float3 (_S1788, _S1790, _S1789);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_6, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_16, uint random_state_16)
{
    float2  _S1791 = drawPair(random_state_16, 3U);
    float3  _S1792 = sampleCosWeightedHemisphere(_S1791.x, _S1791.y);
    bool _S1793 = u_6 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1794 = _S1792.y;
    float _S1795 = - _S1794;
    float _S1796 = _slang_select(_S1793, _S1795,_S1794);
    float3  _S1797 = tangentToWorld(make_float3 (_S1792.x, _S1796, _S1792.z), n_i_12);
    float3  _S1798 = diffuseBSDF(_S1797, n_i_12, material_29, w_16);
    float _S1799 = diffusePDF(_S1796, n_i_dot_v_4, material_29, w_16);
    return SampleBSDF_x24init_0(_S1797, _S1798, random_state_16, _S1793, 0U, _S1799);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1800 = drawPair(random_state_17, 3U);
    float _S1801 = _S1800.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1802 = (F32_acos((clamp_0(1.0f - _S1801, -1.0f, 1.0f))));
        core_0 = _S1802;
    }
    else
    {
        float _S1803 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1801)))), (1.0f))))));
        core_0 = _S1803;
    }
    float _S1804 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1805 = core_0 < (profile_3.a);
    float _S1806 = _slang_select(_S1805, core_0,_S1804);
    float t_14 = _S1806;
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
        float _S1807 = toonP(t_14, profile_3.a, profile_3.s);
        float _S1808 = _S1807 * (F32_sin((t_14)));
        float _S1809 = (F32_cos((t_14)));
        float _S1810 = _slang_select(profile_3.glossy, 1.0f,_S1809);
        float _S1811 = _S1808 * _S1810;
        float _S1812 = toonIntegral(t_14, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1813 = (_S1812 - _S1801) / _S1811;
        bool _S1814 = _S1811 > 0.0f;
        float _S1815 = _slang_select(_S1814, _S1813,0.0f);
        float _S1816 = clamp_0(t_14 - _S1815, 0.0f, profile_3.b);
        int k_13 = k_12 + int(1);
        t_14 = _S1816;
        k_12 = k_13;
    }
    float _S1817 = 6.28318548202514648f * _S1800.y;
    float _S1818 = (F32_sin((t_14)));
    float3  _S1819 = tangentToWorld(make_float3 (_S1818 * (F32_cos((_S1817))), (F32_cos((t_14))), _S1818 * (F32_sin((_S1817)))), profile_3.axis);
    float3  _S1820 = toonBSDF(_S1819, n_i_13, profile_3, w_17);
    bool _S1821 = (dot_0(n_i_13, _S1819)) < 0.0f;
    float _S1822 = toonPDF(_S1819, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1819, _S1820, random_state_17, _S1821, 6U, _S1822);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1823 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1824 = refractBSDF(_S1823, material_30, w_18);
    float _S1825 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1824, random_state_18, true, 1U, _S1825);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1826 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1827 = ((((_S1826)) * make_float3(rnorm3df(((_S1826)).x, ((_S1826)).y, ((_S1826)).z))));
    float _S1828 = maskingG1(_S1827, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1829 = reflectBSDF(_S1828, w_19);
    float _S1830 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1827, _S1829, random_state_19, false, 2U, _S1830);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_15, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1831 = negate_0(in_dir_14);
    float _S1832 = dot_0(n_15, _S1831);
    float _S1833 = sign_0(_S1832);
    float3  n_i_16 = n_15 * make_float3 (_S1833);
    float _S1834 = (F32_abs((_S1832)));
    float _S1835 = material_31.roughness;
    float _S1836 = _S1835 * _S1835;
    AnisotropicFrame _S1837 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1838 = sheenProfile(_S1831, n_i_16, material_31);
    CoatFrame _S1839 = coatFrame(material_31, n_i_16);
    float3  _S1840 = coatSeries(_S1839, material_31);
    Weights _S1841 = lobeWeights(in_dir_14, _S1831, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1837, _S1838, _S1839, _S1840, material_31, eta_i_11, eta_o_10);
    Random _S1842 = draw(random_init_0, 2U);
    bool _S1843 = (_S1842.value) < (_S1841.p_sheen_velvet);
    if(_S1843)
    {
        SampleBSDF _S1844 = sheenVelvetSample(_S1831, n_i_16, _S1834, material_31, _S1841, _S1842.state);
        return _S1844;
    }
    float _S1845 = _S1842.value - _S1841.p_sheen_velvet;
    bool _S1846 = _S1845 < (_S1841.p_coat);
    if(_S1846)
    {
        SampleBSDF _S1847 = coatSample(in_dir_14, _S1831, facets_6.coat_h, _S1839, _S1841, _S1842.state);
        return _S1847;
    }
    float _S1848 = _S1845 - _S1841.p_coat;
    bool _S1849 = _S1848 < (_S1841.p_diffuse);
    if(_S1849)
    {
        SampleBSDF _S1850 = diffuseSample(_S1848, n_i_16, _S1834, material_31, _S1841, _S1842.state);
        return _S1850;
    }
    bool _S1851 = _S1848 < (_S1841.p_diffuse + _S1841.p_toon);
    if(_S1851)
    {
        ToonProfile _S1852 = toonProfile(_S1831, n_i_16, material_31);
        SampleBSDF _S1853 = toonSample(n_i_16, _S1852, _S1841, _S1842.state);
        return _S1853;
    }
    float _S1854 = vndfPDF(_S1831, facets_6.h, n_i_16, _S1834, _S1836, _S1837, _S1841.v_dot_h);
    bool _S1855 = (_S1848 - _S1841.p_toon) < (_S1841.p_diffuse + _S1841.p_refract);
    if(_S1855)
    {
        SampleBSDF _S1856 = refractSample(facets_6.h, n_i_16, _S1836, _S1837, material_31, _S1841, _S1854, eta_i_11, eta_o_10, _S1842.state);
        return _S1856;
    }
    SampleBSDF _S1857 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1836, _S1837, _S1841, _S1854, _S1842.state);
    return _S1857;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_16, float eta_i_12, float eta_o_11)
{
    float3  _S1858 = negate_0(in_dir_15);
    float3  _S1859 = negate_0(make_float3 (eta_i_12) * _S1858 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1860 = ((((_S1859)) * make_float3(rnorm3df(((_S1859)).x, ((_S1859)).y, ((_S1859)).z))));
    float _S1861 = sign_0(dot_0(n_16, _S1858));
    float _S1862 = sign_0(dot_0(_S1859, n_16 * make_float3 (_S1861)));
    return _S1860 * make_float3 (_S1862);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_17, uint offset_6, uint count_9, float wavelength_14, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1863 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1864 = { { _S1863, _S1863, _S1863, _S1863, _S1863, _S1863 } };
        terms_5[int(0)] = _S1863;
        terms_5[int(1)] = _S1863;
        terms_5[int(2)] = _S1863;
        terms_5[int(3)] = _S1863;
        terms_5[int(4)] = _S1863;
        terms_5[int(5)] = _S1863;
        FixedArray<float, 6>  _S1865 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1866 = (fkClosureWeight((offset_6), (k_14)));
            float total_9 = total_8 + _S1866;
            uint k_15 = k_14 + 1U;
            k_14 = k_15;
            total_8 = total_9;
        }
        bool _S1867 = !(total_8 > 0.0f);
        if(_S1867)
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
            BSDFMaterial _S1868 = (fkClosureMaterial((offset_6), (k_14)));
            BSDFMaterial _S1869 = pathMaterial(_S1868, wavelength_14);
            BSDFMaterial _S1870 = blurred(_S1869, blur_7);
            Facets _S1871 = drawFacets(in_dir_16, n_17, _S1870, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_17, _S1870, eta_i_13, eta_o_12, refracted_8, _S1871, &throughputs_4, &lp_2);
            float _S1872 = (fkClosureWeight((offset_6), (k_14)));
            uint _S1873 = droppedLobes(0U, _S1870);
            uint i_37 = 0U;
            density_8 = density_9;
            for(;;)
            {
                if(i_37 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1874 = (lp_2[i_37]) > 0.0f;
                if(_S1874)
                {
                    float3  _S1875 = make_float3 (_S1872) * throughputs_4[i_37] * make_float3 (lp_2[i_37]);
                    bool _S1876 = ((_S1873 >> i_37) & 1U) == 1U;
                    float3  _S1877 = _slang_select(_S1876, _S1863,_S1875);
                    float3  _S1878 = terms_5[i_37] + _S1877;
                    terms_5[i_37] = _S1878;
                    float _S1879 = _S1872 / total_8 * lp_2[i_37];
                    float _S1880 = pdfs_7[i_37] + _S1879;
                    pdfs_7[i_37] = _S1880;
                    float density_10 = density_8 + _S1879;
                    density_8 = density_10;
                }
                else
                {
                }
                uint i_38 = i_37 + 1U;
                i_37 = i_38;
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
    uint _S1881 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1882 = (limits_1 | 545392672U) - (counts_6 & 3749574623U) - _S1881;
    uint _S1883 = extractBits_0(counts_6, 24U, 5U);
    uint _S1884 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1885 = _S1883 == _S1884;
    bool _S1886;
    if(_S1885)
    {
        _S1886 = (_S1882 & 545392672U) == 545392672U;
    }
    else
    {
        _S1886 = false;
    }
    return _S1886;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1887 = lobe_5 == 0U;
    bool _S1888;
    if(_S1887)
    {
        _S1888 = true;
    }
    else
    {
        _S1888 = lobe_5 == 4U;
    }
    if(_S1888)
    {
        _S1888 = true;
    }
    else
    {
        _S1888 = lobe_5 == 6U;
    }
    uint _S1889 = _slang_select(_S1888, 0U,6U);
    bool _S1890 = lobe_5 == 1U;
    if(_S1890)
    {
        _S1888 = true;
    }
    else
    {
        _S1888 = through_3;
    }
    uint _S1891 = _slang_select(_S1888, 12U,_S1889);
    return _S1891;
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
    uint b_8;
    uint counts_7;
    uint layer_1;
    bool is_inside_5;
    bool layered_0;
    bool diffused_0;
    bool viewed_0;
    bool _S1892;
    bool _S1893;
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
    int _S1894;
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
    float3  _S1895 = make_float3 (0.0f);
    Shift _S1896 = Shift_x24init_0(_S1895, 0.0f);
    uint _S1897 = r_11->path;
    uint _S1898 = extractBits_0(r_11->path, 0U, 5U);
    uint _S1899 = extractBits_0(_S1897, 5U, 5U);
    uint _S1900 = extractBits_0(_S1897, 10U, 2U);
    uint _S1901 = extractBits_0(_S1897, 12U, 3U);
    uint _S1902 = _S1899 - 1U;
    bool _S1903 = _S1901 == 3U;
    uint _S1904 = _slang_select(_S1903, 1U,0U);
    uint _S1905 = _S1898 + _S1904;
    bool _S1906 = _S1900 == 0U;
    uint _S1907 = _slang_select(_S1906, _S1905,_S1902);
    FKHit _S1908 = (fcptReservoirHit((*r_11)));
    float3  _S1909 = dom_8->x0;
    float3  _S1910 = dom_8->x1 - dom_8->x0;
    float3  _S1911 = ((((_S1910)) * make_float3(rnorm3df(((_S1910)).x, ((_S1910)).y, ((_S1910)).z))));
    FKRay _S1912 = Ray_x24init_0(dom_8->x1, _S1911);
    FKRay ray_3 = _S1912;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1895;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1895;
    float3  extinction_in_0 = _S1895;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1913 = dom_8->spread;
    float _S1914 = dom_8->width;
    float _S1915 = length_0(_S1910);
    NEEVertex _S1916 = NEEVertex_x24init_0(true, 0.0f, _S1895, _S1895, _S1895);
    NEEVertex nee_vertex_1 = _S1916;
    Vertex _S1917 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1917;
    Reservoir _S1918 = (Reservoir{});
    Reservoir chain_1 = _S1918;
    uint _S1919 = r_11->seed;
    (&chain_1)->seed = r_11->seed;
    uint _S1920 = extractBits_0(_S1897, 24U, 8U);
    uint _S1921 = insertBits_0(0U, _S1920, 24U, 8U);
    (&chain_1)->path = _S1921;
    uint _S1922 = (fcptMaxBounces());
    bool _S1923 = !sel_8->sums;
    uint last_b_0;
    if(_S1923)
    {
        uint _S1924 = (U32_min((_S1922), (30U)));
        last_b_0 = _S1924;
    }
    else
    {
        last_b_0 = _S1922;
    }
    float _S1925 = (fcptFilterGlossy());
    float _S1926 = 1.0f / _S1925;
    float _S1927 = (fcptFilterGlossy());
    bool _S1928 = _S1927 > 0.0f;
    float _S1929 = _slang_select(_S1928, _S1926,4.294967296e+09f);
    uint _S1930 = (fcptCaustics());
    bool _S1931 = (_S1930 & 1U) != 0U;
    uint _S1932 = _slang_select(_S1931, 0U,36U);
    bool _S1933 = (_S1930 & 2U) != 0U;
    uint _S1934 = _slang_select(_S1933, 0U,2U);
    uint _S1935 = _S1932 | _S1934;
    uint _S1936 = (fcptBounceLimits());
    uint _S1937 = extractBits_0(_S1936, 24U, 5U);
    bool _S1938 = _S1937 > 0U;
    uint limits_2;
    if(_S1938)
    {
        uint limits_3 = _S1936 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1936;
    }
    (&ray_3)->origin = _S1909;
    (&hit_4)->distance = _S1915;
    FKMedium _S1939 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1940 = filling_2;
    bool _S1941 = (fcptVaryingUsed());
    uint _S1942 = _slang_select(_S1941, _S1940,4294967295U);
    filling_2 = _S1942;
    scatter_in_0 = _S1939.scatter;
    extinction_in_0 = _S1939.extinction;
    g_in_0 = _S1939.g;
    Reservoir _S1943 = chain_1;
    uint _S1944 = filling_2;
    for(;;)
    {
        bool _S1945 = (fcptVaryingUsed());
        if(_S1945)
        {
            passed_0 = _S1944 != 4294967295U;
        }
        else
        {
            passed_0 = false;
        }
        if(passed_0)
        {
            float _S1946 = (fcptMajorant((_S1944)));
            bool _S1947 = _S1946 > 0.0f;
            collides_0 = _S1947;
        }
        else
        {
            bool _S1948 = any_1(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1948;
        }
        if(replay_2)
        {
            turned_1 = 4294967295U == _S1907;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1900 == 1U;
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
            ended_0 = _S1896;
            min_pdf_2 = 4.294967296e+09f;
            counts_7 = 0U;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1913;
            width_3 = _S1914;
            density_11 = 1.0f;
            throughput_3 = throughput_4;
            b_8 = 4294967295U;
            passed_0 = true;
            break;
        }
        bool _S1949 = (&prev_1)->rough;
        if(_S1949)
        {
            turned_1 = !collides_0;
        }
        else
        {
            turned_1 = false;
        }
        (&prev_1)->rough = turned_1;
        uint _S1950 = stream(_S1919, 384U);
        uint tracking_0 = _S1950;
        weight_2 = throughput_4;
        glowed_0 = _S1895;
        b_8 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_11 = 1.0f;
        counts_7 = 0U;
        spread_1 = _S1913;
        width_3 = _S1914;
        min_pdf_2 = 4.294967296e+09f;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1894 = int(1);
                break;
            }
            float _S1951 = (&hit_4)->distance;
            if(passed_0)
            {
                float3  _S1952 = (&ray_3)->origin;
                float3  _S1953 = (&ray_3)->unit_direction;
                float _S1954 = (&hit_4)->distance;
                bool _S1955 = b_8 == 4294967295U;
                uint _S1956 = _slang_select(_S1955, 0U,b_8);
                uint _S1957 = (&prev_1)->lobe;
                uint _S1958 = _slang_select(_S1955, 3U,_S1957);
                float _S1959 = (fcptTrackMedium((_S1944), (_S1952), (_S1953), (_S1954), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1956), (_S1958), (_S1955)));
                wavelength_15 = _S1959;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1960 = noiseAddress(_S1919, b_8);
                    Random _S1961 = draw(_S1960, 10U);
                    float _S1962 = 3.0f * _S1961.value;
                    uint _S1963 = (U32_min((uint(_S1962)), (2U)));
                    float _S1964 = - (F32_log((1.0f - (_S1962 - float(_S1963))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1963);
                    wavelength_15 = _S1964;
                }
                else
                {
                    wavelength_15 = _S1951;
                }
            }
            bool _S1965 = !(wavelength_15 < ((&hit_4)->distance));
            if(_S1965)
            {
                _S1894 = int(1);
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
                float3  _S1966 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1967 = _S1966 / make_float3 (density_11);
                float3  _S1968 = sel_8->glow + _S1967;
                sel_8->glow = _S1968;
            }
            else
            {
            }
            glowed_0 = _S1895;
            uint b_10 = b_8 + 1U;
            bool _S1969 = b_10 > last_b_0;
            if(_S1969)
            {
                layered_0 = true;
            }
            else
            {
                bool _S1970 = withinLimits(counts_7, limits_2);
                layered_0 = !_S1970;
            }
            if(layered_0)
            {
                _S1894 = int(0);
                ended_0 = _S1896;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_10;
                break;
            }
            float3  _S1971 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1971;
            bool _S1972 = !passed_0;
            if(_S1972)
            {
                float3  _S1973 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1974 = spectral_weight_1 * _S1973;
                throughput_3 = _S1974;
            }
            else
            {
                float3  _S1975 = spectral_weight_1 * weight_2;
                throughput_3 = _S1975;
            }
            uint _S1976 = stream(_S1919, b_10 + 320U);
            tracking_0 = _S1976;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_15;
            float _S1977 = spread_1 + 3.14159274101257324f;
            bool _S1978 = !replay_2;
            if(_S1978)
            {
                diffused_0 = true;
            }
            else
            {
                bool _S1979 = b_10 == _S1907;
                if(_S1979)
                {
                    diffused_0 = _S1972;
                }
                else
                {
                    diffused_0 = false;
                }
            }
            if(diffused_0)
            {
                float3  _S1980 = (&ray_3)->origin;
                float3  _S1981 = (&ray_3)->unit_direction;
                float3  _S1982 = (&ray_3)->unit_direction;
                uint _S1983 = noiseAddress(_S1919, b_10);
                float3  _S1984 = extinction_in_0;
                float3  _S1985 = extinction_in_0;
                uint2  _S1986 = make_uint2 (_S1944);
                float3  _S1987 = (&ray_3)->unit_direction;
                uint _S1988 = arrivalLobe_0(b_10, (&prev_1)->lobe);
                FKHit _S1989 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1990 = _S1989;
                ShadowContext _S1991 = ShadowContext_x24init_0(_S1984, _S1985, _S1986, _S1987, b_10, _S1988, false, wavelength_15, width_6, &_S1990, false);
                ShadowContext _S1992 = _S1991;
                TreeSample _S1993 = sampleLightTree_0(_S1980, _S1981, _S1982, 0.0f, true, _S1983, &_S1992);
                float _S1994 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1993.dir));
                bool _S1995 = b_10 < last_b_0;
                if(_S1995)
                {
                    viewed_0 = (_S1993.density) > 0.0f;
                }
                else
                {
                    viewed_0 = false;
                }
                float _S1996 = _slang_select(viewed_0, _S1994,0.0f);
                float3  _S1997 = throughput_3 * _S1993.radiance;
                float _S1998 = powerHeuristic(_S1993.density, _S1996);
                float3  _S1999 = pathColor(_S1997 * make_float3 (_S1994 * _S1998), throughput_4, 0.0f);
                chain_throughput_1 = _S1999;
            }
            else
            {
                chain_throughput_1 = _S1895;
            }
            if(replay_2)
            {
                viewed_0 = b_10 == _S1907;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                bool _S2000 = _S1900 == 2U;
                if(_S2000)
                {
                    float _S2001 = resamplingTarget(chain_throughput_1);
                    passed_0 = _S2001 > 0.0f;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    Shift _S2002 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1894 = int(0);
                    ended_0 = _S2002;
                    wavelength_15 = _S1977;
                    threshold_0 = width_6;
                    layer_1 = b_10;
                    break;
                }
                _S1894 = int(0);
                ended_0 = _S1896;
                wavelength_15 = _S1977;
                threshold_0 = width_6;
                layer_1 = b_10;
                break;
            }
            if(replay_2)
            {
                _S1892 = b_10 >= last_b_0;
            }
            else
            {
                _S1892 = false;
            }
            if(_S1892)
            {
                _S1894 = int(0);
                ended_0 = _S1896;
                wavelength_15 = _S1977;
                threshold_0 = width_6;
                layer_1 = b_10;
                break;
            }
            if(_S1978)
            {
                Reservoir candidate_4 = _S1943;
                uint _S2003 = extractBits_0(_S1943.path, 24U, 8U);
                uint _S2004 = insertBits_0(0U, _S2003, 24U, 8U);
                uint _S2005 = extractBits_0(_S1943.path, 10U, 2U);
                bool _S2006 = _S2005 == 1U;
                if(_S2006)
                {
                    float3  _S2007 = safeDivide(chain_throughput_1, _S1895);
                    (&candidate_4)->radiance = _S2007;
                    bool _S2008 = blurs(_S1929, min_pdf_2);
                    uint _S2009 = suffixBounces(counts_7, _S1943.bounces, false, _S2008);
                    (&candidate_4)->bounces = _S2009;
                }
                else
                {
                    uint _S2010 = insertBits_0(_S2004, b_10 + 1U, 5U, 5U);
                    uint _S2011 = insertBits_0(_S2010, 2U, 10U, 2U);
                    (&candidate_4)->path = _S2011;
                }
                Reservoir _S2012 = withEnd(candidate_4, 0U, b_10, chain_throughput_1, counts_7);
                offer(sel_8, _S2012, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_11));
                float _S2013 = survivalProbability(abs_0(throughput_3), density_11);
                bool _S2014 = b_10 >= last_b_0;
                if(_S2014)
                {
                    _S1893 = true;
                }
                else
                {
                    bool _S2015 = _S2013 < 1.0f;
                    if(_S2015)
                    {
                        uint _S2016 = noiseAddress(_S1919, b_10);
                        Random _S2017 = draw(_S2016, 8U);
                        _S1893 = _S2013 < (_S2017.value);
                    }
                    else
                    {
                        _S1893 = false;
                    }
                }
                if(_S1893)
                {
                    _S1894 = int(0);
                    ended_0 = _S1896;
                    wavelength_15 = _S1977;
                    threshold_0 = width_6;
                    layer_1 = b_10;
                    break;
                }
                float _S2018 = density_11 * _S2013;
                density_11 = _S2018;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S2019 = noiseAddress(_S1919, b_10);
            float3  _S2020 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2019, &phase_pdf_0);
            (&ray_3)->unit_direction = _S2020;
            uint _S2021 = taken(counts_7, 18U);
            float _S2022 = (F32_min((min_pdf_2), (phase_pdf_0)));
            NEEVertex _S2023 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1895, (&ray_3)->origin);
            nee_vertex_1 = _S2023;
            Vertex _S2024 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S2024;
            float _S2025 = (&prev_1)->pdf;
            FKRay _S2026 = ray_3;
            FKHit _S2027 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S2028 = (fcptTraverseInstanceBVH((_S2026), (true), (4.294967296e+09f), (false), (_S2027), (false)));
            hit_4 = _S2028;
            b_8 = b_10;
            spectral_weight_1 = throughput_3;
            counts_7 = _S2021;
            spread_1 = _S1977;
            width_3 = width_6;
            min_pdf_2 = _S2022;
            sky_pdf_1 = _S2025;
        }
        if(_S1894 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_8 = layer_1;
            passed_0 = true;
            break;
        }
        ended_0 = _S1896;
        throughput_3 = spectral_weight_1;
        passed_0 = false;
        break;
    }
    if(passed_0)
    {
        return ended_0;
    }
    bool _S2029 = b_8 == 4294967295U;
    bool _S2030 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S2030)
    {
        bool _S2031 = blurs(_S1929, min_pdf_2);
        Reservoir _S2032 = chain_1;
        FKRay _S2033 = ray_3;
        Vertex _S2034 = prev_1;
        NEEVertex _S2035 = nee_vertex_1;
        Shift _S2036 = escape_0(r_11, replay_2, _S1907, _S1900, _S1898, _S1901, scale_4, _S1921, &_S2032, _S1895, b_8, &_S2033, throughput_3, density_11, &_S2034, &_S2035, sky_pdf_1, throughput_4, 0.0f, counts_7, _S2031, sel_8);
        return _S2036;
    }
    FKHit _S2037 = hit_4;
    uint _S2038 = filling_2;
    float3  _S2039 = scatter_in_0;
    float3  _S2040 = extinction_in_0;
    float3  _S2041 = weight_2;
    float3  _S2042 = glowed_0;
    float3  _S2043 = (&ray_3)->origin + make_float3 (_S2037.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S2043;
    bool _S2044 = (fcptVaryingUsed());
    if(_S2044)
    {
        passed_0 = _S2038 != 4294967295U;
    }
    else
    {
        passed_0 = false;
    }
    if(passed_0)
    {
        bool _S2045 = !replay_2;
        if(_S2045)
        {
            float3  _S2046 = pathColor(throughput_3 * _S2042, throughput_4, 0.0f);
            float3  _S2047 = _S2046 / make_float3 (density_11);
            float3  _S2048 = sel_8->glow + _S2047;
            sel_8->glow = _S2048;
        }
        else
        {
        }
        float3  _S2049 = throughput_3 * _S2041;
        throughput_3 = _S2049;
    }
    else
    {
        bool _S2050 = any_1(_S2040 > _S1895);
        if(_S2050)
        {
            float3  _S2051 = flightWeight_0(_S2039, _S2040, _S2037.distance, false);
            float3  _S2052 = throughput_3 * _S2051;
            throughput_3 = _S2052;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S2037.distance;
    float2  _S2053 = dom_8->raster;
    uint _S2054 = b_8 + 1U;
    float2  raster_1 = _S2053;
    b_8 = _S2054;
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
    chain_throughput_1 = _S1895;
    float3  reconnection_0 = _S1895;
    viewed_0 = _S2029;
    for(;;)
    {
        float2  _S2055 = make_float2 (-1.0f);
        bool _S2056 = (fcptLampsUsed());
        if(_S2056)
        {
            collides_0 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_2)
        {
            _S1892 = b_8 == _S1898;
        }
        else
        {
            _S1892 = false;
        }
        if(_S1892)
        {
            bool _S2057 = _S1901 == 4U;
            uint _S2058 = _slang_select(_S2057, 1U,0U);
            uint _S2059 = _S1898 + _S2058;
            bool _S2060 = _S1901 == 1U;
            if(_S2060)
            {
                _S1893 = true;
            }
            else
            {
                _S1893 = _S1901 == 2U;
            }
            uint _S2061 = _slang_select(_S1893, 1U,0U);
            _S1893 = _S2059 > (last_b_0 + _S2061);
        }
        else
        {
            _S1893 = false;
        }
        if(_S1893)
        {
            return _S1896;
        }
        bool _S2062;
        if(replay_2)
        {
            _S2062 = _S1900 == 1U;
        }
        else
        {
            _S2062 = false;
        }
        bool _S2063;
        if(_S2062)
        {
            _S2063 = b_8 == _S1899;
        }
        else
        {
            _S2063 = false;
        }
        bool _S2064;
        if(_S2063)
        {
            bool _S2065 = ((&hit_4)->instance_index) != (_S1908.instance_index);
            if(_S2065)
            {
                _S2064 = true;
            }
            else
            {
                _S2064 = ((&hit_4)->triangle_index) != (_S1908.triangle_index);
            }
        }
        else
        {
            _S2064 = false;
        }
        if(_S2064)
        {
            return _S1896;
        }
        FKMedium _S2066 = Medium_x24init_0(_S1895, _S1895, 0.0f);
        BSDFMaterial _S2067 = Material_x24init_0(_S1895, _S1895, 0.0f, 0.0f, 0.0f, 0.0f, _S1895, throughput_4, 1.0f, _S1895, _S1895, 0.5f, 0.0f, 0.0f, _S1895, 0.0f, _S1895, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1895);
        FKMedium _S2068 = _S2066;
        FKSurface _S2069 = Surface_x24init_0(_S1895, _S1895, 0.0f, &_S2067, false, 0U, 1.0f, false, &_S2068, 4294967295U, _S1895, 0U, 0U);
        FKSurface surface_11 = _S2069;
        bool _S2070 = !collides_0;
        bool scatter_2;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S2070)
        {
            uint _S2071 = noiseAddress(_S1919, b_8);
            uint _S2072 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKSurface _S2073 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S2071), (width_3), (layer_1), (b_8), (_S2072), ((&ray_3)->unit_direction), (raster_1)));
            surface_11 = _S2073;
            float3  _S2074 = (&(&surface_11)->material)->emissive;
            float3  _S2075 = _slang_select(passed_0, _S1895,_S2074);
            (&(&surface_11)->material)->emissive = _S2075;
            uint _S2076 = noiseAddress(_S1919, b_8);
            Random _S2077 = draw(_S2076, 9U);
            FKSurface _S2078 = surface_11;
            FKSurface _S2079 = uncovered_0(&_S2078, _S2077.value);
            surface_11 = _S2079;
            float3  _S2080 = (&surface_11)->smooth_n;
            float _S2081 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S2082 = _S2081 < 0.0f;
            bool _S2083 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S2083)
            {
                bool _S2084 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S2084;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S2085 = surface_11;
            FKSurface _S2086 = facingRay_0(&_S2085, (&ray_3)->unit_direction);
            surface_11 = _S2086;
            if(passed_0)
            {
                bool _S2087 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_6 = _S2087;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S2088 = (&hit_4)->distance;
                float3  _S2089 = (&(&surface_11)->material)->absorption;
                float _S2090 = upsample((&(&surface_11)->material)->absorption, wavelength_15);
                float3  _S2091 = make_float3 (_S2090);
                bool _S2092 = wavelength_15 > 0.0f;
                float3  _S2093 = _slang_select(_S2092, _S2091,_S2089);
                float3  _S2094 = beerLambert(_S2088, _S2093);
                float3  _S2095 = throughput_3 * _S2094;
                throughput_5 = _S2095;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S2096 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S2097 = b_8 == _S2054;
            if(_S2097)
            {
                float _S2098 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S2098;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S2099 = geometry_density_0;
            scatter_2 = _S2096;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S2099;
            front_n_0 = _S2080;
            turned_1 = _S2082;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1895;
            is_inside_6 = is_inside_5;
        }
        bool _S2100;
        if(scatter_2)
        {
            _S2100 = (&prev_1)->rough;
        }
        else
        {
            _S2100 = false;
        }
        bool _S2101;
        if(_S2100)
        {
            _S2101 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S2101 = false;
        }
        bool _S2102;
        if(_S2101)
        {
            _S2102 = !layered_0;
        }
        else
        {
            _S2102 = false;
        }
        float _S2103 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S2104 = (fcptDispersionUsed());
        bool _S2105;
        if(_S2104)
        {
            _S2105 = wavelength_15 == 0.0f;
        }
        else
        {
            _S2105 = false;
        }
        bool _S2106;
        if(_S2105)
        {
            _S2106 = scatter_2;
        }
        else
        {
            _S2106 = false;
        }
        bool _S2107;
        if(_S2106)
        {
            bool _S2108 = dispersive((&surface_11)->material);
            _S2107 = _S2108;
        }
        else
        {
            _S2107 = false;
        }
        float3  throughput_6;
        if(_S2107)
        {
            uint _S2109 = stream(_S1919, 512U);
            Random _S2110 = pcg(_S2109);
            uint _S2111 = extractBits_0(_S1897, 25U, 7U);
            float _S2112 = (float(_S2111) + _S2110.value) / 128.0f;
            uint _S2113 = extractBits_0(_S1897, 24U, 1U);
            bool _S2114 = _S2113 == 1U;
            float _S2115 = _slang_select(_S2114, _S2112,_S2110.value);
            float2  _S2116 = sampleWavelength(_S2115);
            float wavelength_16 = _S2116.x;
            float3  _S2117 = wavelengthWeights(wavelength_16);
            float3  _S2118 = _S2117 / make_float3 (_S2116.y);
            float _S2119 = upsample(throughput_5, wavelength_16);
            float3  _S2120 = make_float3 (_S2119);
            float _S2121 = upsample(scatter_in_0, wavelength_16);
            float3  _S2122 = make_float3 (_S2121);
            scatter_in_0 = _S2122;
            float _S2123 = upsample(extinction_in_0, wavelength_16);
            float3  _S2124 = make_float3 (_S2123);
            extinction_in_0 = _S2124;
            wavelength_15 = wavelength_16;
            throughput_6 = _S2120;
            spectral_weight_1 = _S2118;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        float _S2125 = blurOf(_S1929, min_pdf_2);
        BSDFMaterial _S2126 = blurred((&surface_11)->material, _S2125);
        (&surface_11)->material = _S2126;
        uint _S2127 = _slang_select(diffused_0, _S1935,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S2128 = (fcptHairUsed());
        bool _S2129;
        if(_S2128)
        {
            _S2129 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S2129 = false;
        }
        bool _S2130;
        if(_S2129)
        {
            _S2130 = true;
        }
        else
        {
            BSDFMaterial _S2131 = material_32;
            bool _S2132 = isTranslucent_0(&_S2131);
            _S2130 = _S2132;
        }
        bool _S2133;
        if(_S2130)
        {
            _S2133 = true;
        }
        else
        {
            bool _S2134 = (material_32.transmission) > 0.0f;
            if(_S2134)
            {
                uint _S2135 = (fcptLayers((hit_4)));
                _S2133 = _S2135 == 1U;
            }
            else
            {
                _S2133 = false;
            }
        }
        float2  _S2136 = wavelengthEta(material_32, _S2103, wavelength_15);
        Facets facets_7;
        if(_S2129)
        {
            Facets _S2137 = Facets_x24init_0(_S1895, _S1895);
            facets_7 = _S2137;
        }
        else
        {
            Facets _S2138 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S2138;
        }
        bool _S2139 = ((&surface_11)->closure_count) >= 2U;
        bool _S2140 = b_8 <= last_b_0;
        bool _S2141;
        if(_S2140)
        {
            bool _S2142 = withinLimits(counts_7, limits_2);
            _S2141 = _S2142;
        }
        else
        {
            _S2141 = false;
        }
        bool _S2143 = !_S2141;
        bool _S2144;
        if(_S2143)
        {
            _S2144 = b_8 < 30U;
        }
        else
        {
            _S2144 = false;
        }
        bool _S2145;
        if(_S2144)
        {
            uint _S2146 = extractBits_0(counts_7, 24U, 5U);
            uint _S2147 = extractBits_0(limits_2, 24U, 5U);
            _S2145 = _S2146 <= _S2147;
        }
        else
        {
            _S2145 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S2141;
        }
        else
        {
            nee_1 = false;
        }
        bool _S2148;
        if(nee_1)
        {
            _S2148 = _S2139;
        }
        else
        {
            _S2148 = false;
        }
        bool nee_2;
        if(_S2148)
        {
            bool _S2149 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S2125, _S2103, _S2136.x, _S2136.y);
            nee_2 = _S2149;
        }
        else
        {
            if(nee_1)
            {
                bool _S2150 = neeDecision(material_32, _S2103, _S2136.x, _S2136.y);
                nee_2 = _S2150;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S2151;
        if(passed_0)
        {
            _S2151 = true;
        }
        else
        {
            _S2151 = layer_1 != 0U;
        }
        bool nee_3;
        if(_S2151)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S2152 = emitted_0(material_32.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S2153 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            float3  _S2154 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_8), (_S2153), ((&hit_4)->distance)));
            emission_0 = _S2154;
        }
        else
        {
            emission_0 = _S2152;
        }
        bool _S2155 = !replay_2;
        bool _S2156;
        if(_S2155)
        {
            _S2156 = true;
        }
        else
        {
            _S2156 = b_8 >= _S1907;
        }
        bool _S2157;
        if(_S2156)
        {
            float _S2158 = rgb_to_greyscale(emission_0);
            _S2157 = _S2158 > 0.0f;
        }
        else
        {
            _S2157 = false;
        }
        float3  emission_1;
        if(_S2157)
        {
            NEEVertex _S2159 = nee_vertex_1;
            FKHit _S2160 = hit_4;
            float _S2161 = emissionWeight_0(&_S2159, &_S2160, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S2161);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S2162;
        if(replay_2)
        {
            _S2162 = _S1900 == 1U;
        }
        else
        {
            _S2162 = false;
        }
        bool _S2163;
        if(_S2162)
        {
            _S2163 = b_8 > _S1899;
        }
        else
        {
            _S2163 = false;
        }
        bool _S2164;
        if(_S2163)
        {
            _S2164 = b_8 == _S1898;
        }
        else
        {
            _S2164 = false;
        }
        bool _S2165;
        if(_S2164)
        {
            bool _S2166 = _S1901 == 1U;
            if(_S2166)
            {
                _S2165 = true;
            }
            else
            {
                _S2165 = _S1901 == 2U;
            }
        }
        else
        {
            _S2165 = false;
        }
        if(_S2165)
        {
            bool _S2167 = collides_0 != (_S1901 == 2U);
            if(_S2167)
            {
                return _S1896;
            }
            float3  _S2168 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S2168 / make_float3 (r_11->jac), density_11 / r_11->jac);
        }
        uint _S2169 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S2170 = _S2169 == 1U;
        Reservoir here_0 = chain_1;
        uint _S2171 = insertBits_0(_S1921, b_8, 5U, 5U);
        uint _S2172 = insertBits_0(_S2171, 1U, 10U, 2U);
        uint _S2173 = insertBits_0(_S2172, (&prev_1)->lobe, 15U, 3U);
        bool _S2174 = (&prev_1)->inside;
        uint _S2175 = _slang_select(_S2174, 1U,0U);
        uint _S2176 = insertBits_0(_S2173, _S2175, 22U, 1U);
        (&here_0)->path = _S2176;
        uint _S2177 = (&here_0)->path;
        bool _S2178 = wavelength_15 > 0.0f;
        uint _S2179 = _slang_select(_S2178, 1U,0U);
        uint _S2180 = insertBits_0(_S2177, _S2179, 23U, 1U);
        (&here_0)->path = _S2180;
        float _S2181 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S2181;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S2182;
        if(replay_2)
        {
            _S2182 = _S1900 == 1U;
        }
        else
        {
            _S2182 = false;
        }
        bool _S2183;
        if(_S2182)
        {
            _S2183 = b_8 == _S1899;
        }
        else
        {
            _S2183 = false;
        }
        bool _S2184 = b_8 == _S1907;
        bool _S2185;
        if(_S2184)
        {
            bool _S2186 = !scatter_2;
            if(_S2186)
            {
                _S2185 = true;
            }
            else
            {
                bool _S2187 = _S1900 != 1U;
                if(_S2187)
                {
                    _S2185 = _S1900 != 3U;
                }
                else
                {
                    _S2185 = false;
                }
            }
        }
        else
        {
            _S2185 = false;
        }
        bool _S2188;
        if(_S2185)
        {
            _S2188 = _S1900 == 2U;
        }
        else
        {
            _S2188 = false;
        }
        bool _S2189;
        if(_S2188)
        {
            _S2189 = !_S2102;
        }
        else
        {
            _S2189 = false;
        }
        bool _S2190;
        if(_S2189)
        {
            _S2190 = _S1901 != 4U;
        }
        else
        {
            _S2190 = false;
        }
        bool _S2191 = _S1899 == _S1898;
        bool _S2192;
        if(_S2191)
        {
            _S2192 = _S1901 == 0U;
        }
        else
        {
            _S2192 = false;
        }
        bool _S2193;
        if(_S2192)
        {
            _S2193 = ((&hit_4)->instance_index) == (_S1908.instance_index);
        }
        else
        {
            _S2193 = false;
        }
        bool _S2194;
        if(_S2193)
        {
            _S2194 = ((&hit_4)->triangle_index) == (_S1908.triangle_index);
        }
        else
        {
            _S2194 = false;
        }
        bool _S2195;
        if(_S2194)
        {
            _S2195 = _S2102;
        }
        else
        {
            _S2195 = false;
        }
        bool _S2196 = _slang_select(_S2183, _S2195,_S2190);
        bool _S2197;
        if(nee_3)
        {
            _S2197 = _slang_select(replay_2, _S2196,scatter_2);
        }
        else
        {
            _S2197 = false;
        }
        TreeSample _S2198 = TreeSample_x24init_0(_S1895, _S1895, 0.0f, 0U);
        uint2  _S2199 = make_uint2 (0U);
        float2  _S2200 = make_float2 (0.0f);
        FKHit _S2201 = Hit_x24init_0(_S2200, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S2202 = _S2201;
        ShadowContext _S2203 = ShadowContext_x24init_0(_S1895, _S1895, _S2199, _S1895, 0U, 0U, false, 0.0f, 0.0f, &_S2202, false);
        bool _S2204;
        if(nee_3)
        {
            _S2204 = _S2156;
        }
        else
        {
            _S2204 = false;
        }
        ShadowContext context_5;
        if(_S2204)
        {
            uint _S2205 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKMedium _S2206 = (fcptOutsideMedium((hit_4)));
            FKSurface _S2207 = surface_11;
            FKHit _S2208 = hit_4;
            FKMedium _S2209 = _S2206;
            ShadowContext _S2210 = shadowContext_0(&_S2207, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_8, _S2205, (&hit_4)->distance, width_3, &_S2208, _S2129, &_S2209);
            context_5 = _S2210;
        }
        else
        {
            context_5 = _S2203;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S2197)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S2211 = _slang_select(_S2129, _S1895,light_n_0);
            uint _S2212 = noiseAddress(_S1919, b_8);
            ShadowContext _S2213 = context_5;
            TreeSample _S2214 = sampleLightTree_0((&ray_3)->origin, _S2211, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S2133, _S2212, &_S2213);
            bool _S2215 = any_1((_S2214.radiance) != _S1895);
            if(_S2215)
            {
                bool _S2216 = b_8 < last_b_0;
                if(_S2129)
                {
                    FKSurface _S2217 = surface_11;
                    TreeSample _S2218 = _S2214;
                    float3  _S2219 = hairLight_0(&_S2217, (&ray_3)->unit_direction, &_S2218, _S2216);
                    lit_0 = _S2219;
                }
                else
                {
                    if(_S2139)
                    {
                        TreeSample _S2220 = _S2214;
                        FKSurface _S2221 = surface_11;
                        float3  _S2222 = closuresLight_0((&ray_3)->unit_direction, &_S2220, &_S2221, wavelength_15, _S2125, _S2127, _S2136, _S2216);
                        lit_0 = _S2222;
                    }
                    else
                    {
                        float _S2223 = _S2136.x;
                        float _S2224 = _S2136.y;
                        TreeSample _S2225 = _S2214;
                        BSDFMaterial _S2226 = material_32;
                        Facets _S2227 = facets_7;
                        float3  _S2228 = lightBSDF_0((&ray_3)->unit_direction, &_S2225, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S2226, _S2223, _S2224, _S2216, &_S2227, _S2127);
                        lit_0 = _S2228;
                    }
                }
            }
            else
            {
                lit_0 = _S1895;
            }
            light_4 = _S2214;
        }
        else
        {
            light_4 = _S2198;
            lit_0 = _S1895;
        }
        bool _S2229;
        bool passes_0;
        bool viewed_1;
        bool refracted_9;
        bool _S2230;
        bool _S2231;
        float3  throughput_7;
        float density_13;
        if(_S2183)
        {
            bool _S2232 = !_S2102;
            if(_S2232)
            {
                return _S1896;
            }
            uint _S2233 = extractBits_0(_S1897, 23U, 1U);
            bool _S2234 = _S2178 != (_S2233 == 1U);
            if(_S2234)
            {
                return _S1896;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_14 = density_11 * geometry_density_0;
            if(_S2191)
            {
                _S2229 = _S1901 == 1U;
            }
            else
            {
                _S2229 = false;
            }
            if(_S2229)
            {
                float3  _S2235 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2235 / make_float3 (r_11->jac), density_14 / r_11->jac);
            }
            if(_S2191)
            {
                passes_0 = _S1901 == 0U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                bool _S2236 = !nee_3;
                if(_S2236)
                {
                    passed_0 = true;
                }
                else
                {
                    float _S2237 = rgb_to_greyscale(light_4.radiance);
                    passed_0 = !(_S2237 > 0.0f);
                }
                if(passed_0)
                {
                    return _S1896;
                }
                float3  _S2238 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2238 / make_float3 (r_11->jac), density_14 / r_11->jac);
            }
            if(_S2191)
            {
                viewed_1 = _S1901 == 4U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S2239 = !nee_3;
                if(_S2239)
                {
                    return _S1896;
                }
                if(_S2129)
                {
                    Facets _S2240 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S2240;
                }
                if(_S2139)
                {
                    float _S2241 = _S2136.x;
                    float _S2242 = _S2136.y;
                    float _S2243 = environmentPdf_0(r_11->dir);
                    float3  _S2244 = closuresSky_0((&ray_3)->unit_direction, r_11->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S2125, _S2127, _S2241, _S2242, is_inside_6, (&surface_11)->random_state, _S2243, b_8 + 1U);
                    float3  _S2245 = pathColor(throughput_8 * (_S2244 * r_11->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2245 / make_float3 (r_11->jac), density_14 / r_11->jac);
                }
                bool _S2246 = (fcptWorldReadsPath());
                if(_S2246)
                {
                    float3  _S2247 = r_11->dir;
                    float _S2248 = environmentPdf_0(r_11->dir);
                    FKSurface _S2249 = surface_11;
                    BSDFMaterial _S2250 = material_32;
                    Facets _S2251 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S2252 = skyLobes_0((&ray_3)->unit_direction, _S2247, &_S2249, &_S2250, _S2136, is_inside_6, &_S2251, _S2248, _S2127, &terms_6, &pdfs_8);
                    uint _S2253 = b_8 + 1U;
                    FixedArray<float3 , 6>  _S2254 = terms_6;
                    FixedArray<float, 6>  _S2255 = pdfs_8;
                    float3  _S2256 = skyColor_0(_S2247, &_S2254, &_S2255, _S2253);
                    float3  _S2257 = pathColor(throughput_8 * (_S2256 * r_11->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2257 / make_float3 (r_11->jac), density_14 / r_11->jac);
                }
                float _S2258 = environmentPdf_0(r_11->dir);
                FKSurface _S2259 = surface_11;
                BSDFMaterial _S2260 = material_32;
                Facets _S2261 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S2262 = skyLobes_0((&ray_3)->unit_direction, r_11->dir, &_S2259, &_S2260, _S2136, is_inside_6, &_S2261, _S2258, _S2127, &terms_7, &pdfs_9);
                float3  _S2263 = pathColor(throughput_8 * _S2262 * r_11->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2263 / make_float3 (r_11->jac), density_14 / r_11->jac);
            }
            uint _S2264 = extractBits_0(_S1897, 21U, 1U);
            bool _S2265 = nee_3 != (_S2264 == 1U);
            if(_S2265)
            {
                return _S1896;
            }
            throughput_7 = throughput_8;
            density_13 = density_14;
        }
        else
        {
            if(replay_2)
            {
                _S2229 = _S2184;
            }
            else
            {
                _S2229 = false;
            }
            if(_S2229)
            {
                bool _S2266 = !scatter_2;
                if(_S2266)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S2267 = _S1900 != 1U;
                    if(_S2267)
                    {
                        passes_0 = _S1900 != 3U;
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
                bool _S2268 = _S1900 == 2U;
                if(_S2268)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S2102;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = _S1901 == 4U;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    if(_S2129)
                    {
                        return _S1896;
                    }
                    uint _S2269 = noiseAddress(_S1919, b_8);
                    FKRay _S2270 = ray_3;
                    FKSurface _S2271 = surface_11;
                    Facets _S2272 = facets_7;
                    ShadowContext _S2273 = context_5;
                    SkySample _S2274 = sampleSky_0(&_S2270, &_S2271, wavelength_15, _S2125, _S2127, _S2136, is_inside_6, _S2269, &_S2272, &_S2273);
                    float3  _S2275 = pathColor(throughput_6 * _S2274.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2275, 1.0f);
                }
                if(_S2268)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S2102;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float _S2276 = rgb_to_greyscale(light_4.radiance);
                    bool _S2277 = !(_S2276 > 0.0f);
                    if(_S2277)
                    {
                        return _S1896;
                    }
                    float3  _S2278 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2278, 1.0f);
                }
                if(_S1906)
                {
                    passed_0 = _S1901 == 2U;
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
                    float3  _S2279 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2279, 1.0f);
                }
                if(_S1906)
                {
                    passed_0 = _S1901 == 1U;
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
                    passed_0 = !_S2102;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float3  _S2280 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2280, 1.0f);
                }
                return _S1896;
            }
            else
            {
                if(_S2155)
                {
                    viewed_1 = scatter_2;
                }
                else
                {
                    viewed_1 = false;
                }
                if(viewed_1)
                {
                    bool _S2281 = b_8 > 0U;
                    if(_S2281)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S2170)
                        {
                            float3  _S2282 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S2282;
                        }
                        else
                        {
                            if(_S2102)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S2283 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S2284 = withEnd(candidate_5, 1U, b_8, _S2283, counts_7);
                        offer(sel_8, _S2284, _S2283 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    else
                    {
                        float3  _S2285 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S2286 = clampContribution(_S2285, sel_8->clamps.x / scale_4);
                        float3  _S2287 = sel_8->glow + _S2286;
                        sel_8->glow = _S2287;
                    }
                    if(nee_3)
                    {
                        float3  _S2288 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S2170)
                        {
                            float3  _S2289 = safeDivide(_S2288, chain_throughput_1);
                            (&candidate_6)->radiance = _S2289;
                            bool _S2290 = blurs(_S1929, min_pdf_2);
                            uint _S2291 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2290);
                            (&candidate_6)->bounces = _S2291;
                        }
                        else
                        {
                            if(_S2102)
                            {
                                candidate_6 = here_0;
                                uint _S2292 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S2292;
                                (&candidate_6)->dir = light_4.dir;
                                (&candidate_6)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S2293 = insertBits_0(_S1921, b_8 + 1U, 5U, 5U);
                                uint _S2294 = insertBits_0(_S2293, 2U, 10U, 2U);
                                (&candidate_6)->path = _S2294;
                            }
                        }
                        Reservoir _S2295 = withEnd(candidate_6, 0U, b_8, _S2288, counts_7);
                        offer(sel_8, _S2295, _S2288 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S2129;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S2296 = environmentMapped_0();
                        _S2230 = _S2296;
                    }
                    else
                    {
                        _S2230 = false;
                    }
                    if(_S2230)
                    {
                        _S2231 = b_8 < last_b_0;
                    }
                    else
                    {
                        _S2231 = false;
                    }
                    if(_S2231)
                    {
                        uint _S2297 = noiseAddress(_S1919, b_8);
                        FKRay _S2298 = ray_3;
                        FKSurface _S2299 = surface_11;
                        Facets _S2300 = facets_7;
                        ShadowContext _S2301 = context_5;
                        SkySample _S2302 = sampleSky_0(&_S2298, &_S2299, wavelength_15, _S2125, _S2127, _S2136, is_inside_6, _S2297, &_S2300, &_S2301);
                        float3  _S2303 = pathColor(throughput_6 * _S2302.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_7 = chain_1;
                        if(_S2170)
                        {
                            float3  _S2304 = safeDivide(_S2303, chain_throughput_1);
                            (&candidate_7)->radiance = _S2304;
                            bool _S2305 = blurs(_S1929, min_pdf_2);
                            uint _S2306 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2305);
                            (&candidate_7)->bounces = _S2306;
                        }
                        else
                        {
                            if(_S2102)
                            {
                                candidate_7 = here_0;
                                uint _S2307 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S2307;
                                (&candidate_7)->dir = _S2302.dir;
                                (&candidate_7)->radiance = _S2302.radiance;
                            }
                            else
                            {
                                uint _S2308 = insertBits_0(_S1921, b_8 + 1U, 5U, 5U);
                                uint _S2309 = insertBits_0(_S2308, 2U, 10U, 2U);
                                (&candidate_7)->path = _S2309;
                            }
                        }
                        Reservoir _S2310 = withEnd(candidate_7, 4U, b_8, _S2303, counts_7);
                        offer(sel_8, _S2310, _S2303 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_13 = density_11;
        }
        if(scatter_2)
        {
            if(_S2141)
            {
                _S2229 = true;
            }
            else
            {
                _S2229 = _S2145;
            }
        }
        else
        {
            _S2229 = false;
        }
        uint counts_9;
        uint counts_10;
        bool wrong_side_0;
        bool _S2311;
        bool last_0;
        bool _S2312;
        bool _S2313;
        bool straight_0;
        bool _S2314;
        bool _S2315;
        bool _S2316;
        bool _S2317;
        bool _S2318;
        bool _S2319;
        bool _S2320;
        bool _S2321;
        bool _S2322;
        bool _S2323;
        bool _S2324;
        bool collides_1;
        bool _S2325;
        bool _S2326;
        bool _S2327;
        bool _S2328;
        bool diffused_1;
        bool _S2329;
        bool _S2330;
        bool _S2331;
        bool _S2332;
        bool _S2333;
        bool _S2334;
        bool _S2335;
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
        if(_S2229)
        {
            if(replay_2)
            {
                passes_0 = _S2184;
            }
            else
            {
                passes_0 = false;
            }
            uint _S2336 = extractBits_0(_S1897, 15U, 3U);
            uint _S2337 = extractBits_0(_S1897, 18U, 3U);
            uint _S2338 = _slang_select(_S2183, _S2337,_S2336);
            float3  _S2339 = r_11->dir;
            bool refracted_10 = _S2338 == 1U;
            SampleBSDF _S2340 = SampleBSDF_x24init_0(_S1895, _S1895, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S2340;
            if(_S2139)
            {
                viewed_1 = !_S2129;
            }
            else
            {
                viewed_1 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(viewed_1)
            {
                ClosurePick_0 _S2341 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S2125, (&surface_11)->random_state);
                bool _S2342 = (_S2341.total_4) > 0.0f;
                if(_S2342)
                {
                    material_33 = _S2341.material_26;
                    facets_8 = _S2341.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_3 = _S2341.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_3 = 1.0f;
                facets_8 = facets_7;
            }
            if(passes_0)
            {
                uint _S2343 = extractBits_0(_S1897, 22U, 1U);
                bool _S2344 = is_inside_6 != (_S2343 == 1U);
                if(_S2344)
                {
                    return _S1896;
                }
                bool _S2345 = _S1900 == 1U;
                if(_S2345)
                {
                    float3  _S2346 = (fcptHitPosition((_S1908)));
                    throughput_9 = _S2346;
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
                    BSDFMaterial _S2347 = material_33;
                    bool _S2348 = isTranslucent_0(&_S2347);
                    if(_S2348)
                    {
                        refracted_9 = _S2338 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S2349 = (&surface_11)->smooth_n;
                        float3  _S2350 = throughput_9 - (&ray_3)->origin;
                        float3  _S2351 = _slang_select(_S2345, _S2350,_S2339);
                        _S2230 = (dot_0(_S2349, _S2351) * _S2103) < 0.0f;
                    }
                    else
                    {
                        _S2230 = false;
                    }
                    refracted_9 = _S2230;
                }
                if(_S2345)
                {
                    float3  _S2352 = (&ray_3)->origin;
                    float _S2353 = (&surface_11)->geometry_offset;
                    float3  _S2354 = (&surface_11)->smooth_n;
                    float3  _S2355 = - (&surface_11)->smooth_n;
                    bool _S2356 = is_inside_6 != refracted_9;
                    float3  _S2357 = _slang_select(_S2356, _S2355,_S2354);
                    float3  _S2358 = throughput_9 - (_S2352 + make_float3 (_S2353) * _S2357);
                    float3  _S2359 = ((((_S2358)) * make_float3(rnorm3df(((_S2358)).x, ((_S2358)).y, ((_S2358)).z))));
                    f_15 = _S2359;
                }
                else
                {
                    f_15 = _S2339;
                }
                bool _S2360 = !_S2129;
                if(_S2360)
                {
                    bool _S2361 = wrongSide_0(is_inside_6, refracted_9, f_15, (&surface_11)->geometry_n);
                    _S2230 = _S2361;
                }
                else
                {
                    _S2230 = false;
                }
                if(_S2230)
                {
                    return _S1896;
                }
                float3  _S2362 = throughput_9;
                throughput_9 = f_15;
                counts_9 = _S2338;
                wrong_side_0 = false;
                f_15 = _S2362;
            }
            else
            {
                bool _S2363 = !_S2183;
                if(_S2363)
                {
                    if(_S2139)
                    {
                        refracted_9 = !_S2129;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S2230 = !(sky_pdf_3 > 0.0f);
                    }
                    else
                    {
                        _S2230 = false;
                    }
                    if(_S2230)
                    {
                        if(replay_2)
                        {
                            return _S1896;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S2129)
                    {
                        SampleBSDF _S2364 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S2364;
                    }
                    else
                    {
                        SampleBSDF _S2365 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_33, _S2136.x, _S2136.y, facets_8, (&surface_11)->random_state, _S2200);
                        bsdf_sampled_0 = _S2365;
                    }
                    if(_S2129)
                    {
                        _S2231 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S2231 = false;
                    }
                    if(_S2231)
                    {
                        if(replay_2)
                        {
                            return _S1896;
                        }
                        break;
                    }
                    bool _S2366 = !_S2129;
                    if(_S2366)
                    {
                        bool _S2367 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S2367;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S2311 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        _S2311 = false;
                    }
                    if(_S2311)
                    {
                        last_0 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        float _S2368 = _S2136.x;
                        float _S2369 = _S2136.y;
                        Facets _S2370 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2371 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S2368, _S2369, _S2370, (&bsdf_sampled_0)->random_state, _S2200);
                        (&bsdf_sampled_0)->unit_direction = _S2371.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2371.refracted;
                        (&bsdf_sampled_0)->throughput = _S2371.throughput;
                        (&bsdf_sampled_0)->lobe = _S2371.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2372 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2372;
                        }
                    }
                    if(_S2139)
                    {
                        _S2312 = _S2366;
                    }
                    else
                    {
                        _S2312 = false;
                    }
                    if(_S2312)
                    {
                        float3  _S2373 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_3);
                        (&bsdf_sampled_0)->throughput = _S2373;
                    }
                    uint _S2374 = (&bsdf_sampled_0)->lobe;
                    float3  _S2375 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2376 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S2377 = (&bsdf_sampled_0)->pdf;
                    float _S2378 = _slang_select(wrong_side_0, 0.0f,_S2377);
                    (&lobe_6)->pdf = _S2378;
                    throughput_9 = _S2375;
                    counts_9 = _S2374;
                    refracted_9 = _S2376;
                }
                else
                {
                    throughput_9 = _S2339;
                    counts_9 = _S2338;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_0;
            }
            if(passes_0)
            {
                _S2230 = true;
            }
            else
            {
                _S2230 = _S2183;
            }
            float3  chain_throughput_2;
            if(_S2230)
            {
                if(_S2129)
                {
                    SampleBSDF _S2379 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_6 = _S2379;
                }
                else
                {
                    bool _S2380 = !_S2139;
                    if(_S2380)
                    {
                        _S2231 = true;
                    }
                    else
                    {
                        _S2231 = sky_pdf_3 > 0.0f;
                    }
                    if(_S2231)
                    {
                        float3  _S2381 = (&ray_3)->unit_direction;
                        float3  _S2382 = negate_0(_S2381);
                        float _S2383 = sign_0(_S2103);
                        float3  _S2384 = (&surface_11)->smooth_n * make_float3 (_S2383);
                        float _S2385 = dot_0(_S2384, throughput_9);
                        float _S2386 = material_33.roughness;
                        float _S2387 = _S2386 * _S2386;
                        AnisotropicFrame _S2388 = anisotropicFrame(material_33, _S2384);
                        SheenProfile _S2389 = sheenProfile(_S2382, _S2384, material_33);
                        CoatFrame _S2390 = coatFrame(material_33, _S2384);
                        float3  _S2391 = coatSeries(_S2390, material_33);
                        float3  _S2392 = reflectedHalf(_S2381, throughput_9);
                        bool _S2393 = counts_9 == 1U;
                        if(_S2393)
                        {
                            float3  _S2394 = refractedHalf(_S2381, throughput_9, (&surface_11)->smooth_n, _S2136.x, _S2136.y);
                            throughput_10 = _S2394;
                        }
                        else
                        {
                            throughput_10 = _S2392;
                        }
                        Facets _S2395 = facets_8;
                        float3  _S2396 = facets_8.coat_h;
                        bool _S2397 = (dot_0(_S2396, _S2396)) > 0.0f;
                        float3  _S2398 = _slang_select(_S2397, _S2392,_S1895);
                        float _S2399 = _S2136.x;
                        float _S2400 = _S2136.y;
                        Weights _S2401 = lobeWeights(_S2381, _S2382, _S2384, facets_8.h, _S2395.coat_h, throughput_10, _S2398, _S2388, _S2389, _S2390, _S2391, material_33, _S2399, _S2400);
                        switch(counts_9)
                        {
                        case 0U:
                            {
                                float _S2402 = diffusePDF(_S2385, (F32_abs((_S2103))), material_33, _S2401);
                                float3  _S2403 = diffuseBSDF(throughput_9, _S2384, material_33, _S2401);
                                spread_4 = _S2402;
                                throughput_11 = _S2403;
                                break;
                            }
                        case 1U:
                            {
                                float _S2404 = dot_0(throughput_9, throughput_10);
                                float _S2405 = vndfPDF(_S2382, throughput_10, _S2384, (F32_abs((_S2103))), _S2387, _S2388, _S2401.v_dot_h);
                                float _S2406 = refractPDF(_S2404, _S2405, _S2401, _S2399, _S2400);
                                float _S2407 = maskingG1(throughput_9, _S2384, -1.0f, _S2387, _S2388);
                                float3  _S2408 = refractBSDF(_S2407, material_33, _S2401);
                                spread_4 = _S2406;
                                throughput_11 = _S2408;
                                break;
                            }
                        case 4U:
                            {
                                float _S2409 = sheenVelvetPDF(_S2385, (F32_abs((_S2103))), _S2401);
                                float3  _S2410 = sheenVelvetBSDF(throughput_9, _S2382, _S2392, _S2384, material_33, _S2401);
                                spread_4 = _S2409;
                                throughput_11 = _S2410;
                                break;
                            }
                        case 5U:
                            {
                                float _S2411 = coatPDF(_S2382, _S2398, _S2390, _S2401);
                                float3  _S2412 = coatBSDF(_S2401);
                                spread_4 = _S2411;
                                throughput_11 = _S2412;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2413 = toonProfile(_S2382, _S2384, material_33);
                                float _S2414 = toonPDF(throughput_9, _S2384, _S2413, _S2401);
                                float3  _S2415 = toonBSDF(throughput_9, _S2384, _S2413, _S2401);
                                spread_4 = _S2414;
                                throughput_11 = _S2415;
                                break;
                            }
                        default:
                            {
                                float _S2416 = vndfPDF(_S2382, throughput_10, _S2384, (F32_abs((_S2103))), _S2387, _S2388, _S2401.v_dot_h);
                                float _S2417 = reflectPDF(_S2416, _S2401);
                                float _S2418 = maskingG1(throughput_9, _S2384, 1.0f, _S2387, _S2388);
                                float3  _S2419 = reflectBSDF(_S2418, _S2401);
                                spread_4 = _S2417;
                                throughput_11 = _S2419;
                                break;
                            }
                        }
                        bool _S2420 = spread_4 > 0.0f;
                        if(_S2420)
                        {
                            if(_S2139)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_3);
                                chain_throughput_2 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_2 = throughput_11;
                            }
                            SampleBSDF _S2421 = SampleBSDF_x24init_0(throughput_9, chain_throughput_2, (&surface_11)->random_state, _S2393, counts_9, spread_4);
                            lobe_6 = _S2421;
                        }
                    }
                }
            }
            bool _S2422 = counts_9 == 0U;
            if(_S2422)
            {
                _S2231 = true;
            }
            else
            {
                _S2231 = counts_9 == 4U;
            }
            if(_S2231)
            {
                _S2311 = true;
            }
            else
            {
                _S2311 = counts_9 == 6U;
            }
            BSDFMaterial _S2423 = material_33;
            BSDFMaterial _S2424 = material_33;
            bool _S2425 = counts_9 == 5U;
            float _S2426 = _slang_select(_S2425, _S2424.coat_roughness,_S2423.roughness);
            bool _S2427 = !_S2129;
            if(_S2427)
            {
                last_0 = !_S2311;
            }
            else
            {
                last_0 = false;
            }
            if(last_0)
            {
                bool _S2428 = _S2426 == 0.0f;
                if(_S2428)
                {
                    _S2312 = true;
                }
                else
                {
                    bool _S2429 = counts_9 == 1U;
                    if(_S2429)
                    {
                        _S2312 = (_S2136.x) == (_S2136.y);
                    }
                    else
                    {
                        _S2312 = false;
                    }
                }
            }
            else
            {
                _S2312 = false;
            }
            if(_S2427)
            {
                _S2313 = counts_9 == 1U;
            }
            else
            {
                _S2313 = false;
            }
            if(_S2313)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S2314 = _S2427;
            }
            else
            {
                _S2314 = false;
            }
            if(_S2314)
            {
                _S2315 = counts_9 == 1U;
            }
            else
            {
                _S2315 = false;
            }
            if(_S2315)
            {
                _S2316 = (_S2136.x) == (_S2136.y);
            }
            else
            {
                _S2316 = false;
            }
            if(_S2143)
            {
                _S2317 = !straight_0;
            }
            else
            {
                _S2317 = false;
            }
            if(_S2317)
            {
                _S2318 = true;
            }
            else
            {
                if(_S2427)
                {
                    uint _S2430 = droppedLobes(_S2127, material_33);
                    _S2318 = ((_S2430 >> counts_9) & 1U) == 1U;
                }
                else
                {
                    _S2318 = false;
                }
            }
            if(_S2318)
            {
                if(replay_2)
                {
                    return _S1896;
                }
                break;
            }
            BSDFMaterial _S2431 = material_33;
            bool _S2432 = isTranslucent_0(&_S2431);
            if(_S2432)
            {
                _S2319 = _S2422;
            }
            else
            {
                _S2319 = false;
            }
            if(_S2319)
            {
                _S2320 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S2320 = false;
            }
            bool _S2433 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2433)
            {
                if(_S2311)
                {
                    _S2321 = true;
                }
                else
                {
                    _S2321 = ((&lobe_6)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S2321 = false;
            }
            bool _S2434 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2434)
            {
                if(_S2311)
                {
                    _S2322 = true;
                }
                else
                {
                    _S2322 = _S2426 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S2322 = false;
            }
            bool _S2435 = _S1901 == 1U;
            if(_S2435)
            {
                _S2323 = true;
            }
            else
            {
                _S2323 = _S1901 == 2U;
            }
            bool _S2436 = environmentMapped_0();
            if(nee_3)
            {
                _S2324 = !_S2312;
            }
            else
            {
                _S2324 = false;
            }
            if(_S2324)
            {
                collides_1 = !wrong_side_0;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S2325 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S2325 = false;
            }
            if(_S2325)
            {
                if(_S2183)
                {
                    _S2326 = _S2321;
                }
                else
                {
                    _S2326 = false;
                }
                if(_S2326)
                {
                    if(_S2323)
                    {
                        _S2327 = true;
                    }
                    else
                    {
                        if(_S2191)
                        {
                            _S2327 = _S1903;
                        }
                        else
                        {
                            _S2327 = false;
                        }
                        if(_S2327)
                        {
                            _S2328 = _S2436;
                        }
                        else
                        {
                            _S2328 = false;
                        }
                        _S2327 = _S2328;
                    }
                }
                else
                {
                    _S2327 = false;
                }
                if(_S2327)
                {
                    _S2328 = true;
                }
                else
                {
                    bool _S2437 = !_S2183;
                    if(_S2437)
                    {
                        _S2328 = b_8 < last_b_0;
                    }
                    else
                    {
                        _S2328 = false;
                    }
                    if(_S2328)
                    {
                        bool _S2438 = !passes_0;
                        if(_S2438)
                        {
                            diffused_1 = true;
                        }
                        else
                        {
                            if(_S2322)
                            {
                                if(_S2323)
                                {
                                    diffused_1 = true;
                                }
                                else
                                {
                                    bool _S2439 = _S1900 == 3U;
                                    if(_S2439)
                                    {
                                        diffused_1 = _S2436;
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
                    _S2328 = diffused_1;
                }
                _S2326 = _S2328;
            }
            else
            {
                _S2326 = false;
            }
            float _S2440 = (&lobe_6)->pdf;
            if(_S2139)
            {
                _S2327 = _S2427;
            }
            else
            {
                _S2327 = false;
            }
            if(_S2327)
            {
                if(_S2326)
                {
                    _S2328 = true;
                }
                else
                {
                    _S2328 = _S1929 < 4.294967296e+09f;
                }
            }
            else
            {
                _S2328 = false;
            }
            if(_S2328)
            {
                if(refracted_9)
                {
                    diffused_1 = true;
                }
                else
                {
                    BSDFMaterial _S2441 = material_33;
                    bool _S2442 = isTranslucent_0(&_S2441);
                    if(_S2442)
                    {
                        diffused_1 = _S2422;
                    }
                    else
                    {
                        diffused_1 = false;
                    }
                    if(diffused_1)
                    {
                        _S2329 = (dot_0((&surface_11)->smooth_n, throughput_9) * _S2103) < 0.0f;
                    }
                    else
                    {
                        _S2329 = false;
                    }
                    diffused_1 = _S2329;
                }
                float _S2443 = closuresDensity_0((&ray_3)->unit_direction, throughput_9, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S2125, _S2136.x, _S2136.y, diffused_1, (&surface_11)->random_state);
                spread_4 = _S2443;
            }
            else
            {
                spread_4 = _S2440;
            }
            if(nee_3)
            {
                diffused_1 = !_S2312;
            }
            else
            {
                diffused_1 = false;
            }
            if(diffused_1)
            {
                _S2329 = !wrong_side_0;
            }
            else
            {
                _S2329 = false;
            }
            if(_S2329)
            {
                float3  _S2444 = (&surface_11)->smooth_n;
                float3  _S2445 = - (&surface_11)->smooth_n;
                float3  _S2446 = _slang_select(_S2320, _S2445,_S2444);
                float3  _S2447 = (&ray_3)->origin;
                float3  _S2448 = (&surface_11)->smooth_n;
                float3  _S2449 = _slang_select(_S2133, _S1895,_S2448);
                NEEVertex _S2450 = NEEVertex_x24init_0(false, spread_4, _S2447, _S2449, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2446);
                nee_vertex_1 = _S2450;
            }
            else
            {
                if(_S2129)
                {
                    _S2330 = true;
                }
                else
                {
                    _S2330 = counts_9 != 1U;
                }
                if(_S2330)
                {
                    _S2331 = true;
                }
                else
                {
                    _S2331 = (_S2136.x) != (_S2136.y);
                }
                if(_S2331)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S2183)
            {
                bool _S2451 = !_S2321;
                if(_S2451)
                {
                    return _S1896;
                }
                bool _S2452 = _S1901 != 1U;
                if(_S2452)
                {
                    _S2330 = _S1901 != 2U;
                }
                else
                {
                    _S2330 = false;
                }
                if(_S2330)
                {
                    if(_S2191)
                    {
                        passed_0 = _S1903;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        float _S2453 = _slang_select(nee_3, spread_4,0.0f);
                        float _S2454 = escapeWeight_0(_S2453, _S2339);
                        density_15 = _S2454;
                    }
                    else
                    {
                        density_15 = 1.0f;
                    }
                    bool _S2455 = _S1899 < _S1898;
                    if(_S2455)
                    {
                        bool _S2456 = suffixWithin(counts_7, r_11->bounces, limits_2);
                        passed_0 = !_S2456;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1896;
                    }
                    bool _S2457 = blurs(_S1929, (F32_min((min_pdf_2), (spread_4))));
                    if(_S2455)
                    {
                        if(_S2457)
                        {
                            passed_0 = true;
                        }
                        else
                        {
                            uint _S2458 = extractBits_0(r_11->bounces, 31U, 1U);
                            passed_0 = _S2458 == 1U;
                        }
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1896;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * r_11->radiance * make_float3 (density_15) / make_float3 (r_11->jac), density_13 * (&lobe_6)->pdf / r_11->jac);
                }
                float3  _S2459 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2460 = density_13 * (&lobe_6)->pdf;
                throughput_10 = _S2459;
                density_15 = _S2460;
            }
            else
            {
                throughput_10 = throughput_7;
                density_15 = density_13;
            }
            uint _S2461 = (fcptLayers((hit_4)));
            bool _S2462 = _S2461 > 1U;
            if(_S2462)
            {
                _S2330 = (counts_9 == 1U) != passed_0;
            }
            else
            {
                _S2330 = false;
            }
            if(passes_0)
            {
                _S2331 = _S2330;
            }
            else
            {
                _S2331 = false;
            }
            if(_S2331)
            {
                return _S1896;
            }
            if(replay_2)
            {
                _S2332 = b_8 <= _S1907;
            }
            else
            {
                _S2332 = false;
            }
            if(_S2332)
            {
                _S2333 = _S2102;
            }
            else
            {
                _S2333 = false;
            }
            if(_S2333)
            {
                _S2334 = _S2321;
            }
            else
            {
                _S2334 = false;
            }
            if(_S2334)
            {
                _S2335 = true;
            }
            else
            {
                if(passes_0)
                {
                    _S2335 = !_S2322;
                }
                else
                {
                    _S2335 = false;
                }
            }
            if(_S2335)
            {
                return _S1896;
            }
            if(passes_0)
            {
                float3  _S2463 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2464 = (&lobe_6)->pdf;
                throughput_11 = _S2463;
                density_16 = _S2464;
            }
            else
            {
                float3  _S2465 = throughput_10 * max_0((&lobe_6)->throughput, _S1895);
                throughput_11 = _S2465;
                density_16 = density_15;
            }
            bool _S2466;
            if(_S2155)
            {
                _S2466 = !_S2170;
            }
            else
            {
                _S2466 = false;
            }
            bool _S2467;
            if(_S2466)
            {
                _S2467 = _S2102;
            }
            else
            {
                _S2467 = false;
            }
            bool _S2468;
            if(_S2467)
            {
                _S2468 = _S2321;
            }
            else
            {
                _S2468 = false;
            }
            if(_S2468)
            {
                chain_1 = here_0;
                uint _S2469 = insertBits_0((&chain_1)->path, counts_9, 18U, 3U);
                uint _S2470 = _slang_select(nee_3, 1U,0U);
                uint _S2471 = insertBits_0(_S2469, _S2470, 21U, 1U);
                (&chain_1)->path = _S2471;
                float _S2472 = (&chain_1)->jac * (&lobe_6)->pdf;
                (&chain_1)->jac = _S2472;
                (&chain_1)->dir = throughput_9;
                uint _S2473 = counts_7 & 3749574623U;
                (&chain_1)->bounces = _S2473;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S2474 = Vertex_x24init_0(_S2322, counts_9, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S2474;
            bool _S2475 = !_S2312;
            bool _S2476;
            if(_S2475)
            {
                _S2476 = !straight_0;
            }
            else
            {
                _S2476 = false;
            }
            bool _S2477;
            if(_S2476)
            {
                _S2477 = !_S2330;
            }
            else
            {
                _S2477 = false;
            }
            if(_S2477)
            {
                float _S2478 = (F32_min((min_pdf_2), (spread_4)));
                min_pdf_4 = _S2478;
            }
            else
            {
                min_pdf_4 = min_pdf_2;
            }
            bool _S2479 = !straight_0;
            bool _S2480;
            if(_S2479)
            {
                _S2480 = !_S2330;
            }
            else
            {
                _S2480 = false;
            }
            if(_S2480)
            {
                uint _S2481 = bounceKind(counts_9, _S2320);
                uint _S2482 = taken(counts_7, _S2481);
                counts_10 = _S2482;
                diffused_2 = _S2311;
            }
            else
            {
                counts_10 = counts_7;
                diffused_2 = diffused_0;
            }
            bool _S2483 = counts_9 == 1U;
            bool _S2484;
            if(_S2483)
            {
                _S2484 = (_S2136.x) == (_S2136.y);
            }
            else
            {
                _S2484 = false;
            }
            float sky_pdf_4 = _slang_select(_S2484, sky_pdf_1,spread_4);
            float _S2485 = _slang_select(_S2129, 0.0f,sky_pdf_4);
            float _S2486 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2487 = _slang_select(_S2475, _S2486,0.0f);
            float _S2488 = spread_1 + _S2487;
            bool _S2489;
            if(refracted_9)
            {
                _S2489 = !_S2320;
            }
            else
            {
                _S2489 = false;
            }
            bool is_inside_7;
            if(_S2489)
            {
                bool _S2490 = !is_inside_6;
                is_inside_7 = _S2490;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S2491 = surface_11;
            bool _S2492 = boundsVolume_0(&_S2491);
            bool _S2493;
            if(_S2492)
            {
                _S2493 = !_S2330;
            }
            else
            {
                _S2493 = false;
            }
            if(_S2493)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2494 = (&surface_11)->geometry_n;
                float3  _S2495 = - (&surface_11)->geometry_n;
                float3  _S2496 = _slang_select(turned_1, _S2495,_S2494);
                (&faced_2)->geometry_n = _S2496;
                FKMedium _S2497 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2498 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2499 = faced_2;
                FKMedium _S2500 = _S2497;
                FKMedium _S2501 = _S2498;
                MediumSides _S2502 = mediumSides_0(&_S2499, &_S2500, filling_2, (&ray_3)->unit_direction, &_S2501);
                bool _S2503 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2504 = _slang_select(_S2503, _S2502.front.scatter,_S2502.behind.scatter);
                scatter_in_0 = _S2504;
                float3  _S2505 = scatter_in_0;
                float _S2506 = upsample(scatter_in_0, wavelength_15);
                float3  _S2507 = make_float3 (_S2506);
                float3  _S2508 = _slang_select(_S2178, _S2507,_S2505);
                scatter_in_0 = _S2508;
                float3  _S2509 = _slang_select(_S2503, _S2502.front.extinction,_S2502.behind.extinction);
                extinction_in_0 = _S2509;
                float3  _S2510 = extinction_in_0;
                float _S2511 = upsample(extinction_in_0, wavelength_15);
                float3  _S2512 = make_float3 (_S2511);
                float3  _S2513 = _slang_select(_S2178, _S2512,_S2510);
                extinction_in_0 = _S2513;
                float _S2514 = _slang_select(_S2503, _S2502.front.g,_S2502.behind.g);
                g_in_0 = _S2514;
                uint _S2515 = _S2502.fillings.x;
                uint _S2516 = _S2502.fillings.y;
                uint _S2517 = _slang_select(_S2503, _S2516,_S2515);
                bool _S2518 = (fcptVaryingUsed());
                uint _S2519 = _slang_select(_S2518, _S2517,4294967295U);
                filling_2 = _S2519;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2520 = !_S2330;
            if(_S2520)
            {
                float _S2521 = (&surface_11)->geometry_offset;
                float _S2522 = _slang_select(straight_0, 0.0f,_S2521);
                float3  _S2523 = (&surface_11)->smooth_n;
                float3  _S2524 = - (&surface_11)->smooth_n;
                bool _S2525 = is_inside_7 != _S2320;
                float3  _S2526 = _slang_select(_S2525, _S2524,_S2523);
                float3  _S2527 = (&ray_3)->origin + make_float3 (_S2522) * _S2526;
                (&ray_3)->origin = _S2527;
            }
            passes_0 = _S2330;
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_15 = density_16;
            viewed_1 = _S2316;
            sky_pdf_3 = _S2485;
            spread_4 = _S2488;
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
        bool _S2528 = !scatter_2;
        if(_S2528)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = straight_0;
        }
        if(refracted_9)
        {
            _S2230 = true;
        }
        else
        {
            _S2230 = passes_0;
        }
        if(_S2230)
        {
            _S2231 = last_b_0 < 30U;
        }
        else
        {
            _S2231 = false;
        }
        if(_S2231)
        {
            uint last_b_1 = last_b_0 + 1U;
            last_b_0 = last_b_1;
        }
        if(_S2528)
        {
            wrong_side_0 = true;
        }
        else
        {
            wrong_side_0 = straight_0;
        }
        if(wrong_side_0)
        {
            uint _S2529 = counted(counts_10, 24U);
            counts_9 = _S2529;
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
        bool _S2530 = b_8 >= last_b_0;
        if(_S2530)
        {
            if(nee_3)
            {
                _S2311 = true;
            }
            else
            {
                _S2311 = _S2528;
            }
        }
        else
        {
            _S2311 = false;
        }
        if(_S2143)
        {
            bool _S2531 = !_S2145;
            last_0 = _S2531;
        }
        else
        {
            last_0 = _S2311;
        }
        if(replay_2)
        {
            _S2312 = last_0;
        }
        else
        {
            _S2312 = false;
        }
        if(_S2312)
        {
            return _S1896;
        }
        if(_S2155)
        {
            if(collides_0)
            {
                float3  _S2532 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_8 = chain_1;
                uint _S2533 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2534 = _S2533 == 1U;
                if(_S2534)
                {
                    float3  _S2535 = safeDivide(_S2532, chain_throughput_1);
                    (&candidate_8)->radiance = _S2535;
                }
                Reservoir _S2536 = withEnd(candidate_8, 2U, b_8, _S2532, counts_9);
                offer(sel_8, _S2536, _S2532 * make_float3 (scale_4) / make_float3 (density_15));
            }
            if(collides_0)
            {
                _S2313 = true;
            }
            else
            {
                _S2313 = scatter_2;
            }
            if(_S2313)
            {
                float _S2537 = survivalProbability(abs_0(throughput_10), density_15);
                density_16 = _S2537;
            }
            else
            {
                density_16 = 1.0f;
            }
            if(last_0)
            {
                _S2314 = true;
            }
            else
            {
                bool _S2538 = density_16 < 1.0f;
                if(_S2538)
                {
                    uint _S2539 = noiseAddress(_S1919, b_8);
                    Random _S2540 = draw(_S2539, 8U);
                    _S2314 = density_16 < (_S2540.value);
                }
                else
                {
                    _S2314 = false;
                }
            }
            if(_S2314)
            {
                break;
            }
            float _S2541 = density_15 * density_16;
            density_16 = _S2541;
        }
        else
        {
            density_16 = density_15;
        }
        uint _S2542 = layer_1 ^ 1U;
        uint _S2543 = _slang_select(passes_0, _S2542,0U);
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
            uint _S2544 = b_11 + 1U;
            raster_1 = _S2055;
            b_8 = _S2544;
            layer_1 = _S2543;
            passed_0 = passes_0;
            diffused_0 = diffused_1;
            continue;
        }
        if(straight_0)
        {
            _S2313 = true;
        }
        else
        {
            _S2313 = _S2129;
        }
        if(_S2313)
        {
            _S2314 = true;
        }
        else
        {
            _S2314 = collides_0;
        }
        bool _S2545 = !_S2314;
        if(_S2545)
        {
            hit_4 = _S2201;
        }
        FKRay _S2546 = ray_3;
        float _S2547 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S2315 = _S2184;
        }
        else
        {
            _S2315 = false;
        }
        if(_S2315)
        {
            _S2316 = _S1900 == 1U;
        }
        else
        {
            _S2316 = false;
        }
        float _S2548 = _slang_select(_S2316, _S2547,4.294967296e+09f);
        FKHit _S2549 = (fcptTraverseInstanceBVH((_S2546), (_S2070), (_S2548), (!_S2129), (hit_4), (viewed_1)));
        hit_4 = _S2549;
        if(replay_2)
        {
            _S2317 = _S2184;
        }
        else
        {
            _S2317 = false;
        }
        if(_S2317)
        {
            _S2318 = _S1900 == 1U;
        }
        else
        {
            _S2318 = false;
        }
        if(_S2318)
        {
            _S2319 = ((&hit_4)->instance_index) == (_S1908.instance_index);
        }
        else
        {
            _S2319 = false;
        }
        if(_S2319)
        {
            _S2320 = ((&hit_4)->triangle_index) == (_S1908.triangle_index);
        }
        else
        {
            _S2320 = false;
        }
        if(_S2320)
        {
            (&hit_4)->uv = _S1908.uv;
            float _S2550 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2550;
        }
        if(replay_2)
        {
            _S2321 = _S2184;
        }
        else
        {
            _S2321 = false;
        }
        if(_S2321)
        {
            _S2322 = _S1900 == 3U;
        }
        else
        {
            _S2322 = false;
        }
        if(_S2322)
        {
            _S2323 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S2323 = false;
        }
        if(_S2323)
        {
            return _S1896;
        }
        Reservoir _S2551 = chain_1;
        uint _S2552 = filling_2;
        for(;;)
        {
            bool _S2553 = (fcptVaryingUsed());
            if(_S2553)
            {
                _S2324 = _S2552 != 4294967295U;
            }
            else
            {
                _S2324 = false;
            }
            if(_S2324)
            {
                float _S2554 = (fcptMajorant((_S2552)));
                bool _S2555 = _S2554 > 0.0f;
                collides_1 = _S2555;
            }
            else
            {
                bool _S2556 = any_1(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2556;
            }
            if(replay_2)
            {
                _S2325 = _S2184;
            }
            else
            {
                _S2325 = false;
            }
            if(_S2325)
            {
                _S2326 = _S1900 == 1U;
            }
            else
            {
                _S2326 = false;
            }
            if(_S2326)
            {
                _S2327 = collides_1;
            }
            else
            {
                _S2327 = false;
            }
            if(_S2327)
            {
                ended_0 = _S1896;
                diffused_1 = diffused_2;
                min_pdf_3 = min_pdf_4;
                counts_8 = counts_9;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_12 = density_16;
                throughput_9 = throughput_10;
                b_11 = b_8;
                _S2328 = true;
                break;
            }
            bool _S2557 = (&prev_1)->rough;
            if(_S2557)
            {
                _S2328 = !collides_1;
            }
            else
            {
                _S2328 = false;
            }
            (&prev_1)->rough = _S2328;
            uint _S2558 = b_8 + 320U;
            bool _S2559 = b_8 == 4294967295U;
            uint _S2560 = _slang_select(_S2559, 384U,_S2558);
            uint _S2561 = stream(_S1919, _S2560);
            uint tracking_1 = _S2561;
            weight_2 = throughput_4;
            glowed_0 = _S1895;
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
                    _S1894 = int(2);
                    break;
                }
                float _S2562 = (&hit_4)->distance;
                if(_S2324)
                {
                    float3  _S2563 = (&ray_3)->origin;
                    float3  _S2564 = (&ray_3)->unit_direction;
                    float _S2565 = (&hit_4)->distance;
                    bool _S2566 = b_11 == 4294967295U;
                    uint _S2567 = _slang_select(_S2566, 0U,b_11);
                    uint _S2568 = (&prev_1)->lobe;
                    uint _S2569 = _slang_select(_S2566, 3U,_S2568);
                    float _S2570 = (fcptTrackMedium((_S2552), (_S2563), (_S2564), (_S2565), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2567), (_S2569), (_S2566)));
                    spread_3 = _S2570;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2571 = noiseAddress(_S1919, b_11);
                        Random _S2572 = draw(_S2571, 10U);
                        float _S2573 = 3.0f * _S2572.value;
                        uint _S2574 = (U32_min((uint(_S2573)), (2U)));
                        float _S2575 = - (F32_log((1.0f - (_S2573 - float(_S2574))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2574);
                        spread_3 = _S2575;
                    }
                    else
                    {
                        spread_3 = _S2562;
                    }
                }
                bool _S2576 = !(spread_3 < ((&hit_4)->distance));
                if(_S2576)
                {
                    _S1894 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S2324)
                {
                    _S2329 = _S2155;
                }
                else
                {
                    _S2329 = false;
                }
                if(_S2329)
                {
                    _S2330 = (b_11 + 1U) <= last_b_0;
                }
                else
                {
                    _S2330 = false;
                }
                if(_S2330)
                {
                    float3  _S2577 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2578 = _S2577 / make_float3 (density_12);
                    float3  _S2579 = sel_8->glow + _S2578;
                    sel_8->glow = _S2579;
                }
                else
                {
                }
                glowed_0 = _S1895;
                uint b_12 = b_11 + 1U;
                bool _S2580 = b_12 > last_b_0;
                if(_S2580)
                {
                    _S2331 = true;
                }
                else
                {
                    bool _S2581 = withinLimits(counts_8, limits_2);
                    _S2331 = !_S2581;
                }
                if(_S2331)
                {
                    _S1894 = int(1);
                    ended_0 = _S1896;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_9 = b_12;
                    break;
                }
                float3  _S2582 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2582;
                bool _S2583 = !_S2324;
                if(_S2583)
                {
                    float3  _S2584 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2585 = throughput_11 * _S2584;
                    throughput_9 = _S2585;
                }
                else
                {
                    if(_S2178)
                    {
                        float _S2586 = upsample(weight_2, wavelength_15);
                        float3  _S2587 = throughput_11 * make_float3 (_S2586);
                        throughput_9 = _S2587;
                    }
                    else
                    {
                        float3  _S2588 = throughput_11 * weight_2;
                        throughput_9 = _S2588;
                    }
                }
                uint _S2589 = stream(_S1919, b_12 + 320U);
                tracking_1 = _S2589;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2590 = spread_2 + 3.14159274101257324f;
                if(_S2155)
                {
                    _S2332 = true;
                }
                else
                {
                    bool _S2591 = b_12 == _S1907;
                    if(_S2591)
                    {
                        _S2332 = _S2583;
                    }
                    else
                    {
                        _S2332 = false;
                    }
                }
                if(_S2332)
                {
                    float3  _S2592 = (&ray_3)->origin;
                    float3  _S2593 = (&ray_3)->unit_direction;
                    float3  _S2594 = (&ray_3)->unit_direction;
                    uint _S2595 = noiseAddress(_S1919, b_12);
                    float3  _S2596 = extinction_in_0;
                    float3  _S2597 = extinction_in_0;
                    uint2  _S2598 = make_uint2 (_S2552);
                    float3  _S2599 = (&ray_3)->unit_direction;
                    uint _S2600 = arrivalLobe_0(b_12, (&prev_1)->lobe);
                    FKHit _S2601 = _S2201;
                    ShadowContext _S2602 = ShadowContext_x24init_0(_S2596, _S2597, _S2598, _S2599, b_12, _S2600, false, spread_3, width_8, &_S2601, false);
                    ShadowContext _S2603 = _S2602;
                    TreeSample _S2604 = sampleLightTree_0(_S2592, _S2593, _S2594, 0.0f, true, _S2595, &_S2603);
                    float _S2605 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2604.dir));
                    bool _S2606 = b_12 < last_b_0;
                    if(_S2606)
                    {
                        _S2333 = (_S2604.density) > 0.0f;
                    }
                    else
                    {
                        _S2333 = false;
                    }
                    float _S2607 = _slang_select(_S2333, _S2605,0.0f);
                    float3  _S2608 = throughput_9 * _S2604.radiance;
                    float _S2609 = powerHeuristic(_S2604.density, _S2607);
                    float3  _S2610 = pathColor(_S2608 * make_float3 (_S2605 * _S2609), spectral_weight_1, wavelength_15);
                    f_15 = _S2610;
                }
                else
                {
                    f_15 = _S1895;
                }
                if(replay_2)
                {
                    _S2333 = b_12 == _S1907;
                }
                else
                {
                    _S2333 = false;
                }
                if(_S2333)
                {
                    bool _S2611 = _S1900 == 2U;
                    if(_S2611)
                    {
                        float _S2612 = resamplingTarget(f_15);
                        _S2334 = _S2612 > 0.0f;
                    }
                    else
                    {
                        _S2334 = false;
                    }
                    if(_S2334)
                    {
                        Shift _S2613 = Shift_x24init_0(f_15, 1.0f);
                        _S1894 = int(1);
                        ended_0 = _S2613;
                        spread_3 = _S2590;
                        width_5 = width_8;
                        b_9 = b_12;
                        break;
                    }
                    _S1894 = int(1);
                    ended_0 = _S1896;
                    spread_3 = _S2590;
                    width_5 = width_8;
                    b_9 = b_12;
                    break;
                }
                if(replay_2)
                {
                    _S2334 = b_12 >= last_b_0;
                }
                else
                {
                    _S2334 = false;
                }
                if(_S2334)
                {
                    _S1894 = int(1);
                    ended_0 = _S1896;
                    spread_3 = _S2590;
                    width_5 = width_8;
                    b_9 = b_12;
                    break;
                }
                if(_S2155)
                {
                    Reservoir candidate_9 = _S2551;
                    uint _S2614 = extractBits_0(_S2551.path, 24U, 8U);
                    uint _S2615 = insertBits_0(0U, _S2614, 24U, 8U);
                    uint _S2616 = extractBits_0(_S2551.path, 10U, 2U);
                    bool _S2617 = _S2616 == 1U;
                    if(_S2617)
                    {
                        float3  _S2618 = safeDivide(f_15, chain_throughput_1);
                        (&candidate_9)->radiance = _S2618;
                        bool _S2619 = blurs(_S1929, min_pdf_3);
                        uint _S2620 = suffixBounces(counts_8, _S2551.bounces, false, _S2619);
                        (&candidate_9)->bounces = _S2620;
                    }
                    else
                    {
                        uint _S2621 = insertBits_0(_S2615, b_12 + 1U, 5U, 5U);
                        uint _S2622 = insertBits_0(_S2621, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2622;
                    }
                    Reservoir _S2623 = withEnd(candidate_9, 0U, b_12, f_15, counts_8);
                    offer(sel_8, _S2623, f_15 * make_float3 (scale_4) / make_float3 (density_12));
                    float _S2624 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2625 = b_12 >= last_b_0;
                    if(_S2625)
                    {
                        _S2335 = true;
                    }
                    else
                    {
                        bool _S2626 = _S2624 < 1.0f;
                        if(_S2626)
                        {
                            uint _S2627 = noiseAddress(_S1919, b_12);
                            Random _S2628 = draw(_S2627, 8U);
                            _S2335 = _S2624 < (_S2628.value);
                        }
                        else
                        {
                            _S2335 = false;
                        }
                    }
                    if(_S2335)
                    {
                        _S1894 = int(1);
                        ended_0 = _S1896;
                        spread_3 = _S2590;
                        width_5 = width_8;
                        b_9 = b_12;
                        break;
                    }
                    float _S2629 = density_12 * _S2624;
                    density_12 = _S2629;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2630 = noiseAddress(_S1919, b_12);
                float3  _S2631 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2630, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2631;
                uint _S2632 = taken(counts_8, 18U);
                float _S2633 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2634 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1895, (&ray_3)->origin);
                nee_vertex_1 = _S2634;
                Vertex _S2635 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2635;
                float _S2636 = (&prev_1)->pdf;
                FKRay _S2637 = ray_3;
                FKHit _S2638 = (fcptTraverseInstanceBVH((_S2637), (true), (4.294967296e+09f), (false), (_S2201), (false)));
                hit_4 = _S2638;
                b_11 = b_12;
                throughput_11 = throughput_9;
                counts_8 = _S2632;
                spread_2 = _S2590;
                width_4 = width_8;
                min_pdf_3 = _S2633;
                diffused_1 = false;
                sky_pdf_2 = _S2636;
            }
            if(_S1894 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_11 = b_9;
                _S2328 = true;
                break;
            }
            ended_0 = _S1896;
            throughput_9 = throughput_11;
            _S2328 = false;
            break;
        }
        if(_S2328)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S2329 = b_11 == b_8;
        }
        else
        {
            _S2329 = false;
        }
        bool _S2639 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2639)
        {
            bool _S2640 = b_11 >= last_b_0;
            if(_S2640)
            {
                passed_0 = !straight_0;
            }
            else
            {
                passed_0 = false;
            }
            if(passed_0)
            {
                return _S1896;
            }
            bool _S2641 = blurs(_S1929, min_pdf_3);
            Reservoir _S2642 = chain_1;
            FKRay _S2643 = ray_3;
            Vertex _S2644 = prev_1;
            NEEVertex _S2645 = nee_vertex_1;
            Shift _S2646 = escape_0(r_11, replay_2, _S1907, _S1900, _S1898, _S1901, scale_4, _S1921, &_S2642, chain_throughput_1, b_11, &_S2643, throughput_9, density_12, &_S2644, &_S2645, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2641, sel_8);
            return _S2646;
        }
        FKHit _S2647 = hit_4;
        uint _S2648 = filling_2;
        float3  _S2649 = scatter_in_0;
        float3  _S2650 = extinction_in_0;
        float3  _S2651 = weight_2;
        float3  _S2652 = glowed_0;
        bool _S2653 = b_11 >= last_b_0;
        float3  _S2654 = _slang_select(_S2653, _S1895,_S2652);
        float3  _S2655 = (&ray_3)->origin + make_float3 (_S2647.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2655;
        bool _S2656 = (fcptVaryingUsed());
        if(_S2656)
        {
            _S2330 = _S2648 != 4294967295U;
        }
        else
        {
            _S2330 = false;
        }
        if(_S2330)
        {
            if(_S2155)
            {
                float3  _S2657 = pathColor(throughput_9 * _S2654, spectral_weight_1, wavelength_15);
                float3  _S2658 = _S2657 / make_float3 (density_12);
                float3  _S2659 = sel_8->glow + _S2658;
                sel_8->glow = _S2659;
            }
            else
            {
            }
            float3  _S2660 = throughput_9 * _S2651;
            throughput_11 = _S2660;
        }
        else
        {
            bool _S2661 = any_1(_S2650 > _S1895);
            if(_S2661)
            {
                float3  _S2662 = flightWeight_0(_S2649, _S2650, _S2647.distance, false);
                float3  _S2663 = throughput_9 * _S2662;
                throughput_11 = _S2663;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2647.distance;
        viewed_0 = _S2329;
        width_3 = width_9;
        throughput_3 = throughput_11;
        min_pdf_2 = min_pdf_3;
        counts_7 = counts_8;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2544 = b_11 + 1U;
        raster_1 = _S2055;
        b_8 = _S2544;
        layer_1 = _S2543;
        passed_0 = passes_0;
        diffused_0 = diffused_1;
    }
    return _S1896;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  tan_0(float3  x_30)
{
    float3  result_19;
    int i_39 = int(0);
    for(;;)
    {
        if(i_39 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_19, i_39) = (F32_tan((_slang_vector_get_element(x_30, i_39))));
        i_39 = i_39 + int(1);
    }
    return result_19;
}

static __device__ float3  acos_0(float3  x_31)
{
    float3  result_20;
    int i_40 = int(0);
    for(;;)
    {
        if(i_40 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_20, i_40) = (F32_acos((_slang_vector_get_element(x_31, i_40))));
        i_40 = i_40 + int(1);
    }
    return result_20;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2664 = pcg(state_4);
    Random _S2665 = pcg(_S2664.state);
    float _S2666 = 6.28318548202514648f * _S2664.value;
    float _S2667 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2665.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2665.state, _S2667 * (F32_cos((_S2666))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2668;
    (&_S2668)->state = state_5;
    (&_S2668)->value = value_2;
    return _S2668;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2669 = normal_distribution(state_6);
    Random _S2670 = normal_distribution(_S2669.state);
    Random _S2671 = normal_distribution(_S2670.state);
    float3  _S2672 = make_float3 (_S2669.value, _S2670.value, _S2671.value);
    float3  _S2673 = ((((_S2672)) * make_float3(rnorm3df(((_S2672)).x, ((_S2672)).y, ((_S2672)).z))));
    return RandomSphere_x24init_0(_S2671.state, _S2673);
}

__device__ float3  worldToTangent(float3  v_18, float3  n_18)
{
    float3  a_11 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2674 = (F32_abs((dot_0(n_18, a_11)))) > 0.9999847412109375f;
    float3  a_12;
    if(_S2674)
    {
        float3  _S2675 = make_float3 (1.0f, 0.0f, 0.0f);
        a_12 = _S2675;
    }
    else
    {
        a_12 = a_11;
    }
    float3  _S2676 = cross_0(n_18, a_12);
    float3  _S2677 = ((((_S2676)) * make_float3(rnorm3df(((_S2676)).x, ((_S2676)).y, ((_S2676)).z))));
    float3  _S2678 = cross_0(n_18, _S2677);
    return make_float3 (dot_0(v_18, _S2677), dot_0(v_18, n_18), dot_0(v_18, _S2678));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_19)
{
    float3  t_15;
    float3  _S2679 = p1_0 - p0_0;
    float3  _S2680 = p2_0 - p0_0;
    float2  _S2681 = uv1_0 - uv0_0;
    float2  _S2682 = uv2_0 - uv0_0;
    float _S2683 = _S2681.x;
    float _S2684 = _S2682.y;
    float _S2685 = _S2681.y;
    float _S2686 = _S2682.x;
    float _S2687 = _S2683 * _S2684 - _S2685 * _S2686;
    float _S2688 = 1.0f / _S2687;
    float3  t_16 = (_S2679 * make_float3 (_S2684) - _S2680 * make_float3 (_S2685)) * make_float3 (_S2688);
    float3  _S2689 = (_S2680 * make_float3 (_S2683) - _S2679 * make_float3 (_S2686)) * make_float3 (_S2688);
    for(;;)
    {
        float3  _S2690 = t_16 - n_19 * make_float3 (dot_0(n_19, t_16));
        bool _S2691 = (dot_0(_S2690, _S2690)) > 0.0f;
        if(_S2691)
        {
            float3  _S2692 = ((((_S2690)) * make_float3(rnorm3df(((_S2690)).x, ((_S2690)).y, ((_S2690)).z))));
            t_15 = _S2692;
            break;
        }
        float3  _S2693 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_19);
        float3  _S2694 = ((((_S2693)) * make_float3(rnorm3df(((_S2693)).x, ((_S2693)).y, ((_S2693)).z))));
        t_15 = _S2694;
        break;
    }
    bool _S2695 = (dot_0(cross_0(n_19, t_15), _S2689)) > 0.0f;
    if(_S2695)
    {
        float3  _S2696 = negate_0(t_15);
        t_15 = _S2696;
    }
    float3  _S2697 = cross_0(n_19, t_15);
    return makeMatrix<float, 3, 3> (t_15, _S2697, n_19);
}

__device__ float3  tangentToWorldNormalMap(float3  v_19, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_19, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_1)
{
    float3  _S2698 = t1_0 - t0_0;
    float3  _S2699 = t2_2 - t0_0;
    float3  _S2700 = t2_2 - t1_0;
    float _S2701 = (F32_min((length_0(_S2698)), ((F32_min((length_0(_S2699)), (length_0(_S2700)))))));
    float3  _S2702 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2703 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2704 = dot_0(geometry_n_5, _S2703);
    float3  _S2705 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2706 = dot_0(geometry_n_5, _S2705);
    float3  _S2707 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2708 = acos_0(min_1(abs_0(make_float3 (_S2704, _S2706, dot_0(geometry_n_5, _S2707))), make_float3 (1.0f)));
    float3  _S2709 = clamp_1(tan_0(_S2708), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2702 * _S2709, uvw_0), 0.0f, _S2701 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2710 = transmission_2 > 0.0f;
    bool _S2711;
    if(_S2710)
    {
        _S2711 = true;
    }
    else
    {
        float _S2712 = rgb_to_greyscale(translucent_1);
        _S2711 = _S2712 > 0.0f;
    }
    return _S2711;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_20, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2713 = negate_0(in_dir_17);
    float _S2714 = sign_0(dot_0(n_20, _S2713));
    float3  _S2715 = n_20 * make_float3 (_S2714);
    CoatFrame _S2716 = coatFrame(material_34, _S2715);
    float3  _S2717 = make_float3 (0.0f);
    bool _S2718 = (material_34.coat) > 0.0f;
    float3  _S2719 = _slang_select(_S2718, _S2716.normal,_S2717);
    AnisotropicFrame _S2720 = anisotropicFrame(material_34, _S2715);
    SheenProfile _S2721 = sheenProfile(_S2713, _S2715, material_34);
    float3  _S2722 = coatSeries(_S2716, material_34);
    Weights _S2723 = lobeWeights(in_dir_17, _S2713, _S2715, _S2715, _S2719, _S2715, _S2719, _S2720, _S2721, _S2716, _S2722, material_34, eta_i_14, eta_o_13);
    return _S2723;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_21, float u_7)
{
    uint _S2724 = wavelengthStratum(pixel_1, n_21);
    return (float(_S2724) + u_7) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_1(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_17, float3  out_dir_5, uint p_20, float w_20, float alpha_9, uint nt_0)
{
    uint _S2725 = p_20 % 4U;
    float _S2726 = w_20 * HAIR_WIDTHS_0[_S2725];
    float _S2727 = (F32_asin((clamp_0(dot_0(out_dir_5, t_17), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_17), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2725] * alpha_9;
    return ((F32_asinh((_S2727 / _S2726))) / (F32_asinh((3.14159274101257324f / _S2726))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_18, float3  out_dir_6, uint np_0)
{
    float3  _S2728 = worldToTangent(out_dir_6, t_18);
    float3  _S2729 = worldToTangent(in_dir_19, t_18);
    return (F32_frac((((F32_atan2((_S2728.z), (_S2728.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2729.z), (1.17549435082228751e-38f - _S2729.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_19, uint p_21, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2730 = worldToTangent(in_dir_20, t_19);
    uint _S2731 = p_21 % 4U;
    float _S2732 = w_21 * HAIR_WIDTHS_0[_S2731];
    float _S2733 = (F32_asin((clamp_0(dot_0(in_dir_20, t_19), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2731] * alpha_10 + _S2732 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2732))))));
    float _S2734 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2730.z), (1.17549435082228751e-38f - _S2730.x)));
    float _S2735 = (F32_cos((_S2733)));
    float3  _S2736 = tangentToWorld(make_float3 (_S2735 * (F32_cos((_S2734))), (F32_sin((_S2733))), _S2735 * (F32_sin((_S2734)))), t_19);
    return _S2736;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_22, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2737 = make_float3 (0.0f);
    bool _S2738 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2738)
    {
        float3  _S2739 = straightThrough(material_36);
        through_4 = _S2739;
    }
    else
    {
        through_4 = _S2737;
    }
    CoatFrame _S2740 = coatFrame(material_36, n_22);
    bool _S2741 = (_S2740.ior) > 0.0f;
    if(_S2741)
    {
        float _S2742 = fresnel((F32_abs((dot_0(_S2740.normal, toward_1)))), 1.0f, _S2740.ior);
        float3  _S2743 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2742) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2743;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_23, uint offset_7, uint count_10, float wavelength_17, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2744 = closuresPick_0(in_dir_21, n_23, offset_7, count_10, wavelength_17, 0.0f, random_init_1);
    float3  _S2745 = make_float3 (0.0f);
    SampleBSDF _S2746 = SampleBSDF_x24init_0(_S2745, _S2745, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2746;
    bool _S2747 = !((_S2744.total_4) > 0.0f);
    if(_S2747)
    {
        return sample_1;
    }
    SampleBSDF _S2748 = sampleBSDF(in_dir_21, n_23, _S2744.material_26, eta_i_15, eta_o_14, _S2744.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2748;
    float3  _S2749 = (&sample_1)->throughput * make_float3 (_S2744.total_4);
    (&sample_1)->throughput = _S2749;
    bool _S2750 = count_10 > 1U;
    bool _S2751;
    if(_S2750)
    {
        _S2751 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2751 = false;
    }
    if(_S2751)
    {
        float density_17;
        float3  _S2752 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_23, offset_7, count_10, wavelength_17, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_17);
        (&sample_1)->pdf = density_17;
    }
    return sample_1;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_13 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2753 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2754 = !((dot_0(a_13, a_13)) > 0.0f);
    bool _S2755;
    if(_S2754)
    {
        _S2755 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2755 = false;
    }
    float3  a_14;
    float3  b_13;
    if(_S2755)
    {
        Matrix<float, 3, 3>  _S2756 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2757 = _S2756.rows[int(1)] - _S2756.rows[int(0)];
        float3  _S2758 = _S2756.rows[int(2)] - _S2756.rows[int(0)];
        a_14 = _S2757;
        b_13 = _S2758;
    }
    else
    {
        a_14 = a_13;
        b_13 = _S2753;
    }
    float _S2759 = dot_0(a_14, a_14);
    bool _S2760 = !(_S2759 > 0.0f);
    if(_S2760)
    {
        FKRay _S2761 = ray_4;
        float _S2762 = raySphere_0(light_5.position, light_5.variance, &_S2761, max_len_1);
        return _S2762;
    }
    float3  _S2763 = cross_0(a_14, b_13);
    float _S2764 = dot_0(ray_4.unit_direction, _S2763);
    bool _S2765 = !(_S2764 > 0.0f);
    if(_S2765)
    {
        return 4.294967296e+09f;
    }
    float _S2766 = dot_0(light_5.position - ray_4.origin, _S2763) / _S2764;
    bool _S2767 = _S2766 > 0.0000152587890625f;
    if(_S2767)
    {
        _S2755 = _S2766 < max_len_1;
    }
    else
    {
        _S2755 = false;
    }
    bool _S2768 = !_S2755;
    if(_S2768)
    {
        return 4.294967296e+09f;
    }
    float3  _S2769 = ray_4.origin + make_float3 (_S2766) * ray_4.unit_direction - light_5.position;
    float _S2770 = dot_0(_S2769, a_14) / _S2759;
    float _S2771 = dot_0(_S2769, b_13) / dot_0(b_13, b_13);
    float2  _S2772 = make_float2 (_S2770, _S2771);
    float _S2773 = (F32_max((_S2770 * _S2770), (_S2771 * _S2771)));
    float _S2774 = dot_1(_S2772, _S2772);
    bool _S2775 = (a_row_0.w) > 0.0f;
    float _S2776 = _slang_select(_S2775, _S2774,_S2773);
    bool _S2777 = _S2776 <= 1.0f;
    float _S2778 = _slang_select(_S2777, _S2766,4.294967296e+09f);
    return _S2778;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_8, Facets facets_9, float pdf_7)
{
    FKSurface _S2779 = surface_12;
    BSDFMaterial _S2780 = material_37;
    Facets _S2781 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2782 = skyLobes_0(in_dir_22, dir_17, &_S2779, &_S2780, eta_4, is_inside_8, &_S2781, pdf_7, 0U, &terms_8, &pdfs_10);
    return _S2782;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_12, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2783 = dom_9;
    Reservoir _S2784 = r_12;
    Shift _S2785 = walk_0(&_S2783, &_S2784, replay_3, scale_5, sel_9);
    return _S2785;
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

__device__ uint noiseWhite(uint x_32, uint y_6, uint t_20, uint size_1)
{
    FixedArray<uint, 4>  ranks_0;
    uint i_41 = 0U;
    for(;;)
    {
        if(i_41 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2786 = size_1 - 1U;
        uint _S2787 = (x_32 + size_1 / 2U) & _S2786;
        bool _S2788 = i_41 < 2U;
        uint _S2789 = _slang_select(_S2788, x_32,_S2787);
        uint l_5 = _S2789;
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
            uint _S2790 = hash(((r_13 ^ (t_20 << 16U)) ^ (k_17 << 28U)) ^ ((i_41 & 1U) << 31U));
            uint _S2791 = l_5 ^ (_S2790 & _S2786);
            uint k_18 = k_17 + 1U;
            l_5 = r_13;
            r_13 = _S2791;
            k_17 = k_18;
        }
        uint _S2792 = l_5 + r_13 * size_1;
        uint _S2793 = size_1 * size_1;
        bool _S2794 = _S2793 >= 65536U;
        if(_S2794)
        {
            uint _S2795 = _S2792 / (_S2793 / 65536U);
            ranks_0[i_41] = _S2795;
        }
        else
        {
            uint _S2796 = 65536U / _S2793;
            uint _S2797 = _S2792 * _S2796;
            ranks_0[i_41] = _S2797;
        }
        uint i_42 = i_41 + 1U;
        i_41 = i_42;
    }
    bool _S2798 = (ranks_0[int(0)]) == 65535U;
    bool _S2799;
    if(_S2798)
    {
        _S2799 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2799 = false;
    }
    bool _S2800 = (ranks_0[int(2)]) == 65535U;
    bool _S2801;
    if(_S2800)
    {
        _S2801 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2801 = false;
    }
    if(_S2799)
    {
        _S2799 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2799 = false;
    }
    if(_S2799)
    {
        _S2799 = true;
    }
    else
    {
        if(_S2801)
        {
            _S2799 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2799 = false;
        }
    }
    uint _S2802 = ranks_0[int(0)];
    uint _S2803 = ranks_0[int(1)];
    uint _S2804 = ranks_0[int(3)];
    uint _S2805 = _slang_select(_S2799, _S2804,_S2803);
    return _S2802 | (_S2805 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2806 = hash(sweep_0 * 7919U + 1U);
    uint _S2807 = size_2 / 16U;
    uint _S2808 = block_0 % _S2807;
    uint _S2809 = block_0 / _S2807;
    uint _S2810 = _S2809 % _S2807;
    uint _S2811 = block_0 / (_S2807 * _S2807);
    uint3  _S2812 = make_uint3 (_S2808, _S2810, _S2811);
    uint3  _S2813 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2812 * make_uint3 (16U) + _S2813 * make_uint3 (8U) + make_uint3 (_S2806 & 7U, (_S2806 >> 3U) & 7U, (_S2806 >> 6U) & 7U);
}

#undef Matrix
