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

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_3, uint j_0, float3  light_point_0, bool * whole_0)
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
        _S279 = (_S274.z) != 0U;
    }
    else
    {
        _S279 = false;
    }
    *whole_0 = _S279;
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

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_0, uint count_1, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, bool competing_0, uint depth_2)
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
            float _S907 = _slang_select(competing_0, density_0,0.0f);
            float3  _S908 = terms_1[i_13] / make_float3 (_S907 + pdf_1);
            terms_1[i_13] = _S908;
            float3  f_3 = f_2 + terms_1[i_13];
            f_2 = f_3;
        }
        uint i_15 = i_13 + 1U;
        i_13 = i_15;
    }
    bool _S909 = (fcptWorldReadsPath());
    bool _S910;
    if(_S909)
    {
        _S910 = !all_1(f_2 == _S886);
    }
    else
    {
        _S910 = false;
    }
    if(_S910)
    {
        FixedArray<float3 , 6>  _S911 = terms_1;
        FixedArray<float, 6>  _S912 = pdfs_2;
        float3  _S913 = skyColor_0(dir_8, &_S911, &_S912, depth_2);
        return _S913;
    }
    return f_2;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, bool competing_1, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S914 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S914, *facets_1, terms_2, pdfs_3);
    float3  _S915 = make_float3 (0.0f);
    uint _S916 = droppedLobes(mask_2, *material_17);
    uint i_16 = 0U;
    float3  f_4 = _S915;
    for(;;)
    {
        if(i_16 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S917 = ((*pdfs_3)[i_16]) > 0.0f;
        if(_S917)
        {
            float3  _S918 = (*terms_2)[i_16] * make_float3 ((*pdfs_3)[i_16]);
            float _S919 = (*pdfs_3)[i_16];
            float _S920 = _slang_select(competing_1, _S919,0.0f);
            float3  _S921 = _S918 / make_float3 (_S920 + pdf_2);
            bool _S922 = ((_S916 >> i_16) & 1U) == 1U;
            float3  _S923 = _slang_select(_S922, _S915,_S921);
            (*terms_2)[i_16] = _S923;
            float3  f_5 = f_4 + (*terms_2)[i_16];
            f_4 = f_5;
        }
        uint i_17 = i_16 + 1U;
        i_16 = i_17;
    }
    return f_4;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float blur_2, uint mask_3, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, bool competing_2, ShadowContext * context_2)
{
    uint2  _S924 = (fcptEnvironmentCdfSize());
    uint2  _S925 = make_uint2 (1U, 0U);
    uint2  _S926 = _S924 - _S925;
    float2  _S927 = drawPair(init_random_state_0, 6U);
    float2  _S928 = drawPair(init_random_state_0, 7U);
    uint _S929 = _S926.x;
    uint _S930 = searchCDF_0(make_uint2 (_S929, 0U), make_uint2 (0U, 1U), _S926.y, _S927.x);
    uint _S931 = searchCDF_0(make_uint2 (0U, _S930), _S925, _S929, _S927.y);
    float2  _S932 = make_float2 ((float)_S926.x, (float)_S926.y);
    float2  _S933 = (make_float2 (float(_S931), float(_S930)) + _S928) / _S932 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S934 = _S933.y;
    float _S935 = (F32_sin((_S934)));
    float _S936 = _S933.x;
    float3  _S937 = skyFrame_0(make_float3 (_S935 * (F32_cos((_S936))), (F32_cos((_S934))), _S935 * (F32_sin((_S936)))));
    float _S938 = environmentPdf_0(_S937);
    bool _S939 = !(_S938 > 0.0f);
    if(_S939)
    {
        float3  _S940 = make_float3 (0.0f);
        return SkySample_x24init_0(_S937, _S940, _S940, init_random_state_0);
    }
    uint _S941 = surface_2->closure_count;
    bool _S942 = (surface_2->closure_count) >= 2U;
    float3  seen_0;
    if(_S942)
    {
        float3  _S943 = closuresSky_0(ray_0->unit_direction, _S937, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S941, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S938, competing_2, context_2->depth + 1U);
        seen_0 = _S943;
    }
    else
    {
        BSDFMaterial _S944 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S945 = _S944;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S946 = skyLobes_0(ray_0->unit_direction, _S937, surface_2, &_S945, eta_2, is_inside_4, facets_2, _S938, mask_3, competing_2, &terms_3, &pdfs_4);
        bool _S947 = (fcptWorldReadsPath());
        bool _S948;
        if(_S947)
        {
            _S948 = !all_1(_S946 == make_float3 (0.0f));
        }
        else
        {
            _S948 = false;
        }
        if(_S948)
        {
            uint _S949 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S950 = terms_3;
            FixedArray<float, 6>  _S951 = pdfs_4;
            float3  _S952 = skyColor_0(_S937, &_S950, &_S951, _S949);
            seen_0 = _S952;
        }
        else
        {
            seen_0 = _S946;
        }
    }
    float3  _S953 = make_float3 (0.0f);
    bool _S954 = all_1(seen_0 == _S953);
    if(_S954)
    {
        return SkySample_x24init_0(_S937, _S953, _S953, init_random_state_0);
    }
    float3  _S955 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S937, context_2, init_random_state_0);
    return SkySample_x24init_0(_S937, _S955, seen_0 * _S955, init_random_state_0);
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
    SampleBSDF _S956 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S957 = _S956.throughput * make_float3 (_S956.pdf);
    float _S958 = light_1->density;
    float _S959 = 1.0f + _S956.pdf * _S956.pdf / (light_1->density * light_1->density);
    bool _S960;
    if(competing_3)
    {
        _S960 = _S958 > 0.0f;
    }
    else
    {
        _S960 = false;
    }
    float _S961 = _slang_select(_S960, _S959,1.0f);
    return _S957 / make_float3 (_S961) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S962 = noiseTexel_0(address_2, variable_2);
    bool _S963 = (variable_2 & 2147483648U) != 0U;
    bool _S964 = _S962 == 4294967295U;
    if(_S964)
    {
        uint _S965 = stream(address_2, variable_2 & 2147483647U);
        Random _S966 = pcg(_S965);
        if(_S963)
        {
            Random _S967 = pcg(_S966.state);
            return Random_x24init_0(address_2, _S967.value);
        }
        return Random_x24init_0(address_2, _S966.value);
    }
    uint _S968 = _slang_select(_S963, 16U,0U);
    float _S969 = noiseValue_0(_S962 >> _S968);
    return Random_x24init_0(address_2, _S969);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S970;
    (&_S970)->dir = dir_10;
    (&_S970)->radiance = radiance_1;
    (&_S970)->density = density_3;
    (&_S970)->random_state = random_state_7;
    return _S970;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_13, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S971 = importance(first_2, p_13, normal_4);
    float _S972 = importance(second_1, p_13, normal_4);
    float2  _S973 = make_float2 (_S971, _S972);
    bool _S974 = _S971 == 0.0f;
    bool _S975;
    if(_S974)
    {
        _S975 = _S972 == 0.0f;
    }
    else
    {
        _S975 = false;
    }
    if(_S975)
    {
        return 2U;
    }
    float _S976 = _S971 + _S972;
    bool _S977 = _S972 > 0.0f;
    if(_S977)
    {
        _S975 = (*pick_0 * _S976) >= _S971;
    }
    else
    {
        _S975 = false;
    }
    uint _S978 = uint(_S975);
    float _S979 = (F32_min(((*pick_0 * _S976 - float(_S978) * _S971) / _slang_vector_get_element(_S973, _S978)), (0.99999994039535522f)));
    *pick_0 = _S979;
    float _S980 = *probability_3 * (_slang_vector_get_element(_S973, _S978) / _S976);
    *probability_3 = _S980;
    return _S978;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S981 = center_1 - p_14;
    float _S982 = radius_1 * radius_1 / dot_0(_S981, _S981);
    float _S983 = u1_0 * _S982 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S982), (0.0f)))))));
    float _S984 = 2.0f * u1_0;
    bool _S985 = _S982 >= 1.0f;
    float _S986 = _slang_select(_S985, _S984,_S983);
    float _S987 = (F32_sqrt(((F32_max((_S986 * (2.0f - _S986)), (0.0f))))));
    float _S988 = 6.28318548202514648f * u2_0;
    float3  _S989 = make_float3 (_S987 * (F32_cos((_S988))), 1.0f - _S986, _S987 * (F32_sin((_S988))));
    float3  _S990 = ((((_S981)) * make_float3(rnorm3df(((_S981)).x, ((_S981)).y, ((_S981)).z))));
    float3  _S991 = tangentToWorld(_S989, _S990);
    return _S991;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S992 = center_2 - ray_1->origin;
    float3  _S993 = ray_1->unit_direction;
    float _S994 = dot_0(_S992, ray_1->unit_direction);
    float3  _S995 = _S992 - make_float3 (_S994) * _S993;
    float _S996 = dot_0(_S995, _S995);
    float _S997 = radius_3 * radius_3;
    bool _S998 = _S996 > _S997;
    if(_S998)
    {
        return 4.294967296e+09f;
    }
    float _S999 = (F32_sqrt((_S997 - _S996)));
    float _S1000 = _S994 - _S999;
    float _S1001 = _S994 + _S999;
    bool _S1002 = _S1000 > 0.0000152587890625f;
    bool _S1003;
    if(_S1002)
    {
        _S1003 = _S1000 < max_len_0;
    }
    else
    {
        _S1003 = false;
    }
    if(_S1003)
    {
        return _S1000;
    }
    bool _S1004 = _S1001 > 0.0000152587890625f;
    if(_S1004)
    {
        _S1003 = _S1001 < max_len_0;
    }
    else
    {
        _S1003 = false;
    }
    if(_S1003)
    {
        return _S1001;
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
    float _S1005 = sign_0(dot_0(- dir_11, n_8));
    float3  _S1006 = emissive_0 * make_float3 ((F32_max((_S1005), (0.0f))));
    bool _S1007 = ((true));
    float3  _S1008 = _slang_select(_S1007, emissive_0,_S1006);
    return _S1008;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S1009 = draw(init_random_state_1, 4U);
    float3  _S1010 = make_float3 (0.0f);
    TreeSample _S1011 = TreeSample_x24init_0(_S1010, _S1010, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S1011;
    float3  _S1012 = _slang_select(sided_0, _S1010,smooth_n_3);
    float3  _S1013 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S1009.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S1014 = (fcptLightNode((n_9)));
        if((_S1014.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S1015 = (fcptLightSecond((n_9)));
        uint _S1016 = n_9 + 1U;
        LightNode _S1017 = (fcptLightBounds((_S1016)));
        LightNode _S1018 = (fcptLightBounds((_S1015)));
        uint _S1019 = pickChild(_S1017, _S1018, origin_4, _S1012, &pick_1, &probability_4);
        bool _S1020 = _S1019 > 1U;
        if(_S1020)
        {
            return sample_0;
        }
        bool _S1021 = _S1019 == 1U;
        uint _S1022 = _slang_select(_S1021, _S1015,_S1016);
        n_9 = _S1022;
    }
    bool _S1023 = n_9 == 0U;
    bool _S1024;
    if(_S1023)
    {
        LightNode _S1025 = (fcptLightBounds((0U)));
        float _S1026 = importance(_S1025, origin_4, _S1012);
        _S1024 = !(_S1026 > 0.0f);
    }
    else
    {
        _S1024 = false;
    }
    if(_S1024)
    {
        return sample_0;
    }
    uint4  _S1027 = (fcptLightNode((n_9)));
    bool _S1028 = (fcptLampsUsed());
    if(_S1028)
    {
        _S1024 = (_S1027.x) == 2U;
    }
    else
    {
        _S1024 = false;
    }
    uint _S1029 = _S1027.w;
    bool _S1030 = (fcptLampsUsed());
    uint _S1031 = _slang_select(_S1030, _S1029,0U);
    float2  _S1032 = make_float2 (0.0f);
    FKHit _S1033 = Hit_x24init_0(_S1032, 4294967295U, 0U, 0U, 0.0f);
    bool _S1034;
    if(_S1024)
    {
        _S1034 = _S1031 == 0U;
    }
    else
    {
        _S1034 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S1034)
    {
        uint _S1035 = _S1027.y;
        FKLight _S1036 = (fcptLight((_S1035)));
        if(sided_0)
        {
            float _S1037 = sign_0(dot_0(geometry_n_2, _S1036.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S1037);
            float3  _S1038 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S1038;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S1013;
            lift_n_0 = smooth_n_3;
        }
        bool _S1039 = (_S1036.variance) == 0.0f;
        if(_S1039)
        {
            float3  _S1040 = _S1036.position - start_4;
            float3  _S1041 = ((((_S1040)) * make_float3(rnorm3df(((_S1040)).x, ((_S1040)).y, ((_S1040)).z))));
            (&sample_0)->dir = _S1041;
            float3  _S1042 = _S1036.color * make_float3 (_S1036.intensity) / make_float3 (dot_0(_S1040, _S1040) * probability_4);
            (&sample_0)->radiance = _S1042;
            shadow_1 = _S1040;
            emitter_0 = _S1033;
            emitter_point_0 = _S1010;
        }
        else
        {
            float2  _S1043 = drawPair(init_random_state_1, 5U);
            float3  _S1044 = sampleSphere(_S1036.position, _S1036.variance, start_4, _S1043.x, _S1043.y);
            (&sample_0)->dir = _S1044;
            float _S1045 = sphereDensity(_S1036.position, _S1036.variance, start_4);
            float _S1046 = probability_4 * _S1045;
            (&sample_0)->density = _S1046;
            float3  _S1047 = pointLightRadiance(_S1036.color, _S1036.intensity, _S1036.variance);
            float3  _S1048 = _S1047 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S1048;
            FKRay _S1049 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S1050 = raySphere_0(_S1036.position, _S1036.variance, &_S1049, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S1050);
            FKHit _S1051 = Hit_x24init_0(_S1032, _S1035, 0U, 1U, 0.0f);
            float3  _S1052 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S1051;
            emitter_point_0 = _S1052;
        }
    }
    else
    {
        bool _S1053 = !_S1024;
        uint triangle_index_3;
        if(_S1053)
        {
            uint _S1054 = (fcptTriangleOffset((_S1027.y)));
            uint _S1055 = _S1054 + _S1027.z;
            triangle_index_3 = _S1055;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S1056 = _S1031 == 3U;
        if(_S1056)
        {
            _S1034 = sided_0;
        }
        else
        {
            _S1034 = false;
        }
        if(_S1034)
        {
            FKLight _S1057 = (fcptLight((_S1027.y)));
            float _S1058 = sign_0(dot_0(geometry_n_2, _S1057.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S1058);
            float3  _S1059 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S1059;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_4 = _S1013;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S1060 = lightShape_0(_S1027, triangle_index_3, _S1031, start_4);
        float2  _S1061 = drawPair(init_random_state_1, 5U);
        float _S1062 = (F32_sqrt((_S1061.x)));
        float _S1063 = _S1061.y;
        float2  _S1064 = make_float2 (_S1062 * (1.0f - _S1063), _S1062 * _S1063);
        bool _S1065 = _S1031 == 1U;
        float2  uv_1;
        if(_S1065)
        {
            float2  _S1066 = make_float2 (2.0f) * _S1061 - make_float2 (1.0f);
            uv_1 = _S1066;
        }
        else
        {
            bool _S1067 = _S1031 >= 2U;
            if(_S1067)
            {
                float _S1068 = 6.28318548202514648f * _S1063;
                float2  _S1069 = make_float2 (_S1062) * make_float2 ((F32_cos((_S1068))), (F32_sin((_S1068))));
                uv_1 = _S1069;
            }
            else
            {
                uv_1 = _S1064;
            }
        }
        float _S1070 = 1.0f - uv_1.x - uv_1.y;
        float _S1071 = 1.0f - _S1062;
        bool _S1072 = _S1031 == 0U;
        float _S1073 = _slang_select(_S1072, _S1071,_S1070);
        float3  _S1074 = mul_0(make_float3 (_S1073, uv_1.x, uv_1.y), _S1060);
        float3  _S1075 = cross_0(_S1060.rows[int(1)] - _S1060.rows[int(0)], _S1060.rows[int(2)] - _S1060.rows[int(0)]);
        if(_S1024)
        {
            _S1034 = !((dot_0(_S1075, _S1074 - origin_4)) > 0.0f);
        }
        else
        {
            _S1034 = false;
        }
        if(_S1034)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1076 = sign_0(dot_0(geometry_n_2, _S1074 - origin_4));
            float3  _S1077 = smooth_n_3 * make_float3 (_S1076);
            float3  _S1078 = _slang_select(_S1056, lift_n_0,_S1077);
            float3  _S1079 = origin_4 + make_float3 (geometry_offset_1) * _S1078;
            start_4 = _S1079;
            lift_n_0 = _S1078;
        }
        else
        {
            bool _S1080 = !((dot_0(smooth_n_3, _S1074 - origin_4)) > 0.0f);
            if(_S1080)
            {
                return sample_0;
            }
        }
        FKHit _S1081 = Hit_x24init_0(uv_1, _S1027.y, triangle_index_3, uint(_S1024), 0.0f);
        float3  _S1082 = _S1074 - start_4;
        float3  _S1083 = ((((_S1082)) * make_float3(rnorm3df(((_S1082)).x, ((_S1082)).y, ((_S1082)).z))));
        (&sample_0)->dir = _S1083;
        float _S1084 = probability_4;
        float _S1085 = _slang_select(_S1065, 8.0f,1.0f);
        bool _S1086 = _S1031 >= 2U;
        float _S1087 = _slang_select(_S1086, 6.28318548202514648f,_S1085);
        float _S1088 = solidAngle(_S1084, _S1075 * make_float3 (_S1087), _S1082);
        (&sample_0)->density = _S1088;
        shadow_1 = _S1082;
        emitter_0 = _S1081;
        emitter_point_0 = _S1074;
    }
    FKHit _S1089 = emitter_0;
    float3  _S1090 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1089);
    bool _S1091 = (emitter_0.instance_index) != 4294967295U;
    if(_S1091)
    {
        bool _S1092 = (fcptShadowFirst());
        bool _S1093 = !_S1092;
        if(_S1093)
        {
            _S1034 = true;
        }
        else
        {
            _S1034 = !all_1(_S1090 == _S1010);
        }
    }
    else
    {
        _S1034 = false;
    }
    if(_S1034)
    {
        FKSurface _S1094 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1094.random_state;
        float3  _S1095 = emitted_0(_S1094.material.emissive, (&sample_0)->dir, _S1094.smooth_n);
        float3  _S1096 = _slang_select(_S1094.skip, _S1010,_S1095);
        float3  _S1097 = _S1096 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1097;
    }
    float _S1098 = (&sample_0)->density;
    if(_S1024)
    {
        _S1024 = (_S1027.z) != 0U;
    }
    else
    {
        _S1024 = false;
    }
    float _S1099 = _slang_select(_S1024, 0.0f,_S1098);
    (&sample_0)->density = _S1099;
    float3  _S1100 = (&sample_0)->radiance * _S1090;
    bool _S1101 = all_1(_S1090 == _S1010);
    float3  _S1102 = _slang_select(_S1101, _S1010,_S1100);
    (&sample_0)->radiance = _S1102;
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
    float _S1103 = 1.0f / (1.0f + b_2 / a_7 * (b_2 / a_7));
    bool _S1104 = b_2 > 0.0f;
    float _S1105 = _slang_select(_S1104, _S1103,1.0f);
    return _S1105;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S1106 = vertex_0->none;
    if(_S1106)
    {
        return 1.0f;
    }
    bool whole_1 = false;
    uint _S1107 = (fcptLightSlot((*hit_1)));
    float _S1108 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1107, light_point_1, &whole_1);
    float _S1109 = powerHeuristic(vertex_0->pdf, _S1108);
    bool _S1110 = whole_1;
    bool _S1111;
    if(_S1110)
    {
        _S1111 = _S1108 > 0.0f;
    }
    else
    {
        _S1111 = false;
    }
    float _S1112 = _slang_select(_S1111, 0.0f,_S1109);
    return _S1112;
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
    bool _S1113 = wavelength_5 > 0.0f;
    if(_S1113)
    {
        float _S1114 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1114);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_1, uint offset_1, uint count_2)
{
    return (e_1 >> offset_1) & ((1U << count_2) - 1U);
}

__device__ float3  safeDivide(float3  a_8, float3  b_3)
{
    float3  _S1115 = a_8 / b_3;
    float3  _S1116 = make_float3 (0.0f);
    bool3  _S1117 = b_3 == _S1116;
    float3  _S1118 = _slang_select(_S1117, _S1116,_S1115);
    return _S1118;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_2, uint count_3)
{
    uint _S1119 = (1U << count_3) - 1U;
    return (e_2 & (~(_S1119 << offset_2))) | ((newbits_0 & _S1119) << offset_2);
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1120 = (counts_0 & 545392672U) >> 5U;
    uint _S1121 = _slang_select(escaped_0, _S1120,0U);
    uint _S1122 = (counts_0 & 3749574623U) - _S1121 - before_0;
    uint _S1123 = extractBits_0(before_0, 24U, 5U);
    uint _S1124 = insertBits_0(_S1122, _S1123, 24U, 5U);
    uint _S1125 = _slang_select(blurs_0, 1U,0U);
    uint _S1126 = insertBits_0(_S1124, _S1125, 31U, 1U);
    return _S1126;
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_3;
    uint _S1127 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1128 = insertBits_0(_S1127, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1128;
    (&candidate_0)->f = f_7;
    uint _S1129 = counts_1 & 8255455U;
    bool _S1130 = end_type_0 == 1U;
    bool _S1131;
    if(_S1130)
    {
        _S1131 = true;
    }
    else
    {
        _S1131 = end_type_0 == 2U;
    }
    if(_S1131)
    {
        _S1131 = true;
    }
    else
    {
        _S1131 = end_type_0 == 3U;
    }
    bool _S1132 = _S1129 == 0U;
    if(_S1132)
    {
        _S1131 = true;
    }
    else
    {
        if(_S1131)
        {
            _S1131 = (_S1129 & 4294700990U) == 0U;
        }
        else
        {
            _S1131 = false;
        }
        if(_S1131)
        {
            _S1131 = (_S1129 & (_S1129 - 1U)) == 0U;
        }
        else
        {
            _S1131 = false;
        }
    }
    uint _S1133 = _slang_select(_S1131, 1U,0U);
    uint _S1134 = insertBits_0(r_3.bounces, _S1133, 30U, 1U);
    (&candidate_0)->bounces = _S1134;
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
    float _S1135 = rgb_to_greyscale(abs_0(f_8));
    return _S1135;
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
    float3  _S1136 = make_float3 (0.0f);
    bool3  _S1137 = isfinite_0(color_4);
    float3  _S1138 = _slang_select(_S1137, color_4,_S1136);
    float _S1139 = (F32_abs((_S1138.x))) + (F32_abs((_S1138.y))) + (F32_abs((_S1138.z)));
    float _S1140 = 3.0f * clamp_2;
    float _S1141 = _S1140 / _S1139;
    bool _S1142 = clamp_2 > 0.0f;
    bool _S1143;
    if(_S1142)
    {
        _S1143 = _S1139 > _S1140;
    }
    else
    {
        _S1143 = false;
    }
    float _S1144 = _slang_select(_S1143, _S1141,1.0f);
    return _S1138 * make_float3 (_S1144);
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1145 = resamplingTarget(weight_1);
    bool _S1146 = _S1145 > 0.0f;
    bool _S1147;
    if(_S1146)
    {
        _S1147 = _S1145 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1147 = false;
    }
    bool _S1148 = !_S1147;
    if(_S1148)
    {
        return;
    }
    uint _S1149 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1150 = _S1149 == 1U;
    float _S1151 = sel_2->clamps.y;
    float _S1152 = sel_2->clamps.x;
    float _S1153 = _slang_select(_S1150, _S1152,_S1151);
    float3  clamped_0 = clampContribution(weight_1, _S1153);
    bool _S1154 = sel_2->sums;
    if(_S1154)
    {
        float3  _S1155 = sel_2->color + clamped_0;
        sel_2->color = _S1155;
        return;
    }
    float _S1156 = sel_2->w_sum + _S1145;
    sel_2->w_sum = _S1156;
    float3  _S1157 = sel_2->color + clamped_0;
    sel_2->color = _S1157;
    Random _S1158 = pcg(sel_2->random_state);
    sel_2->random_state = _S1158.state;
    bool _S1159 = (_S1158.value * sel_2->w_sum) <= _S1145;
    if(_S1159)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_3)
{
    Shift _S1160 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1161 = !nee_vertex_0->none;
    float _S1162 = _slang_select(_S1161, sky_pdf_0,0.0f);
    float3  _S1163 = ray_2->unit_direction;
    float _S1164 = escapeWeight_0(_S1162, ray_2->unit_direction);
    uint _S1165 = prev_0->lobe;
    bool _S1166 = (fcptFlagsEscapes());
    float3  _S1167 = environment_0(_S1163, b_4, (prev_0->lobe) | _slang_select(_S1166, 8U,0U));
    float3  _S1168 = pathColor(throughput_0 * _S1167, spectral_weight_0, wavelength_6);
    if(replay_1)
    {
        bool _S1169 = b_4 == stop_0;
        bool _S1170;
        if(_S1169)
        {
            _S1170 = rc_0 == 3U;
        }
        else
        {
            _S1170 = false;
        }
        if(_S1170)
        {
            return Shift_x24init_0(_S1168 * make_float3 (_S1164) / make_float3 (r_4->jac), density_4 / r_4->jac);
        }
        bool _S1171 = rc_0 == 0U;
        if(_S1171)
        {
            _S1170 = end_type_1 == 3U;
        }
        else
        {
            _S1170 = false;
        }
        if(_S1170)
        {
            _S1170 = b_4 == end_1;
        }
        else
        {
            _S1170 = false;
        }
        if(_S1170)
        {
            _S1170 = !prev_0->rough;
        }
        else
        {
            _S1170 = false;
        }
        if(_S1170)
        {
            return Shift_x24init_0(_S1168 * make_float3 (_S1164), 1.0f);
        }
        return _S1160;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1172 = chain_0->path;
    uint _S1173 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1174 = _S1173 == 1U;
    if(_S1174)
    {
        uint _S1175 = extractBits_0(_S1172, 5U, 5U);
        bool _S1176 = _S1175 == b_4;
        float _S1177 = _slang_select(_S1176, 1.0f,_S1164);
        float3  _S1178 = safeDivide(_S1168 * make_float3 (_S1177), chain_throughput_0);
        (&candidate_2)->radiance = _S1178;
        uint _S1179 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1179;
    }
    else
    {
        bool _S1180 = prev_0->rough;
        if(_S1180)
        {
            uint _S1181 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1182 = insertBits_0(_S1181, 3U, 10U, 2U);
            uint _S1183 = insertBits_0(_S1182, _S1165, 15U, 3U);
            bool _S1184 = prev_0->inside;
            uint _S1185 = _slang_select(_S1184, 1U,0U);
            uint _S1186 = insertBits_0(_S1183, _S1185, 22U, 1U);
            (&candidate_2)->path = _S1186;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1163;
        }
    }
    float3  _S1187 = _S1168 * make_float3 (_S1164);
    Reservoir _S1188 = withEnd(candidate_2, 3U, b_4, _S1187, counts_2);
    offer(sel_3, _S1188, _S1187 * make_float3 (scale_3) / make_float3 (density_4));
    return _S1160;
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
    float3  _S1189 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1189;
    float _S1190 = r_5.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1190;
    float2  _S1191 = sel_4->clamps;
    float2  _S1192 = _S1191 * make_float2 (mis_0);
    sel_4->clamps = _S1192;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    sel_4->clamps = _S1191;
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_2)
{
    Reservoir r_6 = sel_5.r;
    float _S1193 = resamplingTarget((&r_6)->f);
    float _S1194 = sel_5.w_sum / _S1193;
    bool _S1195 = _S1193 > 0.0f;
    float _S1196 = _slang_select(_S1195, _S1194,0.0f);
    (&r_6)->w = _S1196;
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
    uint2  _S1197 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1198 = make_int2 ((int)_S1197.x, (int)_S1197.y);
    float3  _S1199 = make_float3 (0.0f);
    float2  _S1200 = make_float2 (0.0f);
    FKHit _S1201 = Hit_x24init_0(_S1200, 0U, 0U, 0U, 0.0f);
    Domain _S1202 = Domain_x24init_0(_S1199, _S1199, &_S1201, 0.0f, 0.0f, _S1200);
    Domain dom_5 = _S1202;
    bool _S1203 = (fcptCurrentDomain((_S1198), (&dom_5)));
    bool _S1204 = !_S1203;
    if(_S1204)
    {
        Reservoir _S1205 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1198), (_S1205), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1206 = (fcptLoadReservoirTemporal((_S1198)));
    FixedArray<int2 , 3>  partners_0;
    FixedArray<float, 3>  c_n_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S1206.c;
    for(;;)
    {
        uint _S1207 = (fcptRestirNeighbours());
        if(t_7 < _S1207)
        {
        }
        else
        {
            break;
        }
        int2  _S1208 = partner_0(_S1198, t_7);
        partners_0[t_7] = _S1208;
        Domain neighbor_0 = _S1202;
        bool _S1209 = (fcptCurrentDomain((_S1208), (&neighbor_0)));
        if(_S1209)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_5 = count_4 + 1.0f;
            uint4  _S1210 = (fcptReservoirTemporal((_S1208), (0U)));
            float _S1211 = (U32_asfloat((_S1210.w)));
            c_n_0[t_7] = _S1211;
            float c_sum_1 = c_sum_0 + c_n_0[t_7];
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1212 = _S1206.c / (F32_max((count_4), (1.0f)));
    float _S1213 = resamplingTarget(_S1206.f);
    bool _S1214 = count_4 == 0.0f;
    float _S1215 = _slang_select(_S1214, 1.0f,0.0f);
    Selection _S1216 = (Selection{});
    Selection sel_6 = _S1216;
    uint _S1217 = (fcptFrame());
    uint _S1218 = hash(_S1217);
    uint _S1219 = global_invocation_id_0.x;
    uint2  _S1220 = (fcptRenderSize());
    uint _S1221 = stream(_S1218, _S1219 + _S1220.x * global_invocation_id_0.y);
    uint _S1222 = stream(_S1221, 195U);
    (&sel_6)->random_state = _S1222;
    float _S1223 = (fcptClampDirect());
    float _S1224 = (fcptClampIndirect());
    float2  _S1225 = make_float2 (_S1223, _S1224);
    (&sel_6)->clamps = _S1225;
    t_7 = 0U;
    float canonical_mis_0 = _S1215;
    for(;;)
    {
        uint _S1226 = (fcptRestirNeighbours());
        if(t_7 < _S1226)
        {
        }
        else
        {
            break;
        }
        int2  _S1227 = partners_0[t_7];
        bool _S1228 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1228)
        {
            float _S1229 = (c_n_0[t_7] + _S1212) / c_sum_0;
            bool _S1230 = _S1213 > 0.0f;
            float canonical_mis_1;
            if(_S1230)
            {
                uint4  _S1231 = (fcptShiftData((_S1198), (t_7)));
                float4  _S1232 = asfloat_0(_S1231);
                float _S1233 = _S1229 * _S1212 * _S1213;
                float _S1234 = _S1212 * _S1213;
                float _S1235 = resamplingTarget(float3 {_S1232.x, _S1232.y, _S1232.z});
                float canonical_mis_2 = canonical_mis_0 + _S1233 / (_S1234 + c_n_0[t_7] * _S1235);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            uint4  _S1236 = (fcptShiftData((_S1227), (t_7)));
            float4  _S1237 = asfloat_0(_S1236);
            float3  _S1238 = float3 {_S1237.x, _S1237.y, _S1237.z};
            bool _S1239 = any_1(_S1238 != _S1199);
            bool _S1240;
            if(_S1239)
            {
                _S1240 = (c_n_0[t_7]) > 0.0f;
            }
            else
            {
                _S1240 = false;
            }
            if(_S1240)
            {
                Reservoir _S1241 = (fcptLoadReservoirTemporal((_S1227)));
                float _S1242 = resamplingTarget(_S1241.f);
                Shift _S1243 = Shift_x24init_0(_S1238, _S1237.w);
                float _S1244 = _S1229 * c_n_0[t_7] * _S1242;
                float _S1245 = c_n_0[t_7] * _S1242;
                float _S1246 = resamplingTarget(_S1238);
                offerShifted(&sel_6, _S1241, _S1243, _S1244 / (_S1245 + _S1212 * _S1246));
            }
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1206, Shift_x24init_0(_S1206.f, 1.0f), canonical_mis_0);
    Reservoir _S1247 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1198), (_S1247), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1198), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1198), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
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
    uint _S1248 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1249 = _S1248 != 4294967295U;
    if(_S1249)
    {
        uint2  _S1250 = make_uint2 (_S1248, _S1248 >> 14U) & make_uint2 (16383U);
        int2  _S1251 = make_int2 ((int)_S1250.x, (int)_S1250.y);
        ShiftJob _S1252 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1252;
        Shift _S1253 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1254 = _S1248 >> 28U;
        bool _S1255 = spatialJob_0(_S1251, _S1254, &shift_job_0, true);
        Shift shifted_1;
        if(_S1255)
        {
            Domain _S1256 = (&shift_job_0)->dom;
            Reservoir _S1257 = (&shift_job_0)->r;
            Shift _S1258 = passShift_0(&_S1256, &_S1257);
            shifted_1 = _S1258;
        }
        else
        {
            shifted_1 = _S1253;
        }
        fcptStoreShiftData((_S1251), (_S1254), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1259 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1260 = _S1259 != 4294967295U;
    if(_S1260)
    {
        uint2  _S1261 = make_uint2 (_S1259, _S1259 >> 14U) & make_uint2 (16383U);
        int2  _S1262 = make_int2 ((int)_S1261.x, (int)_S1261.y);
        int2  _S1263 = storedNeighbor_0(_S1262);
        uint _S1264 = _S1259 >> 28U;
        Shift _S1265 = temporalShiftAt_0(_S1262, _S1263, _S1264);
        fcptStoreTemporalShift((_S1262), (_S1264), (make_uint4 (asuint_1(_S1265.f).x, asuint_1(_S1265.f).y, asuint_1(_S1265.f).z, (F32_asuint((_S1265.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_9, float b_5, float t_10)
{
    return a_9 + (b_5 - a_9) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1266 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1267 = make_int2 ((int)_S1266.x, (int)_S1266.y);
    float3  _S1268 = make_float3 (0.0f);
    float2  _S1269 = make_float2 (0.0f);
    FKHit _S1270 = Hit_x24init_0(_S1269, 0U, 0U, 0U, 0.0f);
    Domain _S1271 = Domain_x24init_0(_S1268, _S1268, &_S1270, 0.0f, 0.0f, _S1269);
    Domain dom_6 = _S1271;
    bool _S1272 = (fcptCurrentDomain((_S1267), (&dom_6)));
    bool _S1273 = !_S1272;
    if(_S1273)
    {
        Reservoir _S1274 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1267), (_S1274), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1275 = (fcptLoadReservoirInitial((_S1267)));
    bool _S1276 = (fcptTemporalQueued());
    bool _S1277 = (fcptSceneUnchanged());
    bool _S1278;
    if(_S1277)
    {
        _S1278 = true;
    }
    else
    {
        _S1278 = !_S1276;
    }
    int2  q_3;
    if(_S1278)
    {
        int2  _S1279 = sampleNeighbor_0(_S1267, _S1275.seed);
        q_3 = _S1279;
    }
    else
    {
        int2  _S1280 = storedNeighbor_0(_S1267);
        q_3 = _S1280;
    }
    bool _S1281 = (q_3.x) >= int(0);
    Reservoir r_7;
    if(_S1281)
    {
        Reservoir _S1282 = (fcptLoadReservoirPrevious((q_3)));
        float _S1283 = (F32_min((_S1282.c), (20.0f)));
        uint _S1284 = (fcptRestirDecorrelation());
        bool _S1285 = _S1284 == 1U;
        float c_t_0;
        if(_S1285)
        {
            uint4  _S1286 = (fcptDuplication((q_3)));
            float _S1287 = (U32_asfloat((_S1286.x)));
            float _S1288 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1287), (0.10000000149011612f))));
            float _S1289 = (F32_min((_S1282.c), (_S1288)));
            c_t_0 = _S1289;
        }
        else
        {
            c_t_0 = _S1283;
        }
        bool _S1290 = (fcptSceneUnchanged());
        float4  _S1291 = make_float4 (_S1282.f.x, _S1282.f.y, _S1282.f.z, 1.0f);
        bool _S1292 = !_S1290;
        if(_S1292)
        {
            _S1278 = _S1276;
        }
        else
        {
            _S1278 = false;
        }
        float4  to_current_0;
        if(_S1278)
        {
            uint4  _S1293 = (fcptTemporalShift((_S1267), (0U)));
            float4  _S1294 = asfloat_0(_S1293);
            to_current_0 = _S1294;
        }
        else
        {
            if(_S1292)
            {
                _S1278 = !_S1276;
            }
            else
            {
                _S1278 = false;
            }
            if(_S1278)
            {
                Shift _S1295 = temporalShiftAt_0(_S1267, q_3, 0U);
                float4  _S1296 = make_float4 (_S1295.f.x, _S1295.f.y, _S1295.f.z, _S1295.jac);
                to_current_0 = _S1296;
            }
            else
            {
                to_current_0 = _S1291;
            }
        }
        Domain own_1 = _S1271;
        if(_S1290)
        {
            _S1278 = true;
        }
        else
        {
            bool _S1297 = (fcptPreviousScenes());
            bool _S1298 = !_S1297;
            if(_S1298)
            {
                _S1278 = (_S1275.w) > 0.0f;
            }
            else
            {
                _S1278 = false;
            }
            if(_S1278)
            {
                bool _S1299 = (fcptStoredDomainInitial((_S1267), (_S1275.seed), (&own_1)));
                _S1278 = _S1299;
            }
            else
            {
                _S1278 = false;
            }
            if(_S1278)
            {
                Domain _S1300 = (fcptPreviousDomain((q_3), (_S1275.seed)));
                Domain _S1301 = _S1300;
                Domain _S1302 = own_1;
                bool _S1303 = sameDomain_0(&_S1301, &_S1302);
                _S1278 = _S1303;
            }
            else
            {
                _S1278 = false;
            }
        }
        float4  _S1304 = make_float4 (_S1275.f.x, _S1275.f.y, _S1275.f.z, 1.0f);
        bool _S1305 = !_S1278;
        if(_S1305)
        {
            _S1278 = _S1276;
        }
        else
        {
            _S1278 = false;
        }
        float4  to_previous_0;
        if(_S1278)
        {
            uint4  _S1306 = (fcptTemporalShift((_S1267), (1U)));
            float4  _S1307 = asfloat_0(_S1306);
            to_previous_0 = _S1307;
        }
        else
        {
            if(_S1305)
            {
                _S1278 = !_S1276;
            }
            else
            {
                _S1278 = false;
            }
            if(_S1278)
            {
                Shift _S1308 = temporalShiftAt_0(_S1267, q_3, 1U);
                float4  _S1309 = make_float4 (_S1308.f.x, _S1308.f.y, _S1308.f.z, _S1308.jac);
                to_previous_0 = _S1309;
            }
            else
            {
                to_previous_0 = _S1304;
            }
        }
        float _S1310 = resamplingTarget(_S1275.f);
        float _S1311 = resamplingTarget(_S1282.f);
        Selection _S1312 = (Selection{});
        Selection sel_7 = _S1312;
        uint _S1313 = (fcptFrame());
        uint _S1314 = hash(_S1313);
        uint _S1315 = global_invocation_id_1.x;
        uint2  _S1316 = (fcptRenderSize());
        uint _S1317 = stream(_S1314, _S1315 + _S1316.x * global_invocation_id_1.y);
        uint _S1318 = stream(_S1317, 194U);
        (&sel_7)->random_state = _S1318;
        float _S1319 = _S1275.c * _S1310;
        float4  _S1320 = to_previous_0;
        float _S1321 = resamplingTarget(float3 {_S1320.x, _S1320.y, _S1320.z});
        float _S1322 = _S1319 / (_S1319 + c_t_0 * _S1321);
        float _S1323 = c_t_0 * _S1311;
        float4  _S1324 = to_current_0;
        float3  _S1325 = float3 {_S1324.x, _S1324.y, _S1324.z};
        float _S1326 = resamplingTarget(_S1325);
        float _S1327 = _S1323 / (_S1323 + _S1275.c * _S1326);
        float2  _S1328 = make_float2 (_S1322, _S1327);
        offerShifted(&sel_7, _S1275, Shift_x24init_0(_S1275.f, 1.0f), _S1322);
        offerShifted(&sel_7, _S1282, Shift_x24init_0(_S1325, to_current_0.w), _S1327);
        Reservoir _S1329 = finalize(sel_7, _S1275.c + c_t_0);
        r_7 = _S1329;
    }
    else
    {
        r_7 = _S1275;
    }
    fcptStoreReservoirTemporal((_S1267), (r_7), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_15, uint k_4)
{
    uint _S1330 = ((p_15.x) >> 11U) | (((p_15.y) >> 11U) << 4U);
    uint _S1331 = 8192U + (k_4 >> 10U) + (_S1330 << 20U);
    uint _S1332 = (fkBlueNoiseSize());
    uint2  _S1333 = noiseOffset(_S1331, _S1332);
    uint2  _S1334 = (p_15 + _S1333) & make_uint2 (2047U);
    return ((_S1334.x) | ((_S1334.y) << 11U)) | ((k_4 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_10)
{
    uint _S1335 = stream(pixel_0, 512U);
    return (_S1335 + n_10 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1336 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1337 = make_int2 ((int)_S1336.x, (int)_S1336.y);
    float3  _S1338 = make_float3 (0.0f);
    float2  _S1339 = make_float2 (0.0f);
    FKHit _S1340 = Hit_x24init_0(_S1339, 0U, 0U, 0U, 0.0f);
    Domain _S1341 = Domain_x24init_0(_S1338, _S1338, &_S1340, 0.0f, 0.0f, _S1339);
    Domain dom_7 = _S1341;
    bool _S1342 = (fcptCurrentDomain((_S1337), (&dom_7)));
    bool _S1343 = !_S1342;
    if(_S1343)
    {
        Reservoir _S1344 = (Reservoir{});
        fcptStoreReservoirInitial((_S1337), (_S1344), ((&dom_7)->hit));
        return;
    }
    uint _S1345 = global_invocation_id_2.x;
    uint2  _S1346 = (fcptRenderSize());
    uint _S1347 = _S1345 + _S1346.x * global_invocation_id_2.y;
    uint _S1348 = (fcptFrame());
    uint _S1349 = hash(_S1348);
    uint _S1350 = stream(_S1349, _S1347);
    Selection _S1351 = (Selection{});
    Selection initial_0 = _S1351;
    uint _S1352 = stream(_S1350, 193U);
    (&initial_0)->random_state = _S1352;
    bool _S1353 = (fcptRestirUsed());
    bool _S1354 = !_S1353;
    (&initial_0)->sums = _S1354;
    float _S1355 = (fcptClampDirect());
    float _S1356 = (fcptClampIndirect());
    float2  _S1357 = make_float2 (_S1355, _S1356);
    uint _S1358 = (fcptSamples());
    float2  _S1359 = _S1357 / make_float2 (float(_S1358));
    (&initial_0)->clamps = _S1359;
    uint _S1360 = stream(_S1350, 0U);
    (&(&initial_0)->r)->seed = _S1360;
    FKHit _S1361 = (&dom_7)->hit;
    uint _S1362 = (fcptSamples());
    float _S1363 = 1.0f / float(_S1362);
    FKHit hit_2 = _S1361;
    uint i_24 = 0U;
    float3  seen_1 = _S1338;
    for(;;)
    {
        uint _S1364 = (fcptSamples());
        if(i_24 < _S1364)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1365 = (Reservoir{});
        Reservoir r_8 = _S1365;
        uint _S1366 = (fcptFrame());
        uint _S1367 = (fcptSamples());
        uint _S1368 = _S1366 * _S1367 + i_24;
        uint _S1369 = noiseOrigin(_S1336, _S1368);
        (&r_8)->seed = _S1369;
        uint _S1370 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1371 = wavelengthStratum(_S1347, _S1368);
        uint _S1372 = insertBits_0(_S1370, _S1371, 25U, 7U);
        (&r_8)->path = _S1372;
        Domain path_0 = dom_7;
        bool _S1373 = seedDomain_0(_S1337, (&r_8)->seed, &path_0);
        bool _S1374 = !_S1373;
        if(_S1374)
        {
            float3  _S1375 = (fcptMissed((_S1337), (path_0), (_S1363)));
            float3  seen_2 = seen_1 + _S1375;
            seen_1 = seen_2;
            uint i_25 = i_24 + 1U;
            i_24 = i_25;
            continue;
        }
        Domain _S1376 = path_0;
        Reservoir _S1377 = r_8;
        Shift _S1378 = passWalk_0(&_S1376, &_S1377, false, _S1363, &initial_0);
        bool _S1379 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
        FKHit hit_3;
        if(_S1379)
        {
            FKHit _S1380 = (&path_0)->hit;
            hit_3 = _S1380;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_25 = i_24 + 1U;
        i_24 = i_25;
    }
    uint _S1381 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1381));
    float3  _S1382 = seen_3 + (&initial_0)->color;
    bool _S1383 = (&initial_0)->sums;
    float3  _S1384 = _slang_select(_S1383, _S1382,seen_3);
    fcptAddColor((_S1337), (make_float4 (_S1384.x, _S1384.y, _S1384.z, 1.0f)));
    Reservoir _S1385 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1337), (_S1385), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_5)
{
    NEEVertex _S1386;
    (&_S1386)->none = none_0;
    (&_S1386)->pdf = pdf_3;
    (&_S1386)->origin = origin_5;
    (&_S1386)->smooth_n = smooth_n_4;
    (&_S1386)->start = start_5;
    return _S1386;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1387;
    (&_S1387)->rough = rough_1;
    (&_S1387)->lobe = lobe_1;
    (&_S1387)->pdf = pdf_4;
    (&_S1387)->cos = cos_0;
    (&_S1387)->inside = inside_0;
    return _S1387;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1388 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1389 = 64U + bounce_0 * 17U;
    uint _S1390 = (fkBlueNoiseSize());
    uint2  _S1391 = noiseOffset(_S1389, _S1390);
    uint2  _S1392 = (_S1388 + _S1391) & make_uint2 (2047U);
    return ((_S1392.x) | ((_S1392.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1393 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1394 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1395 = _S1394 / make_float3 (_S1393.x + _S1393.y + _S1393.z);
    float3  _S1396 = scatter_0 * _S1394 / make_float3 (dot_0(scatter_0, _S1393));
    float3  _S1397 = _slang_select(scatters_0, _S1396,_S1395);
    return _S1397;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1398 = b_6 > 0U;
    uint _S1399 = _slang_select(_S1398, prev_lobe_0,3U);
    return _S1399;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1400;
    (&_S1400)->extinction_behind = extinction_behind_0;
    (&_S1400)->extinction_front = extinction_front_0;
    (&_S1400)->fillings = fillings_0;
    (&_S1400)->side = side_1;
    (&_S1400)->depth = depth_3;
    (&_S1400)->lobe = lobe_2;
    (&_S1400)->surface = surface_4;
    (&_S1400)->length = length_2;
    (&_S1400)->width = width_1;
    (&_S1400)->own = *own_2;
    (&_S1400)->fiber = fiber_0;
    return _S1400;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1401 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1401)
    {
        return 0.07957746833562851f;
    }
    float _S1402 = g_0 * g_0;
    float _S1403 = 1.0f + _S1402 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1402) * 0.25f * 0.31830987334251404f / (_S1403 * (F32_sqrt((_S1403))));
}

__device__ bool blurs(float filter_0, float min_pdf_0)
{
    bool _S1404 = filter_0 < 4.294967296e+09f;
    bool _S1405;
    if(_S1404)
    {
        _S1405 = (filter_0 * min_pdf_0) < 1.0f;
    }
    else
    {
        _S1405 = false;
    }
    return _S1405;
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1406 = drawPair(random_state_8, 11U);
    float _S1407 = 1.0f - 2.0f * _S1406.x;
    float _S1408 = (F32_sqrt(((F32_max((1.0f - _S1407 * _S1407), (0.0f))))));
    float _S1409 = 6.28318548202514648f * _S1406.y;
    return make_float3 (_S1408 * (F32_cos((_S1409))), _S1408 * (F32_sin((_S1409))), _S1407);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1410 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1410)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1411 = isotropic_0(random_state_9);
        return _S1411;
    }
    float2  _S1412 = drawPair(random_state_9, 11U);
    float _S1413 = g_1 * g_1;
    float _S1414 = 2.0f * g_1;
    float _S1415 = (1.0f - _S1413) / (1.0f - g_1 + _S1414 * _S1412.x);
    float _S1416 = clamp_0((1.0f + _S1413 - _S1415 * _S1415) / _S1414, -1.0f, 1.0f);
    float _S1417 = (F32_sqrt(((F32_max((1.0f - _S1416 * _S1416), (0.0f))))));
    float _S1418 = 6.28318548202514648f * _S1412.y;
    float _S1419 = phaseHG_0(g_1, _S1416);
    *pdf_5 = _S1419;
    float3  _S1420 = tangentToWorld(make_float3 (_S1417 * (F32_cos((_S1418))), _S1416, _S1417 * (F32_sin((_S1418)))), dir_12);
    float3  _S1421 = ((((_S1420)) * make_float3(rnorm3df(((_S1420)).x, ((_S1420)).y, ((_S1420)).z))));
    return _S1421;
}

__device__ uint counted(uint counts_4, uint kind_0)
{
    uint _S1422 = 1U << kind_0;
    uint _S1423 = extractBits_0(counts_4, kind_0, 5U);
    bool _S1424 = _S1423 < 31U;
    uint _S1425 = _slang_select(_S1424, _S1422,0U);
    return counts_4 + _S1425;
}

__device__ uint taken(uint counts_5, uint kind_1)
{
    uint _S1426 = counted(counts_5 & 3749574623U, kind_1);
    return _S1426 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1427;
    (&_S1427)->albedo = albedo_1;
    (&_S1427)->emissive = emissive_1;
    (&_S1427)->roughness = roughness_0;
    (&_S1427)->metallic = metallic_0;
    (&_S1427)->transmission = transmission_0;
    (&_S1427)->ior = ior_1;
    (&_S1427)->absorption = absorption_0;
    (&_S1427)->specular_tint = specular_tint_0;
    (&_S1427)->specular_level = specular_level_0;
    (&_S1427)->translucent = translucent_0;
    (&_S1427)->sheen = sheen_2;
    (&_S1427)->sheen_roughness = sheen_roughness_0;
    (&_S1427)->anisotropy = anisotropy_0;
    (&_S1427)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1427)->tangent = tangent_2;
    (&_S1427)->velvet = velvet_0;
    (&_S1427)->toon = toon_2;
    (&_S1427)->dispersion = dispersion_0;
    (&_S1427)->coat = coat_3;
    (&_S1427)->coat_roughness = coat_roughness_0;
    (&_S1427)->coat_ior = coat_ior_0;
    (&_S1427)->coat_tint = coat_tint_0;
    (&_S1427)->coat_normal = coat_normal_0;
    return _S1427;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1428;
    (&_S1428)->scatter = scatter_1;
    (&_S1428)->extinction = extinction_1;
    (&_S1428)->g = g_2;
    return _S1428;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1429;
    (&_S1429)->smooth_n = smooth_n_5;
    (&_S1429)->geometry_n = geometry_n_3;
    (&_S1429)->geometry_offset = geometry_offset_2;
    (&_S1429)->material = *material_18;
    (&_S1429)->skip = skip_0;
    (&_S1429)->random_state = random_state_10;
    (&_S1429)->coverage = coverage_0;
    (&_S1429)->encloses = encloses_0;
    (&_S1429)->volume = *volume_0;
    (&_S1429)->fills = fills_0;
    (&_S1429)->hair = hair_0;
    (&_S1429)->closure_offset = closure_offset_0;
    (&_S1429)->closure_count = closure_count_0;
    return _S1429;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1430 = surface_5->coverage;
    bool _S1431 = u_1 < _S1430;
    if(_S1431)
    {
        return *surface_5;
    }
    float3  _S1432 = make_float3 (0.0f);
    float3  _S1433 = make_float3 (1.0f);
    BSDFMaterial _S1434 = Material_x24init_0(_S1432, _S1432, 0.0f, 0.0f, 0.0f, 0.0f, _S1432, _S1433, 1.0f, _S1432, _S1432, 0.5f, 0.0f, 0.0f, _S1432, 0.0f, _S1432, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1433, _S1432);
    BSDFMaterial material_19 = _S1434;
    (&material_19)->albedo = _S1433;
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
    bool _S1435 = transmission_1 > 0.0f;
    bool _S1436;
    if(_S1435)
    {
        _S1436 = true;
    }
    else
    {
        _S1436 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1437 = _slang_select(_S1436, 1.0f,-1.0f);
    return _S1437;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_11)
{
    return (dot_0(dir_13, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1438 = surface_6->geometry_n;
    float _S1439 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1440 = surface_6->smooth_n * make_float3 (_S1439);
    (&faced_0)->smooth_n = _S1440;
    float3  _S1441 = _S1438 * make_float3 (_S1439);
    (&faced_0)->geometry_n = _S1441;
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
    float3  _S1442 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1442));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1443 = (material_20.dispersion) > 0.0f;
    bool _S1444;
    if(_S1443)
    {
        _S1444 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1444 = false;
    }
    return _S1444;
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
        uint _S1445 = (low_1 + high_1 + 1U) / 2U;
        bool _S1446 = (WAVELENGTH_CDF_0[_S1445]) <= u_2;
        if(_S1446)
        {
            low_1 = _S1445;
        }
        else
        {
            uint _S1447 = _S1445 - 1U;
            high_1 = _S1447;
        }
    }
    uint _S1448 = low_1;
    float _S1449 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1448]) / _S1449), _S1449 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1450 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1451 = (U32_min((uint(_S1450)), (79U)));
    uint _S1452 = 3U * _S1451;
    float3  _S1453 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1452], WAVELENGTH_WEIGHTS_0[_S1452 + 1U], WAVELENGTH_WEIGHTS_0[_S1452 + 2U]);
    float3  _S1454 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1452 + 3U], WAVELENGTH_WEIGHTS_0[_S1452 + 4U], WAVELENGTH_WEIGHTS_0[_S1452 + 5U]);
    return _S1453 + (_S1454 - _S1453) * make_float3 (_S1450 - float(_S1451));
}

__device__ float blurOf(float filter_1, float min_pdf_1)
{
    float _S1455 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_1))) * 0.5f)));
    bool _S1456 = blurs(filter_1, min_pdf_1);
    float _S1457 = _slang_select(_S1456, _S1455,0.0f);
    return _S1457;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1458 = rgb_to_greyscale(material_21->translucent);
    return _S1458 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1459 = !(dispersion_1 > 0.0f);
    if(_S1459)
    {
        return ior_2;
    }
    float _S1460 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1460 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1461 = n_dot_v_0 < 0.0f;
    float _S1462 = _slang_select(_S1461, material_22.ior,1.0f);
    float _S1463 = _slang_select(_S1461, 1.0f,material_22.ior);
    return make_float2 (_S1462, _S1463);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1464 = wavelength_9 > 0.0f;
    if(_S1464)
    {
        float _S1465 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1465;
    }
    float2  _S1466 = vertexEta(refractive_0, n_dot_v_1);
    return _S1466;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1467 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1468 = mix_0(make_float3 (_S1467), material_24.albedo, material_24.metallic);
    float _S1469 = rgb_to_greyscale(_S1468);
    float _S1470 = (F32_max(((1.0f - _S1469) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1471 = _S1470 > 0.03999999910593033f;
    bool _S1472;
    if(_S1471)
    {
        _S1472 = true;
    }
    else
    {
        _S1472 = (material_24.roughness) > 0.10000000149011612f;
    }
    return _S1472;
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
            BSDFMaterial _S1473 = (fkClosureMaterial((offset_3), (k_5)));
            BSDFMaterial _S1474 = pathMaterial(_S1473, wavelength_10);
            BSDFMaterial _S1475 = blurred(_S1474, blur_3);
            bool _S1476 = neeDecision(_S1475, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1476;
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
    MediumSides _S1477;
    (&_S1477)->behind = *behind_1;
    (&_S1477)->front = *front_0;
    (&_S1477)->fillings = fillings_1;
    (&_S1477)->face = face_1;
    return _S1477;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1478 = surface_7->geometry_n;
    MediumSides _S1479 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1479;
    bool _S1480 = surface_7->encloses;
    if(_S1480)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1481 = (dot_0(dir_15, _S1478)) > 0.0f;
        if(_S1481)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1482 = surface_8->geometry_n;
    ShadowContext _S1483 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1484 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1484)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1485 = - _S1482;
        float3  _S1486 = _slang_select(turned_0, _S1485,_S1482);
        (&faced_1)->geometry_n = _S1486;
        FKMedium _S1487 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1488 = faced_1;
        FKMedium _S1489 = _S1487;
        MediumSides _S1490 = mediumSides_0(&_S1488, &_S1489, filling_1, dir_16, outside_1);
        ShadowContext _S1491 = ShadowContext_x24init_0(_S1490.behind.extinction, _S1490.front.extinction, _S1490.fillings, _S1482, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1492 = _S1490.fillings;
            ShadowContext _S1493 = ShadowContext_x24init_0(_S1490.front.extinction, _S1490.behind.extinction, uint2 {_S1492.y, _S1492.x}, _S1482, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1493;
        }
        else
        {
            context_4 = _S1491;
        }
    }
    else
    {
        context_4 = _S1483;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_12, uint offset_4, uint count_7, float wavelength_11, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1494;
    uint i_28;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1495 = make_float3 (0.0f);
        _S1494 = _S1495;
        FixedArray<float3 , 6>  _S1496 = { { _S1495, _S1495, _S1495, _S1495, _S1495, _S1495 } };
        terms_4[int(0)] = _S1495;
        terms_4[int(1)] = _S1495;
        terms_4[int(2)] = _S1495;
        terms_4[int(3)] = _S1495;
        terms_4[int(4)] = _S1495;
        terms_4[int(5)] = _S1495;
        FixedArray<float, 6>  _S1497 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1498 = (fkClosureWeight((offset_4), (k_7)));
            float total_3 = total_2 + _S1498;
            uint k_8 = k_7 + 1U;
            k_7 = k_8;
            total_2 = total_3;
        }
        bool _S1499 = !(total_2 > 0.0f);
        if(_S1499)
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
            BSDFMaterial _S1500 = (fkClosureMaterial((offset_4), (k_7)));
            BSDFMaterial _S1501 = pathMaterial(_S1500, wavelength_11);
            BSDFMaterial _S1502 = blurred(_S1501, blur_4);
            Facets _S1503 = drawFacets(in_dir_8, n_12, _S1502, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_12, _S1502, eta_i_8, eta_o_7, refracted_6, _S1503, &throughputs_2, &lp_1);
            float _S1504 = (fkClosureWeight((offset_4), (k_7)));
            uint _S1505 = droppedLobes(mask_4, _S1502);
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
                bool _S1506 = (lp_1[i_28]) > 0.0f;
                if(_S1506)
                {
                    float3  _S1507 = make_float3 (_S1504) * throughputs_2[i_28] * make_float3 (lp_1[i_28]);
                    bool _S1508 = ((_S1505 >> i_28) & 1U) == 1U;
                    float3  _S1509 = _slang_select(_S1508, _S1495,_S1507);
                    float3  _S1510 = terms_4[i_28] + _S1509;
                    terms_4[i_28] = _S1510;
                    float _S1511 = _S1504 / total_2 * lp_1[i_28];
                    float _S1512 = pdfs_5[i_28] + _S1511;
                    pdfs_5[i_28] = _S1512;
                    float _S1513 = *density_6 + _S1511;
                    *density_6 = _S1513;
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
    float3  f_9 = _S1494;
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

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float blur_5, uint mask_5, float2  eta_3, bool competing_4)
{
    float3  _S1514 = light_2->dir;
    bool _S1515 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1516 = closuresBSDF(in_dir_9, _S1514, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, blur_5, mask_5, eta_3.x, eta_3.y, _S1515, surface_9->random_state, &density_7);
    bool _S1517;
    if(competing_4)
    {
        _S1517 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1517 = false;
    }
    float3  _S1518 = _S1516 * light_2->radiance;
    float _S1519 = light_2->density * light_2->density;
    float _S1520 = _S1519 / (_S1519 + density_7 * density_7);
    float _S1521 = _slang_select(_S1517, _S1520,1.0f);
    return _S1518 * make_float3 (_S1521);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_5, Facets * facets_3, uint mask_6)
{
    float3  _S1522 = light_3->dir;
    bool _S1523 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1522, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1523, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1524;
    if(competing_5)
    {
        _S1524 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1524 = false;
    }
    float3  _S1525 = make_float3 (0.0f);
    uint _S1526 = droppedLobes(mask_6, *material_25);
    uint i_31 = 0U;
    float3  f_11 = _S1525;
    for(;;)
    {
        if(i_31 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1527 = (pdfs_6[i_31]) > 0.0f;
        bool _S1528;
        if(_S1527)
        {
            _S1528 = ((_S1526 >> i_31) & 1U) == 0U;
        }
        else
        {
            _S1528 = false;
        }
        if(_S1528)
        {
            float3  f_12;
            if(_S1524)
            {
                float _S1529 = light_3->density;
                float _S1530 = pdfs_6[i_31] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_31] * make_float3 (pdfs_6[i_31]) / make_float3 (_S1529 * (1.0f + _S1530 * _S1530));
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
    float3  _S1531 = f_11 * light_3->radiance;
    float3  _S1532 = _S1531 * make_float3 (light_3->density);
    float3  _S1533 = _slang_select(_S1524, _S1532,_S1531);
    return _S1533;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1534;
    (&_S1534)->unit_direction = unit_direction_1;
    (&_S1534)->throughput = throughput_2;
    (&_S1534)->random_state = random_state_12;
    (&_S1534)->refracted = refracted_7;
    (&_S1534)->lobe = lobe_4;
    (&_S1534)->pdf = pdf_6;
    return _S1534;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1535;
    (&_S1535)->material_26 = *material_27;
    (&_S1535)->facets_4 = *facets_5;
    (&_S1535)->total_4 = total_5;
    return _S1535;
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
        float _S1536 = (fkClosureWeight((offset_5), (k_10)));
        float total_7 = total_6 + _S1536;
        uint k_11 = k_10 + 1U;
        k_10 = k_11;
        total_6 = total_7;
    }
    float3  _S1537 = make_float3 (0.0f);
    float3  _S1538 = make_float3 (1.0f);
    Facets _S1539 = Facets_x24init_0(_S1537, _S1537);
    BSDFMaterial _S1540 = Material_x24init_0(_S1537, _S1537, 0.0f, 0.0f, 0.0f, 0.0f, _S1537, _S1538, 1.0f, _S1537, _S1537, 0.5f, 0.0f, 0.0f, _S1537, 0.0f, _S1537, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1538, _S1537);
    Facets _S1541 = _S1539;
    ClosurePick_0 _S1542 = ClosurePick_x24init_0(&_S1540, &_S1541, 0.0f);
    ClosurePick_0 picked_0 = _S1542;
    (&picked_0)->total_4 = total_6;
    bool _S1543 = !(total_6 > 0.0f);
    if(_S1543)
    {
        return picked_0;
    }
    Random _S1544 = draw(random_state_13, 2147483650U);
    float _S1545 = _S1544.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1545;
    for(;;)
    {
        uint _S1546 = pick_2 + 1U;
        if(_S1546 < count_8)
        {
        }
        else
        {
            break;
        }
        float _S1547 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1548 = !(u_3 >= _S1547);
        if(_S1548)
        {
            break;
        }
        float u_4 = u_3 - _S1547;
        pick_2 = _S1546;
        u_3 = u_4;
    }
    BSDFMaterial _S1549 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1550 = pathMaterial(_S1549, wavelength_13);
    BSDFMaterial _S1551 = blurred(_S1550, blur_6);
    (&picked_0)->material_26 = _S1551;
    Facets _S1552 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1552;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_14, uint random_state_14)
{
    float2  _S1553 = drawPair(random_state_14, 3U);
    float _S1554 = _S1553.x;
    float _S1555 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1554 * _S1554))))));
    float _S1556 = 6.28318548202514648f * _S1553.y;
    float3  _S1557 = tangentToWorld(make_float3 (_S1555 * (F32_cos((_S1556))), _S1554, _S1555 * (F32_sin((_S1556)))), n_i_11);
    float3  _S1558 = _S1557 + v_10;
    float3  _S1559 = ((((_S1558)) * make_float3(rnorm3df(((_S1558)).x, ((_S1558)).y, ((_S1558)).z))));
    float3  _S1560 = sheenVelvetBSDF(_S1557, v_10, _S1559, n_i_11, material_28, w_14);
    float _S1561 = sheenVelvetPDF(_S1554, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1557, _S1560, random_state_14, false, 4U, _S1561);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1562 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1563 = ((((_S1562)) * make_float3(rnorm3df(((_S1562)).x, ((_S1562)).y, ((_S1562)).z))));
    float3  _S1564 = coatBSDF(w_15);
    float _S1565 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1563, _S1564, random_state_15, false, 5U, _S1565);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1566 = (F32_sqrt((random_1_0)));
    float _S1567 = 6.28318548202514648f * random_2_0;
    float _S1568 = _S1566 * (F32_cos((_S1567)));
    float _S1569 = _S1566 * (F32_sin((_S1567)));
    float _S1570 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1568 * _S1568 - _S1569 * _S1569))))));
    return make_float3 (_S1568, _S1570, _S1569);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_16, uint random_state_16)
{
    float2  _S1571 = drawPair(random_state_16, 3U);
    float3  _S1572 = sampleCosWeightedHemisphere(_S1571.x, _S1571.y);
    bool _S1573 = u_5 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1574 = _S1572.y;
    float _S1575 = - _S1574;
    float _S1576 = _slang_select(_S1573, _S1575,_S1574);
    float3  _S1577 = tangentToWorld(make_float3 (_S1572.x, _S1576, _S1572.z), n_i_12);
    float3  _S1578 = diffuseBSDF(_S1577, n_i_12, material_29, w_16);
    float _S1579 = diffusePDF(_S1576, n_i_dot_v_4, material_29, w_16);
    return SampleBSDF_x24init_0(_S1577, _S1578, random_state_16, _S1573, 0U, _S1579);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1580 = drawPair(random_state_17, 3U);
    float _S1581 = _S1580.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1582 = (F32_acos((clamp_0(1.0f - _S1581, -1.0f, 1.0f))));
        core_0 = _S1582;
    }
    else
    {
        float _S1583 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1581)))), (1.0f))))));
        core_0 = _S1583;
    }
    float _S1584 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1585 = core_0 < (profile_3.a);
    float _S1586 = _slang_select(_S1585, core_0,_S1584);
    float t_11 = _S1586;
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
        float _S1587 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1588 = _S1587 * (F32_sin((t_11)));
        float _S1589 = (F32_cos((t_11)));
        float _S1590 = _slang_select(profile_3.glossy, 1.0f,_S1589);
        float _S1591 = _S1588 * _S1590;
        float _S1592 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1593 = (_S1592 - _S1581) / _S1591;
        bool _S1594 = _S1591 > 0.0f;
        float _S1595 = _slang_select(_S1594, _S1593,0.0f);
        float _S1596 = clamp_0(t_11 - _S1595, 0.0f, profile_3.b);
        int k_13 = k_12 + int(1);
        t_11 = _S1596;
        k_12 = k_13;
    }
    float _S1597 = 6.28318548202514648f * _S1580.y;
    float _S1598 = (F32_sin((t_11)));
    float3  _S1599 = tangentToWorld(make_float3 (_S1598 * (F32_cos((_S1597))), (F32_cos((t_11))), _S1598 * (F32_sin((_S1597)))), profile_3.axis);
    float3  _S1600 = toonBSDF(_S1599, n_i_13, profile_3, w_17);
    bool _S1601 = (dot_0(n_i_13, _S1599)) < 0.0f;
    float _S1602 = toonPDF(_S1599, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1599, _S1600, random_state_17, _S1601, 6U, _S1602);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1603 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1604 = refractBSDF(_S1603, material_30, w_18);
    float _S1605 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1604, random_state_18, true, 1U, _S1605);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1606 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1607 = ((((_S1606)) * make_float3(rnorm3df(((_S1606)).x, ((_S1606)).y, ((_S1606)).z))));
    float _S1608 = maskingG1(_S1607, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1609 = reflectBSDF(_S1608, w_19);
    float _S1610 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1607, _S1609, random_state_19, false, 2U, _S1610);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_13, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1611 = negate_0(in_dir_14);
    float _S1612 = dot_0(n_13, _S1611);
    float _S1613 = sign_0(_S1612);
    float3  n_i_16 = n_13 * make_float3 (_S1613);
    float _S1614 = (F32_abs((_S1612)));
    float _S1615 = material_31.roughness;
    float _S1616 = _S1615 * _S1615;
    AnisotropicFrame _S1617 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1618 = sheenProfile(_S1611, n_i_16, material_31);
    CoatFrame _S1619 = coatFrame(material_31, n_i_16);
    float3  _S1620 = coatSeries(_S1619, material_31);
    Weights _S1621 = lobeWeights(in_dir_14, _S1611, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1617, _S1618, _S1619, _S1620, material_31, eta_i_11, eta_o_10);
    Random _S1622 = draw(random_init_0, 2U);
    bool _S1623 = (_S1622.value) < (_S1621.p_sheen_velvet);
    if(_S1623)
    {
        SampleBSDF _S1624 = sheenVelvetSample(_S1611, n_i_16, _S1614, material_31, _S1621, _S1622.state);
        return _S1624;
    }
    float _S1625 = _S1622.value - _S1621.p_sheen_velvet;
    bool _S1626 = _S1625 < (_S1621.p_coat);
    if(_S1626)
    {
        SampleBSDF _S1627 = coatSample(in_dir_14, _S1611, facets_6.coat_h, _S1619, _S1621, _S1622.state);
        return _S1627;
    }
    float _S1628 = _S1625 - _S1621.p_coat;
    bool _S1629 = _S1628 < (_S1621.p_diffuse);
    if(_S1629)
    {
        SampleBSDF _S1630 = diffuseSample(_S1628, n_i_16, _S1614, material_31, _S1621, _S1622.state);
        return _S1630;
    }
    bool _S1631 = _S1628 < (_S1621.p_diffuse + _S1621.p_toon);
    if(_S1631)
    {
        ToonProfile _S1632 = toonProfile(_S1611, n_i_16, material_31);
        SampleBSDF _S1633 = toonSample(n_i_16, _S1632, _S1621, _S1622.state);
        return _S1633;
    }
    float _S1634 = vndfPDF(_S1611, facets_6.h, n_i_16, _S1614, _S1616, _S1617, _S1621.v_dot_h);
    bool _S1635 = (_S1628 - _S1621.p_toon) < (_S1621.p_diffuse + _S1621.p_refract);
    if(_S1635)
    {
        SampleBSDF _S1636 = refractSample(facets_6.h, n_i_16, _S1616, _S1617, material_31, _S1621, _S1634, eta_i_11, eta_o_10, _S1622.state);
        return _S1636;
    }
    SampleBSDF _S1637 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1616, _S1617, _S1621, _S1634, _S1622.state);
    return _S1637;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_14, float eta_i_12, float eta_o_11)
{
    float3  _S1638 = negate_0(in_dir_15);
    float3  _S1639 = negate_0(make_float3 (eta_i_12) * _S1638 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1640 = ((((_S1639)) * make_float3(rnorm3df(((_S1639)).x, ((_S1639)).y, ((_S1639)).z))));
    float _S1641 = sign_0(dot_0(n_14, _S1638));
    float _S1642 = sign_0(dot_0(_S1639, n_14 * make_float3 (_S1641)));
    return _S1640 * make_float3 (_S1642);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_15, uint offset_6, uint count_9, float wavelength_14, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1643 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1644 = { { _S1643, _S1643, _S1643, _S1643, _S1643, _S1643 } };
        terms_5[int(0)] = _S1643;
        terms_5[int(1)] = _S1643;
        terms_5[int(2)] = _S1643;
        terms_5[int(3)] = _S1643;
        terms_5[int(4)] = _S1643;
        terms_5[int(5)] = _S1643;
        FixedArray<float, 6>  _S1645 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1646 = (fkClosureWeight((offset_6), (k_14)));
            float total_9 = total_8 + _S1646;
            uint k_15 = k_14 + 1U;
            k_14 = k_15;
            total_8 = total_9;
        }
        bool _S1647 = !(total_8 > 0.0f);
        if(_S1647)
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
            BSDFMaterial _S1648 = (fkClosureMaterial((offset_6), (k_14)));
            BSDFMaterial _S1649 = pathMaterial(_S1648, wavelength_14);
            BSDFMaterial _S1650 = blurred(_S1649, blur_7);
            Facets _S1651 = drawFacets(in_dir_16, n_15, _S1650, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_15, _S1650, eta_i_13, eta_o_12, refracted_8, _S1651, &throughputs_4, &lp_2);
            float _S1652 = (fkClosureWeight((offset_6), (k_14)));
            uint _S1653 = droppedLobes(0U, _S1650);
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
                bool _S1654 = (lp_2[i_33]) > 0.0f;
                if(_S1654)
                {
                    float3  _S1655 = make_float3 (_S1652) * throughputs_4[i_33] * make_float3 (lp_2[i_33]);
                    bool _S1656 = ((_S1653 >> i_33) & 1U) == 1U;
                    float3  _S1657 = _slang_select(_S1656, _S1643,_S1655);
                    float3  _S1658 = terms_5[i_33] + _S1657;
                    terms_5[i_33] = _S1658;
                    float _S1659 = _S1652 / total_8 * lp_2[i_33];
                    float _S1660 = pdfs_7[i_33] + _S1659;
                    pdfs_7[i_33] = _S1660;
                    float density_10 = density_8 + _S1659;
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
    uint _S1661 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1662 = (limits_1 | 545392672U) - (counts_6 & 3749574623U) - _S1661;
    uint _S1663 = extractBits_0(counts_6, 24U, 5U);
    uint _S1664 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1665 = _S1663 == _S1664;
    bool _S1666;
    if(_S1665)
    {
        _S1666 = (_S1662 & 545392672U) == 545392672U;
    }
    else
    {
        _S1666 = false;
    }
    return _S1666;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1667 = lobe_5 == 0U;
    bool _S1668;
    if(_S1667)
    {
        _S1668 = true;
    }
    else
    {
        _S1668 = lobe_5 == 4U;
    }
    if(_S1668)
    {
        _S1668 = true;
    }
    else
    {
        _S1668 = lobe_5 == 6U;
    }
    uint _S1669 = _slang_select(_S1668, 0U,6U);
    bool _S1670 = lobe_5 == 1U;
    if(_S1670)
    {
        _S1668 = true;
    }
    else
    {
        _S1668 = through_3;
    }
    uint _S1671 = _slang_select(_S1668, 12U,_S1669);
    return _S1671;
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
    bool _S1672;
    bool _S1673;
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
    int _S1674;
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
    float3  _S1675 = make_float3 (0.0f);
    Shift _S1676 = Shift_x24init_0(_S1675, 0.0f);
    uint _S1677 = r_9->path;
    uint _S1678 = extractBits_0(r_9->path, 0U, 5U);
    uint _S1679 = extractBits_0(_S1677, 5U, 5U);
    uint _S1680 = extractBits_0(_S1677, 10U, 2U);
    uint _S1681 = extractBits_0(_S1677, 12U, 3U);
    uint _S1682 = _S1679 - 1U;
    bool _S1683 = _S1681 == 3U;
    uint _S1684 = _slang_select(_S1683, 1U,0U);
    uint _S1685 = _S1678 + _S1684;
    bool _S1686 = _S1680 == 0U;
    uint _S1687 = _slang_select(_S1686, _S1685,_S1682);
    FKHit _S1688 = (fcptReservoirHit((*r_9)));
    float3  _S1689 = dom_8->x0;
    float3  _S1690 = dom_8->x1 - dom_8->x0;
    float3  _S1691 = ((((_S1690)) * make_float3(rnorm3df(((_S1690)).x, ((_S1690)).y, ((_S1690)).z))));
    FKRay _S1692 = Ray_x24init_0(dom_8->x1, _S1691);
    FKRay ray_3 = _S1692;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1675;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1675;
    float3  extinction_in_0 = _S1675;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1693 = dom_8->spread;
    float _S1694 = dom_8->width;
    float _S1695 = length_0(_S1690);
    NEEVertex _S1696 = NEEVertex_x24init_0(true, 0.0f, _S1675, _S1675, _S1675);
    NEEVertex nee_vertex_1 = _S1696;
    Vertex _S1697 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1697;
    Reservoir _S1698 = (Reservoir{});
    Reservoir chain_1 = _S1698;
    uint _S1699 = r_9->seed;
    (&chain_1)->seed = r_9->seed;
    uint _S1700 = extractBits_0(_S1677, 24U, 8U);
    uint _S1701 = insertBits_0(0U, _S1700, 24U, 8U);
    (&chain_1)->path = _S1701;
    uint _S1702 = (fcptMaxBounces());
    bool _S1703 = !sel_8->sums;
    uint last_b_0;
    if(_S1703)
    {
        uint _S1704 = (U32_min((_S1702), (30U)));
        last_b_0 = _S1704;
    }
    else
    {
        last_b_0 = _S1702;
    }
    float _S1705 = (fcptFilterGlossy());
    float _S1706 = 1.0f / _S1705;
    float _S1707 = (fcptFilterGlossy());
    bool _S1708 = _S1707 > 0.0f;
    float _S1709 = _slang_select(_S1708, _S1706,4.294967296e+09f);
    uint _S1710 = (fcptCaustics());
    bool _S1711 = (_S1710 & 1U) != 0U;
    uint _S1712 = _slang_select(_S1711, 0U,36U);
    bool _S1713 = (_S1710 & 2U) != 0U;
    uint _S1714 = _slang_select(_S1713, 0U,2U);
    uint _S1715 = _S1712 | _S1714;
    uint _S1716 = (fcptBounceLimits());
    uint _S1717 = extractBits_0(_S1716, 24U, 5U);
    bool _S1718 = _S1717 > 0U;
    uint limits_2;
    if(_S1718)
    {
        uint limits_3 = _S1716 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1716;
    }
    (&ray_3)->origin = _S1689;
    (&hit_4)->distance = _S1695;
    FKMedium _S1719 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1720 = filling_2;
    bool _S1721 = (fcptVaryingUsed());
    uint _S1722 = _slang_select(_S1721, _S1720,4294967295U);
    filling_2 = _S1722;
    scatter_in_0 = _S1719.scatter;
    extinction_in_0 = _S1719.extinction;
    g_in_0 = _S1719.g;
    Reservoir _S1723 = chain_1;
    uint _S1724 = filling_2;
    for(;;)
    {
        bool _S1725 = (fcptVaryingUsed());
        if(_S1725)
        {
            passed_0 = _S1724 != 4294967295U;
        }
        else
        {
            passed_0 = false;
        }
        if(passed_0)
        {
            float _S1726 = (fcptMajorant((_S1724)));
            bool _S1727 = _S1726 > 0.0f;
            collides_0 = _S1727;
        }
        else
        {
            bool _S1728 = any_1(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1728;
        }
        if(replay_2)
        {
            turned_1 = 4294967295U == _S1687;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1680 == 1U;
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
            ended_0 = _S1676;
            min_pdf_2 = 4.294967296e+09f;
            counts_7 = 0U;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1693;
            width_3 = _S1694;
            density_11 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passed_0 = true;
            break;
        }
        bool _S1729 = (&prev_1)->rough;
        if(_S1729)
        {
            turned_1 = !collides_0;
        }
        else
        {
            turned_1 = false;
        }
        (&prev_1)->rough = turned_1;
        uint _S1730 = stream(_S1699, 384U);
        uint tracking_0 = _S1730;
        weight_2 = throughput_4;
        glowed_0 = _S1675;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_11 = 1.0f;
        counts_7 = 0U;
        spread_1 = _S1693;
        width_3 = _S1694;
        min_pdf_2 = 4.294967296e+09f;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1674 = int(1);
                break;
            }
            float _S1731 = (&hit_4)->distance;
            if(passed_0)
            {
                float3  _S1732 = (&ray_3)->origin;
                float3  _S1733 = (&ray_3)->unit_direction;
                float _S1734 = (&hit_4)->distance;
                bool _S1735 = b_7 == 4294967295U;
                uint _S1736 = _slang_select(_S1735, 0U,b_7);
                uint _S1737 = (&prev_1)->lobe;
                uint _S1738 = _slang_select(_S1735, 3U,_S1737);
                float _S1739 = (fcptTrackMedium((_S1724), (_S1732), (_S1733), (_S1734), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1736), (_S1738), (_S1735)));
                wavelength_15 = _S1739;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1740 = noiseAddress(_S1699, b_7);
                    Random _S1741 = draw(_S1740, 10U);
                    float _S1742 = 3.0f * _S1741.value;
                    uint _S1743 = (U32_min((uint(_S1742)), (2U)));
                    float _S1744 = - (F32_log((1.0f - (_S1742 - float(_S1743))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1743);
                    wavelength_15 = _S1744;
                }
                else
                {
                    wavelength_15 = _S1731;
                }
            }
            bool _S1745 = !(wavelength_15 < ((&hit_4)->distance));
            if(_S1745)
            {
                _S1674 = int(1);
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
                float3  _S1746 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1747 = _S1746 / make_float3 (density_11);
                float3  _S1748 = sel_8->glow + _S1747;
                sel_8->glow = _S1748;
            }
            else
            {
            }
            glowed_0 = _S1675;
            uint b_9 = b_7 + 1U;
            bool _S1749 = b_9 > last_b_0;
            if(_S1749)
            {
                layered_0 = true;
            }
            else
            {
                bool _S1750 = withinLimits(counts_7, limits_2);
                layered_0 = !_S1750;
            }
            if(layered_0)
            {
                _S1674 = int(0);
                ended_0 = _S1676;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1751 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1751;
            bool _S1752 = !passed_0;
            if(_S1752)
            {
                float3  _S1753 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1754 = spectral_weight_1 * _S1753;
                throughput_3 = _S1754;
            }
            else
            {
                float3  _S1755 = spectral_weight_1 * weight_2;
                throughput_3 = _S1755;
            }
            uint _S1756 = stream(_S1699, b_9 + 320U);
            tracking_0 = _S1756;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_15;
            float _S1757 = spread_1 + 3.14159274101257324f;
            bool _S1758 = !replay_2;
            if(_S1758)
            {
                diffused_0 = true;
            }
            else
            {
                bool _S1759 = b_9 == _S1687;
                if(_S1759)
                {
                    diffused_0 = _S1752;
                }
                else
                {
                    diffused_0 = false;
                }
            }
            if(diffused_0)
            {
                float3  _S1760 = (&ray_3)->origin;
                float3  _S1761 = (&ray_3)->unit_direction;
                float3  _S1762 = (&ray_3)->unit_direction;
                uint _S1763 = noiseAddress(_S1699, b_9);
                float3  _S1764 = extinction_in_0;
                float3  _S1765 = extinction_in_0;
                uint2  _S1766 = make_uint2 (_S1724);
                float3  _S1767 = (&ray_3)->unit_direction;
                uint _S1768 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1769 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1770 = _S1769;
                ShadowContext _S1771 = ShadowContext_x24init_0(_S1764, _S1765, _S1766, _S1767, b_9, _S1768, false, wavelength_15, width_6, &_S1770, false);
                ShadowContext _S1772 = _S1771;
                TreeSample _S1773 = sampleLightTree_0(_S1760, _S1761, _S1762, 0.0f, true, _S1763, &_S1772);
                float _S1774 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1773.dir));
                bool _S1775 = b_9 < last_b_0;
                if(_S1775)
                {
                    viewed_0 = (_S1773.density) > 0.0f;
                }
                else
                {
                    viewed_0 = false;
                }
                float _S1776 = _slang_select(viewed_0, _S1774,0.0f);
                float3  _S1777 = throughput_3 * _S1773.radiance;
                float _S1778 = powerHeuristic(_S1773.density, _S1776);
                float3  _S1779 = pathColor(_S1777 * make_float3 (_S1774 * _S1778), throughput_4, 0.0f);
                chain_throughput_1 = _S1779;
            }
            else
            {
                chain_throughput_1 = _S1675;
            }
            if(replay_2)
            {
                viewed_0 = b_9 == _S1687;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                bool _S1780 = _S1680 == 2U;
                if(_S1780)
                {
                    float _S1781 = resamplingTarget(chain_throughput_1);
                    passed_0 = _S1781 > 0.0f;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    Shift _S1782 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1674 = int(0);
                    ended_0 = _S1782;
                    wavelength_15 = _S1757;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1674 = int(0);
                ended_0 = _S1676;
                wavelength_15 = _S1757;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                _S1672 = b_9 >= last_b_0;
            }
            else
            {
                _S1672 = false;
            }
            if(_S1672)
            {
                _S1674 = int(0);
                ended_0 = _S1676;
                wavelength_15 = _S1757;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1758)
            {
                Reservoir candidate_4 = _S1723;
                uint _S1783 = extractBits_0(_S1723.path, 24U, 8U);
                uint _S1784 = insertBits_0(0U, _S1783, 24U, 8U);
                uint _S1785 = extractBits_0(_S1723.path, 10U, 2U);
                bool _S1786 = _S1785 == 1U;
                if(_S1786)
                {
                    float3  _S1787 = safeDivide(chain_throughput_1, _S1675);
                    (&candidate_4)->radiance = _S1787;
                    bool _S1788 = blurs(_S1709, min_pdf_2);
                    uint _S1789 = suffixBounces(counts_7, _S1723.bounces, false, _S1788);
                    (&candidate_4)->bounces = _S1789;
                }
                else
                {
                    uint _S1790 = insertBits_0(_S1784, b_9 + 1U, 5U, 5U);
                    uint _S1791 = insertBits_0(_S1790, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1791;
                }
                Reservoir _S1792 = withEnd(candidate_4, 0U, b_9, chain_throughput_1, counts_7);
                offer(sel_8, _S1792, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_11));
                float _S1793 = survivalProbability(abs_0(throughput_3), density_11);
                bool _S1794 = b_9 >= last_b_0;
                if(_S1794)
                {
                    _S1673 = true;
                }
                else
                {
                    bool _S1795 = _S1793 < 1.0f;
                    if(_S1795)
                    {
                        uint _S1796 = noiseAddress(_S1699, b_9);
                        Random _S1797 = draw(_S1796, 8U);
                        _S1673 = _S1793 < (_S1797.value);
                    }
                    else
                    {
                        _S1673 = false;
                    }
                }
                if(_S1673)
                {
                    _S1674 = int(0);
                    ended_0 = _S1676;
                    wavelength_15 = _S1757;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1798 = density_11 * _S1793;
                density_11 = _S1798;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1799 = noiseAddress(_S1699, b_9);
            float3  _S1800 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1799, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1800;
            uint _S1801 = taken(counts_7, 18U);
            float _S1802 = (F32_min((min_pdf_2), (phase_pdf_0)));
            NEEVertex _S1803 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1675, (&ray_3)->origin);
            nee_vertex_1 = _S1803;
            Vertex _S1804 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1804;
            float _S1805 = (&prev_1)->pdf;
            FKRay _S1806 = ray_3;
            FKHit _S1807 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1808 = (fcptTraverseInstanceBVH((_S1806), (true), (4.294967296e+09f), (false), (_S1807), (false)));
            hit_4 = _S1808;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            counts_7 = _S1801;
            spread_1 = _S1757;
            width_3 = width_6;
            min_pdf_2 = _S1802;
            sky_pdf_1 = _S1805;
        }
        if(_S1674 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_7 = layer_1;
            passed_0 = true;
            break;
        }
        ended_0 = _S1676;
        throughput_3 = spectral_weight_1;
        passed_0 = false;
        break;
    }
    if(passed_0)
    {
        return ended_0;
    }
    bool _S1809 = b_7 == 4294967295U;
    bool _S1810 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1810)
    {
        bool _S1811 = blurs(_S1709, min_pdf_2);
        Reservoir _S1812 = chain_1;
        FKRay _S1813 = ray_3;
        Vertex _S1814 = prev_1;
        NEEVertex _S1815 = nee_vertex_1;
        Shift _S1816 = escape_0(r_9, replay_2, _S1687, _S1680, _S1678, _S1681, scale_4, _S1701, &_S1812, _S1675, b_7, &_S1813, throughput_3, density_11, &_S1814, &_S1815, sky_pdf_1, throughput_4, 0.0f, counts_7, _S1811, sel_8);
        return _S1816;
    }
    FKHit _S1817 = hit_4;
    uint _S1818 = filling_2;
    float3  _S1819 = scatter_in_0;
    float3  _S1820 = extinction_in_0;
    float3  _S1821 = weight_2;
    float3  _S1822 = glowed_0;
    float3  _S1823 = (&ray_3)->origin + make_float3 (_S1817.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1823;
    bool _S1824 = (fcptVaryingUsed());
    if(_S1824)
    {
        passed_0 = _S1818 != 4294967295U;
    }
    else
    {
        passed_0 = false;
    }
    if(passed_0)
    {
        bool _S1825 = !replay_2;
        if(_S1825)
        {
            float3  _S1826 = pathColor(throughput_3 * _S1822, throughput_4, 0.0f);
            float3  _S1827 = _S1826 / make_float3 (density_11);
            float3  _S1828 = sel_8->glow + _S1827;
            sel_8->glow = _S1828;
        }
        else
        {
        }
        float3  _S1829 = throughput_3 * _S1821;
        throughput_3 = _S1829;
    }
    else
    {
        bool _S1830 = any_1(_S1820 > _S1675);
        if(_S1830)
        {
            float3  _S1831 = flightWeight_0(_S1819, _S1820, _S1817.distance, false);
            float3  _S1832 = throughput_3 * _S1831;
            throughput_3 = _S1832;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1817.distance;
    float2  _S1833 = dom_8->raster;
    uint _S1834 = b_7 + 1U;
    float2  raster_1 = _S1833;
    b_7 = _S1834;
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
    chain_throughput_1 = _S1675;
    float3  reconnection_0 = _S1675;
    viewed_0 = _S1809;
    for(;;)
    {
        float2  _S1835 = make_float2 (-1.0f);
        bool _S1836 = (fcptLampsUsed());
        if(_S1836)
        {
            collides_0 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_2)
        {
            _S1672 = b_7 == _S1678;
        }
        else
        {
            _S1672 = false;
        }
        if(_S1672)
        {
            bool _S1837 = _S1681 == 1U;
            if(_S1837)
            {
                _S1673 = true;
            }
            else
            {
                _S1673 = _S1681 == 2U;
            }
            uint _S1838 = _slang_select(_S1673, 1U,0U);
            _S1673 = _S1678 > (last_b_0 + _S1838);
        }
        else
        {
            _S1673 = false;
        }
        if(_S1673)
        {
            return _S1676;
        }
        bool _S1839;
        if(replay_2)
        {
            _S1839 = _S1680 == 1U;
        }
        else
        {
            _S1839 = false;
        }
        bool _S1840;
        if(_S1839)
        {
            _S1840 = b_7 == _S1679;
        }
        else
        {
            _S1840 = false;
        }
        bool _S1841;
        if(_S1840)
        {
            bool _S1842 = ((&hit_4)->instance_index) != (_S1688.instance_index);
            if(_S1842)
            {
                _S1841 = true;
            }
            else
            {
                _S1841 = ((&hit_4)->triangle_index) != (_S1688.triangle_index);
            }
        }
        else
        {
            _S1841 = false;
        }
        if(_S1841)
        {
            return _S1676;
        }
        FKMedium _S1843 = Medium_x24init_0(_S1675, _S1675, 0.0f);
        BSDFMaterial _S1844 = Material_x24init_0(_S1675, _S1675, 0.0f, 0.0f, 0.0f, 0.0f, _S1675, throughput_4, 1.0f, _S1675, _S1675, 0.5f, 0.0f, 0.0f, _S1675, 0.0f, _S1675, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1675);
        FKMedium _S1845 = _S1843;
        FKSurface _S1846 = Surface_x24init_0(_S1675, _S1675, 0.0f, &_S1844, false, 0U, 1.0f, false, &_S1845, 4294967295U, _S1675, 0U, 0U);
        FKSurface surface_11 = _S1846;
        bool _S1847 = !collides_0;
        bool scatter_2;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1847)
        {
            uint _S1848 = noiseAddress(_S1699, b_7);
            uint _S1849 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1850 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1848), (width_3), (layer_1), (b_7), (_S1849), ((&ray_3)->unit_direction), (raster_1)));
            surface_11 = _S1850;
            float3  _S1851 = (&(&surface_11)->material)->emissive;
            float3  _S1852 = _slang_select(passed_0, _S1675,_S1851);
            (&(&surface_11)->material)->emissive = _S1852;
            uint _S1853 = noiseAddress(_S1699, b_7);
            Random _S1854 = draw(_S1853, 9U);
            FKSurface _S1855 = surface_11;
            FKSurface _S1856 = uncovered_0(&_S1855, _S1854.value);
            surface_11 = _S1856;
            float3  _S1857 = (&surface_11)->smooth_n;
            float _S1858 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1859 = _S1858 < 0.0f;
            bool _S1860 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1860)
            {
                bool _S1861 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1861;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1862 = surface_11;
            FKSurface _S1863 = facingRay_0(&_S1862, (&ray_3)->unit_direction);
            surface_11 = _S1863;
            if(passed_0)
            {
                bool _S1864 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_6 = _S1864;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S1865 = (&hit_4)->distance;
                float3  _S1866 = (&(&surface_11)->material)->absorption;
                float _S1867 = upsample((&(&surface_11)->material)->absorption, wavelength_15);
                float3  _S1868 = make_float3 (_S1867);
                bool _S1869 = wavelength_15 > 0.0f;
                float3  _S1870 = _slang_select(_S1869, _S1868,_S1866);
                float3  _S1871 = beerLambert(_S1865, _S1870);
                float3  _S1872 = throughput_3 * _S1871;
                throughput_5 = _S1872;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1873 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1874 = b_7 == _S1834;
            if(_S1874)
            {
                float _S1875 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1875;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1876 = geometry_density_0;
            scatter_2 = _S1873;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1876;
            front_n_0 = _S1857;
            turned_1 = _S1859;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1675;
            is_inside_6 = is_inside_5;
        }
        bool _S1877;
        if(scatter_2)
        {
            _S1877 = (&prev_1)->rough;
        }
        else
        {
            _S1877 = false;
        }
        bool _S1878;
        if(_S1877)
        {
            _S1878 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1878 = false;
        }
        bool _S1879;
        if(_S1878)
        {
            _S1879 = !layered_0;
        }
        else
        {
            _S1879 = false;
        }
        float _S1880 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1881 = (fcptDispersionUsed());
        bool _S1882;
        if(_S1881)
        {
            _S1882 = wavelength_15 == 0.0f;
        }
        else
        {
            _S1882 = false;
        }
        bool _S1883;
        if(_S1882)
        {
            _S1883 = scatter_2;
        }
        else
        {
            _S1883 = false;
        }
        bool _S1884;
        if(_S1883)
        {
            bool _S1885 = dispersive((&surface_11)->material);
            _S1884 = _S1885;
        }
        else
        {
            _S1884 = false;
        }
        float3  throughput_6;
        if(_S1884)
        {
            uint _S1886 = stream(_S1699, 512U);
            Random _S1887 = pcg(_S1886);
            uint _S1888 = extractBits_0(_S1677, 25U, 7U);
            float _S1889 = (float(_S1888) + _S1887.value) / 128.0f;
            uint _S1890 = extractBits_0(_S1677, 24U, 1U);
            bool _S1891 = _S1890 == 1U;
            float _S1892 = _slang_select(_S1891, _S1889,_S1887.value);
            float2  _S1893 = sampleWavelength(_S1892);
            float wavelength_16 = _S1893.x;
            float3  _S1894 = wavelengthWeights(wavelength_16);
            float3  _S1895 = _S1894 / make_float3 (_S1893.y);
            float _S1896 = upsample(throughput_5, wavelength_16);
            float3  _S1897 = make_float3 (_S1896);
            float _S1898 = upsample(scatter_in_0, wavelength_16);
            float3  _S1899 = make_float3 (_S1898);
            scatter_in_0 = _S1899;
            float _S1900 = upsample(extinction_in_0, wavelength_16);
            float3  _S1901 = make_float3 (_S1900);
            extinction_in_0 = _S1901;
            wavelength_15 = wavelength_16;
            throughput_6 = _S1897;
            spectral_weight_1 = _S1895;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        float _S1902 = blurOf(_S1709, min_pdf_2);
        BSDFMaterial _S1903 = blurred((&surface_11)->material, _S1902);
        (&surface_11)->material = _S1903;
        uint _S1904 = _slang_select(diffused_0, _S1715,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S1905 = (fcptHairUsed());
        bool _S1906;
        if(_S1905)
        {
            _S1906 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1906 = false;
        }
        bool _S1907;
        if(_S1906)
        {
            _S1907 = true;
        }
        else
        {
            BSDFMaterial _S1908 = material_32;
            bool _S1909 = isTranslucent_0(&_S1908);
            _S1907 = _S1909;
        }
        bool _S1910;
        if(_S1907)
        {
            _S1910 = true;
        }
        else
        {
            bool _S1911 = (material_32.transmission) > 0.0f;
            if(_S1911)
            {
                uint _S1912 = (fcptLayers((hit_4)));
                _S1910 = _S1912 == 1U;
            }
            else
            {
                _S1910 = false;
            }
        }
        float2  _S1913 = wavelengthEta(material_32, _S1880, wavelength_15);
        Facets facets_7;
        if(_S1906)
        {
            Facets _S1914 = Facets_x24init_0(_S1675, _S1675);
            facets_7 = _S1914;
        }
        else
        {
            Facets _S1915 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1915;
        }
        bool _S1916 = ((&surface_11)->closure_count) >= 2U;
        bool _S1917 = b_7 <= last_b_0;
        bool _S1918;
        if(_S1917)
        {
            bool _S1919 = withinLimits(counts_7, limits_2);
            _S1918 = _S1919;
        }
        else
        {
            _S1918 = false;
        }
        bool _S1920 = !_S1918;
        bool _S1921;
        if(_S1920)
        {
            _S1921 = b_7 < 30U;
        }
        else
        {
            _S1921 = false;
        }
        bool _S1922;
        if(_S1921)
        {
            uint _S1923 = extractBits_0(counts_7, 24U, 5U);
            uint _S1924 = extractBits_0(limits_2, 24U, 5U);
            _S1922 = _S1923 <= _S1924;
        }
        else
        {
            _S1922 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1918;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1925;
        if(nee_1)
        {
            _S1925 = _S1916;
        }
        else
        {
            _S1925 = false;
        }
        bool nee_2;
        if(_S1925)
        {
            bool _S1926 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1902, _S1880, _S1913.x, _S1913.y);
            nee_2 = _S1926;
        }
        else
        {
            if(nee_1)
            {
                bool _S1927 = neeDecision(material_32, _S1880, _S1913.x, _S1913.y);
                nee_2 = _S1927;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1928;
        if(passed_0)
        {
            _S1928 = true;
        }
        else
        {
            _S1928 = layer_1 != 0U;
        }
        bool nee_3;
        if(_S1928)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1929 = emitted_0(material_32.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1930 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            float3  _S1931 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_7), (_S1930), ((&hit_4)->distance)));
            emission_0 = _S1931;
        }
        else
        {
            emission_0 = _S1929;
        }
        bool _S1932 = !replay_2;
        bool _S1933;
        if(_S1932)
        {
            _S1933 = true;
        }
        else
        {
            _S1933 = b_7 >= _S1687;
        }
        bool _S1934;
        if(_S1933)
        {
            float _S1935 = rgb_to_greyscale(emission_0);
            _S1934 = _S1935 > 0.0f;
        }
        else
        {
            _S1934 = false;
        }
        float3  emission_1;
        if(_S1934)
        {
            NEEVertex _S1936 = nee_vertex_1;
            FKHit _S1937 = hit_4;
            float _S1938 = emissionWeight_0(&_S1936, &_S1937, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1938);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1939;
        if(replay_2)
        {
            _S1939 = _S1680 == 1U;
        }
        else
        {
            _S1939 = false;
        }
        bool _S1940;
        if(_S1939)
        {
            _S1940 = b_7 > _S1679;
        }
        else
        {
            _S1940 = false;
        }
        bool _S1941;
        if(_S1940)
        {
            _S1941 = b_7 == _S1678;
        }
        else
        {
            _S1941 = false;
        }
        bool _S1942;
        if(_S1941)
        {
            bool _S1943 = _S1681 == 1U;
            if(_S1943)
            {
                _S1942 = true;
            }
            else
            {
                _S1942 = _S1681 == 2U;
            }
        }
        else
        {
            _S1942 = false;
        }
        if(_S1942)
        {
            bool _S1944 = collides_0 != (_S1681 == 2U);
            if(_S1944)
            {
                return _S1676;
            }
            float3  _S1945 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1945 / make_float3 (r_9->jac), density_11 / r_9->jac);
        }
        uint _S1946 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1947 = _S1946 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1948 = insertBits_0(_S1701, b_7, 5U, 5U);
        uint _S1949 = insertBits_0(_S1948, 1U, 10U, 2U);
        uint _S1950 = insertBits_0(_S1949, (&prev_1)->lobe, 15U, 3U);
        bool _S1951 = (&prev_1)->inside;
        uint _S1952 = _slang_select(_S1951, 1U,0U);
        uint _S1953 = insertBits_0(_S1950, _S1952, 22U, 1U);
        (&here_0)->path = _S1953;
        uint _S1954 = (&here_0)->path;
        bool _S1955 = wavelength_15 > 0.0f;
        uint _S1956 = _slang_select(_S1955, 1U,0U);
        uint _S1957 = insertBits_0(_S1954, _S1956, 23U, 1U);
        (&here_0)->path = _S1957;
        float _S1958 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1958;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1959;
        if(replay_2)
        {
            _S1959 = _S1680 == 1U;
        }
        else
        {
            _S1959 = false;
        }
        bool _S1960;
        if(_S1959)
        {
            _S1960 = b_7 == _S1679;
        }
        else
        {
            _S1960 = false;
        }
        bool _S1961 = b_7 == _S1687;
        bool _S1962;
        if(_S1961)
        {
            bool _S1963 = !scatter_2;
            if(_S1963)
            {
                _S1962 = true;
            }
            else
            {
                bool _S1964 = _S1680 != 1U;
                if(_S1964)
                {
                    _S1962 = _S1680 != 3U;
                }
                else
                {
                    _S1962 = false;
                }
            }
        }
        else
        {
            _S1962 = false;
        }
        bool _S1965;
        if(_S1962)
        {
            _S1965 = _S1680 == 2U;
        }
        else
        {
            _S1965 = false;
        }
        bool _S1966;
        if(_S1965)
        {
            _S1966 = !_S1879;
        }
        else
        {
            _S1966 = false;
        }
        bool _S1967;
        if(_S1966)
        {
            _S1967 = _S1681 != 4U;
        }
        else
        {
            _S1967 = false;
        }
        bool _S1968 = _S1679 == _S1678;
        bool _S1969;
        if(_S1968)
        {
            _S1969 = _S1681 == 0U;
        }
        else
        {
            _S1969 = false;
        }
        bool _S1970;
        if(_S1969)
        {
            _S1970 = ((&hit_4)->instance_index) == (_S1688.instance_index);
        }
        else
        {
            _S1970 = false;
        }
        bool _S1971;
        if(_S1970)
        {
            _S1971 = ((&hit_4)->triangle_index) == (_S1688.triangle_index);
        }
        else
        {
            _S1971 = false;
        }
        bool _S1972;
        if(_S1971)
        {
            _S1972 = _S1879;
        }
        else
        {
            _S1972 = false;
        }
        bool _S1973 = _slang_select(_S1960, _S1972,_S1967);
        bool _S1974;
        if(nee_3)
        {
            _S1974 = _slang_select(replay_2, _S1973,scatter_2);
        }
        else
        {
            _S1974 = false;
        }
        TreeSample _S1975 = TreeSample_x24init_0(_S1675, _S1675, 0.0f, 0U);
        uint2  _S1976 = make_uint2 (0U);
        float2  _S1977 = make_float2 (0.0f);
        FKHit _S1978 = Hit_x24init_0(_S1977, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1979 = _S1978;
        ShadowContext _S1980 = ShadowContext_x24init_0(_S1675, _S1675, _S1976, _S1675, 0U, 0U, false, 0.0f, 0.0f, &_S1979, false);
        bool _S1981;
        if(nee_3)
        {
            _S1981 = _S1933;
        }
        else
        {
            _S1981 = false;
        }
        ShadowContext context_5;
        if(_S1981)
        {
            uint _S1982 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1983 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1984 = surface_11;
            FKHit _S1985 = hit_4;
            FKMedium _S1986 = _S1983;
            ShadowContext _S1987 = shadowContext_0(&_S1984, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1982, (&hit_4)->distance, width_3, &_S1985, _S1906, &_S1986);
            context_5 = _S1987;
        }
        else
        {
            context_5 = _S1980;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1974)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1988 = _slang_select(_S1906, _S1675,light_n_0);
            uint _S1989 = noiseAddress(_S1699, b_7);
            ShadowContext _S1990 = context_5;
            TreeSample _S1991 = sampleLightTree_0((&ray_3)->origin, _S1988, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1910, _S1989, &_S1990);
            bool _S1992 = any_1((_S1991.radiance) != _S1675);
            if(_S1992)
            {
                bool _S1993 = b_7 < last_b_0;
                if(_S1906)
                {
                    FKSurface _S1994 = surface_11;
                    TreeSample _S1995 = _S1991;
                    float3  _S1996 = hairLight_0(&_S1994, (&ray_3)->unit_direction, &_S1995, _S1993);
                    lit_0 = _S1996;
                }
                else
                {
                    if(_S1916)
                    {
                        TreeSample _S1997 = _S1991;
                        FKSurface _S1998 = surface_11;
                        float3  _S1999 = closuresLight_0((&ray_3)->unit_direction, &_S1997, &_S1998, wavelength_15, _S1902, _S1904, _S1913, _S1993);
                        lit_0 = _S1999;
                    }
                    else
                    {
                        float _S2000 = _S1913.x;
                        float _S2001 = _S1913.y;
                        TreeSample _S2002 = _S1991;
                        BSDFMaterial _S2003 = material_32;
                        Facets _S2004 = facets_7;
                        float3  _S2005 = lightBSDF_0((&ray_3)->unit_direction, &_S2002, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S2003, _S2000, _S2001, _S1993, &_S2004, _S1904);
                        lit_0 = _S2005;
                    }
                }
            }
            else
            {
                lit_0 = _S1675;
            }
            light_4 = _S1991;
        }
        else
        {
            light_4 = _S1975;
            lit_0 = _S1675;
        }
        bool _S2006;
        bool passes_0;
        bool viewed_1;
        bool refracted_9;
        bool _S2007;
        float3  throughput_7;
        float density_13;
        if(_S1960)
        {
            bool _S2008 = !_S1879;
            if(_S2008)
            {
                return _S1676;
            }
            uint _S2009 = extractBits_0(_S1677, 23U, 1U);
            bool _S2010 = _S1955 != (_S2009 == 1U);
            if(_S2010)
            {
                return _S1676;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_14 = density_11 * geometry_density_0;
            if(_S1968)
            {
                _S2006 = _S1681 == 1U;
            }
            else
            {
                _S2006 = false;
            }
            if(_S2006)
            {
                float3  _S2011 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2011 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            if(_S1968)
            {
                passes_0 = _S1681 == 0U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                bool _S2012 = !nee_3;
                if(_S2012)
                {
                    passed_0 = true;
                }
                else
                {
                    float _S2013 = rgb_to_greyscale(light_4.radiance);
                    passed_0 = !(_S2013 > 0.0f);
                }
                if(passed_0)
                {
                    return _S1676;
                }
                float3  _S2014 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2014 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            if(_S1968)
            {
                viewed_1 = _S1681 == 4U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S2015 = !nee_3;
                if(_S2015)
                {
                    return _S1676;
                }
                if(_S1906)
                {
                    Facets _S2016 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S2016;
                }
                if(_S1916)
                {
                    float _S2017 = _S1913.x;
                    float _S2018 = _S1913.y;
                    float _S2019 = environmentPdf_0(r_9->dir);
                    float3  _S2020 = closuresSky_0((&ray_3)->unit_direction, r_9->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1902, _S1904, _S2017, _S2018, is_inside_6, (&surface_11)->random_state, _S2019, b_7 < last_b_0, b_7 + 1U);
                    float3  _S2021 = pathColor(throughput_8 * (_S2020 * r_9->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2021 / make_float3 (r_9->jac), density_14 / r_9->jac);
                }
                bool _S2022 = (fcptWorldReadsPath());
                if(_S2022)
                {
                    float3  _S2023 = r_9->dir;
                    float _S2024 = environmentPdf_0(r_9->dir);
                    bool _S2025 = b_7 < last_b_0;
                    FKSurface _S2026 = surface_11;
                    BSDFMaterial _S2027 = material_32;
                    Facets _S2028 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S2029 = skyLobes_0((&ray_3)->unit_direction, _S2023, &_S2026, &_S2027, _S1913, is_inside_6, &_S2028, _S2024, _S1904, _S2025, &terms_6, &pdfs_8);
                    uint _S2030 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S2031 = terms_6;
                    FixedArray<float, 6>  _S2032 = pdfs_8;
                    float3  _S2033 = skyColor_0(_S2023, &_S2031, &_S2032, _S2030);
                    float3  _S2034 = pathColor(throughput_8 * (_S2033 * r_9->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2034 / make_float3 (r_9->jac), density_14 / r_9->jac);
                }
                float _S2035 = environmentPdf_0(r_9->dir);
                bool _S2036 = b_7 < last_b_0;
                FKSurface _S2037 = surface_11;
                BSDFMaterial _S2038 = material_32;
                Facets _S2039 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S2040 = skyLobes_0((&ray_3)->unit_direction, r_9->dir, &_S2037, &_S2038, _S1913, is_inside_6, &_S2039, _S2035, _S1904, _S2036, &terms_7, &pdfs_9);
                float3  _S2041 = pathColor(throughput_8 * _S2040 * r_9->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2041 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            uint _S2042 = extractBits_0(_S1677, 21U, 1U);
            bool _S2043 = nee_3 != (_S2042 == 1U);
            if(_S2043)
            {
                return _S1676;
            }
            throughput_7 = throughput_8;
            density_13 = density_14;
        }
        else
        {
            if(replay_2)
            {
                _S2006 = _S1961;
            }
            else
            {
                _S2006 = false;
            }
            if(_S2006)
            {
                bool _S2044 = !scatter_2;
                if(_S2044)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S2045 = _S1680 != 1U;
                    if(_S2045)
                    {
                        passes_0 = _S1680 != 3U;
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
                bool _S2046 = _S1680 == 2U;
                if(_S2046)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S1879;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = _S1681 == 4U;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    if(_S1906)
                    {
                        return _S1676;
                    }
                    uint _S2047 = noiseAddress(_S1699, b_7);
                    bool _S2048 = b_7 < last_b_0;
                    FKRay _S2049 = ray_3;
                    FKSurface _S2050 = surface_11;
                    Facets _S2051 = facets_7;
                    ShadowContext _S2052 = context_5;
                    SkySample _S2053 = sampleSky_0(&_S2049, &_S2050, wavelength_15, _S1902, _S1904, _S1913, is_inside_6, _S2047, &_S2051, _S2048, &_S2052);
                    float3  _S2054 = pathColor(throughput_6 * _S2053.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2054, 1.0f);
                }
                if(_S2046)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S1879;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float _S2055 = rgb_to_greyscale(light_4.radiance);
                    bool _S2056 = !(_S2055 > 0.0f);
                    if(_S2056)
                    {
                        return _S1676;
                    }
                    float3  _S2057 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2057, 1.0f);
                }
                if(_S1686)
                {
                    passed_0 = _S1681 == 2U;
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
                    float3  _S2058 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2058, 1.0f);
                }
                if(_S1686)
                {
                    passed_0 = _S1681 == 1U;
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
                    passed_0 = !_S1879;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float3  _S2059 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2059, 1.0f);
                }
                return _S1676;
            }
            else
            {
                if(_S1932)
                {
                    viewed_1 = scatter_2;
                }
                else
                {
                    viewed_1 = false;
                }
                if(viewed_1)
                {
                    bool _S2060 = b_7 > 0U;
                    if(_S2060)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1947)
                        {
                            float3  _S2061 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S2061;
                        }
                        else
                        {
                            if(_S1879)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S2062 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S2063 = withEnd(candidate_5, 1U, b_7, _S2062, counts_7);
                        offer(sel_8, _S2063, _S2062 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    else
                    {
                        float3  _S2064 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S2065 = clampContribution(_S2064, sel_8->clamps.x / scale_4);
                        float3  _S2066 = sel_8->glow + _S2065;
                        sel_8->glow = _S2066;
                    }
                    if(nee_3)
                    {
                        float3  _S2067 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1947)
                        {
                            float3  _S2068 = safeDivide(_S2067, chain_throughput_1);
                            (&candidate_6)->radiance = _S2068;
                            bool _S2069 = blurs(_S1709, min_pdf_2);
                            uint _S2070 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2069);
                            (&candidate_6)->bounces = _S2070;
                        }
                        else
                        {
                            if(_S1879)
                            {
                                candidate_6 = here_0;
                                uint _S2071 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S2071;
                                (&candidate_6)->dir = light_4.dir;
                                (&candidate_6)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S2072 = insertBits_0(_S1701, b_7 + 1U, 5U, 5U);
                                uint _S2073 = insertBits_0(_S2072, 2U, 10U, 2U);
                                (&candidate_6)->path = _S2073;
                            }
                        }
                        Reservoir _S2074 = withEnd(candidate_6, 0U, b_7, _S2067, counts_7);
                        offer(sel_8, _S2074, _S2067 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1906;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S2075 = environmentMapped_0();
                        _S2007 = _S2075;
                    }
                    else
                    {
                        _S2007 = false;
                    }
                    if(_S2007)
                    {
                        uint _S2076 = noiseAddress(_S1699, b_7);
                        bool _S2077 = b_7 < last_b_0;
                        FKRay _S2078 = ray_3;
                        FKSurface _S2079 = surface_11;
                        Facets _S2080 = facets_7;
                        ShadowContext _S2081 = context_5;
                        SkySample _S2082 = sampleSky_0(&_S2078, &_S2079, wavelength_15, _S1902, _S1904, _S1913, is_inside_6, _S2076, &_S2080, _S2077, &_S2081);
                        float3  _S2083 = pathColor(throughput_6 * _S2082.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_7 = chain_1;
                        if(_S1947)
                        {
                            float3  _S2084 = safeDivide(_S2083, chain_throughput_1);
                            (&candidate_7)->radiance = _S2084;
                            bool _S2085 = blurs(_S1709, min_pdf_2);
                            uint _S2086 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2085);
                            (&candidate_7)->bounces = _S2086;
                        }
                        else
                        {
                            if(_S1879)
                            {
                                candidate_7 = here_0;
                                uint _S2087 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S2087;
                                (&candidate_7)->dir = _S2082.dir;
                                (&candidate_7)->radiance = _S2082.radiance;
                            }
                            else
                            {
                                uint _S2088 = insertBits_0(_S1701, b_7 + 1U, 5U, 5U);
                                uint _S2089 = insertBits_0(_S2088, 2U, 10U, 2U);
                                (&candidate_7)->path = _S2089;
                            }
                        }
                        Reservoir _S2090 = withEnd(candidate_7, 4U, b_7, _S2083, counts_7);
                        offer(sel_8, _S2090, _S2083 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_13 = density_11;
        }
        if(scatter_2)
        {
            if(_S1918)
            {
                _S2006 = true;
            }
            else
            {
                _S2006 = _S1922;
            }
        }
        else
        {
            _S2006 = false;
        }
        uint counts_9;
        uint counts_10;
        bool _S2091;
        bool wrong_side_0;
        bool _S2092;
        bool last_0;
        bool _S2093;
        bool _S2094;
        bool straight_0;
        bool _S2095;
        bool _S2096;
        bool _S2097;
        bool _S2098;
        bool _S2099;
        bool _S2100;
        bool _S2101;
        bool _S2102;
        bool _S2103;
        bool _S2104;
        bool _S2105;
        bool collides_1;
        bool _S2106;
        bool _S2107;
        bool _S2108;
        bool _S2109;
        bool diffused_1;
        bool _S2110;
        bool _S2111;
        bool _S2112;
        bool _S2113;
        bool _S2114;
        bool _S2115;
        bool _S2116;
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
        if(_S2006)
        {
            if(replay_2)
            {
                passes_0 = _S1961;
            }
            else
            {
                passes_0 = false;
            }
            uint _S2117 = extractBits_0(_S1677, 15U, 3U);
            uint _S2118 = extractBits_0(_S1677, 18U, 3U);
            uint _S2119 = _slang_select(_S1960, _S2118,_S2117);
            float3  _S2120 = r_9->dir;
            bool refracted_10 = _S2119 == 1U;
            SampleBSDF _S2121 = SampleBSDF_x24init_0(_S1675, _S1675, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S2121;
            if(_S1916)
            {
                viewed_1 = !_S1906;
            }
            else
            {
                viewed_1 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(viewed_1)
            {
                ClosurePick_0 _S2122 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1902, (&surface_11)->random_state);
                bool _S2123 = (_S2122.total_4) > 0.0f;
                if(_S2123)
                {
                    material_33 = _S2122.material_26;
                    facets_8 = _S2122.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_3 = _S2122.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_3 = 1.0f;
                facets_8 = facets_7;
            }
            if(passes_0)
            {
                uint _S2124 = extractBits_0(_S1677, 22U, 1U);
                bool _S2125 = is_inside_6 != (_S2124 == 1U);
                if(_S2125)
                {
                    return _S1676;
                }
                bool _S2126 = _S1680 == 1U;
                if(_S2126)
                {
                    float3  _S2127 = (fcptHitPosition((_S1688)));
                    throughput_9 = _S2127;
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
                    BSDFMaterial _S2128 = material_33;
                    bool _S2129 = isTranslucent_0(&_S2128);
                    if(_S2129)
                    {
                        refracted_9 = _S2119 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S2130 = (&surface_11)->smooth_n;
                        float3  _S2131 = throughput_9 - (&ray_3)->origin;
                        float3  _S2132 = _slang_select(_S2126, _S2131,_S2120);
                        _S2007 = (dot_0(_S2130, _S2132) * _S1880) < 0.0f;
                    }
                    else
                    {
                        _S2007 = false;
                    }
                    refracted_9 = _S2007;
                }
                if(_S2126)
                {
                    float3  _S2133 = (&ray_3)->origin;
                    float _S2134 = (&surface_11)->geometry_offset;
                    float3  _S2135 = (&surface_11)->smooth_n;
                    float3  _S2136 = - (&surface_11)->smooth_n;
                    bool _S2137 = is_inside_6 != refracted_9;
                    float3  _S2138 = _slang_select(_S2137, _S2136,_S2135);
                    float3  _S2139 = throughput_9 - (_S2133 + make_float3 (_S2134) * _S2138);
                    float3  _S2140 = ((((_S2139)) * make_float3(rnorm3df(((_S2139)).x, ((_S2139)).y, ((_S2139)).z))));
                    f_15 = _S2140;
                }
                else
                {
                    f_15 = _S2120;
                }
                bool _S2141 = !_S1906;
                if(_S2141)
                {
                    bool _S2142 = wrongSide_0(is_inside_6, refracted_9, f_15, (&surface_11)->geometry_n);
                    _S2007 = _S2142;
                }
                else
                {
                    _S2007 = false;
                }
                if(_S2007)
                {
                    return _S1676;
                }
                float3  _S2143 = throughput_9;
                throughput_9 = f_15;
                counts_9 = _S2119;
                wrong_side_0 = false;
                f_15 = _S2143;
            }
            else
            {
                bool _S2144 = !_S1960;
                if(_S2144)
                {
                    if(_S1916)
                    {
                        refracted_9 = !_S1906;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S2007 = !(sky_pdf_3 > 0.0f);
                    }
                    else
                    {
                        _S2007 = false;
                    }
                    if(_S2007)
                    {
                        if(replay_2)
                        {
                            return _S1676;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1906)
                    {
                        SampleBSDF _S2145 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S2145;
                    }
                    else
                    {
                        SampleBSDF _S2146 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_33, _S1913.x, _S1913.y, facets_8, (&surface_11)->random_state, _S1977);
                        bsdf_sampled_0 = _S2146;
                    }
                    if(_S1906)
                    {
                        _S2091 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S2091 = false;
                    }
                    if(_S2091)
                    {
                        if(replay_2)
                        {
                            return _S1676;
                        }
                        break;
                    }
                    bool _S2147 = !_S1906;
                    if(_S2147)
                    {
                        bool _S2148 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S2148;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S2092 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        _S2092 = false;
                    }
                    if(_S2092)
                    {
                        last_0 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        float _S2149 = _S1913.x;
                        float _S2150 = _S1913.y;
                        Facets _S2151 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2152 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S2149, _S2150, _S2151, (&bsdf_sampled_0)->random_state, _S1977);
                        (&bsdf_sampled_0)->unit_direction = _S2152.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2152.refracted;
                        (&bsdf_sampled_0)->throughput = _S2152.throughput;
                        (&bsdf_sampled_0)->lobe = _S2152.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2153 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2153;
                        }
                    }
                    if(_S1916)
                    {
                        _S2093 = _S2147;
                    }
                    else
                    {
                        _S2093 = false;
                    }
                    if(_S2093)
                    {
                        float3  _S2154 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_3);
                        (&bsdf_sampled_0)->throughput = _S2154;
                    }
                    uint _S2155 = (&bsdf_sampled_0)->lobe;
                    float3  _S2156 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2157 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S2158 = (&bsdf_sampled_0)->pdf;
                    float _S2159 = _slang_select(wrong_side_0, 0.0f,_S2158);
                    (&lobe_6)->pdf = _S2159;
                    throughput_9 = _S2156;
                    counts_9 = _S2155;
                    refracted_9 = _S2157;
                }
                else
                {
                    throughput_9 = _S2120;
                    counts_9 = _S2119;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_0;
            }
            if(passes_0)
            {
                _S2007 = true;
            }
            else
            {
                _S2007 = _S1960;
            }
            float3  chain_throughput_2;
            if(_S2007)
            {
                if(_S1906)
                {
                    SampleBSDF _S2160 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_6 = _S2160;
                }
                else
                {
                    bool _S2161 = !_S1916;
                    if(_S2161)
                    {
                        _S2091 = true;
                    }
                    else
                    {
                        _S2091 = sky_pdf_3 > 0.0f;
                    }
                    if(_S2091)
                    {
                        float3  _S2162 = (&ray_3)->unit_direction;
                        float3  _S2163 = negate_0(_S2162);
                        float _S2164 = sign_0(_S1880);
                        float3  _S2165 = (&surface_11)->smooth_n * make_float3 (_S2164);
                        float _S2166 = dot_0(_S2165, throughput_9);
                        float _S2167 = material_33.roughness;
                        float _S2168 = _S2167 * _S2167;
                        AnisotropicFrame _S2169 = anisotropicFrame(material_33, _S2165);
                        SheenProfile _S2170 = sheenProfile(_S2163, _S2165, material_33);
                        CoatFrame _S2171 = coatFrame(material_33, _S2165);
                        float3  _S2172 = coatSeries(_S2171, material_33);
                        float3  _S2173 = reflectedHalf(_S2162, throughput_9);
                        bool _S2174 = counts_9 == 1U;
                        if(_S2174)
                        {
                            float3  _S2175 = refractedHalf(_S2162, throughput_9, (&surface_11)->smooth_n, _S1913.x, _S1913.y);
                            throughput_10 = _S2175;
                        }
                        else
                        {
                            throughput_10 = _S2173;
                        }
                        Facets _S2176 = facets_8;
                        float3  _S2177 = facets_8.coat_h;
                        bool _S2178 = (dot_0(_S2177, _S2177)) > 0.0f;
                        float3  _S2179 = _slang_select(_S2178, _S2173,_S1675);
                        float _S2180 = _S1913.x;
                        float _S2181 = _S1913.y;
                        Weights _S2182 = lobeWeights(_S2162, _S2163, _S2165, facets_8.h, _S2176.coat_h, throughput_10, _S2179, _S2169, _S2170, _S2171, _S2172, material_33, _S2180, _S2181);
                        switch(counts_9)
                        {
                        case 0U:
                            {
                                float _S2183 = diffusePDF(_S2166, (F32_abs((_S1880))), material_33, _S2182);
                                float3  _S2184 = diffuseBSDF(throughput_9, _S2165, material_33, _S2182);
                                spread_4 = _S2183;
                                throughput_11 = _S2184;
                                break;
                            }
                        case 1U:
                            {
                                float _S2185 = dot_0(throughput_9, throughput_10);
                                float _S2186 = vndfPDF(_S2163, throughput_10, _S2165, (F32_abs((_S1880))), _S2168, _S2169, _S2182.v_dot_h);
                                float _S2187 = refractPDF(_S2185, _S2186, _S2182, _S2180, _S2181);
                                float _S2188 = maskingG1(throughput_9, _S2165, -1.0f, _S2168, _S2169);
                                float3  _S2189 = refractBSDF(_S2188, material_33, _S2182);
                                spread_4 = _S2187;
                                throughput_11 = _S2189;
                                break;
                            }
                        case 4U:
                            {
                                float _S2190 = sheenVelvetPDF(_S2166, (F32_abs((_S1880))), _S2182);
                                float3  _S2191 = sheenVelvetBSDF(throughput_9, _S2163, _S2173, _S2165, material_33, _S2182);
                                spread_4 = _S2190;
                                throughput_11 = _S2191;
                                break;
                            }
                        case 5U:
                            {
                                float _S2192 = coatPDF(_S2163, _S2179, _S2171, _S2182);
                                float3  _S2193 = coatBSDF(_S2182);
                                spread_4 = _S2192;
                                throughput_11 = _S2193;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2194 = toonProfile(_S2163, _S2165, material_33);
                                float _S2195 = toonPDF(throughput_9, _S2165, _S2194, _S2182);
                                float3  _S2196 = toonBSDF(throughput_9, _S2165, _S2194, _S2182);
                                spread_4 = _S2195;
                                throughput_11 = _S2196;
                                break;
                            }
                        default:
                            {
                                float _S2197 = vndfPDF(_S2163, throughput_10, _S2165, (F32_abs((_S1880))), _S2168, _S2169, _S2182.v_dot_h);
                                float _S2198 = reflectPDF(_S2197, _S2182);
                                float _S2199 = maskingG1(throughput_9, _S2165, 1.0f, _S2168, _S2169);
                                float3  _S2200 = reflectBSDF(_S2199, _S2182);
                                spread_4 = _S2198;
                                throughput_11 = _S2200;
                                break;
                            }
                        }
                        bool _S2201 = spread_4 > 0.0f;
                        if(_S2201)
                        {
                            if(_S1916)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_3);
                                chain_throughput_2 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_2 = throughput_11;
                            }
                            SampleBSDF _S2202 = SampleBSDF_x24init_0(throughput_9, chain_throughput_2, (&surface_11)->random_state, _S2174, counts_9, spread_4);
                            lobe_6 = _S2202;
                        }
                    }
                }
            }
            bool _S2203 = counts_9 == 0U;
            if(_S2203)
            {
                _S2091 = true;
            }
            else
            {
                _S2091 = counts_9 == 4U;
            }
            if(_S2091)
            {
                _S2092 = true;
            }
            else
            {
                _S2092 = counts_9 == 6U;
            }
            BSDFMaterial _S2204 = material_33;
            BSDFMaterial _S2205 = material_33;
            bool _S2206 = counts_9 == 5U;
            float _S2207 = _slang_select(_S2206, _S2205.coat_roughness,_S2204.roughness);
            bool _S2208 = !_S1906;
            if(_S2208)
            {
                last_0 = !_S2092;
            }
            else
            {
                last_0 = false;
            }
            if(last_0)
            {
                bool _S2209 = _S2207 == 0.0f;
                if(_S2209)
                {
                    _S2093 = true;
                }
                else
                {
                    bool _S2210 = counts_9 == 1U;
                    if(_S2210)
                    {
                        _S2093 = (_S1913.x) == (_S1913.y);
                    }
                    else
                    {
                        _S2093 = false;
                    }
                }
            }
            else
            {
                _S2093 = false;
            }
            if(_S2208)
            {
                _S2094 = counts_9 == 1U;
            }
            else
            {
                _S2094 = false;
            }
            if(_S2094)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S2095 = _S2208;
            }
            else
            {
                _S2095 = false;
            }
            if(_S2095)
            {
                _S2096 = counts_9 == 1U;
            }
            else
            {
                _S2096 = false;
            }
            if(_S2096)
            {
                _S2097 = (_S1913.x) == (_S1913.y);
            }
            else
            {
                _S2097 = false;
            }
            if(_S1920)
            {
                _S2098 = !straight_0;
            }
            else
            {
                _S2098 = false;
            }
            if(_S2098)
            {
                _S2099 = true;
            }
            else
            {
                if(_S2208)
                {
                    uint _S2211 = droppedLobes(_S1904, material_33);
                    _S2099 = ((_S2211 >> counts_9) & 1U) == 1U;
                }
                else
                {
                    _S2099 = false;
                }
            }
            if(_S2099)
            {
                if(replay_2)
                {
                    return _S1676;
                }
                break;
            }
            BSDFMaterial _S2212 = material_33;
            bool _S2213 = isTranslucent_0(&_S2212);
            if(_S2213)
            {
                _S2100 = _S2203;
            }
            else
            {
                _S2100 = false;
            }
            if(_S2100)
            {
                _S2101 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S2101 = false;
            }
            bool _S2214 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2214)
            {
                if(_S2092)
                {
                    _S2102 = true;
                }
                else
                {
                    _S2102 = ((&lobe_6)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S2102 = false;
            }
            bool _S2215 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2215)
            {
                if(_S2092)
                {
                    _S2103 = true;
                }
                else
                {
                    _S2103 = _S2207 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S2103 = false;
            }
            bool _S2216 = _S1681 == 1U;
            if(_S2216)
            {
                _S2104 = true;
            }
            else
            {
                _S2104 = _S1681 == 2U;
            }
            bool _S2217 = environmentMapped_0();
            if(nee_3)
            {
                _S2105 = !_S2093;
            }
            else
            {
                _S2105 = false;
            }
            if(_S2105)
            {
                collides_1 = !wrong_side_0;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S2106 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S2106 = false;
            }
            if(_S2106)
            {
                if(_S1960)
                {
                    _S2107 = _S2102;
                }
                else
                {
                    _S2107 = false;
                }
                if(_S2107)
                {
                    if(_S2104)
                    {
                        _S2108 = true;
                    }
                    else
                    {
                        if(_S1968)
                        {
                            _S2108 = _S1683;
                        }
                        else
                        {
                            _S2108 = false;
                        }
                        if(_S2108)
                        {
                            _S2109 = _S2217;
                        }
                        else
                        {
                            _S2109 = false;
                        }
                        _S2108 = _S2109;
                    }
                }
                else
                {
                    _S2108 = false;
                }
                if(_S2108)
                {
                    _S2109 = true;
                }
                else
                {
                    bool _S2218 = !_S1960;
                    if(_S2218)
                    {
                        _S2109 = b_7 < last_b_0;
                    }
                    else
                    {
                        _S2109 = false;
                    }
                    if(_S2109)
                    {
                        bool _S2219 = !passes_0;
                        if(_S2219)
                        {
                            diffused_1 = true;
                        }
                        else
                        {
                            if(_S2103)
                            {
                                if(_S2104)
                                {
                                    diffused_1 = true;
                                }
                                else
                                {
                                    bool _S2220 = _S1680 == 3U;
                                    if(_S2220)
                                    {
                                        diffused_1 = _S2217;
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
                    _S2109 = diffused_1;
                }
                _S2107 = _S2109;
            }
            else
            {
                _S2107 = false;
            }
            float _S2221 = (&lobe_6)->pdf;
            if(_S1916)
            {
                _S2108 = _S2208;
            }
            else
            {
                _S2108 = false;
            }
            if(_S2108)
            {
                if(_S2107)
                {
                    _S2109 = true;
                }
                else
                {
                    _S2109 = _S1709 < 4.294967296e+09f;
                }
            }
            else
            {
                _S2109 = false;
            }
            if(_S2109)
            {
                if(refracted_9)
                {
                    diffused_1 = true;
                }
                else
                {
                    BSDFMaterial _S2222 = material_33;
                    bool _S2223 = isTranslucent_0(&_S2222);
                    if(_S2223)
                    {
                        diffused_1 = _S2203;
                    }
                    else
                    {
                        diffused_1 = false;
                    }
                    if(diffused_1)
                    {
                        _S2110 = (dot_0((&surface_11)->smooth_n, throughput_9) * _S1880) < 0.0f;
                    }
                    else
                    {
                        _S2110 = false;
                    }
                    diffused_1 = _S2110;
                }
                float _S2224 = closuresDensity_0((&ray_3)->unit_direction, throughput_9, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1902, _S1913.x, _S1913.y, diffused_1, (&surface_11)->random_state);
                spread_4 = _S2224;
            }
            else
            {
                spread_4 = _S2221;
            }
            if(nee_3)
            {
                diffused_1 = !_S2093;
            }
            else
            {
                diffused_1 = false;
            }
            if(diffused_1)
            {
                _S2110 = !wrong_side_0;
            }
            else
            {
                _S2110 = false;
            }
            if(_S2110)
            {
                float3  _S2225 = (&surface_11)->smooth_n;
                float3  _S2226 = - (&surface_11)->smooth_n;
                float3  _S2227 = _slang_select(_S2101, _S2226,_S2225);
                float3  _S2228 = (&ray_3)->origin;
                float3  _S2229 = (&surface_11)->smooth_n;
                float3  _S2230 = _slang_select(_S1910, _S1675,_S2229);
                NEEVertex _S2231 = NEEVertex_x24init_0(false, spread_4, _S2228, _S2230, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2227);
                nee_vertex_1 = _S2231;
            }
            else
            {
                if(_S1906)
                {
                    _S2111 = true;
                }
                else
                {
                    _S2111 = counts_9 != 1U;
                }
                if(_S2111)
                {
                    _S2112 = true;
                }
                else
                {
                    _S2112 = (_S1913.x) != (_S1913.y);
                }
                if(_S2112)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1960)
            {
                bool _S2232 = !_S2102;
                if(_S2232)
                {
                    return _S1676;
                }
                bool _S2233 = _S1681 != 1U;
                if(_S2233)
                {
                    _S2111 = _S1681 != 2U;
                }
                else
                {
                    _S2111 = false;
                }
                if(_S2111)
                {
                    if(_S1968)
                    {
                        passed_0 = _S1683;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        float _S2234 = _slang_select(nee_3, spread_4,0.0f);
                        float _S2235 = escapeWeight_0(_S2234, _S2120);
                        density_15 = _S2235;
                    }
                    else
                    {
                        density_15 = 1.0f;
                    }
                    bool _S2236 = _S1679 < _S1678;
                    if(_S2236)
                    {
                        bool _S2237 = suffixWithin(counts_7, r_9->bounces, limits_2);
                        passed_0 = !_S2237;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1676;
                    }
                    bool _S2238 = blurs(_S1709, (F32_min((min_pdf_2), (spread_4))));
                    if(_S2236)
                    {
                        if(_S2238)
                        {
                            passed_0 = true;
                        }
                        else
                        {
                            uint _S2239 = extractBits_0(r_9->bounces, 31U, 1U);
                            passed_0 = _S2239 == 1U;
                        }
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1676;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * r_9->radiance * make_float3 (density_15) / make_float3 (r_9->jac), density_13 * (&lobe_6)->pdf / r_9->jac);
                }
                float3  _S2240 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2241 = density_13 * (&lobe_6)->pdf;
                throughput_10 = _S2240;
                density_15 = _S2241;
            }
            else
            {
                throughput_10 = throughput_7;
                density_15 = density_13;
            }
            uint _S2242 = (fcptLayers((hit_4)));
            bool _S2243 = _S2242 > 1U;
            if(_S2243)
            {
                _S2111 = (counts_9 == 1U) != passed_0;
            }
            else
            {
                _S2111 = false;
            }
            if(passes_0)
            {
                _S2112 = _S2111;
            }
            else
            {
                _S2112 = false;
            }
            if(_S2112)
            {
                return _S1676;
            }
            if(replay_2)
            {
                _S2113 = b_7 <= _S1687;
            }
            else
            {
                _S2113 = false;
            }
            if(_S2113)
            {
                _S2114 = _S1879;
            }
            else
            {
                _S2114 = false;
            }
            if(_S2114)
            {
                _S2115 = _S2102;
            }
            else
            {
                _S2115 = false;
            }
            if(_S2115)
            {
                _S2116 = true;
            }
            else
            {
                if(passes_0)
                {
                    _S2116 = !_S2103;
                }
                else
                {
                    _S2116 = false;
                }
            }
            if(_S2116)
            {
                return _S1676;
            }
            if(passes_0)
            {
                float3  _S2244 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2245 = (&lobe_6)->pdf;
                throughput_11 = _S2244;
                density_16 = _S2245;
            }
            else
            {
                float3  _S2246 = throughput_10 * max_0((&lobe_6)->throughput, _S1675);
                throughput_11 = _S2246;
                density_16 = density_15;
            }
            bool _S2247;
            if(_S1932)
            {
                _S2247 = !_S1947;
            }
            else
            {
                _S2247 = false;
            }
            bool _S2248;
            if(_S2247)
            {
                _S2248 = _S1879;
            }
            else
            {
                _S2248 = false;
            }
            bool _S2249;
            if(_S2248)
            {
                _S2249 = _S2102;
            }
            else
            {
                _S2249 = false;
            }
            if(_S2249)
            {
                chain_1 = here_0;
                uint _S2250 = insertBits_0((&chain_1)->path, counts_9, 18U, 3U);
                uint _S2251 = _slang_select(nee_3, 1U,0U);
                uint _S2252 = insertBits_0(_S2250, _S2251, 21U, 1U);
                (&chain_1)->path = _S2252;
                float _S2253 = (&chain_1)->jac * (&lobe_6)->pdf;
                (&chain_1)->jac = _S2253;
                (&chain_1)->dir = throughput_9;
                uint _S2254 = counts_7 & 3749574623U;
                (&chain_1)->bounces = _S2254;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S2255 = Vertex_x24init_0(_S2103, counts_9, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S2255;
            bool _S2256 = !_S2093;
            bool _S2257;
            if(_S2256)
            {
                _S2257 = !straight_0;
            }
            else
            {
                _S2257 = false;
            }
            bool _S2258;
            if(_S2257)
            {
                _S2258 = !_S2111;
            }
            else
            {
                _S2258 = false;
            }
            if(_S2258)
            {
                float _S2259 = (F32_min((min_pdf_2), (spread_4)));
                min_pdf_4 = _S2259;
            }
            else
            {
                min_pdf_4 = min_pdf_2;
            }
            bool _S2260 = !straight_0;
            bool _S2261;
            if(_S2260)
            {
                _S2261 = !_S2111;
            }
            else
            {
                _S2261 = false;
            }
            if(_S2261)
            {
                uint _S2262 = bounceKind(counts_9, _S2101);
                uint _S2263 = taken(counts_7, _S2262);
                counts_10 = _S2263;
                diffused_2 = _S2092;
            }
            else
            {
                counts_10 = counts_7;
                diffused_2 = diffused_0;
            }
            bool _S2264 = counts_9 == 1U;
            bool _S2265;
            if(_S2264)
            {
                _S2265 = (_S1913.x) == (_S1913.y);
            }
            else
            {
                _S2265 = false;
            }
            float sky_pdf_4 = _slang_select(_S2265, sky_pdf_1,spread_4);
            float _S2266 = _slang_select(_S1906, 0.0f,sky_pdf_4);
            float _S2267 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2268 = _slang_select(_S2256, _S2267,0.0f);
            float _S2269 = spread_1 + _S2268;
            bool _S2270;
            if(refracted_9)
            {
                _S2270 = !_S2101;
            }
            else
            {
                _S2270 = false;
            }
            bool is_inside_7;
            if(_S2270)
            {
                bool _S2271 = !is_inside_6;
                is_inside_7 = _S2271;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S2272 = surface_11;
            bool _S2273 = boundsVolume_0(&_S2272);
            bool _S2274;
            if(_S2273)
            {
                _S2274 = !_S2111;
            }
            else
            {
                _S2274 = false;
            }
            if(_S2274)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2275 = (&surface_11)->geometry_n;
                float3  _S2276 = - (&surface_11)->geometry_n;
                float3  _S2277 = _slang_select(turned_1, _S2276,_S2275);
                (&faced_2)->geometry_n = _S2277;
                FKMedium _S2278 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2279 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2280 = faced_2;
                FKMedium _S2281 = _S2278;
                FKMedium _S2282 = _S2279;
                MediumSides _S2283 = mediumSides_0(&_S2280, &_S2281, filling_2, (&ray_3)->unit_direction, &_S2282);
                bool _S2284 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2285 = _slang_select(_S2284, _S2283.front.scatter,_S2283.behind.scatter);
                scatter_in_0 = _S2285;
                float3  _S2286 = scatter_in_0;
                float _S2287 = upsample(scatter_in_0, wavelength_15);
                float3  _S2288 = make_float3 (_S2287);
                float3  _S2289 = _slang_select(_S1955, _S2288,_S2286);
                scatter_in_0 = _S2289;
                float3  _S2290 = _slang_select(_S2284, _S2283.front.extinction,_S2283.behind.extinction);
                extinction_in_0 = _S2290;
                float3  _S2291 = extinction_in_0;
                float _S2292 = upsample(extinction_in_0, wavelength_15);
                float3  _S2293 = make_float3 (_S2292);
                float3  _S2294 = _slang_select(_S1955, _S2293,_S2291);
                extinction_in_0 = _S2294;
                float _S2295 = _slang_select(_S2284, _S2283.front.g,_S2283.behind.g);
                g_in_0 = _S2295;
                uint _S2296 = _S2283.fillings.x;
                uint _S2297 = _S2283.fillings.y;
                uint _S2298 = _slang_select(_S2284, _S2297,_S2296);
                bool _S2299 = (fcptVaryingUsed());
                uint _S2300 = _slang_select(_S2299, _S2298,4294967295U);
                filling_2 = _S2300;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2301 = !_S2111;
            if(_S2301)
            {
                float _S2302 = (&surface_11)->geometry_offset;
                float _S2303 = _slang_select(straight_0, 0.0f,_S2302);
                float3  _S2304 = (&surface_11)->smooth_n;
                float3  _S2305 = - (&surface_11)->smooth_n;
                bool _S2306 = is_inside_7 != _S2101;
                float3  _S2307 = _slang_select(_S2306, _S2305,_S2304);
                float3  _S2308 = (&ray_3)->origin + make_float3 (_S2303) * _S2307;
                (&ray_3)->origin = _S2308;
            }
            passes_0 = _S2111;
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_15 = density_16;
            viewed_1 = _S2097;
            sky_pdf_3 = _S2266;
            spread_4 = _S2269;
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
        bool _S2309 = !scatter_2;
        if(_S2309)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = straight_0;
        }
        if(refracted_9)
        {
            _S2007 = true;
        }
        else
        {
            _S2007 = passes_0;
        }
        if(_S2007)
        {
            _S2091 = last_b_0 < 30U;
        }
        else
        {
            _S2091 = false;
        }
        if(_S2091)
        {
            uint last_b_1 = last_b_0 + 1U;
            last_b_0 = last_b_1;
        }
        if(_S2309)
        {
            wrong_side_0 = true;
        }
        else
        {
            wrong_side_0 = straight_0;
        }
        if(wrong_side_0)
        {
            uint _S2310 = counted(counts_10, 24U);
            counts_9 = _S2310;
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
        bool _S2311 = b_7 >= last_b_0;
        if(_S2311)
        {
            if(nee_3)
            {
                _S2092 = true;
            }
            else
            {
                _S2092 = _S2309;
            }
        }
        else
        {
            _S2092 = false;
        }
        if(_S1920)
        {
            bool _S2312 = !_S1922;
            last_0 = _S2312;
        }
        else
        {
            last_0 = _S2092;
        }
        if(replay_2)
        {
            _S2093 = last_0;
        }
        else
        {
            _S2093 = false;
        }
        if(_S2093)
        {
            return _S1676;
        }
        if(_S1932)
        {
            if(collides_0)
            {
                float3  _S2313 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_8 = chain_1;
                uint _S2314 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2315 = _S2314 == 1U;
                if(_S2315)
                {
                    float3  _S2316 = safeDivide(_S2313, chain_throughput_1);
                    (&candidate_8)->radiance = _S2316;
                }
                Reservoir _S2317 = withEnd(candidate_8, 2U, b_7, _S2313, counts_9);
                offer(sel_8, _S2317, _S2313 * make_float3 (scale_4) / make_float3 (density_15));
            }
            if(collides_0)
            {
                _S2094 = true;
            }
            else
            {
                _S2094 = scatter_2;
            }
            if(_S2094)
            {
                float _S2318 = survivalProbability(abs_0(throughput_10), density_15);
                density_16 = _S2318;
            }
            else
            {
                density_16 = 1.0f;
            }
            if(last_0)
            {
                _S2095 = true;
            }
            else
            {
                bool _S2319 = density_16 < 1.0f;
                if(_S2319)
                {
                    uint _S2320 = noiseAddress(_S1699, b_7);
                    Random _S2321 = draw(_S2320, 8U);
                    _S2095 = density_16 < (_S2321.value);
                }
                else
                {
                    _S2095 = false;
                }
            }
            if(_S2095)
            {
                break;
            }
            float _S2322 = density_15 * density_16;
            density_16 = _S2322;
        }
        else
        {
            density_16 = density_15;
        }
        uint _S2323 = layer_1 ^ 1U;
        uint _S2324 = _slang_select(passes_0, _S2323,0U);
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
            uint _S2325 = b_10 + 1U;
            raster_1 = _S1835;
            b_7 = _S2325;
            layer_1 = _S2324;
            passed_0 = passes_0;
            diffused_0 = diffused_1;
            continue;
        }
        if(straight_0)
        {
            _S2094 = true;
        }
        else
        {
            _S2094 = _S1906;
        }
        if(_S2094)
        {
            _S2095 = true;
        }
        else
        {
            _S2095 = collides_0;
        }
        bool _S2326 = !_S2095;
        if(_S2326)
        {
            hit_4 = _S1978;
        }
        FKRay _S2327 = ray_3;
        float _S2328 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S2096 = _S1961;
        }
        else
        {
            _S2096 = false;
        }
        if(_S2096)
        {
            _S2097 = _S1680 == 1U;
        }
        else
        {
            _S2097 = false;
        }
        float _S2329 = _slang_select(_S2097, _S2328,4.294967296e+09f);
        FKHit _S2330 = (fcptTraverseInstanceBVH((_S2327), (_S1847), (_S2329), (!_S1906), (hit_4), (viewed_1)));
        hit_4 = _S2330;
        if(replay_2)
        {
            _S2098 = _S1961;
        }
        else
        {
            _S2098 = false;
        }
        if(_S2098)
        {
            _S2099 = _S1680 == 1U;
        }
        else
        {
            _S2099 = false;
        }
        if(_S2099)
        {
            _S2100 = ((&hit_4)->instance_index) == (_S1688.instance_index);
        }
        else
        {
            _S2100 = false;
        }
        if(_S2100)
        {
            _S2101 = ((&hit_4)->triangle_index) == (_S1688.triangle_index);
        }
        else
        {
            _S2101 = false;
        }
        if(_S2101)
        {
            (&hit_4)->uv = _S1688.uv;
            float _S2331 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2331;
        }
        if(replay_2)
        {
            _S2102 = _S1961;
        }
        else
        {
            _S2102 = false;
        }
        if(_S2102)
        {
            _S2103 = _S1680 == 3U;
        }
        else
        {
            _S2103 = false;
        }
        if(_S2103)
        {
            _S2104 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S2104 = false;
        }
        if(_S2104)
        {
            return _S1676;
        }
        Reservoir _S2332 = chain_1;
        uint _S2333 = filling_2;
        for(;;)
        {
            bool _S2334 = (fcptVaryingUsed());
            if(_S2334)
            {
                _S2105 = _S2333 != 4294967295U;
            }
            else
            {
                _S2105 = false;
            }
            if(_S2105)
            {
                float _S2335 = (fcptMajorant((_S2333)));
                bool _S2336 = _S2335 > 0.0f;
                collides_1 = _S2336;
            }
            else
            {
                bool _S2337 = any_1(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2337;
            }
            if(replay_2)
            {
                _S2106 = _S1961;
            }
            else
            {
                _S2106 = false;
            }
            if(_S2106)
            {
                _S2107 = _S1680 == 1U;
            }
            else
            {
                _S2107 = false;
            }
            if(_S2107)
            {
                _S2108 = collides_1;
            }
            else
            {
                _S2108 = false;
            }
            if(_S2108)
            {
                ended_0 = _S1676;
                diffused_1 = diffused_2;
                min_pdf_3 = min_pdf_4;
                counts_8 = counts_9;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_12 = density_16;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S2109 = true;
                break;
            }
            bool _S2338 = (&prev_1)->rough;
            if(_S2338)
            {
                _S2109 = !collides_1;
            }
            else
            {
                _S2109 = false;
            }
            (&prev_1)->rough = _S2109;
            uint _S2339 = b_7 + 320U;
            bool _S2340 = b_7 == 4294967295U;
            uint _S2341 = _slang_select(_S2340, 384U,_S2339);
            uint _S2342 = stream(_S1699, _S2341);
            uint tracking_1 = _S2342;
            weight_2 = throughput_4;
            glowed_0 = _S1675;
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
                    _S1674 = int(2);
                    break;
                }
                float _S2343 = (&hit_4)->distance;
                if(_S2105)
                {
                    float3  _S2344 = (&ray_3)->origin;
                    float3  _S2345 = (&ray_3)->unit_direction;
                    float _S2346 = (&hit_4)->distance;
                    bool _S2347 = b_10 == 4294967295U;
                    uint _S2348 = _slang_select(_S2347, 0U,b_10);
                    uint _S2349 = (&prev_1)->lobe;
                    uint _S2350 = _slang_select(_S2347, 3U,_S2349);
                    float _S2351 = (fcptTrackMedium((_S2333), (_S2344), (_S2345), (_S2346), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2348), (_S2350), (_S2347)));
                    spread_3 = _S2351;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2352 = noiseAddress(_S1699, b_10);
                        Random _S2353 = draw(_S2352, 10U);
                        float _S2354 = 3.0f * _S2353.value;
                        uint _S2355 = (U32_min((uint(_S2354)), (2U)));
                        float _S2356 = - (F32_log((1.0f - (_S2354 - float(_S2355))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2355);
                        spread_3 = _S2356;
                    }
                    else
                    {
                        spread_3 = _S2343;
                    }
                }
                bool _S2357 = !(spread_3 < ((&hit_4)->distance));
                if(_S2357)
                {
                    _S1674 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S2105)
                {
                    _S2110 = _S1932;
                }
                else
                {
                    _S2110 = false;
                }
                if(_S2110)
                {
                    _S2111 = (b_10 + 1U) <= last_b_0;
                }
                else
                {
                    _S2111 = false;
                }
                if(_S2111)
                {
                    float3  _S2358 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2359 = _S2358 / make_float3 (density_12);
                    float3  _S2360 = sel_8->glow + _S2359;
                    sel_8->glow = _S2360;
                }
                else
                {
                }
                glowed_0 = _S1675;
                uint b_11 = b_10 + 1U;
                bool _S2361 = b_11 > last_b_0;
                if(_S2361)
                {
                    _S2112 = true;
                }
                else
                {
                    bool _S2362 = withinLimits(counts_8, limits_2);
                    _S2112 = !_S2362;
                }
                if(_S2112)
                {
                    _S1674 = int(1);
                    ended_0 = _S1676;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S2363 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2363;
                bool _S2364 = !_S2105;
                if(_S2364)
                {
                    float3  _S2365 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2366 = throughput_11 * _S2365;
                    throughput_9 = _S2366;
                }
                else
                {
                    if(_S1955)
                    {
                        float _S2367 = upsample(weight_2, wavelength_15);
                        float3  _S2368 = throughput_11 * make_float3 (_S2367);
                        throughput_9 = _S2368;
                    }
                    else
                    {
                        float3  _S2369 = throughput_11 * weight_2;
                        throughput_9 = _S2369;
                    }
                }
                uint _S2370 = stream(_S1699, b_11 + 320U);
                tracking_1 = _S2370;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2371 = spread_2 + 3.14159274101257324f;
                if(_S1932)
                {
                    _S2113 = true;
                }
                else
                {
                    bool _S2372 = b_11 == _S1687;
                    if(_S2372)
                    {
                        _S2113 = _S2364;
                    }
                    else
                    {
                        _S2113 = false;
                    }
                }
                if(_S2113)
                {
                    float3  _S2373 = (&ray_3)->origin;
                    float3  _S2374 = (&ray_3)->unit_direction;
                    float3  _S2375 = (&ray_3)->unit_direction;
                    uint _S2376 = noiseAddress(_S1699, b_11);
                    float3  _S2377 = extinction_in_0;
                    float3  _S2378 = extinction_in_0;
                    uint2  _S2379 = make_uint2 (_S2333);
                    float3  _S2380 = (&ray_3)->unit_direction;
                    uint _S2381 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2382 = _S1978;
                    ShadowContext _S2383 = ShadowContext_x24init_0(_S2377, _S2378, _S2379, _S2380, b_11, _S2381, false, spread_3, width_8, &_S2382, false);
                    ShadowContext _S2384 = _S2383;
                    TreeSample _S2385 = sampleLightTree_0(_S2373, _S2374, _S2375, 0.0f, true, _S2376, &_S2384);
                    float _S2386 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2385.dir));
                    bool _S2387 = b_11 < last_b_0;
                    if(_S2387)
                    {
                        _S2114 = (_S2385.density) > 0.0f;
                    }
                    else
                    {
                        _S2114 = false;
                    }
                    float _S2388 = _slang_select(_S2114, _S2386,0.0f);
                    float3  _S2389 = throughput_9 * _S2385.radiance;
                    float _S2390 = powerHeuristic(_S2385.density, _S2388);
                    float3  _S2391 = pathColor(_S2389 * make_float3 (_S2386 * _S2390), spectral_weight_1, wavelength_15);
                    f_15 = _S2391;
                }
                else
                {
                    f_15 = _S1675;
                }
                if(replay_2)
                {
                    _S2114 = b_11 == _S1687;
                }
                else
                {
                    _S2114 = false;
                }
                if(_S2114)
                {
                    bool _S2392 = _S1680 == 2U;
                    if(_S2392)
                    {
                        float _S2393 = resamplingTarget(f_15);
                        _S2115 = _S2393 > 0.0f;
                    }
                    else
                    {
                        _S2115 = false;
                    }
                    if(_S2115)
                    {
                        Shift _S2394 = Shift_x24init_0(f_15, 1.0f);
                        _S1674 = int(1);
                        ended_0 = _S2394;
                        spread_3 = _S2371;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1674 = int(1);
                    ended_0 = _S1676;
                    spread_3 = _S2371;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    _S2115 = b_11 >= last_b_0;
                }
                else
                {
                    _S2115 = false;
                }
                if(_S2115)
                {
                    _S1674 = int(1);
                    ended_0 = _S1676;
                    spread_3 = _S2371;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1932)
                {
                    Reservoir candidate_9 = _S2332;
                    uint _S2395 = extractBits_0(_S2332.path, 24U, 8U);
                    uint _S2396 = insertBits_0(0U, _S2395, 24U, 8U);
                    uint _S2397 = extractBits_0(_S2332.path, 10U, 2U);
                    bool _S2398 = _S2397 == 1U;
                    if(_S2398)
                    {
                        float3  _S2399 = safeDivide(f_15, chain_throughput_1);
                        (&candidate_9)->radiance = _S2399;
                        bool _S2400 = blurs(_S1709, min_pdf_3);
                        uint _S2401 = suffixBounces(counts_8, _S2332.bounces, false, _S2400);
                        (&candidate_9)->bounces = _S2401;
                    }
                    else
                    {
                        uint _S2402 = insertBits_0(_S2396, b_11 + 1U, 5U, 5U);
                        uint _S2403 = insertBits_0(_S2402, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2403;
                    }
                    Reservoir _S2404 = withEnd(candidate_9, 0U, b_11, f_15, counts_8);
                    offer(sel_8, _S2404, f_15 * make_float3 (scale_4) / make_float3 (density_12));
                    float _S2405 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2406 = b_11 >= last_b_0;
                    if(_S2406)
                    {
                        _S2116 = true;
                    }
                    else
                    {
                        bool _S2407 = _S2405 < 1.0f;
                        if(_S2407)
                        {
                            uint _S2408 = noiseAddress(_S1699, b_11);
                            Random _S2409 = draw(_S2408, 8U);
                            _S2116 = _S2405 < (_S2409.value);
                        }
                        else
                        {
                            _S2116 = false;
                        }
                    }
                    if(_S2116)
                    {
                        _S1674 = int(1);
                        ended_0 = _S1676;
                        spread_3 = _S2371;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2410 = density_12 * _S2405;
                    density_12 = _S2410;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2411 = noiseAddress(_S1699, b_11);
                float3  _S2412 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2411, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2412;
                uint _S2413 = taken(counts_8, 18U);
                float _S2414 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2415 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1675, (&ray_3)->origin);
                nee_vertex_1 = _S2415;
                Vertex _S2416 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2416;
                float _S2417 = (&prev_1)->pdf;
                FKRay _S2418 = ray_3;
                FKHit _S2419 = (fcptTraverseInstanceBVH((_S2418), (true), (4.294967296e+09f), (false), (_S1978), (false)));
                hit_4 = _S2419;
                b_10 = b_11;
                throughput_11 = throughput_9;
                counts_8 = _S2413;
                spread_2 = _S2371;
                width_4 = width_8;
                min_pdf_3 = _S2414;
                diffused_1 = false;
                sky_pdf_2 = _S2417;
            }
            if(_S1674 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S2109 = true;
                break;
            }
            ended_0 = _S1676;
            throughput_9 = throughput_11;
            _S2109 = false;
            break;
        }
        if(_S2109)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S2110 = b_10 == b_7;
        }
        else
        {
            _S2110 = false;
        }
        bool _S2420 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2420)
        {
            bool _S2421 = b_10 > last_b_0;
            if(_S2421)
            {
                passed_0 = !straight_0;
            }
            else
            {
                passed_0 = false;
            }
            if(passed_0)
            {
                return _S1676;
            }
            bool _S2422 = blurs(_S1709, min_pdf_3);
            Reservoir _S2423 = chain_1;
            FKRay _S2424 = ray_3;
            Vertex _S2425 = prev_1;
            NEEVertex _S2426 = nee_vertex_1;
            Shift _S2427 = escape_0(r_9, replay_2, _S1687, _S1680, _S1678, _S1681, scale_4, _S1701, &_S2423, chain_throughput_1, b_10, &_S2424, throughput_9, density_12, &_S2425, &_S2426, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2422, sel_8);
            return _S2427;
        }
        FKHit _S2428 = hit_4;
        uint _S2429 = filling_2;
        float3  _S2430 = scatter_in_0;
        float3  _S2431 = extinction_in_0;
        float3  _S2432 = weight_2;
        float3  _S2433 = glowed_0;
        bool _S2434 = b_10 >= last_b_0;
        float3  _S2435 = _slang_select(_S2434, _S1675,_S2433);
        float3  _S2436 = (&ray_3)->origin + make_float3 (_S2428.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2436;
        bool _S2437 = (fcptVaryingUsed());
        if(_S2437)
        {
            _S2111 = _S2429 != 4294967295U;
        }
        else
        {
            _S2111 = false;
        }
        if(_S2111)
        {
            if(_S1932)
            {
                float3  _S2438 = pathColor(throughput_9 * _S2435, spectral_weight_1, wavelength_15);
                float3  _S2439 = _S2438 / make_float3 (density_12);
                float3  _S2440 = sel_8->glow + _S2439;
                sel_8->glow = _S2440;
            }
            else
            {
            }
            float3  _S2441 = throughput_9 * _S2432;
            throughput_11 = _S2441;
        }
        else
        {
            bool _S2442 = any_1(_S2431 > _S1675);
            if(_S2442)
            {
                float3  _S2443 = flightWeight_0(_S2430, _S2431, _S2428.distance, false);
                float3  _S2444 = throughput_9 * _S2443;
                throughput_11 = _S2444;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2428.distance;
        viewed_0 = _S2110;
        width_3 = width_9;
        throughput_3 = throughput_11;
        min_pdf_2 = min_pdf_3;
        counts_7 = counts_8;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2325 = b_10 + 1U;
        raster_1 = _S1835;
        b_7 = _S2325;
        layer_1 = _S2324;
        passed_0 = passes_0;
        diffused_0 = diffused_1;
    }
    return _S1676;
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
    Random _S2445 = pcg(state_4);
    Random _S2446 = pcg(_S2445.state);
    float _S2447 = 6.28318548202514648f * _S2445.value;
    float _S2448 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2446.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2446.state, _S2448 * (F32_cos((_S2447))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2449;
    (&_S2449)->state = state_5;
    (&_S2449)->value = value_2;
    return _S2449;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2450 = normal_distribution(state_6);
    Random _S2451 = normal_distribution(_S2450.state);
    Random _S2452 = normal_distribution(_S2451.state);
    float3  _S2453 = make_float3 (_S2450.value, _S2451.value, _S2452.value);
    float3  _S2454 = ((((_S2453)) * make_float3(rnorm3df(((_S2453)).x, ((_S2453)).y, ((_S2453)).z))));
    return RandomSphere_x24init_0(_S2452.state, _S2454);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_16)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2455 = (F32_abs((dot_0(n_16, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2455)
    {
        float3  _S2456 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2456;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2457 = cross_0(n_16, a_11);
    float3  _S2458 = ((((_S2457)) * make_float3(rnorm3df(((_S2457)).x, ((_S2457)).y, ((_S2457)).z))));
    float3  _S2459 = cross_0(n_16, _S2458);
    return make_float3 (dot_0(v_12, _S2458), dot_0(v_12, n_16), dot_0(v_12, _S2459));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_12;
    float3  _S2460 = p1_0 - p0_0;
    float3  _S2461 = p2_0 - p0_0;
    float2  _S2462 = uv1_0 - uv0_0;
    float2  _S2463 = uv2_0 - uv0_0;
    float _S2464 = _S2462.x;
    float _S2465 = _S2463.y;
    float _S2466 = _S2462.y;
    float _S2467 = _S2463.x;
    float _S2468 = _S2464 * _S2465 - _S2466 * _S2467;
    float _S2469 = 1.0f / _S2468;
    float3  t_13 = (_S2460 * make_float3 (_S2465) - _S2461 * make_float3 (_S2466)) * make_float3 (_S2469);
    float3  _S2470 = (_S2461 * make_float3 (_S2464) - _S2460 * make_float3 (_S2467)) * make_float3 (_S2469);
    for(;;)
    {
        float3  _S2471 = t_13 - n_17 * make_float3 (dot_0(n_17, t_13));
        bool _S2472 = (dot_0(_S2471, _S2471)) > 0.0f;
        if(_S2472)
        {
            float3  _S2473 = ((((_S2471)) * make_float3(rnorm3df(((_S2471)).x, ((_S2471)).y, ((_S2471)).z))));
            t_12 = _S2473;
            break;
        }
        float3  _S2474 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2475 = ((((_S2474)) * make_float3(rnorm3df(((_S2474)).x, ((_S2474)).y, ((_S2474)).z))));
        t_12 = _S2475;
        break;
    }
    bool _S2476 = (dot_0(cross_0(n_17, t_12), _S2470)) > 0.0f;
    if(_S2476)
    {
        float3  _S2477 = negate_0(t_12);
        t_12 = _S2477;
    }
    float3  _S2478 = cross_0(n_17, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2478, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_1)
{
    float3  _S2479 = t1_0 - t0_0;
    float3  _S2480 = t2_2 - t0_0;
    float3  _S2481 = t2_2 - t1_0;
    float _S2482 = (F32_min((length_0(_S2479)), ((F32_min((length_0(_S2480)), (length_0(_S2481)))))));
    float3  _S2483 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2484 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2485 = dot_0(geometry_n_5, _S2484);
    float3  _S2486 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2487 = dot_0(geometry_n_5, _S2486);
    float3  _S2488 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2489 = acos_0(min_1(abs_0(make_float3 (_S2485, _S2487, dot_0(geometry_n_5, _S2488))), make_float3 (1.0f)));
    float3  _S2490 = clamp_1(tan_0(_S2489), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2483 * _S2490, uvw_0), 0.0f, _S2482 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2491 = transmission_2 > 0.0f;
    bool _S2492;
    if(_S2491)
    {
        _S2492 = true;
    }
    else
    {
        float _S2493 = rgb_to_greyscale(translucent_1);
        _S2492 = _S2493 > 0.0f;
    }
    return _S2492;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_18, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2494 = negate_0(in_dir_17);
    float _S2495 = sign_0(dot_0(n_18, _S2494));
    float3  _S2496 = n_18 * make_float3 (_S2495);
    CoatFrame _S2497 = coatFrame(material_34, _S2496);
    float3  _S2498 = make_float3 (0.0f);
    bool _S2499 = (material_34.coat) > 0.0f;
    float3  _S2500 = _slang_select(_S2499, _S2497.normal,_S2498);
    AnisotropicFrame _S2501 = anisotropicFrame(material_34, _S2496);
    SheenProfile _S2502 = sheenProfile(_S2494, _S2496, material_34);
    float3  _S2503 = coatSeries(_S2497, material_34);
    Weights _S2504 = lobeWeights(in_dir_17, _S2494, _S2496, _S2496, _S2500, _S2496, _S2500, _S2501, _S2502, _S2497, _S2503, material_34, eta_i_14, eta_o_13);
    return _S2504;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_19, float u_6)
{
    uint _S2505 = wavelengthStratum(pixel_1, n_19);
    return (float(_S2505) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_0(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_14, float3  out_dir_5, uint p_16, float w_20, float alpha_9, uint nt_0)
{
    uint _S2506 = p_16 % 4U;
    float _S2507 = w_20 * HAIR_WIDTHS_0[_S2506];
    float _S2508 = (F32_asin((clamp_0(dot_0(out_dir_5, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2506] * alpha_9;
    return ((F32_asinh((_S2508 / _S2507))) / (F32_asinh((3.14159274101257324f / _S2507))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_15, float3  out_dir_6, uint np_0)
{
    float3  _S2509 = worldToTangent(out_dir_6, t_15);
    float3  _S2510 = worldToTangent(in_dir_19, t_15);
    return (F32_frac((((F32_atan2((_S2509.z), (_S2509.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2510.z), (1.17549435082228751e-38f - _S2510.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_16, uint p_17, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2511 = worldToTangent(in_dir_20, t_16);
    uint _S2512 = p_17 % 4U;
    float _S2513 = w_21 * HAIR_WIDTHS_0[_S2512];
    float _S2514 = (F32_asin((clamp_0(dot_0(in_dir_20, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2512] * alpha_10 + _S2513 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2513))))));
    float _S2515 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2511.z), (1.17549435082228751e-38f - _S2511.x)));
    float _S2516 = (F32_cos((_S2514)));
    float3  _S2517 = tangentToWorld(make_float3 (_S2516 * (F32_cos((_S2515))), (F32_sin((_S2514))), _S2516 * (F32_sin((_S2515)))), t_16);
    return _S2517;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2518 = make_float3 (0.0f);
    bool _S2519 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2519)
    {
        float3  _S2520 = straightThrough(material_36);
        through_4 = _S2520;
    }
    else
    {
        through_4 = _S2518;
    }
    CoatFrame _S2521 = coatFrame(material_36, n_20);
    bool _S2522 = (_S2521.ior) > 0.0f;
    if(_S2522)
    {
        float _S2523 = fresnel((F32_abs((dot_0(_S2521.normal, toward_1)))), 1.0f, _S2521.ior);
        float3  _S2524 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2523) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2524;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_21, uint offset_7, uint count_10, float wavelength_17, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2525 = closuresPick_0(in_dir_21, n_21, offset_7, count_10, wavelength_17, 0.0f, random_init_1);
    float3  _S2526 = make_float3 (0.0f);
    SampleBSDF _S2527 = SampleBSDF_x24init_0(_S2526, _S2526, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2527;
    bool _S2528 = !((_S2525.total_4) > 0.0f);
    if(_S2528)
    {
        return sample_1;
    }
    SampleBSDF _S2529 = sampleBSDF(in_dir_21, n_21, _S2525.material_26, eta_i_15, eta_o_14, _S2525.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2529;
    float3  _S2530 = (&sample_1)->throughput * make_float3 (_S2525.total_4);
    (&sample_1)->throughput = _S2530;
    bool _S2531 = count_10 > 1U;
    bool _S2532;
    if(_S2531)
    {
        _S2532 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2532 = false;
    }
    if(_S2532)
    {
        float density_17;
        float3  _S2533 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_21, offset_7, count_10, wavelength_17, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_17);
        (&sample_1)->pdf = density_17;
    }
    return sample_1;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_12 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2534 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2535 = !((dot_0(a_12, a_12)) > 0.0f);
    bool _S2536;
    if(_S2535)
    {
        _S2536 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2536 = false;
    }
    float3  a_13;
    float3  b_12;
    if(_S2536)
    {
        Matrix<float, 3, 3>  _S2537 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2538 = _S2537.rows[int(1)] - _S2537.rows[int(0)];
        float3  _S2539 = _S2537.rows[int(2)] - _S2537.rows[int(0)];
        a_13 = _S2538;
        b_12 = _S2539;
    }
    else
    {
        a_13 = a_12;
        b_12 = _S2534;
    }
    float _S2540 = dot_0(a_13, a_13);
    bool _S2541 = !(_S2540 > 0.0f);
    if(_S2541)
    {
        FKRay _S2542 = ray_4;
        float _S2543 = raySphere_0(light_5.position, light_5.variance, &_S2542, max_len_1);
        return _S2543;
    }
    float3  _S2544 = cross_0(a_13, b_12);
    float _S2545 = dot_0(ray_4.unit_direction, _S2544);
    bool _S2546 = !(_S2545 > 0.0f);
    if(_S2546)
    {
        return 4.294967296e+09f;
    }
    float _S2547 = dot_0(light_5.position - ray_4.origin, _S2544) / _S2545;
    bool _S2548 = _S2547 > 0.0000152587890625f;
    if(_S2548)
    {
        _S2536 = _S2547 < max_len_1;
    }
    else
    {
        _S2536 = false;
    }
    bool _S2549 = !_S2536;
    if(_S2549)
    {
        return 4.294967296e+09f;
    }
    float3  _S2550 = ray_4.origin + make_float3 (_S2547) * ray_4.unit_direction - light_5.position;
    float _S2551 = dot_0(_S2550, a_13) / _S2540;
    float _S2552 = dot_0(_S2550, b_12) / dot_0(b_12, b_12);
    float2  _S2553 = make_float2 (_S2551, _S2552);
    float _S2554 = (F32_max((_S2551 * _S2551), (_S2552 * _S2552)));
    float _S2555 = dot_1(_S2553, _S2553);
    bool _S2556 = (a_row_0.w) > 0.0f;
    float _S2557 = _slang_select(_S2556, _S2555,_S2554);
    bool _S2558 = _S2557 <= 1.0f;
    float _S2559 = _slang_select(_S2558, _S2547,4.294967296e+09f);
    return _S2559;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_8, Facets facets_9, float pdf_7)
{
    FKSurface _S2560 = surface_12;
    BSDFMaterial _S2561 = material_37;
    Facets _S2562 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2563 = skyLobes_0(in_dir_22, dir_17, &_S2560, &_S2561, eta_4, is_inside_8, &_S2562, pdf_7, 0U, true, &terms_8, &pdfs_10);
    return _S2563;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_10, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2564 = dom_9;
    Reservoir _S2565 = r_10;
    Shift _S2566 = walk_0(&_S2564, &_S2565, replay_3, scale_5, sel_9);
    return _S2566;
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
        uint _S2567 = size_1 - 1U;
        uint _S2568 = (x_28 + size_1 / 2U) & _S2567;
        bool _S2569 = i_37 < 2U;
        uint _S2570 = _slang_select(_S2569, x_28,_S2568);
        uint l_5 = _S2570;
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
            uint _S2571 = hash(((r_11 ^ (t_17 << 16U)) ^ (k_17 << 28U)) ^ ((i_37 & 1U) << 31U));
            uint _S2572 = l_5 ^ (_S2571 & _S2567);
            uint k_18 = k_17 + 1U;
            l_5 = r_11;
            r_11 = _S2572;
            k_17 = k_18;
        }
        uint _S2573 = l_5 + r_11 * size_1;
        uint _S2574 = size_1 * size_1;
        bool _S2575 = _S2574 >= 65536U;
        if(_S2575)
        {
            uint _S2576 = _S2573 / (_S2574 / 65536U);
            ranks_0[i_37] = _S2576;
        }
        else
        {
            uint _S2577 = 65536U / _S2574;
            uint _S2578 = _S2573 * _S2577;
            ranks_0[i_37] = _S2578;
        }
        uint i_38 = i_37 + 1U;
        i_37 = i_38;
    }
    bool _S2579 = (ranks_0[int(0)]) == 65535U;
    bool _S2580;
    if(_S2579)
    {
        _S2580 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2580 = false;
    }
    bool _S2581 = (ranks_0[int(2)]) == 65535U;
    bool _S2582;
    if(_S2581)
    {
        _S2582 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2582 = false;
    }
    if(_S2580)
    {
        _S2580 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2580 = false;
    }
    if(_S2580)
    {
        _S2580 = true;
    }
    else
    {
        if(_S2582)
        {
            _S2580 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2580 = false;
        }
    }
    uint _S2583 = ranks_0[int(0)];
    uint _S2584 = ranks_0[int(1)];
    uint _S2585 = ranks_0[int(3)];
    uint _S2586 = _slang_select(_S2580, _S2585,_S2584);
    return _S2583 | (_S2586 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2587 = hash(sweep_0 * 7919U + 1U);
    uint _S2588 = size_2 / 16U;
    uint _S2589 = block_0 % _S2588;
    uint _S2590 = block_0 / _S2588;
    uint _S2591 = _S2590 % _S2588;
    uint _S2592 = block_0 / (_S2588 * _S2588);
    uint3  _S2593 = make_uint3 (_S2589, _S2591, _S2592);
    uint3  _S2594 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2593 * make_uint3 (16U) + _S2594 * make_uint3 (8U) + make_uint3 (_S2587 & 7U, (_S2587 >> 3U) & 7U, (_S2587 >> 6U) & 7U);
}

#undef Matrix
