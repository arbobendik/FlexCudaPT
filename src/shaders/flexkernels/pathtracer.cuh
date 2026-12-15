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

static __device__ bool oneSide_0(float3  p_13, float3  n_1, Matrix<float, 3, 3>  t_4)
{
    float3  _S252 = make_float3 (dot_0(n_1, t_4.rows[int(0)] - p_13), dot_0(n_1, t_4.rows[int(1)] - p_13), dot_0(n_1, t_4.rows[int(2)] - p_13));
    bool _S253 = all_1(_S252 > make_float3 (0.0f));
    bool _S254;
    if(_S253)
    {
        _S254 = true;
    }
    else
    {
        _S254 = all_1(_S252 < make_float3 (0.0f));
    }
    return _S254;
}

static __device__ bool triangleSpherical_0(float3  p_14, Matrix<float, 3, 3>  t_5)
{
    float3  _S255 = t_5.rows[int(1)] - t_5.rows[int(0)];
    float3  _S256 = t_5.rows[int(2)] - t_5.rows[int(0)];
    float3  _S257 = cross_0(_S255, _S256);
    float _S258 = dot_0(_S255, _S255);
    float _S259 = dot_0(_S256, _S256);
    float3  _S260 = t_5.rows[int(2)] - t_5.rows[int(1)];
    float _S261 = dot_0(_S260, _S260);
    float3  _S262 = make_float3 (_S258, _S259, _S261);
    float _S263 = dot_0(_S257, t_5.rows[int(0)] - p_14);
    return ((F32_max((_S258), ((F32_max((_S259), (_S261)))))) * dot_0(_S257, _S257)) > (_S263 * _S263);
}

static __device__ float3  safeNormalize_0(float3  v_1)
{
    float _S264 = length_0(v_1);
    float3  _S265 = v_1 / make_float3 (_S264);
    bool _S266 = _S264 != 0.0f;
    float3  _S267 = _slang_select(_S266, _S265,v_1);
    return _S267;
}

static __device__ float triangleSolidAngle_0(float3  p_15, Matrix<float, 3, 3>  t_6)
{
    float3  _S268 = safeNormalize_0(t_6.rows[int(0)] - p_15);
    float3  _S269 = safeNormalize_0(t_6.rows[int(1)] - p_15);
    float3  _S270 = safeNormalize_0(t_6.rows[int(2)] - p_15);
    return 2.0f * (F32_atan2(((F32_abs((dot_0(_S268, cross_0(_S269, _S270)))))), (1.0f + dot_0(_S269, _S270) + dot_0(_S268, _S270) + dot_0(_S268, _S269))));
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S271 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S271 * (F32_sqrt((_S271))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_3, uint j_0, float3  light_point_0)
{
    bool _S272 = j_0 == 4294967295U;
    if(_S272)
    {
        return 0.0f;
    }
    uint4  _S273 = (fcptLightTrail((j_0)));
    uint2  _S274 = uint2 {_S273.x, _S273.y};
    uint n_2 = 0U;
    uint2  trail_0 = _S274;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S275 = (fcptLightNode((n_2)));
        if((_S275.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S276 = (fcptLightSecond((n_2)));
        uint _S277 = n_2 + 1U;
        LightNode _S278 = (fcptLightBounds((_S277)));
        LightNode _S279 = (fcptLightBounds((_S276)));
        uint _S280 = trail_0.x;
        uint _S281 = _S280 & 1U;
        float _S282 = childShare(_S278, _S279, origin_3, smooth_n_1, _S281);
        float probability_2 = probability_1 * _S282;
        bool _S283 = _S281 == 1U;
        uint _S284 = _slang_select(_S283, _S276,_S277);
        uint _S285 = trail_0.y;
        uint2  _S286 = make_uint2 ((_S280 >> 1U) | (_S285 << 31U), _S285 >> 1U);
        n_2 = _S284;
        trail_0 = _S286;
        probability_1 = probability_2;
    }
    bool _S287 = (fcptSlotLeaf((n_2), (j_0)));
    bool _S288 = !_S287;
    bool _S289;
    if(_S288)
    {
        _S289 = true;
    }
    else
    {
        LightNode _S290 = (fcptLightBounds((n_2)));
        float _S291 = importance(_S290, origin_3, smooth_n_1);
        _S289 = !(_S291 > 0.0f);
    }
    if(_S289)
    {
        _S289 = true;
    }
    else
    {
        bool _S292 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S292)
        {
            _S289 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S289 = false;
        }
    }
    if(_S289)
    {
        return 0.0f;
    }
    uint4  _S293 = (fcptLightNode((n_2)));
    bool _S294 = (fcptLampsUsed());
    if(_S294)
    {
        _S289 = (_S293.x) == 2U;
    }
    else
    {
        _S289 = false;
    }
    uint _S295 = _S293.w;
    bool _S296 = (fcptLampsUsed());
    uint _S297 = _slang_select(_S296, _S295,0U);
    bool _S298;
    if(_S289)
    {
        _S298 = _S297 == 0U;
    }
    else
    {
        _S298 = false;
    }
    if(_S298)
    {
        FKLight _S299 = (fcptLight((_S293.y)));
        float _S300 = sphereDensity(_S299.position, _S299.variance, start_3);
        return probability_1 * _S300;
    }
    bool _S301 = !_S289;
    uint triangle_index_2;
    if(_S301)
    {
        uint _S302 = (fcptTriangleOffset((_S293.y)));
        uint _S303 = _S302 + _S293.z;
        triangle_index_2 = _S303;
    }
    else
    {
        triangle_index_2 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S304 = lightShape_0(_S293, triangle_index_2, _S297, start_3);
    bool _S305 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
    if(_S305)
    {
        _S289 = true;
    }
    else
    {
        _S289 = all_1(start_3 == origin_3);
    }
    if(_S289)
    {
        _S289 = true;
    }
    else
    {
        bool _S306 = oneSide_0(origin_3, start_3 - origin_3, _S304);
        _S289 = _S306;
    }
    if(_S301)
    {
        _S298 = _S297 == 0U;
    }
    else
    {
        _S298 = false;
    }
    if(_S298)
    {
    }
    else
    {
        _S289 = false;
    }
    if(_S289)
    {
        bool _S307 = triangleSpherical_0(start_3, _S304);
        _S289 = _S307;
    }
    else
    {
        _S289 = false;
    }
    if(_S289)
    {
        float _S308 = triangleSolidAngle_0(start_3, _S304);
        bool _S309 = _S308 >= 0.00000999999974738f;
        if(_S309)
        {
            return probability_1 / _S308;
        }
    }
    float3  _S310 = cross_0(_S304.rows[int(1)] - _S304.rows[int(0)], _S304.rows[int(2)] - _S304.rows[int(0)]);
    bool _S311 = _S297 == 1U;
    float _S312 = _slang_select(_S311, 8.0f,1.0f);
    bool _S313 = _S297 >= 2U;
    float _S314 = _slang_select(_S313, 6.28318548202514648f,_S312);
    float _S315 = solidAngle(probability_1, _S310 * make_float3 (_S314), light_point_0 - start_3);
    return _S315;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S316 = (fcptEnvironmentMapSize());
    bool _S317 = all_0(_S316 > make_uint2 (1U));
    if(_S317)
    {
        float3  _S318 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S318;
    }
    float3  _S319 = (fcptAmbient());
    return _S319;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S320 = (fcptEnvironmentCdfSize());
    bool _S321 = !all_0(_S320 > make_uint2 (1U));
    if(_S321)
    {
        return false;
    }
    uint2  _S322 = (fcptEnvironmentMapSize());
    return all_0(_S322 > make_uint2 (1U));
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
    uint2  _S323 = (fcptEnvironmentCdfSize());
    uint2  _S324 = _S323 - make_uint2 (1U, 0U);
    float3  _S325 = skyFrame_0(dir_4);
    float2  _S326 = make_float2 ((F32_atan2((- _S325.z), (- _S325.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S325.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S327 = make_float2 ((float)_S324.x, (float)_S324.y);
    float2  _S328 = _S326 * _S327;
    uint2  _S329 = make_uint2 ((uint)_S328.x, (uint)_S328.y);
    uint2  _S330 = min_0(_S329, _S324 - make_uint2 (1U));
    float4  _S331 = (fcptEnvironmentCdf((_S330)));
    float _S332 = _S331.y;
    uint _S333 = _S324.x;
    float4  _S334 = (fcptEnvironmentCdf((make_uint2 (_S333, _S330.y))));
    float _S335 = _S332 * _S334.y;
    return _S335 * float(_S333 * _S324.y) / (19.73921012878417969f * length_1(float2 {_S325.x, _S325.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S336 = pdf_0 <= 0.0f;
    bool _S337;
    if(_S336)
    {
        _S337 = true;
    }
    else
    {
        bool _S338 = environmentMapped_0();
        _S337 = !_S338;
    }
    if(_S337)
    {
        return 1.0f;
    }
    float _S339 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S339);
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
    uint _S340 = hash(index_0);
    uint _S341 = hash(seed_3 ^ _S340);
    return _S341;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S342 = address_0 >> 22U;
    uint _S343 = _S342 / 32U;
    uint _S344 = (fkBlueNoiseSize());
    uint _S345 = variable_0 & 2147483647U;
    uint _S346 = stream(_S343, _S345);
    uint2  _S347 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S348 = noiseOffset(_S345, _S344);
    uint2  _S349 = _S347 + _S348;
    uint2  _S350 = noiseOffset(4096U + _S343, _S344);
    uint2  _S351 = (_S349 + _S350 + make_uint2 (_S346, _S346 >> 16U)) & make_uint2 (_S344 - 1U);
    uint _S352 = (fkBlueNoise((_S351.x), (_S351.y), ((_S342 + ((_S343 * 2654435769U) >> 27U)) % 32U)));
    return _S352;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S353;
    (&_S353)->state = state_0;
    (&_S353)->value = value_0;
    return _S353;
}

__device__ Random pcg(uint state_1)
{
    uint _S354 = hash(state_1);
    float value_1 = float(_S354 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S354, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S355 = noiseTexel_0(address_1, variable_1);
    bool _S356 = _S355 == 4294967295U;
    if(_S356)
    {
        uint _S357 = stream(address_1, variable_1);
        Random _S358 = pcg(_S357);
        Random _S359 = pcg(_S358.state);
        return make_float2 (_S358.value, _S359.value);
    }
    float _S360 = noiseValue_0(_S355);
    float _S361 = noiseValue_0(_S355 >> 16U);
    return make_float2 (_S360, _S361);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S362;
    (&_S362)->dir = dir_6;
    (&_S362)->radiance = radiance_0;
    (&_S362)->color = color_0;
    (&_S362)->random_state = random_state_2;
    return _S362;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S363 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S364 = (U32_min((uint(_S363)), (79U)));
    uint _S365 = 3U * _S364;
    float3  _S366 = make_float3 (SPECTRAL_PRIMARIES_0[_S365], SPECTRAL_PRIMARIES_0[_S365 + 1U], SPECTRAL_PRIMARIES_0[_S365 + 2U]);
    float3  _S367 = make_float3 (SPECTRAL_PRIMARIES_0[_S365 + 3U], SPECTRAL_PRIMARIES_0[_S365 + 4U], SPECTRAL_PRIMARIES_0[_S365 + 5U]);
    return dot_0(rgb_0, _S366 + (_S367 - _S366) * make_float3 (_S363 - float(_S364)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S368 = upsample(material_0.albedo, wavelength_1);
    float3  _S369 = make_float3 (_S368);
    (&at_0)->albedo = _S369;
    float _S370 = upsample(material_0.emissive, wavelength_1);
    float3  _S371 = make_float3 (_S370);
    (&at_0)->emissive = _S371;
    float _S372 = upsample(material_0.absorption, wavelength_1);
    float3  _S373 = make_float3 (_S372);
    (&at_0)->absorption = _S373;
    float _S374 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S375 = make_float3 (_S374);
    (&at_0)->specular_tint = _S375;
    float _S376 = upsample(material_0.translucent, wavelength_1);
    float3  _S377 = make_float3 (_S376);
    (&at_0)->translucent = _S377;
    float _S378 = upsample(material_0.sheen, wavelength_1);
    float3  _S379 = make_float3 (_S378);
    (&at_0)->sheen = _S379;
    float _S380 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S381 = make_float3 (_S380);
    (&at_0)->coat_tint = _S381;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S382 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S382)
    {
        BSDFMaterial _S383 = atWavelength(material_1, wavelength_2);
        at_1 = _S383;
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
    float _S384 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S384;
    float _S385 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S385;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_12)
{
    return - x_12;
}

static __device__ float sign_0(float e_0)
{
    bool _S386 = e_0 < 0.0f;
    float _S387 = _slang_select(_S386, -1.0f,0.0f);
    bool _S388 = e_0 > 0.0f;
    float _S389 = _slang_select(_S388, 1.0f,_S387);
    return _S389;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S390;
    (&_S390)->tangent = tangent_0;
    (&_S390)->alphas = alphas_0;
    return _S390;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S391;
    float _S392 = material_3.roughness;
    float _S393 = _S392 * _S392;
    bool _S394 = (material_3.anisotropy) == 0.0f;
    bool _S395;
    if(_S394)
    {
        _S395 = true;
    }
    else
    {
        _S395 = !(_S393 > 0.0f);
    }
    if(_S395)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S396 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S397 = (dot_0(_S396, _S396)) > 0.0f;
        if(_S397)
        {
            float3  _S398 = ((((_S396)) * make_float3(rnorm3df(((_S396)).x, ((_S396)).y, ((_S396)).z))));
            _S391 = _S398;
            break;
        }
        float3  _S399 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S400 = ((((_S399)) * make_float3(rnorm3df(((_S399)).x, ((_S399)).y, ((_S399)).z))));
        _S391 = _S400;
        break;
    }
    float _S401 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S402 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S403 = 1.0f / _S402;
    bool _S404 = (material_3.anisotropy) < 0.0f;
    float _S405 = _slang_select(_S404, _S403,_S402);
    return AnisotropicFrame_x24init_0(_S391 * make_float3 ((F32_cos((_S401)))) + cross_0(n_i_0, _S391) * make_float3 ((F32_sin((_S401)))), make_float2 (_S393 / _S405, _S393 * _S405));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_7, float3  n_3)
{
    return make_float3 (dot_0(w_0, t_7), dot_0(w_0, cross_0(n_3, t_7)), dot_0(w_0, n_3));
}

static __device__ float unshared_0(float x_13)
{
    return x_13;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S406 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S407 = ((((_S406)) * make_float3(rnorm3df(((_S406)).x, ((_S406)).y, ((_S406)).z))));
    float _S408 = _S407.x;
    float _S409 = _S407.y;
    float _S410 = _S408 * _S408 + _S409 * _S409;
    float3  _S411 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S412 = make_float3 (- _S409, _S408, 0.0f);
    float _S413 = (rsqrtf((_S410)));
    float3  _S414 = _S412 * make_float3 (_S413);
    bool _S415 = _S410 > 0.0f;
    float3  _S416 = _slang_select(_S415, _S414,_S411);
    float3  _S417 = cross_0(_S407, _S416);
    float _S418 = (F32_sqrt((U1_0)));
    float _S419 = 6.28318548202514648f * U2_0;
    float _S420 = _S418 * (F32_cos((_S419)));
    float t2_0 = _S418 * (F32_sin((_S419)));
    float _S421 = 0.5f * (1.0f + _S407.z);
    float t2_1 = (1.0f - _S421) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S420 * _S420)))))) + _S421 * t2_0;
    float3  _S422 = make_float3 (_S420) * _S416 + make_float3 (t2_1) * _S417;
    float _S423 = unshared_0(_S420);
    float _S424 = unshared_0(_S420);
    float3  _S425 = _S422 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S423 * _S424 - t2_1 * t2_1))))))) * _S407;
    float3  _S426 = make_float3 (alpha_0 * _S425.x, alpha_0 * _S425.y, (F32_max((0.0f), (_S425.z))));
    float3  _S427 = ((((_S426)) * make_float3(rnorm3df(((_S426)).x, ((_S426)).y, ((_S426)).z))));
    return _S427;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_2, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S428 = drawPair(*random_state_3, first_1);
    bool _S429 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S429)
    {
        float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S430 = (F32_abs((dot_0(n_i_1, a_3)))) > 0.9999847412109375f;
        if(_S430)
        {
            float3  _S431 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S431;
        }
        else
        {
            tangent_1 = a_3;
        }
        float3  _S432 = cross_0(n_i_1, tangent_1);
        float3  _S433 = ((((_S432)) * make_float3(rnorm3df(((_S432)).x, ((_S432)).y, ((_S432)).z))));
        float2  _S434 = make_float2 (alpha_1);
        tangent_1 = _S433;
        alphas_1 = _S434;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S435 = anisotropicLocal(v_2, tangent_1, n_i_1);
    float _S436 = alphas_1.x;
    float _S437 = alphas_1.y;
    float3  _S438 = sampleGGXVNDF(make_float3 (_S436 * _S435.x, _S437 * _S435.y, _S435.z), 1.0f, _S428.x, _S428.y);
    float3  _S439 = make_float3 (_S436 * _S438.x, _S437 * _S438.y, _S438.z);
    float3  _S440 = ((((_S439)) * make_float3(rnorm3df(((_S439)).x, ((_S439)).y, ((_S439)).z))));
    return make_float3 (_S440.x) * tangent_1 + make_float3 (_S440.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S440.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S441;
    (&_S441)->normal = normal_3;
    (&_S441)->alpha = alpha_2;
    (&_S441)->ior = ior_0;
    return _S441;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_4)
{
    CoatFrame _S442 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S443 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S443)
    {
        float3  _S444 = material_4.coat_normal;
        bool _S445 = (dot_0(_S444, _S444)) > 0.0f;
        float3  n_c_0;
        if(_S445)
        {
            float3  _S446 = material_4.coat_normal;
            float3  _S447 = ((((_S446)) * make_float3(rnorm3df(((_S446)).x, ((_S446)).y, ((_S446)).z))));
            n_c_0 = _S447;
        }
        else
        {
            n_c_0 = n_4;
        }
        float _S448 = sign_0(dot_0(n_c_0, n_4));
        float _S449 = material_4.coat_roughness;
        CoatFrame _S450 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S448), _S449 * _S449, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S450;
    }
    else
    {
        frame_1 = _S442;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_3, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S451 = !((dot_0(coat_frame_0.normal, v_3)) > 0.0f);
    if(_S451)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S452 = sampleHalfVector(v_3, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S452;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S453;
    (&_S453)->h = h_0;
    (&_S453)->coat_h = coat_h_0;
    return _S453;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_5, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S454 = negate_0(in_dir_0);
    float _S455 = sign_0(dot_0(n_5, _S454));
    float3  _S456 = n_5 * make_float3 (_S455);
    uint state_3 = random_state_5;
    float _S457 = material_5.roughness;
    float _S458 = _S457 * _S457;
    AnisotropicFrame _S459 = anisotropicFrame(material_5, _S456);
    float3  _S460 = sampleHalfVector(_S454, _S456, _S458, _S459, &state_3, 0U);
    CoatFrame _S461 = coatFrame(material_5, _S456);
    float3  _S462 = coatHalf(_S454, _S461, random_state_5);
    return Facets_x24init_0(_S460, _S462);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S463;
    (&_S463)->on = on_0;
    (&_S463)->albedo = albedo_0;
    return _S463;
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
    SheenProfile _S464 = SheenProfile_x24init_0(false, 0.0f);
    float _S465 = rgb_to_greyscale(material_6.sheen);
    bool _S466 = _S465 > 0.0f;
    SheenProfile profile_0;
    if(_S466)
    {
        float _S467 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_4)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S468 = (U32_min((uint(_S467)), (22U)));
        float _S469 = (F32_sqrt((0.05000000074505806f)));
        float _S470 = (F32_sqrt((0.00999999977648258f)));
        bool _S471 = (material_6.velvet) > 0.0f;
        float _S472 = _slang_select(_S471, _S470,_S469);
        float _S473 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S472, 1.0f) - _S472) / (1.0f - _S472) * 23.0f;
        uint _S474 = (U32_min((uint(_S473)), (22U)));
        uint _S475 = _S468 * 24U + _S474;
        float _S476 = _S467 - float(_S468);
        float _S477 = _S473 - float(_S474);
        if(_S471)
        {
            uint _S478 = _S475 + 24U;
            float _S479 = VELVET_ALBEDO_0[_S475] + (VELVET_ALBEDO_0[_S478] - VELVET_ALBEDO_0[_S475]) * _S476;
            uint _S480 = _S475 + 1U;
            float _S481 = VELVET_ALBEDO_0[_S480] + (VELVET_ALBEDO_0[_S478 + 1U] - VELVET_ALBEDO_0[_S480]) * _S476;
            SheenProfile _S482 = SheenProfile_x24init_0(true, _S479 + (_S481 - _S479) * _S477);
            profile_0 = _S482;
        }
        else
        {
            uint _S483 = _S475 + 24U;
            float _S484 = SHEEN_ALBEDO_0[_S475] + (SHEEN_ALBEDO_0[_S483] - SHEEN_ALBEDO_0[_S475]) * _S476;
            uint _S485 = _S475 + 1U;
            float _S486 = SHEEN_ALBEDO_0[_S485] + (SHEEN_ALBEDO_0[_S483 + 1U] - SHEEN_ALBEDO_0[_S485]) * _S476;
            SheenProfile _S487 = SheenProfile_x24init_0(true, (F32_exp((_S484 + (_S486 - _S484) * _S477))));
            profile_0 = _S487;
        }
    }
    else
    {
        profile_0 = _S464;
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
    float3  _S488 = make_float3 (0.0f);
    bool _S489 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S489)
    {
        float _S490 = coat_frame_1.ior * coat_frame_1.ior;
        float _S491 = _S490 * _S490;
        float _S492 = coat_frame_1.ior - 1.0f;
        float _S493 = coat_frame_1.ior + 1.0f;
        float _S494 = _S490 - 1.0f;
        float _S495 = _S490 + 1.0f;
        float _S496 = _S491 - 1.0f;
        float _S497 = _S495 * _S496;
        float _S498 = 0.5f + _S492 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S493 * _S493) + _S490 * _S494 * _S494 / (_S495 * _S495 * _S495) * (F32_log((_S492 / _S493))) - 2.0f * _S490 * coat_frame_1.ior * (_S490 + 2.0f * coat_frame_1.ior - 1.0f) / _S497 + 8.0f * _S491 * (_S491 + 1.0f) / (_S497 * _S496) * (F32_log((coat_frame_1.ior)));
        float _S499 = 1.0f - (1.0f - _S498) / _S490;
        float3  _S500 = make_float3 (1.0f) - material_7.albedo;
        float3  _S501 = clamp_1(material_7.albedo + _S500 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S500 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S488, make_float3 (1.0f));
        float3  _S502 = mix_0(material_7.albedo, _S501, material_7.metallic);
        float3  _S503 = material_7.coat_tint;
        float3  _S504 = _S503 * _S503 * make_float3 (1.0f - _S499) / (make_float3 (1.0f) - _S502 * make_float3 (_S499));
        series_0 = _S504;
    }
    else
    {
        series_0 = _S488;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S505 = negate_0(in_dir_1);
    float3  _S506 = _S505 + out_dir_0;
    float3  _S507 = ((((_S506)) * make_float3(rnorm3df(((_S506)).x, ((_S506)).y, ((_S506)).z))));
    return _S507;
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
    float _S508 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S509 = eta_i_0 / eta_o_0 * _S508;
    bool _S510 = _S509 < 1.0f;
    float kr_0;
    if(_S510)
    {
        float _S511 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S509 * _S509))))));
        bool _S512 = eta_i_0 == eta_o_0;
        float _S513 = _slang_select(_S512, cos_theta_0,_S511);
        float _S514 = eta_o_0 * cos_theta_0;
        float _S515 = eta_i_0 * _S513;
        float _S516 = (_S514 - _S515) / (_S514 + _S515);
        float _S517 = eta_i_0 * cos_theta_0;
        float _S518 = eta_o_0 * _S513;
        float _S519 = (_S517 - _S518) / (_S517 + _S518);
        float _S520 = (_S516 * _S516 + _S519 * _S519) / 2.0f;
        kr_0 = _S520;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_7, float3  n_6, float eta_0)
{
    float _S521 = dot_0(n_6, i_7);
    float _S522 = 1.0f - eta_0 * eta_0 * (1.0f - _S521 * _S521);
    if(_S522 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S521 + (F32_sqrt((_S522)))) * n_6;
}

static __device__ float3  reflect_0(float3  i_8, float3  n_7)
{
    return i_8 - make_float3 (2.0f * dot_0(n_7, i_8)) * n_7;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S523 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S523 / (_S523 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S523)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S524 = !(alpha_3 > 0.0f);
    if(_S524)
    {
        return 1.0f;
    }
    float _S525 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S525 + (1.0f - _S525) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S526 = (frame_2.alphas.x) > 0.0f;
    if(_S526)
    {
        float3  _S527 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S528 = anisotropicG1(_S527, frame_2.alphas);
        return _S528;
    }
    float _S529 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S529;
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
    HalfTerms_0 _S530;
    (&_S530)->v_dot_h_0 = v_dot_h_1;
    (&_S530)->refracted_1 = refracted_2;
    (&_S530)->F_dielectric_0 = F_dielectric_1;
    (&_S530)->G1_l_0 = G1_l_1;
    return _S530;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S531;
    (&_S531)->coat_0 = coat_1;
    (&_S531)->up_0 = up_1;
    (&_S531)->through_0 = through_1;
    return _S531;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_5, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S532 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S533 = (F32_abs((dot_0(v_5, coat_h_1))));
    float _S534 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S533 * _S533), (0.0f))))));
    float _S535 = (F32_sqrt(((F32_max((1.0f - _S534 * _S534), (0.0f))))));
    float _S536 = _slang_select(behind_0, _S535,_S533);
    float _S537 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S538 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S539 = fresnel(_S536, _S537, _S538);
    float _S540 = smithG1(coat_frame_2.alpha, _S532);
    float _S541 = _S539 * _S540;
    bool _S542 = _S532 > 0.0f;
    float _S543 = _slang_select(_S542, _S541,0.0f);
    return _S543;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S544;
    (&_S544)->v_dot_h = v_dot_h_2;
    (&_S544)->refracted = refracted_3;
    (&_S544)->F = F_0;
    (&_S544)->reflect_weight = reflect_weight_0;
    (&_S544)->diffuse_weight = diffuse_weight_0;
    (&_S544)->refract_weight = refract_weight_0;
    (&_S544)->p_diffuse = p_diffuse_0;
    (&_S544)->p_reflect = p_reflect_0;
    (&_S544)->p_refract = p_refract_0;
    (&_S544)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S544)->p_toon = p_toon_0;
    (&_S544)->sheen = sheen_0;
    (&_S544)->toon = toon_0;
    (&_S544)->coat = coat_2;
    (&_S544)->p_coat = p_coat_0;
    (&_S544)->translucent_share = translucent_share_0;
    return _S544;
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
    float _S545 = rgb_to_greyscale(material_8.translucent);
    float _S546 = rgb_to_greyscale(material_8.albedo);
    float _S547 = _S545 / (_S546 + _S545);
    bool _S548 = _S545 > 0.0f;
    float _S549 = _slang_select(_S548, _S547,0.0f);
    return _S549;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_6, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S550 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S551 = _S550 * _S550;
    float _S552 = (1.0f + _S550) / (1.0f - _S550);
    float3  _S553 = make_float3 (1.0f);
    float3  _S554 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S555 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S556 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S555);
        float _S557 = rgb_to_greyscale(material_9.sheen);
        float _S558 = _S557 * _S555;
        float3  _S559 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S558;
        sheen_1 = _S559;
        scale_1 = _S556;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S554;
        scale_1 = _S553;
    }
    float _S560 = (F32_abs((material_9.toon.x)));
    bool _S561 = _S560 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S561)
    {
        float _S562 = (F32_min((_S560), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S562);
        float _S563 = rgb_to_greyscale(material_9.albedo);
        float _S564 = _S562 * _S563;
        float3  _S565 = make_float3 (_S562) * material_9.albedo;
        toon_component_0 = _S564;
        toon_1 = _S565;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S554;
    }
    bool _S566 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S566)
    {
        float _S567 = frame_3.alphas.x;
        float _S568 = (F32_sqrt(((F32_min((_S567), (frame_3.alphas.y))))));
        bool _S569 = _S567 > 0.0f;
        float _S570 = _slang_select(_S569, _S568,material_9.roughness);
        float _S571 = _S570 * _S570;
        float _S572 = (F32_pow((_S571), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S571) / (1.0f + 1.28094995021820068f * _S571);
        bool _S573 = _S571 > 0.0f;
        float _S574 = _slang_select(_S573, _S572,0.0f);
        float _S575 = clamp_0(dot_0(n_i_4, v_6), 0.0f, 1.0f);
        float _S576 = _S571 * _S570;
        float _S577 = (F32_min((1.00064504146575928f - _S570 * (0.00375499995425344f + _S575 * (-0.04133399948477745f + _S575 * (-0.90938502550125122f + _S575 * 0.35275399684906006f))) - _S571 * (0.27602800726890564f + _S575 * (1.27023398876190186f + _S575 * 0.04740000143647194f)) - _S576 * (0.31452900171279907f - _S575 * 0.34830701351165771f) + _S576 * _S570 * 0.27229699492454529f), (1.0f)));
        float3  _S578 = make_float3 (1.0f) - material_9.albedo;
        float3  _S579 = clamp_1(material_9.albedo + _S578 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S578 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S554, _S553);
        float3  _S580 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S579 * make_float3 (_S574)), make_float3 (1.0f / (F32_max((_S577), (0.0000152587890625f)))));
        rebounce_0 = _S580;
    }
    else
    {
        rebounce_0 = _S553;
    }
    float _S581 = dot_0(h_1, v_6);
    float _S582 = (F32_abs((_S581)));
    bool _S583 = eta_i_2 > eta_o_1;
    float _S584 = _slang_select(_S583, _S552,1.0f);
    float _S585 = _slang_select(_S583, 1.0f,_S552);
    float _S586 = fresnel(_S582, _S584, _S585);
    float _S587 = eta_i_2 * eta_i_2;
    float _S588 = eta_o_1 * eta_o_1;
    bool _S589 = (_S587 * (1.0f - _S581 * _S581)) >= _S588;
    float3  _S590 = material_9.specular_tint * make_float3 (_S551);
    float3  _S591 = make_float3 (1.0f) - _S590;
    float _S592 = 1.0f - _S551;
    float3  _S593 = _S590 + _S591 * make_float3 (_S586 - _S551) / make_float3 (_S592);
    float3  _S594 = _slang_select(_S589, _S553,_S593);
    bool _S595 = (material_9.transmission) > 0.0f;
    bool _S596;
    if(_S595)
    {
        _S596 = !_S589;
    }
    else
    {
        _S596 = false;
    }
    float3  refracted_4;
    if(_S596)
    {
        float _S597 = eta_i_2 / eta_o_1;
        float3  _S598 = refract_0(in_dir_3, h_1, _S597);
        float3  _S599 = ((((_S598)) * make_float3(rnorm3df(((_S598)).x, ((_S598)).y, ((_S598)).z))));
        refracted_4 = _S599;
    }
    else
    {
        refracted_4 = _S554;
    }
    float _S600 = 1.0f - material_9.metallic;
    float _S601 = (1.0f - material_9.transmission) * _S600;
    bool _S602 = _S601 > 0.0f;
    float G1_l_2;
    if(_S602)
    {
        float _S603 = material_9.roughness;
        float _S604 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S603 * _S603, frame_3);
        G1_l_2 = _S604;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S605 = HalfTerms_x24init_0(_S581, refracted_4, _S594, G1_l_2);
    CoatLayer_0 _S606 = CoatLayer_x24init_0(_S554, _S553, _S553);
    bool _S607 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S607)
    {
        float _S608 = coatFresnel(in_dir_3, v_6, coat_h_2, coat_frame_3, eta_i_2, _S583);
        float _S609 = material_9.coat * _S608;
        float3  _S610 = material_9.coat_tint;
        float3  _S611 = _S610 * _S610;
        float3  _S612 = _slang_select(_S583, _S611,_S553);
        float3  _S613 = make_float3 (_S609) * _S612;
        float _S614 = 1.0f - _S608;
        bool _S615 = !_S583;
        float3  _S616 = _slang_select(_S615, coat_series_0,_S553);
        float3  _S617 = mix_0(_S553, make_float3 (_S614) * _S616, material_9.coat);
        float3  _S618 = mix_0(_S553, make_float3 (_S614) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S619 = CoatLayer_x24init_0(_S613, _S617, _S618);
        layer_0 = _S619;
    }
    else
    {
        layer_0 = _S606;
    }
    float3  _S620 = scale_1 * layer_0.coat_0;
    float _S621 = rgb_to_greyscale(_S620);
    float3  F_metal_0;
    if(_S566)
    {
        float _S622 = (F32_min(((F32_abs((_S605.v_dot_h_0)))), (1.0f)));
        float _S623 = 1.0f - _S622;
        float _S624 = _S623 * _S623;
        float3  _S625 = make_float3 (1.0f) - material_9.albedo;
        float3  _S626 = material_9.albedo + _S625 * make_float3 (0.46266436576843262f);
        float3  _S627 = clamp_1(material_9.albedo + _S625 * make_float3 (_S624) * make_float3 (_S624) * make_float3 (_S623) - (make_float3 (1.0f) - material_9.specular_tint) * _S626 * make_float3 (_S622) * make_float3 (_S624) * make_float3 (_S624) * make_float3 (_S624) * make_float3 (17.65138435363769531f), _S554, _S553);
        F_metal_0 = _S627;
    }
    else
    {
        F_metal_0 = _S554;
    }
    float3  _S628 = mix_0(_S605.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S629 = layer_0;
    float3  F_1 = _S628 * scale_1 * layer_0.up_0;
    float _S630 = rgb_to_greyscale(F_1);
    float3  _S631 = make_float3 (_S601) * (make_float3 (1.0f) - _S605.F_dielectric_0 * make_float3 (_S605.G1_l_0)) * scale_1;
    float3  _S632 = _S631 * _S629.up_0;
    float _S633 = material_9.transmission * _S600;
    float3  _S634 = make_float3 (_S633) * (make_float3 (1.0f) - _S605.F_dielectric_0) * scale_1;
    CoatLayer_0 _S635 = layer_0;
    float3  _S636 = _S634 * layer_0.through_0;
    float _S637 = (F32_max((_S630), (0.0f)));
    float _S638 = rgb_to_greyscale(_S632);
    float _S639 = (F32_max((_S638), (0.0f)));
    float _S640 = rgb_to_greyscale(_S636);
    float _S641 = length_0(_S605.refracted_1);
    float _S642 = sign_0(_S641);
    float _S643 = (F32_max((_S640 * _S642), (0.0f)));
    float _S644 = _S637 + _S639 + _S643 + toon_component_0 + _S621;
    float _S645 = (F32_min((sheen_component_0), (1.0f)));
    bool _S646 = sheen_component_0 > 0.0f;
    if(_S646)
    {
        _S596 = !(_S644 > 0.0f);
    }
    else
    {
        _S596 = false;
    }
    float _S647 = _slang_select(_S596, 1.0f,_S645);
    float _S648 = (1.0f - _S647) / (F32_max((_S644), (0.0000152587890625f)));
    float _S649 = _S639 * _S648;
    float _S650 = _S637 * _S648;
    float _S651 = _S643 * _S648;
    Weights _S652 = Weights_x24init_0(_S605.v_dot_h_0, _S605.refracted_1, F_1, 1.0f, _S632, _S636, _S649, _S650, _S651, _S647, toon_component_0 * _S648, sheen_1, toon_1, _S620, _S621 * _S648, 0.0f);
    bool _S653 = any_1(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S653)
    {
        float _S654 = dot_0(ggx_n_0, v_6);
        float _S655 = (F32_abs((_S654)));
        float _S656 = _slang_select(_S583, _S552,1.0f);
        float _S657 = _slang_select(_S583, 1.0f,_S552);
        float _S658 = fresnel(_S655, _S656, _S657);
        bool _S659 = (_S587 * (1.0f - _S654 * _S654)) >= _S588;
        float3  _S660 = _S590 + _S591 * make_float3 (_S658 - _S551) / make_float3 (_S592);
        float3  _S661 = _slang_select(_S659, _S553,_S660);
        if(_S595)
        {
            _S596 = !_S659;
        }
        else
        {
            _S596 = false;
        }
        if(_S596)
        {
            float _S662 = eta_i_2 / eta_o_1;
            float3  _S663 = refract_0(in_dir_3, ggx_n_0, _S662);
            float3  _S664 = ((((_S663)) * make_float3(rnorm3df(((_S663)).x, ((_S663)).y, ((_S663)).z))));
            refracted_4 = _S664;
        }
        else
        {
            refracted_4 = _S554;
        }
        if(_S602)
        {
            float _S665 = material_9.roughness;
            float _S666 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S665 * _S665, frame_3);
            G1_l_2 = _S666;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S667 = HalfTerms_x24init_0(_S654, refracted_4, _S661, G1_l_2);
        float _S668 = rgb_to_greyscale(_S620);
        if(_S566)
        {
            float _S669 = (F32_min(((F32_abs((_S667.v_dot_h_0)))), (1.0f)));
            float _S670 = 1.0f - _S669;
            float _S671 = _S670 * _S670;
            float3  _S672 = make_float3 (1.0f) - material_9.albedo;
            float3  _S673 = material_9.albedo + _S672 * make_float3 (0.46266436576843262f);
            float3  _S674 = clamp_1(material_9.albedo + _S672 * make_float3 (_S671) * make_float3 (_S671) * make_float3 (_S670) - (make_float3 (1.0f) - material_9.specular_tint) * _S673 * make_float3 (_S669) * make_float3 (_S671) * make_float3 (_S671) * make_float3 (_S671) * make_float3 (17.65138435363769531f), _S554, _S553);
            F_metal_0 = _S674;
        }
        else
        {
            F_metal_0 = _S554;
        }
        float3  _S675 = mix_0(_S667.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S675 * scale_1 * _S629.up_0;
        float _S676 = rgb_to_greyscale(F_2);
        float3  _S677 = make_float3 (_S601) * (make_float3 (1.0f) - _S667.F_dielectric_0 * make_float3 (_S667.G1_l_0)) * scale_1 * _S629.up_0;
        float3  _S678 = make_float3 (_S633) * (make_float3 (1.0f) - _S667.F_dielectric_0) * scale_1 * _S635.through_0;
        float _S679 = (F32_max((_S676), (0.0f)));
        float _S680 = rgb_to_greyscale(_S677);
        float _S681 = (F32_max((_S680), (0.0f)));
        float _S682 = rgb_to_greyscale(_S678);
        float _S683 = sign_0(length_0(_S667.refracted_1));
        float _S684 = (F32_max((_S682 * _S683), (0.0f)));
        float _S685 = _S679 + _S681 + _S684 + toon_component_0 + _S668;
        if(_S646)
        {
            _S596 = !(_S685 > 0.0f);
        }
        else
        {
            _S596 = false;
        }
        float _S686 = _slang_select(_S596, 1.0f,_S645);
        float _S687 = (1.0f - _S686) / (F32_max((_S685), (0.0000152587890625f)));
        float _S688 = _S681 * _S687;
        float _S689 = _S679 * _S687;
        float _S690 = _S684 * _S687;
        Weights _S691 = Weights_x24init_0(_S667.v_dot_h_0, _S667.refracted_1, F_2, 1.0f, _S677, _S678, _S688, _S689, _S690, _S686, toon_component_0 * _S687, sheen_1, toon_1, _S620, _S668 * _S687, 0.0f);
        leaving_0 = _S691;
    }
    else
    {
        leaving_0 = _S652;
    }
    bool _S692 = any_1(coat_n_0 != coat_h_2);
    if(_S692)
    {
        _S596 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S596 = false;
    }
    Weights coated_0;
    if(_S596)
    {
        bool _S693 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S693)
        {
            float _S694 = coatFresnel(in_dir_3, v_6, coat_n_0, coat_frame_3, eta_i_2, _S583);
            float _S695 = material_9.coat * _S694;
            float3  _S696 = material_9.coat_tint;
            float3  _S697 = _S696 * _S696;
            float3  _S698 = _slang_select(_S583, _S697,_S553);
            float3  _S699 = make_float3 (_S695) * _S698;
            float _S700 = 1.0f - _S694;
            bool _S701 = !_S583;
            float3  _S702 = _slang_select(_S701, coat_series_0,_S553);
            float3  _S703 = mix_0(_S553, make_float3 (_S700) * _S702, material_9.coat);
            float3  _S704 = mix_0(_S553, make_float3 (_S700) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S705 = CoatLayer_x24init_0(_S699, _S703, _S704);
            layer_0 = _S705;
        }
        else
        {
            layer_0 = _S606;
        }
        float3  _S706 = scale_1 * layer_0.coat_0;
        float _S707 = rgb_to_greyscale(_S706);
        if(_S566)
        {
            float _S708 = (F32_min(((F32_abs((_S605.v_dot_h_0)))), (1.0f)));
            float _S709 = 1.0f - _S708;
            float _S710 = _S709 * _S709;
            float3  _S711 = make_float3 (1.0f) - material_9.albedo;
            float3  _S712 = material_9.albedo + _S711 * make_float3 (0.46266436576843262f);
            float3  _S713 = clamp_1(material_9.albedo + _S711 * make_float3 (_S710) * make_float3 (_S710) * make_float3 (_S709) - (make_float3 (1.0f) - material_9.specular_tint) * _S712 * make_float3 (_S708) * make_float3 (_S710) * make_float3 (_S710) * make_float3 (_S710) * make_float3 (17.65138435363769531f), _S554, _S553);
            F_metal_0 = _S713;
        }
        else
        {
            F_metal_0 = _S554;
        }
        float3  _S714 = mix_0(_S605.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S715 = layer_0;
        float3  F_3 = _S714 * scale_1 * layer_0.up_0;
        float _S716 = rgb_to_greyscale(F_3);
        float3  _S717 = _S631 * _S715.up_0;
        float3  _S718 = _S634 * layer_0.through_0;
        float _S719 = (F32_max((_S716), (0.0f)));
        float _S720 = rgb_to_greyscale(_S717);
        float _S721 = (F32_max((_S720), (0.0f)));
        float _S722 = rgb_to_greyscale(_S718);
        float _S723 = sign_0(_S641);
        float _S724 = (F32_max((_S722 * _S723), (0.0f)));
        float _S725 = _S719 + _S721 + _S724 + toon_component_0 + _S707;
        if(_S646)
        {
            _S596 = !(_S725 > 0.0f);
        }
        else
        {
            _S596 = false;
        }
        float _S726 = _slang_select(_S596, 1.0f,_S645);
        float _S727 = (1.0f - _S726) / (F32_max((_S725), (0.0000152587890625f)));
        float _S728 = _S721 * _S727;
        float _S729 = _S719 * _S727;
        float _S730 = _S724 * _S727;
        Weights _S731 = Weights_x24init_0(_S605.v_dot_h_0, _S605.refracted_1, F_3, 1.0f, _S717, _S718, _S728, _S729, _S730, _S726, toon_component_0 * _S727, sheen_1, toon_1, _S706, _S707 * _S727, 0.0f);
        coated_0 = _S731;
    }
    else
    {
        coated_0 = _S652;
    }
    float _S732 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S652.diffuse_weight, leaving_0.refract_weight, _S652.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S652.p_sheen_velvet, _S652.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S732);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S733 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S734 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S735 = 1.0f - w_2.translucent_share;
    bool _S736 = n_i_dot_l_0 < 0.0f;
    float _S737 = _slang_select(_S736, w_2.translucent_share,_S735);
    float _S738 = _S734 * _S737;
    bool _S739 = (w_2.translucent_share) > 0.0f;
    float _S740 = _slang_select(_S739, _S738,_S733);
    bool _S741 = n_i_dot_v_0 > 0.0f;
    float _S742 = _slang_select(_S741, _S740,0.0f);
    return _S742;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S743 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S744 = _slang_select(_S743, material_11.translucent,material_11.albedo);
    float _S745 = 1.0f - w_3.translucent_share;
    float _S746 = _slang_select(_S743, w_3.translucent_share,_S745);
    float3  _S747 = _S744 / make_float3 (_S746);
    bool _S748 = (w_3.translucent_share) > 0.0f;
    float3  _S749 = _slang_select(_S748, _S747,material_11.albedo);
    return w_3.diffuse_weight * _S749 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S750 = alphas_3.x;
    float _S751 = h_2.x / _S750;
    float _S752 = alphas_3.y;
    float _S753 = h_2.y / _S752;
    float _S754 = h_2.z;
    float _S755 = _S751 * _S751 + _S753 * _S753 + _S754 * _S754;
    return 1.0f / (F32_max((3.14159274101257324f * _S750 * _S752 * _S755 * _S755), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S756 = alpha_5 * alpha_5;
    float _S757 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S756 * n_dot_h_0 * n_dot_h_0;
    return _S756 / (F32_max((3.14159274101257324f * _S757 * _S757), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_7, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S758 = dot_0(n_i_6, h_3);
    bool _S759 = (frame_4.alphas.x) > 0.0f;
    bool _S760;
    if(_S759)
    {
        float3  _S761 = anisotropicLocal(v_7, frame_4.tangent, n_i_6);
        float _S762 = anisotropicG1(_S761, frame_4.alphas);
        float3  _S763 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S764 = anisotropicD(_S763, frame_4.alphas);
        float _S765 = _S762 * _S764;
        float _S766 = _S765 * v_dot_h_3 / n_i_dot_v_1;
        bool _S767 = v_dot_h_3 > 0.0f;
        if(_S767)
        {
            _S760 = _S758 > 0.0f;
        }
        else
        {
            _S760 = false;
        }
        if(_S760)
        {
            _S760 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S760 = false;
        }
        float _S768 = _slang_select(_S760, _S766,0.0f);
        return _S768;
    }
    float _S769 = smithG1(alpha_6, n_i_dot_v_1);
    float _S770 = _S769 * v_dot_h_3;
    float _S771 = trowbridgeReitz(alpha_6, _S758);
    float _S772 = _S770 * _S771 / n_i_dot_v_1;
    bool _S773 = alpha_6 > 0.0f;
    if(_S773)
    {
        _S760 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S760 = false;
    }
    if(_S760)
    {
        _S760 = _S758 > 0.0f;
    }
    else
    {
        _S760 = false;
    }
    if(_S760)
    {
        _S760 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S760 = false;
    }
    float _S774 = _slang_select(_S760, _S772,0.0f);
    return _S774;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S775 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S776 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S775 * _S775);
    bool _S777 = eta_i_3 != eta_o_2;
    bool _S778;
    if(_S777)
    {
        _S778 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S778 = false;
    }
    float _S779 = _slang_select(_S778, _S776,0.0f);
    return _S779;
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
    bool _S780 = (material_12.ior) == 1.0f;
    float _S781 = _slang_select(_S780, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S781) * sqrt_0(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S782 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S783 = pdf_h_1 > 0.0f;
    float _S784 = _slang_select(_S783, _S782,0.0f);
    return _S784;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S785 = make_float3 (0.0f);
    float3  _S786 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S787 = (w_7.p_reflect) > 0.0f;
    float3  _S788 = _slang_select(_S787, _S786,_S785);
    return _S788;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S789 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S790 = n_i_dot_l_1 > 0.0f;
    bool _S791;
    if(_S790)
    {
        _S791 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S791 = false;
    }
    float _S792 = _slang_select(_S791, _S789,0.0f);
    return _S792;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_8, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S793 = dot_0(n_i_7, h_4);
    float _S794 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S795 = (F32_max((dot_0(n_i_7, v_8)), (0.0f)));
    bool _S796 = (material_13.velvet) > 0.0f;
    float f_1;
    if(_S796)
    {
        float _S797 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S798 = _S797 * _S797;
        float _S799 = (F32_max((1.0f - _S793 * _S793), (0.0000152587890625f)));
        float _S800 = (F32_exp((- _S793 * _S793 / (_S799 * _S798)))) / (3.14159274101257324f * _S798 * _S799 * _S799) * (F32_min((1.0f), (2.0f * _S793 * (F32_min((_S794), (_S795))) / (F32_max(((F32_abs((dot_0(h_4, v_8))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S794 * _S795), (0.0000152587890625f)));
        f_1 = _S800;
    }
    else
    {
        float _S801 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S802 = (2.0f + _S801) * (F32_pow(((F32_max((1.0f - _S793 * _S793), (0.0f)))), (0.5f * _S801))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S794 + _S795 - _S794 * _S795)), (0.0000152587890625f)));
        f_1 = _S802;
    }
    return w_9.sheen * make_float3 (f_1 * _S794 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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

__device__ __forceinline__ float toonP(float t_8, float a_4, float s_0)
{
    float _S803 = (F32_max((1.0f - (t_8 - a_4) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S804 = t_8 < a_4;
    float _S805 = _slang_select(_S804, 1.0f,_S803);
    return _S805;
}

__device__ __forceinline__ float toonIntegral(float t_9, float a_5, float s_1, bool glossy_0)
{
    float _S806 = (F32_min((t_9), (a_5)));
    float _S807 = (F32_sin((_S806)));
    float _S808 = _S807 * _S807 / 2.0f;
    float _S809 = 1.0f - (F32_cos((_S806)));
    float _S810 = _slang_select(glossy_0, _S809,_S808);
    bool _S811 = t_9 > a_5;
    bool _S812;
    if(_S811)
    {
        _S812 = s_1 > 0.0f;
    }
    else
    {
        _S812 = false;
    }
    float integral_0;
    if(_S812)
    {
        if(glossy_0)
        {
            float _S813 = (F32_cos((a_5)));
            float _S814 = (F32_cos((t_9)));
            float integral_1 = _S810 + ((1.0f + a_5 / s_1) * (_S813 - _S814) - ((F32_sin((t_9))) - t_9 * _S814 - ((F32_sin((a_5))) - a_5 * _S813)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S815 = 2.0f * a_5;
            float _S816 = (F32_cos((_S815)));
            float _S817 = 2.0f * t_9;
            float _S818 = (F32_cos((_S817)));
            float integral_2 = _S810 + ((1.0f + a_5 / s_1) * (_S816 - _S818) / 4.0f - ((F32_sin((_S817))) / 8.0f - t_9 * _S818 / 4.0f - ((F32_sin((_S815))) / 8.0f - a_5 * _S816 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S810;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_6, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S819;
    (&_S819)->glossy = glossy_1;
    (&_S819)->a = a_6;
    (&_S819)->s = s_2;
    (&_S819)->b = b_1;
    (&_S819)->norm = norm_0;
    (&_S819)->view = view_0;
    (&_S819)->axis = axis_0;
    return _S819;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_9, float3  n_i_8, BSDFMaterial material_14)
{
    float _S820 = material_14.toon.x;
    bool _S821 = _S820 < 0.0f;
    float _S822 = clamp_0(material_14.toon.y / _S820, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S823 = clamp_0(material_14.toon.z / _S820, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S824 = (F32_min((_S822 + _S823), (1.57079637050628662f)));
    float _S825 = dot_0(n_i_8, v_9);
    float _S826 = toonP((F32_acos(((F32_min((_S825), (1.0f)))))), _S822, _S823);
    float3  axis_1;
    if(_S821)
    {
        float3  _S827 = make_float3 (2.0f * _S825) * n_i_8 - v_9;
        float3  _S828 = ((((_S827)) * make_float3(rnorm3df(((_S827)).x, ((_S827)).y, ((_S827)).z))));
        axis_1 = _S828;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S829 = toonIntegral(_S824, _S822, _S823, _S821);
    return ToonProfile_x24init_0(_S821, _S822, _S823, _S824, 6.28318548202514648f * _S829, _S826, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S830 = dot_0(n_i_9, l_3);
    float _S831 = dot_0(l_3, profile_1.axis);
    float _S832 = _slang_select(profile_1.glossy, _S831,_S830);
    float _S833 = (F32_acos((clamp_0(_S832, -1.0f, 1.0f))));
    float _S834 = toonP(_S833, profile_1.a, profile_1.s);
    float _S835 = w_10.p_toon * _S834;
    float _S836 = _slang_select(profile_1.glossy, 1.0f,_S830);
    float _S837 = _S835 * _S836 / profile_1.norm;
    bool _S838;
    if(profile_1.glossy)
    {
        _S838 = true;
    }
    else
    {
        _S838 = _S830 > 0.0f;
    }
    float _S839 = _slang_select(_S838, _S837,0.0f);
    return _S839;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S840 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S841 = _slang_select(profile_2.glossy, _S840,profile_2.view);
    return w_11.toon * make_float3 (_S841) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_10, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S842 = !((coat_frame_4.alpha) > 0.0f);
    if(_S842)
    {
        return 0.0f;
    }
    float _S843 = dot_0(coat_frame_4.normal, v_10);
    float _S844 = smithG1(coat_frame_4.alpha, _S843);
    float _S845 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S844 * _S845 / (4.0f * _S843));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_8, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S846 = negate_0(in_dir_4);
    float _S847 = dot_0(n_8, _S846);
    float _S848 = sign_0(_S847);
    float3  _S849 = n_8 * make_float3 (_S848);
    float _S850 = dot_0(_S849, out_dir_1);
    float _S851 = material_15.roughness;
    float _S852 = _S851 * _S851;
    AnisotropicFrame _S853 = anisotropicFrame(material_15, _S849);
    SheenProfile _S854 = sheenProfile(_S846, _S849, material_15);
    CoatFrame _S855 = coatFrame(material_15, _S849);
    float3  _S856 = coatSeries(_S855, material_15);
    float _S857 = rgb_to_greyscale(material_15.translucent);
    bool _S858 = _S857 > 0.0f;
    bool _S859 = (dot_0(n_8, out_dir_1) * _S847) < 0.0f;
    bool _S860 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S861 = facets_0.coat_h;
    bool _S862 = (dot_0(_S861, _S861)) > 0.0f;
    bool _S863;
    if(_S858)
    {
        _S863 = _S859;
    }
    else
    {
        _S863 = false;
    }
    bool _S864 = _S863 == refracted_5;
    bool _S865 = !refracted_5;
    if(_S865)
    {
        _S863 = _S860;
    }
    else
    {
        _S863 = false;
    }
    bool _S866;
    if(_S865)
    {
        _S866 = _S862;
    }
    else
    {
        _S866 = false;
    }
    float3  _S867 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S868 = negate_0(make_float3 (eta_i_4) * _S846 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S869 = ((((_S868)) * make_float3(rnorm3df(((_S868)).x, ((_S868)).y, ((_S868)).z))));
        float _S870 = sign_0(dot_0(_S869, _S849));
        float3  _S871 = _S869 * make_float3 (_S870);
        ggx_n_1 = _S871;
    }
    else
    {
        float3  _S872 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S872;
    }
    float3  _S873 = _slang_select(_S866, ggx_n_1,_S867);
    Weights _S874 = lobeWeights(in_dir_4, _S846, _S849, facets_0.h, facets_0.coat_h, ggx_n_1, _S873, _S853, _S854, _S855, _S856, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S875 = { { _S867, _S867, _S867, _S867, _S867, _S867 } };
    (*throughputs_0)[int(0)] = _S867;
    (*throughputs_0)[int(1)] = _S867;
    (*throughputs_0)[int(2)] = _S867;
    (*throughputs_0)[int(3)] = _S867;
    (*throughputs_0)[int(4)] = _S867;
    (*throughputs_0)[int(5)] = _S867;
    FixedArray<float, 6>  _S876 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S877;
    if(_S864)
    {
        _S877 = (_S874.p_diffuse) > 0.0f;
    }
    else
    {
        _S877 = false;
    }
    if(_S877)
    {
        float _S878 = diffusePDF(_S850, (F32_abs((_S847))), material_15, _S874);
        (*pdfs_0)[int(0)] = _S878;
        float3  _S879 = diffuseBSDF(out_dir_1, _S849, material_15, _S874);
        (*throughputs_0)[int(0)] = _S879;
    }
    float _S880 = _slang_select(refracted_5, _S874.p_refract,_S874.p_reflect);
    bool _S881 = _S880 > 0.0f;
    if(_S881)
    {
        float _S882 = vndfPDF(_S846, ggx_n_1, _S849, (F32_abs((_S847))), _S852, _S853, _S874.v_dot_h);
        if(refracted_5)
        {
            float _S883 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S882, _S874, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S883;
            float _S884 = maskingG1(out_dir_1, _S849, -1.0f, _S852, _S853);
            float3  _S885 = refractBSDF(_S884, material_15, _S874);
            (*throughputs_0)[int(1)] = _S885;
        }
        else
        {
            float _S886 = reflectPDF(_S882, _S874);
            (*pdfs_0)[int(2)] = _S886;
            float _S887 = maskingG1(out_dir_1, _S849, 1.0f, _S852, _S853);
            float3  _S888 = reflectBSDF(_S887, _S874);
            (*throughputs_0)[int(2)] = _S888;
        }
    }
    if(_S865)
    {
        _S877 = (_S874.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S877 = false;
    }
    if(_S877)
    {
        float _S889 = sheenVelvetPDF(_S850, (F32_abs((_S847))), _S874);
        (*pdfs_0)[int(3)] = _S889;
        float3  _S890 = sheenVelvetBSDF(out_dir_1, _S846, ggx_n_1, _S849, material_15, _S874);
        (*throughputs_0)[int(3)] = _S890;
    }
    if(_S863)
    {
        _S863 = (_S874.p_toon) > 0.0f;
    }
    else
    {
        _S863 = false;
    }
    if(_S863)
    {
        ToonProfile _S891 = toonProfile(_S846, _S849, material_15);
        float _S892 = toonPDF(out_dir_1, _S849, _S891, _S874);
        (*pdfs_0)[int(4)] = _S892;
        float3  _S893 = toonBSDF(out_dir_1, _S849, _S891, _S874);
        (*throughputs_0)[int(4)] = _S893;
    }
    if(_S866)
    {
        _S863 = (_S874.p_coat) > 0.0f;
    }
    else
    {
        _S863 = false;
    }
    if(_S863)
    {
        float _S894 = coatPDF(_S846, _S873, _S855, _S874);
        (*pdfs_0)[int(5)] = _S894;
        float3  _S895 = coatBSDF(_S874);
        (*throughputs_0)[int(5)] = _S895;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S896 = mask_0 & 4294967293U;
    bool _S897 = (material_16.ior) == 1.0f;
    uint _S898 = _slang_select(_S897, _S896,mask_0);
    return _S898;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S899 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S899;
    uint i_11 = 0U;
    float3  color_1 = _S899;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S900 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S900)
        {
            bool _S901 = (fcptWorldReadsPath());
            bool _S902;
            if(_S901)
            {
                _S902 = true;
            }
            else
            {
                _S902 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S902)
            {
                bool _S903 = i_11 == 5U;
                uint _S904 = _slang_select(_S903, 5U,i_11);
                bool _S905 = i_11 == 4U;
                uint _S906 = _slang_select(_S905, 6U,_S904);
                bool _S907 = i_11 == 3U;
                uint _S908 = _slang_select(_S907, 4U,_S906);
                float3  _S909 = (fcptEnvMapSample((dir_7), (depth_1), (_S908)));
                world_2 = _S909;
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
    float3  _S910;
    uint i_13;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S911 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S912 = make_float3 (0.0f);
        _S910 = _S912;
        FixedArray<float3 , 6>  _S913 = { { _S912, _S912, _S912, _S912, _S912, _S912 } };
        terms_1[int(0)] = _S912;
        terms_1[int(1)] = _S912;
        terms_1[int(2)] = _S912;
        terms_1[int(3)] = _S912;
        terms_1[int(4)] = _S912;
        terms_1[int(5)] = _S912;
        FixedArray<float, 6>  _S914 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S915 = (fkClosureWeight((offset_0), (k_1)));
            float total_1 = total_0 + _S915;
            uint k_2 = k_1 + 1U;
            k_1 = k_2;
            total_0 = total_1;
        }
        bool _S916 = !(total_0 > 0.0f);
        if(_S916)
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
            BSDFMaterial _S917 = (fkClosureMaterial((offset_0), (k_1)));
            BSDFMaterial _S918 = pathMaterial(_S917, wavelength_3);
            BSDFMaterial _S919 = blurred(_S918, blur_1);
            Facets _S920 = drawFacets(in_dir_5, smooth_n_2, _S919, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S919, eta_i_5, eta_o_4, _S911, _S920, &throughputs_1, &lp_0);
            float _S921 = (fkClosureWeight((offset_0), (k_1)));
            uint _S922 = droppedLobes(mask_1, _S919);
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
                bool _S923 = (lp_0[i_13]) > 0.0f;
                if(_S923)
                {
                    float3  _S924 = make_float3 (_S921) * throughputs_1[i_13] * make_float3 (lp_0[i_13]);
                    bool _S925 = ((_S922 >> i_13) & 1U) == 1U;
                    float3  _S926 = _slang_select(_S925, _S912,_S924);
                    float3  _S927 = terms_1[i_13] + _S926;
                    terms_1[i_13] = _S927;
                    float _S928 = _S921 / total_0 * lp_0[i_13];
                    float _S929 = pdfs_2[i_13] + _S928;
                    pdfs_2[i_13] = _S929;
                    float density_2 = density_0 + _S928;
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
    float3  f_2 = _S910;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S930 = (pdfs_2[i_13]) > 0.0f;
        if(_S930)
        {
            float _S931 = _slang_select(competing_0, density_0,0.0f);
            float3  _S932 = terms_1[i_13] / make_float3 (_S931 + pdf_1);
            terms_1[i_13] = _S932;
            float3  f_3 = f_2 + terms_1[i_13];
            f_2 = f_3;
        }
        uint i_15 = i_13 + 1U;
        i_13 = i_15;
    }
    bool _S933 = (fcptWorldReadsPath());
    bool _S934;
    if(_S933)
    {
        _S934 = !all_1(f_2 == _S910);
    }
    else
    {
        _S934 = false;
    }
    if(_S934)
    {
        FixedArray<float3 , 6>  _S935 = terms_1;
        FixedArray<float, 6>  _S936 = pdfs_2;
        float3  _S937 = skyColor_0(dir_8, &_S935, &_S936, depth_2);
        return _S937;
    }
    return f_2;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, bool competing_1, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S938 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S938, *facets_1, terms_2, pdfs_3);
    float3  _S939 = make_float3 (0.0f);
    uint _S940 = droppedLobes(mask_2, *material_17);
    uint i_16 = 0U;
    float3  f_4 = _S939;
    for(;;)
    {
        if(i_16 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S941 = ((*pdfs_3)[i_16]) > 0.0f;
        if(_S941)
        {
            float3  _S942 = (*terms_2)[i_16] * make_float3 ((*pdfs_3)[i_16]);
            float _S943 = (*pdfs_3)[i_16];
            float _S944 = _slang_select(competing_1, _S943,0.0f);
            float3  _S945 = _S942 / make_float3 (_S944 + pdf_2);
            bool _S946 = ((_S940 >> i_16) & 1U) == 1U;
            float3  _S947 = _slang_select(_S946, _S939,_S945);
            (*terms_2)[i_16] = _S947;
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
    uint2  _S948 = (fcptEnvironmentCdfSize());
    uint2  _S949 = make_uint2 (1U, 0U);
    uint2  _S950 = _S948 - _S949;
    float2  _S951 = drawPair(init_random_state_0, 6U);
    float2  _S952 = drawPair(init_random_state_0, 7U);
    uint _S953 = _S950.x;
    uint _S954 = searchCDF_0(make_uint2 (_S953, 0U), make_uint2 (0U, 1U), _S950.y, _S951.x);
    uint _S955 = searchCDF_0(make_uint2 (0U, _S954), _S949, _S953, _S951.y);
    float2  _S956 = make_float2 ((float)_S950.x, (float)_S950.y);
    float2  _S957 = (make_float2 (float(_S955), float(_S954)) + _S952) / _S956 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S958 = _S957.y;
    float _S959 = (F32_sin((_S958)));
    float _S960 = _S957.x;
    float3  _S961 = skyFrame_0(make_float3 (_S959 * (F32_cos((_S960))), (F32_cos((_S958))), _S959 * (F32_sin((_S960)))));
    float _S962 = environmentPdf_0(_S961);
    bool _S963 = !(_S962 > 0.0f);
    if(_S963)
    {
        float3  _S964 = make_float3 (0.0f);
        return SkySample_x24init_0(_S961, _S964, _S964, init_random_state_0);
    }
    uint _S965 = surface_2->closure_count;
    bool _S966 = (surface_2->closure_count) >= 2U;
    float3  seen_0;
    if(_S966)
    {
        float3  _S967 = closuresSky_0(ray_0->unit_direction, _S961, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S965, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S962, competing_2, context_2->depth + 1U);
        seen_0 = _S967;
    }
    else
    {
        BSDFMaterial _S968 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S969 = _S968;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S970 = skyLobes_0(ray_0->unit_direction, _S961, surface_2, &_S969, eta_2, is_inside_4, facets_2, _S962, mask_3, competing_2, &terms_3, &pdfs_4);
        bool _S971 = (fcptWorldReadsPath());
        bool _S972;
        if(_S971)
        {
            _S972 = !all_1(_S970 == make_float3 (0.0f));
        }
        else
        {
            _S972 = false;
        }
        if(_S972)
        {
            uint _S973 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S974 = terms_3;
            FixedArray<float, 6>  _S975 = pdfs_4;
            float3  _S976 = skyColor_0(_S961, &_S974, &_S975, _S973);
            seen_0 = _S976;
        }
        else
        {
            seen_0 = _S970;
        }
    }
    float3  _S977 = make_float3 (0.0f);
    bool _S978 = all_1(seen_0 == _S977);
    if(_S978)
    {
        return SkySample_x24init_0(_S961, _S977, _S977, init_random_state_0);
    }
    float3  _S979 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S961, context_2, init_random_state_0);
    return SkySample_x24init_0(_S961, _S979, seen_0 * _S979, init_random_state_0);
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
    SampleBSDF _S980 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S981 = _S980.throughput * make_float3 (_S980.pdf);
    float _S982 = light_1->density;
    float _S983 = 1.0f + _S980.pdf * _S980.pdf / (light_1->density * light_1->density);
    bool _S984;
    if(competing_3)
    {
        _S984 = _S982 > 0.0f;
    }
    else
    {
        _S984 = false;
    }
    float _S985 = _slang_select(_S984, _S983,1.0f);
    return _S981 / make_float3 (_S985) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S986 = noiseTexel_0(address_2, variable_2);
    bool _S987 = (variable_2 & 2147483648U) != 0U;
    bool _S988 = _S986 == 4294967295U;
    if(_S988)
    {
        uint _S989 = stream(address_2, variable_2 & 2147483647U);
        Random _S990 = pcg(_S989);
        if(_S987)
        {
            Random _S991 = pcg(_S990.state);
            return Random_x24init_0(address_2, _S991.value);
        }
        return Random_x24init_0(address_2, _S990.value);
    }
    uint _S992 = _slang_select(_S987, 16U,0U);
    float _S993 = noiseValue_0(_S986 >> _S992);
    return Random_x24init_0(address_2, _S993);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S994;
    (&_S994)->dir = dir_10;
    (&_S994)->radiance = radiance_1;
    (&_S994)->density = density_3;
    (&_S994)->random_state = random_state_7;
    return _S994;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_16, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S995 = importance(first_2, p_16, normal_4);
    float _S996 = importance(second_1, p_16, normal_4);
    float2  _S997 = make_float2 (_S995, _S996);
    bool _S998 = _S995 == 0.0f;
    bool _S999;
    if(_S998)
    {
        _S999 = _S996 == 0.0f;
    }
    else
    {
        _S999 = false;
    }
    if(_S999)
    {
        return 2U;
    }
    float _S1000 = _S995 + _S996;
    bool _S1001 = _S996 > 0.0f;
    if(_S1001)
    {
        _S999 = (*pick_0 * _S1000) >= _S995;
    }
    else
    {
        _S999 = false;
    }
    uint _S1002 = uint(_S999);
    float _S1003 = (F32_min(((*pick_0 * _S1000 - float(_S1002) * _S995) / _slang_vector_get_element(_S997, _S1002)), (0.99999994039535522f)));
    *pick_0 = _S1003;
    float _S1004 = *probability_3 * (_slang_vector_get_element(_S997, _S1002) / _S1000);
    *probability_3 = _S1004;
    return _S1002;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_17, float u1_0, float u2_0)
{
    float3  _S1005 = center_1 - p_17;
    float _S1006 = radius_1 * radius_1 / dot_0(_S1005, _S1005);
    float _S1007 = u1_0 * _S1006 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S1006), (0.0f)))))));
    float _S1008 = 2.0f * u1_0;
    bool _S1009 = _S1006 >= 1.0f;
    float _S1010 = _slang_select(_S1009, _S1008,_S1007);
    float _S1011 = (F32_sqrt(((F32_max((_S1010 * (2.0f - _S1010)), (0.0f))))));
    float _S1012 = 6.28318548202514648f * u2_0;
    float3  _S1013 = make_float3 (_S1011 * (F32_cos((_S1012))), 1.0f - _S1010, _S1011 * (F32_sin((_S1012))));
    float3  _S1014 = ((((_S1005)) * make_float3(rnorm3df(((_S1005)).x, ((_S1005)).y, ((_S1005)).z))));
    float3  _S1015 = tangentToWorld(_S1013, _S1014);
    return _S1015;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S1016 = center_2 - ray_1->origin;
    float3  _S1017 = ray_1->unit_direction;
    float _S1018 = dot_0(_S1016, ray_1->unit_direction);
    float3  _S1019 = _S1016 - make_float3 (_S1018) * _S1017;
    float _S1020 = dot_0(_S1019, _S1019);
    float _S1021 = radius_3 * radius_3;
    bool _S1022 = _S1020 > _S1021;
    if(_S1022)
    {
        return 4.294967296e+09f;
    }
    float _S1023 = (F32_sqrt((_S1021 - _S1020)));
    float _S1024 = _S1018 - _S1023;
    float _S1025 = _S1018 + _S1023;
    bool _S1026 = _S1024 > 0.0000152587890625f;
    bool _S1027;
    if(_S1026)
    {
        _S1027 = _S1024 < max_len_0;
    }
    else
    {
        _S1027 = false;
    }
    if(_S1027)
    {
        return _S1024;
    }
    bool _S1028 = _S1025 > 0.0000152587890625f;
    if(_S1028)
    {
        _S1027 = _S1025 < max_len_0;
    }
    else
    {
        _S1027 = false;
    }
    if(_S1027)
    {
        return _S1025;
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

static __device__ float4  sphericalTriangle_0(float3  p_18, Matrix<float, 3, 3>  t_10, float2  rand_0)
{
    float3  _S1029 = safeNormalize_0(t_10.rows[int(0)] - p_18);
    float3  _S1030 = safeNormalize_0(t_10.rows[int(1)] - p_18);
    float3  _S1031 = safeNormalize_0(t_10.rows[int(2)] - p_18);
    float _S1032 = dot_0(_S1029, _S1031);
    float _S1033 = dot_0(_S1029, _S1030);
    float _S1034 = 2.0f * (F32_atan2(((F32_abs((dot_0(_S1029, cross_0(_S1030, _S1031)))))), (1.0f + dot_0(_S1030, _S1031) + _S1032 + _S1033)));
    float3  _S1035 = safeNormalize_0(cross_0(_S1029, _S1030));
    float3  _S1036 = safeNormalize_0(cross_0(_S1029, _S1031));
    float _S1037 = clamp_0(dot_0(_S1035, _S1036), -1.0f, 1.0f);
    float _S1038 = (F32_sqrt(((F32_max((1.0f - _S1037 * _S1037), (0.0f))))));
    float _S1039 = rand_0.x * _S1034 - (F32_acos((_S1037)));
    float _S1040 = (F32_sin((_S1039)));
    float _S1041 = (F32_cos((_S1039)));
    float _S1042 = _S1041 - _S1037;
    float _S1043 = _S1040 + _S1038 * _S1033;
    float _S1044 = (_S1043 * _S1040 + _S1042 * _S1041) * _S1038;
    float _S1045 = ((_S1043 * _S1041 - _S1042 * _S1040) * _S1037 - _S1043) / _S1044;
    bool _S1046 = _S1044 == 0.0f;
    float _S1047 = _slang_select(_S1046, 1.0f,_S1045);
    float _S1048 = clamp_0(_S1047, -1.0f, 1.0f);
    float3  _S1049 = make_float3 (_S1048) * _S1029;
    float _S1050 = (F32_sqrt(((F32_max((1.0f - _S1048 * _S1048), (0.0f))))));
    float3  _S1051 = safeNormalize_0(_S1031 - make_float3 (_S1032) * _S1029);
    float3  _S1052 = safeNormalize_0(_S1049 + make_float3 (_S1050) * _S1051);
    float _S1053 = dot_0(_S1052, _S1030);
    float _S1054 = 1.0f - rand_0.y * (1.0f - _S1053);
    float3  _S1055 = make_float3 (_S1054) * _S1030;
    float _S1056 = (F32_sqrt(((F32_max((1.0f - _S1054 * _S1054), (0.0f))))));
    float3  _S1057 = safeNormalize_0(_S1052 - make_float3 (_S1053) * _S1030);
    return make_float4 ((_S1055 + make_float3 (_S1056) * _S1057).x, (_S1055 + make_float3 (_S1056) * _S1057).y, (_S1055 + make_float3 (_S1056) * _S1057).z, _S1034);
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_9)
{
    float _S1058 = sign_0(dot_0(- dir_11, n_9));
    float3  _S1059 = emissive_0 * make_float3 ((F32_max((_S1058), (0.0f))));
    bool _S1060 = ((true));
    float3  _S1061 = _slang_select(_S1060, emissive_0,_S1059);
    return _S1061;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S1062 = draw(init_random_state_1, 4U);
    float3  _S1063 = make_float3 (0.0f);
    TreeSample _S1064 = TreeSample_x24init_0(_S1063, _S1063, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S1064;
    float3  _S1065 = _slang_select(sided_0, _S1063,smooth_n_3);
    float3  _S1066 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S1062.value;
    float probability_4 = 1.0f;
    uint n_10 = 0U;
    for(;;)
    {
        uint4  _S1067 = (fcptLightNode((n_10)));
        if((_S1067.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S1068 = (fcptLightSecond((n_10)));
        uint _S1069 = n_10 + 1U;
        LightNode _S1070 = (fcptLightBounds((_S1069)));
        LightNode _S1071 = (fcptLightBounds((_S1068)));
        uint _S1072 = pickChild(_S1070, _S1071, origin_4, _S1065, &pick_1, &probability_4);
        bool _S1073 = _S1072 > 1U;
        if(_S1073)
        {
            return sample_0;
        }
        bool _S1074 = _S1072 == 1U;
        uint _S1075 = _slang_select(_S1074, _S1068,_S1069);
        n_10 = _S1075;
    }
    bool _S1076 = n_10 == 0U;
    bool _S1077;
    if(_S1076)
    {
        LightNode _S1078 = (fcptLightBounds((0U)));
        float _S1079 = importance(_S1078, origin_4, _S1065);
        _S1077 = !(_S1079 > 0.0f);
    }
    else
    {
        _S1077 = false;
    }
    if(_S1077)
    {
        return sample_0;
    }
    uint4  _S1080 = (fcptLightNode((n_10)));
    bool _S1081 = (fcptLampsUsed());
    if(_S1081)
    {
        _S1077 = (_S1080.x) == 2U;
    }
    else
    {
        _S1077 = false;
    }
    uint _S1082 = _S1080.w;
    bool _S1083 = (fcptLampsUsed());
    uint _S1084 = _slang_select(_S1083, _S1082,0U);
    float2  _S1085 = make_float2 (0.0f);
    FKHit _S1086 = Hit_x24init_0(_S1085, 4294967295U, 0U, 0U, 0.0f);
    bool _S1087;
    if(_S1077)
    {
        _S1087 = _S1084 == 0U;
    }
    else
    {
        _S1087 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S1087)
    {
        uint _S1088 = _S1080.y;
        FKLight _S1089 = (fcptLight((_S1088)));
        if(sided_0)
        {
            float _S1090 = sign_0(dot_0(geometry_n_2, _S1089.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S1090);
            float3  _S1091 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S1091;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S1066;
            lift_n_0 = smooth_n_3;
        }
        bool _S1092 = (_S1089.variance) == 0.0f;
        if(_S1092)
        {
            float3  _S1093 = _S1089.position - start_4;
            float3  _S1094 = ((((_S1093)) * make_float3(rnorm3df(((_S1093)).x, ((_S1093)).y, ((_S1093)).z))));
            (&sample_0)->dir = _S1094;
            float3  _S1095 = _S1089.color * make_float3 (_S1089.intensity) / make_float3 (dot_0(_S1093, _S1093) * probability_4);
            (&sample_0)->radiance = _S1095;
            shadow_1 = _S1093;
            emitter_0 = _S1086;
            emitter_point_0 = _S1063;
        }
        else
        {
            float2  _S1096 = drawPair(init_random_state_1, 5U);
            float3  _S1097 = sampleSphere(_S1089.position, _S1089.variance, start_4, _S1096.x, _S1096.y);
            (&sample_0)->dir = _S1097;
            float _S1098 = sphereDensity(_S1089.position, _S1089.variance, start_4);
            float _S1099 = probability_4 * _S1098;
            (&sample_0)->density = _S1099;
            float3  _S1100 = pointLightRadiance(_S1089.color, _S1089.intensity, _S1089.variance);
            float3  _S1101 = _S1100 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S1101;
            FKRay _S1102 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S1103 = raySphere_0(_S1089.position, _S1089.variance, &_S1102, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S1103);
            FKHit _S1104 = Hit_x24init_0(_S1085, _S1088, 0U, 1U, 0.0f);
            float3  _S1105 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S1104;
            emitter_point_0 = _S1105;
        }
    }
    else
    {
        bool _S1106 = !_S1077;
        uint triangle_index_3;
        if(_S1106)
        {
            uint _S1107 = (fcptTriangleOffset((_S1080.y)));
            uint _S1108 = _S1107 + _S1080.z;
            triangle_index_3 = _S1108;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S1109 = _S1084 == 3U;
        if(_S1109)
        {
            _S1087 = sided_0;
        }
        else
        {
            _S1087 = false;
        }
        if(_S1087)
        {
            FKLight _S1110 = (fcptLight((_S1080.y)));
            float _S1111 = sign_0(dot_0(geometry_n_2, _S1110.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S1111);
            float3  _S1112 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S1112;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_4 = _S1066;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S1113 = lightShape_0(_S1080, triangle_index_3, _S1084, start_4);
        float2  _S1114 = drawPair(init_random_state_1, 5U);
        float _S1115 = (F32_sqrt((_S1114.x)));
        float _S1116 = _S1114.y;
        float2  _S1117 = make_float2 (_S1115 * (1.0f - _S1116), _S1115 * _S1116);
        bool _S1118 = _S1084 == 1U;
        float2  uv_1;
        if(_S1118)
        {
            float2  _S1119 = make_float2 (2.0f) * _S1114 - make_float2 (1.0f);
            uv_1 = _S1119;
        }
        else
        {
            bool _S1120 = _S1084 >= 2U;
            if(_S1120)
            {
                float _S1121 = 6.28318548202514648f * _S1116;
                float2  _S1122 = make_float2 (_S1115) * make_float2 ((F32_cos((_S1121))), (F32_sin((_S1121))));
                uv_1 = _S1122;
            }
            else
            {
                uv_1 = _S1117;
            }
        }
        float _S1123 = 1.0f - uv_1.x - uv_1.y;
        float _S1124 = 1.0f - _S1115;
        bool _S1125 = _S1084 == 0U;
        float _S1126 = _slang_select(_S1125, _S1124,_S1123);
        float3  _S1127 = mul_0(make_float3 (_S1126, uv_1.x, uv_1.y), _S1113);
        bool _S1128 = !sided_0;
        if(_S1128)
        {
            _S1087 = true;
        }
        else
        {
            _S1087 = geometry_offset_1 == 0.0f;
        }
        if(_S1087)
        {
            _S1087 = true;
        }
        else
        {
            _S1087 = all_1(smooth_n_3 == _S1063);
        }
        if(_S1087)
        {
            _S1087 = true;
        }
        else
        {
            bool _S1129 = oneSide_0(origin_4, smooth_n_3, _S1113);
            _S1087 = _S1129;
        }
        bool _S1130;
        if(sided_0)
        {
            _S1130 = geometry_offset_1 > 0.0f;
        }
        else
        {
            _S1130 = false;
        }
        if(_S1130)
        {
            _S1130 = _S1087;
        }
        else
        {
            _S1130 = false;
        }
        if(_S1130)
        {
            _S1130 = _S1106;
        }
        else
        {
            _S1130 = false;
        }
        if(_S1130)
        {
            _S1130 = _S1125;
        }
        else
        {
            _S1130 = false;
        }
        if(_S1130)
        {
            float _S1131 = sign_0(dot_0(geometry_n_2, (_S1113.rows[int(0)] + _S1113.rows[int(1)] + _S1113.rows[int(2)]) / make_float3 (3.0f) - origin_4));
            float3  lift_n_3 = smooth_n_3 * make_float3 (_S1131);
            float3  _S1132 = origin_4 + make_float3 (geometry_offset_1) * lift_n_3;
            start_4 = _S1132;
            lift_n_0 = lift_n_3;
        }
        if(_S1106)
        {
            _S1130 = _S1125;
        }
        else
        {
            _S1130 = false;
        }
        if(_S1130)
        {
        }
        else
        {
            _S1087 = false;
        }
        if(_S1087)
        {
            bool _S1133 = triangleSpherical_0(start_4, _S1113);
            _S1087 = _S1133;
        }
        else
        {
            _S1087 = false;
        }
        float solid_angle_0;
        if(_S1087)
        {
            float4  _S1134 = sphericalTriangle_0(start_4, _S1113, _S1114);
            float _S1135 = _S1134.w;
            bool _S1136 = _S1135 >= 0.00000999999974738f;
            if(_S1136)
            {
                float3  _S1137 = _S1113.rows[int(1)] - _S1113.rows[int(0)];
                float3  _S1138 = _S1113.rows[int(2)] - _S1113.rows[int(0)];
                float3  _S1139 = cross_0(_S1137, _S1138);
                float3  _S1140 = float3 {_S1134.x, _S1134.y, _S1134.z};
                float _S1141 = dot_0(_S1139, _S1113.rows[int(0)] - start_4) / dot_0(_S1139, _S1140);
                bool _S1142 = _S1141 > 0.0f;
                if(_S1142)
                {
                    _S1087 = (F32_isfinite((_S1141)));
                }
                else
                {
                    _S1087 = false;
                }
                bool _S1143 = !_S1087;
                if(_S1143)
                {
                    return sample_0;
                }
                float3  point_0 = start_4 + _S1140 * make_float3 (_S1141);
                float3  _S1144 = point_0 - _S1113.rows[int(0)];
                float2  _S1145 = make_float2 (dot_0(cross_0(_S1144, _S1138), _S1139), dot_0(cross_0(_S1137, _S1144), _S1139)) / make_float2 (dot_0(_S1139, _S1139));
                shadow_1 = point_0;
                solid_angle_0 = _S1135;
                uv_1 = _S1145;
            }
            else
            {
                shadow_1 = _S1127;
                solid_angle_0 = 0.0f;
            }
        }
        else
        {
            shadow_1 = _S1127;
            solid_angle_0 = 0.0f;
        }
        float3  _S1146 = cross_0(_S1113.rows[int(1)] - _S1113.rows[int(0)], _S1113.rows[int(2)] - _S1113.rows[int(0)]);
        if(_S1077)
        {
            _S1087 = !((dot_0(_S1146, shadow_1 - origin_4)) > 0.0f);
        }
        else
        {
            _S1087 = false;
        }
        if(_S1087)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1147 = sign_0(dot_0(geometry_n_2, shadow_1 - origin_4));
            float3  _S1148 = smooth_n_3 * make_float3 (_S1147);
            if(_S1109)
            {
                _S1087 = true;
            }
            else
            {
                bool _S1149 = solid_angle_0 > 0.0f;
                if(_S1149)
                {
                    _S1087 = geometry_offset_1 > 0.0f;
                }
                else
                {
                    _S1087 = false;
                }
            }
            float3  _S1150 = _slang_select(_S1087, lift_n_0,_S1148);
            float3  _S1151 = origin_4 + make_float3 (geometry_offset_1) * _S1150;
            start_4 = _S1151;
            lift_n_0 = _S1150;
        }
        else
        {
            bool _S1152 = !((dot_0(smooth_n_3, shadow_1 - origin_4)) > 0.0f);
            if(_S1152)
            {
                return sample_0;
            }
        }
        FKHit _S1153 = Hit_x24init_0(uv_1, _S1080.y, triangle_index_3, uint(_S1077), 0.0f);
        float3  _S1154 = shadow_1 - start_4;
        float3  _S1155 = ((((_S1154)) * make_float3(rnorm3df(((_S1154)).x, ((_S1154)).y, ((_S1154)).z))));
        (&sample_0)->dir = _S1155;
        float _S1156 = probability_4;
        float _S1157 = _slang_select(_S1118, 8.0f,1.0f);
        bool _S1158 = _S1084 >= 2U;
        float _S1159 = _slang_select(_S1158, 6.28318548202514648f,_S1157);
        float _S1160 = solidAngle(_S1156, _S1146 * make_float3 (_S1159), _S1154);
        float _S1161 = probability_4 / solid_angle_0;
        bool _S1162 = solid_angle_0 > 0.0f;
        float _S1163 = _slang_select(_S1162, _S1161,_S1160);
        (&sample_0)->density = _S1163;
        float3  _S1164 = shadow_1;
        shadow_1 = _S1154;
        emitter_0 = _S1153;
        emitter_point_0 = _S1164;
    }
    FKHit _S1165 = emitter_0;
    float3  _S1166 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1165);
    bool _S1167 = (emitter_0.instance_index) != 4294967295U;
    if(_S1167)
    {
        bool _S1168 = (fcptShadowFirst());
        bool _S1169 = !_S1168;
        if(_S1169)
        {
            _S1077 = true;
        }
        else
        {
            _S1077 = !all_1(_S1166 == _S1063);
        }
    }
    else
    {
        _S1077 = false;
    }
    if(_S1077)
    {
        FKSurface _S1170 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1170.random_state;
        float3  _S1171 = emitted_0(_S1170.material.emissive, (&sample_0)->dir, _S1170.smooth_n);
        float3  _S1172 = _slang_select(_S1170.skip, _S1063,_S1171);
        float3  _S1173 = _S1172 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1173;
    }
    float3  _S1174 = (&sample_0)->radiance * _S1166;
    bool _S1175 = all_1(_S1166 == _S1063);
    float3  _S1176 = _slang_select(_S1175, _S1063,_S1174);
    (&sample_0)->radiance = _S1176;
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
    float _S1177 = 1.0f / (1.0f + b_2 / a_7 * (b_2 / a_7));
    bool _S1178 = b_2 > 0.0f;
    float _S1179 = _slang_select(_S1178, _S1177,1.0f);
    return _S1179;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S1180 = vertex_0->none;
    if(_S1180)
    {
        return 1.0f;
    }
    uint _S1181 = (fcptLightSlot((*hit_1)));
    float _S1182 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1181, light_point_1);
    float _S1183 = powerHeuristic(vertex_0->pdf, _S1182);
    return _S1183;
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
    bool _S1184 = wavelength_5 > 0.0f;
    if(_S1184)
    {
        float _S1185 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1185);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_1, uint offset_1, uint count_2)
{
    return (e_1 >> offset_1) & ((1U << count_2) - 1U);
}

__device__ float3  safeDivide(float3  a_8, float3  b_3)
{
    float3  _S1186 = a_8 / b_3;
    float3  _S1187 = make_float3 (0.0f);
    bool3  _S1188 = b_3 == _S1187;
    float3  _S1189 = _slang_select(_S1188, _S1187,_S1186);
    return _S1189;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_2, uint count_3)
{
    uint _S1190 = (1U << count_3) - 1U;
    return (e_2 & (~(_S1190 << offset_2))) | ((newbits_0 & _S1190) << offset_2);
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1191 = (counts_0 & 545392672U) >> 5U;
    uint _S1192 = _slang_select(escaped_0, _S1191,0U);
    uint _S1193 = (counts_0 & 3749574623U) - _S1192 - before_0;
    uint _S1194 = extractBits_0(before_0, 24U, 5U);
    uint _S1195 = insertBits_0(_S1193, _S1194, 24U, 5U);
    uint _S1196 = _slang_select(blurs_0, 1U,0U);
    uint _S1197 = insertBits_0(_S1195, _S1196, 31U, 1U);
    return _S1197;
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_3;
    uint _S1198 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1199 = insertBits_0(_S1198, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1199;
    (&candidate_0)->f = f_7;
    uint _S1200 = counts_1 & 8255455U;
    bool _S1201 = end_type_0 == 1U;
    bool _S1202;
    if(_S1201)
    {
        _S1202 = true;
    }
    else
    {
        _S1202 = end_type_0 == 2U;
    }
    if(_S1202)
    {
        _S1202 = true;
    }
    else
    {
        _S1202 = end_type_0 == 3U;
    }
    bool _S1203 = _S1200 == 0U;
    if(_S1203)
    {
        _S1202 = true;
    }
    else
    {
        if(_S1202)
        {
            _S1202 = (_S1200 & 4294700990U) == 0U;
        }
        else
        {
            _S1202 = false;
        }
        if(_S1202)
        {
            _S1202 = (_S1200 & (_S1200 - 1U)) == 0U;
        }
        else
        {
            _S1202 = false;
        }
    }
    uint _S1204 = _slang_select(_S1202, 1U,0U);
    uint _S1205 = insertBits_0(r_3.bounces, _S1204, 30U, 1U);
    (&candidate_0)->bounces = _S1205;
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
    float _S1206 = rgb_to_greyscale(abs_0(f_8));
    return _S1206;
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
    float3  _S1207 = make_float3 (0.0f);
    bool3  _S1208 = isfinite_0(color_4);
    float3  _S1209 = _slang_select(_S1208, color_4,_S1207);
    float _S1210 = (F32_abs((_S1209.x))) + (F32_abs((_S1209.y))) + (F32_abs((_S1209.z)));
    float _S1211 = 3.0f * clamp_2;
    float _S1212 = _S1211 / _S1210;
    bool _S1213 = clamp_2 > 0.0f;
    bool _S1214;
    if(_S1213)
    {
        _S1214 = _S1210 > _S1211;
    }
    else
    {
        _S1214 = false;
    }
    float _S1215 = _slang_select(_S1214, _S1212,1.0f);
    return _S1209 * make_float3 (_S1215);
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1216 = resamplingTarget(weight_1);
    bool _S1217 = _S1216 > 0.0f;
    bool _S1218;
    if(_S1217)
    {
        _S1218 = _S1216 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1218 = false;
    }
    bool _S1219 = !_S1218;
    if(_S1219)
    {
        return;
    }
    uint _S1220 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1221 = _S1220 == 1U;
    float _S1222 = sel_2->clamps.y;
    float _S1223 = sel_2->clamps.x;
    float _S1224 = _slang_select(_S1221, _S1223,_S1222);
    float3  clamped_0 = clampContribution(weight_1, _S1224);
    bool _S1225 = sel_2->sums;
    if(_S1225)
    {
        float3  _S1226 = sel_2->color + clamped_0;
        sel_2->color = _S1226;
        return;
    }
    float _S1227 = sel_2->w_sum + _S1216;
    sel_2->w_sum = _S1227;
    float3  _S1228 = sel_2->color + clamped_0;
    sel_2->color = _S1228;
    Random _S1229 = pcg(sel_2->random_state);
    sel_2->random_state = _S1229.state;
    bool _S1230 = (_S1229.value * sel_2->w_sum) <= _S1216;
    if(_S1230)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_3)
{
    Shift _S1231 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1232 = !nee_vertex_0->none;
    float _S1233 = _slang_select(_S1232, sky_pdf_0,0.0f);
    float3  _S1234 = ray_2->unit_direction;
    float _S1235 = escapeWeight_0(_S1233, ray_2->unit_direction);
    uint _S1236 = prev_0->lobe;
    bool _S1237 = (fcptFlagsEscapes());
    float3  _S1238 = environment_0(_S1234, b_4, (prev_0->lobe) | _slang_select(_S1237, 8U,0U));
    float3  _S1239 = pathColor(throughput_0 * _S1238, spectral_weight_0, wavelength_6);
    if(replay_1)
    {
        bool _S1240 = b_4 == stop_0;
        bool _S1241;
        if(_S1240)
        {
            _S1241 = rc_0 == 3U;
        }
        else
        {
            _S1241 = false;
        }
        if(_S1241)
        {
            return Shift_x24init_0(_S1239 * make_float3 (_S1235) / make_float3 (r_4->jac), density_4 / r_4->jac);
        }
        bool _S1242 = rc_0 == 0U;
        if(_S1242)
        {
            _S1241 = end_type_1 == 3U;
        }
        else
        {
            _S1241 = false;
        }
        if(_S1241)
        {
            _S1241 = b_4 == end_1;
        }
        else
        {
            _S1241 = false;
        }
        if(_S1241)
        {
            _S1241 = !prev_0->rough;
        }
        else
        {
            _S1241 = false;
        }
        if(_S1241)
        {
            return Shift_x24init_0(_S1239 * make_float3 (_S1235), 1.0f);
        }
        return _S1231;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1243 = chain_0->path;
    uint _S1244 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1245 = _S1244 == 1U;
    if(_S1245)
    {
        uint _S1246 = extractBits_0(_S1243, 5U, 5U);
        bool _S1247 = _S1246 == b_4;
        float _S1248 = _slang_select(_S1247, 1.0f,_S1235);
        float3  _S1249 = safeDivide(_S1239 * make_float3 (_S1248), chain_throughput_0);
        (&candidate_2)->radiance = _S1249;
        uint _S1250 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1250;
    }
    else
    {
        bool _S1251 = prev_0->rough;
        if(_S1251)
        {
            uint _S1252 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1253 = insertBits_0(_S1252, 3U, 10U, 2U);
            uint _S1254 = insertBits_0(_S1253, _S1236, 15U, 3U);
            bool _S1255 = prev_0->inside;
            uint _S1256 = _slang_select(_S1255, 1U,0U);
            uint _S1257 = insertBits_0(_S1254, _S1256, 22U, 1U);
            (&candidate_2)->path = _S1257;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1234;
        }
    }
    float3  _S1258 = _S1239 * make_float3 (_S1235);
    Reservoir _S1259 = withEnd(candidate_2, 3U, b_4, _S1258, counts_2);
    offer(sel_3, _S1259, _S1258 * make_float3 (scale_3) / make_float3 (density_4));
    return _S1231;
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
    float3  _S1260 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1260;
    float _S1261 = r_5.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1261;
    float2  _S1262 = sel_4->clamps;
    float2  _S1263 = _S1262 * make_float2 (mis_0);
    sel_4->clamps = _S1263;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    sel_4->clamps = _S1262;
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_2)
{
    Reservoir r_6 = sel_5.r;
    float _S1264 = resamplingTarget((&r_6)->f);
    float _S1265 = sel_5.w_sum / _S1264;
    bool _S1266 = _S1264 > 0.0f;
    float _S1267 = _slang_select(_S1266, _S1265,0.0f);
    (&r_6)->w = _S1267;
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
    uint2  _S1268 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1269 = make_int2 ((int)_S1268.x, (int)_S1268.y);
    float3  _S1270 = make_float3 (0.0f);
    float2  _S1271 = make_float2 (0.0f);
    FKHit _S1272 = Hit_x24init_0(_S1271, 0U, 0U, 0U, 0.0f);
    Domain _S1273 = Domain_x24init_0(_S1270, _S1270, &_S1272, 0.0f, 0.0f, _S1271);
    Domain dom_5 = _S1273;
    bool _S1274 = (fcptCurrentDomain((_S1269), (&dom_5)));
    bool _S1275 = !_S1274;
    if(_S1275)
    {
        Reservoir _S1276 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1269), (_S1276), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1277 = (fcptLoadReservoirTemporal((_S1269)));
    FixedArray<int2 , 3>  partners_0;
    FixedArray<float, 3>  c_n_0;
    uint t_11 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S1277.c;
    for(;;)
    {
        uint _S1278 = (fcptRestirNeighbours());
        if(t_11 < _S1278)
        {
        }
        else
        {
            break;
        }
        int2  _S1279 = partner_0(_S1269, t_11);
        partners_0[t_11] = _S1279;
        Domain neighbor_0 = _S1273;
        bool _S1280 = (fcptCurrentDomain((_S1279), (&neighbor_0)));
        if(_S1280)
        {
            uint domains_1 = domains_0 | (1U << t_11);
            float count_5 = count_4 + 1.0f;
            uint4  _S1281 = (fcptReservoirTemporal((_S1279), (0U)));
            float _S1282 = (U32_asfloat((_S1281.w)));
            c_n_0[t_11] = _S1282;
            float c_sum_1 = c_sum_0 + c_n_0[t_11];
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_12 = t_11 + 1U;
        t_11 = t_12;
    }
    float _S1283 = _S1277.c / (F32_max((count_4), (1.0f)));
    float _S1284 = resamplingTarget(_S1277.f);
    bool _S1285 = count_4 == 0.0f;
    float _S1286 = _slang_select(_S1285, 1.0f,0.0f);
    Selection _S1287 = (Selection{});
    Selection sel_6 = _S1287;
    uint _S1288 = (fcptFrame());
    uint _S1289 = hash(_S1288);
    uint _S1290 = global_invocation_id_0.x;
    uint2  _S1291 = (fcptRenderSize());
    uint _S1292 = stream(_S1289, _S1290 + _S1291.x * global_invocation_id_0.y);
    uint _S1293 = stream(_S1292, 195U);
    (&sel_6)->random_state = _S1293;
    float _S1294 = (fcptClampDirect());
    float _S1295 = (fcptClampIndirect());
    float2  _S1296 = make_float2 (_S1294, _S1295);
    (&sel_6)->clamps = _S1296;
    t_11 = 0U;
    float canonical_mis_0 = _S1286;
    for(;;)
    {
        uint _S1297 = (fcptRestirNeighbours());
        if(t_11 < _S1297)
        {
        }
        else
        {
            break;
        }
        int2  _S1298 = partners_0[t_11];
        bool _S1299 = ((domains_0 >> t_11) & 1U) != 0U;
        if(_S1299)
        {
            float _S1300 = (c_n_0[t_11] + _S1283) / c_sum_0;
            bool _S1301 = _S1284 > 0.0f;
            float canonical_mis_1;
            if(_S1301)
            {
                uint4  _S1302 = (fcptShiftData((_S1269), (t_11)));
                float4  _S1303 = asfloat_0(_S1302);
                float _S1304 = _S1300 * _S1283 * _S1284;
                float _S1305 = _S1283 * _S1284;
                float _S1306 = resamplingTarget(float3 {_S1303.x, _S1303.y, _S1303.z});
                float canonical_mis_2 = canonical_mis_0 + _S1304 / (_S1305 + c_n_0[t_11] * _S1306);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            uint4  _S1307 = (fcptShiftData((_S1298), (t_11)));
            float4  _S1308 = asfloat_0(_S1307);
            float3  _S1309 = float3 {_S1308.x, _S1308.y, _S1308.z};
            bool _S1310 = any_1(_S1309 != _S1270);
            bool _S1311;
            if(_S1310)
            {
                _S1311 = (c_n_0[t_11]) > 0.0f;
            }
            else
            {
                _S1311 = false;
            }
            if(_S1311)
            {
                Reservoir _S1312 = (fcptLoadReservoirTemporal((_S1298)));
                float _S1313 = resamplingTarget(_S1312.f);
                Shift _S1314 = Shift_x24init_0(_S1309, _S1308.w);
                float _S1315 = _S1300 * c_n_0[t_11] * _S1313;
                float _S1316 = c_n_0[t_11] * _S1313;
                float _S1317 = resamplingTarget(_S1309);
                offerShifted(&sel_6, _S1312, _S1314, _S1315 / (_S1316 + _S1283 * _S1317));
            }
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_13 = t_11 + 1U;
        t_11 = t_13;
    }
    offerShifted(&sel_6, _S1277, Shift_x24init_0(_S1277.f, 1.0f), canonical_mis_0);
    Reservoir _S1318 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1269), (_S1318), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1269), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1269), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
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
    uint _S1319 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1320 = _S1319 != 4294967295U;
    if(_S1320)
    {
        uint2  _S1321 = make_uint2 (_S1319, _S1319 >> 14U) & make_uint2 (16383U);
        int2  _S1322 = make_int2 ((int)_S1321.x, (int)_S1321.y);
        ShiftJob _S1323 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1323;
        Shift _S1324 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1325 = _S1319 >> 28U;
        bool _S1326 = spatialJob_0(_S1322, _S1325, &shift_job_0, true);
        Shift shifted_1;
        if(_S1326)
        {
            Domain _S1327 = (&shift_job_0)->dom;
            Reservoir _S1328 = (&shift_job_0)->r;
            Shift _S1329 = passShift_0(&_S1327, &_S1328);
            shifted_1 = _S1329;
        }
        else
        {
            shifted_1 = _S1324;
        }
        fcptStoreShiftData((_S1322), (_S1325), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1330 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1331 = _S1330 != 4294967295U;
    if(_S1331)
    {
        uint2  _S1332 = make_uint2 (_S1330, _S1330 >> 14U) & make_uint2 (16383U);
        int2  _S1333 = make_int2 ((int)_S1332.x, (int)_S1332.y);
        int2  _S1334 = storedNeighbor_0(_S1333);
        uint _S1335 = _S1330 >> 28U;
        Shift _S1336 = temporalShiftAt_0(_S1333, _S1334, _S1335);
        fcptStoreTemporalShift((_S1333), (_S1335), (make_uint4 (asuint_1(_S1336.f).x, asuint_1(_S1336.f).y, asuint_1(_S1336.f).z, (F32_asuint((_S1336.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_9, float b_5, float t_14)
{
    return a_9 + (b_5 - a_9) * t_14;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1337 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1338 = make_int2 ((int)_S1337.x, (int)_S1337.y);
    float3  _S1339 = make_float3 (0.0f);
    float2  _S1340 = make_float2 (0.0f);
    FKHit _S1341 = Hit_x24init_0(_S1340, 0U, 0U, 0U, 0.0f);
    Domain _S1342 = Domain_x24init_0(_S1339, _S1339, &_S1341, 0.0f, 0.0f, _S1340);
    Domain dom_6 = _S1342;
    bool _S1343 = (fcptCurrentDomain((_S1338), (&dom_6)));
    bool _S1344 = !_S1343;
    if(_S1344)
    {
        Reservoir _S1345 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1338), (_S1345), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1346 = (fcptLoadReservoirInitial((_S1338)));
    bool _S1347 = (fcptTemporalQueued());
    bool _S1348 = (fcptSceneUnchanged());
    bool _S1349;
    if(_S1348)
    {
        _S1349 = true;
    }
    else
    {
        _S1349 = !_S1347;
    }
    int2  q_3;
    if(_S1349)
    {
        int2  _S1350 = sampleNeighbor_0(_S1338, _S1346.seed);
        q_3 = _S1350;
    }
    else
    {
        int2  _S1351 = storedNeighbor_0(_S1338);
        q_3 = _S1351;
    }
    bool _S1352 = (q_3.x) >= int(0);
    Reservoir r_7;
    if(_S1352)
    {
        Reservoir _S1353 = (fcptLoadReservoirPrevious((q_3)));
        float _S1354 = (F32_min((_S1353.c), (20.0f)));
        uint _S1355 = (fcptRestirDecorrelation());
        bool _S1356 = _S1355 == 1U;
        float c_t_0;
        if(_S1356)
        {
            uint4  _S1357 = (fcptDuplication((q_3)));
            float _S1358 = (U32_asfloat((_S1357.x)));
            float _S1359 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1358), (0.10000000149011612f))));
            float _S1360 = (F32_min((_S1353.c), (_S1359)));
            c_t_0 = _S1360;
        }
        else
        {
            c_t_0 = _S1354;
        }
        bool _S1361 = (fcptSceneUnchanged());
        float4  _S1362 = make_float4 (_S1353.f.x, _S1353.f.y, _S1353.f.z, 1.0f);
        bool _S1363 = !_S1361;
        if(_S1363)
        {
            _S1349 = _S1347;
        }
        else
        {
            _S1349 = false;
        }
        float4  to_current_0;
        if(_S1349)
        {
            uint4  _S1364 = (fcptTemporalShift((_S1338), (0U)));
            float4  _S1365 = asfloat_0(_S1364);
            to_current_0 = _S1365;
        }
        else
        {
            if(_S1363)
            {
                _S1349 = !_S1347;
            }
            else
            {
                _S1349 = false;
            }
            if(_S1349)
            {
                Shift _S1366 = temporalShiftAt_0(_S1338, q_3, 0U);
                float4  _S1367 = make_float4 (_S1366.f.x, _S1366.f.y, _S1366.f.z, _S1366.jac);
                to_current_0 = _S1367;
            }
            else
            {
                to_current_0 = _S1362;
            }
        }
        Domain own_1 = _S1342;
        if(_S1361)
        {
            _S1349 = true;
        }
        else
        {
            bool _S1368 = (fcptPreviousScenes());
            bool _S1369 = !_S1368;
            if(_S1369)
            {
                _S1349 = (_S1346.w) > 0.0f;
            }
            else
            {
                _S1349 = false;
            }
            if(_S1349)
            {
                bool _S1370 = (fcptStoredDomainInitial((_S1338), (_S1346.seed), (&own_1)));
                _S1349 = _S1370;
            }
            else
            {
                _S1349 = false;
            }
            if(_S1349)
            {
                Domain _S1371 = (fcptPreviousDomain((q_3), (_S1346.seed)));
                Domain _S1372 = _S1371;
                Domain _S1373 = own_1;
                bool _S1374 = sameDomain_0(&_S1372, &_S1373);
                _S1349 = _S1374;
            }
            else
            {
                _S1349 = false;
            }
        }
        float4  _S1375 = make_float4 (_S1346.f.x, _S1346.f.y, _S1346.f.z, 1.0f);
        bool _S1376 = !_S1349;
        if(_S1376)
        {
            _S1349 = _S1347;
        }
        else
        {
            _S1349 = false;
        }
        float4  to_previous_0;
        if(_S1349)
        {
            uint4  _S1377 = (fcptTemporalShift((_S1338), (1U)));
            float4  _S1378 = asfloat_0(_S1377);
            to_previous_0 = _S1378;
        }
        else
        {
            if(_S1376)
            {
                _S1349 = !_S1347;
            }
            else
            {
                _S1349 = false;
            }
            if(_S1349)
            {
                Shift _S1379 = temporalShiftAt_0(_S1338, q_3, 1U);
                float4  _S1380 = make_float4 (_S1379.f.x, _S1379.f.y, _S1379.f.z, _S1379.jac);
                to_previous_0 = _S1380;
            }
            else
            {
                to_previous_0 = _S1375;
            }
        }
        float _S1381 = resamplingTarget(_S1346.f);
        float _S1382 = resamplingTarget(_S1353.f);
        Selection _S1383 = (Selection{});
        Selection sel_7 = _S1383;
        uint _S1384 = (fcptFrame());
        uint _S1385 = hash(_S1384);
        uint _S1386 = global_invocation_id_1.x;
        uint2  _S1387 = (fcptRenderSize());
        uint _S1388 = stream(_S1385, _S1386 + _S1387.x * global_invocation_id_1.y);
        uint _S1389 = stream(_S1388, 194U);
        (&sel_7)->random_state = _S1389;
        float _S1390 = _S1346.c * _S1381;
        float4  _S1391 = to_previous_0;
        float _S1392 = resamplingTarget(float3 {_S1391.x, _S1391.y, _S1391.z});
        float _S1393 = _S1390 / (_S1390 + c_t_0 * _S1392);
        float _S1394 = c_t_0 * _S1382;
        float4  _S1395 = to_current_0;
        float3  _S1396 = float3 {_S1395.x, _S1395.y, _S1395.z};
        float _S1397 = resamplingTarget(_S1396);
        float _S1398 = _S1394 / (_S1394 + _S1346.c * _S1397);
        float2  _S1399 = make_float2 (_S1393, _S1398);
        offerShifted(&sel_7, _S1346, Shift_x24init_0(_S1346.f, 1.0f), _S1393);
        offerShifted(&sel_7, _S1353, Shift_x24init_0(_S1396, to_current_0.w), _S1398);
        Reservoir _S1400 = finalize(sel_7, _S1346.c + c_t_0);
        r_7 = _S1400;
    }
    else
    {
        r_7 = _S1346;
    }
    fcptStoreReservoirTemporal((_S1338), (r_7), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_19, uint k_4)
{
    uint _S1401 = ((p_19.x) >> 11U) | (((p_19.y) >> 11U) << 4U);
    uint _S1402 = 8192U + (k_4 >> 10U) + (_S1401 << 20U);
    uint _S1403 = (fkBlueNoiseSize());
    uint2  _S1404 = noiseOffset(_S1402, _S1403);
    uint2  _S1405 = (p_19 + _S1404) & make_uint2 (2047U);
    return ((_S1405.x) | ((_S1405.y) << 11U)) | ((k_4 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_11)
{
    uint _S1406 = stream(pixel_0, 512U);
    return (_S1406 + n_11 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1407 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1408 = make_int2 ((int)_S1407.x, (int)_S1407.y);
    float3  _S1409 = make_float3 (0.0f);
    float2  _S1410 = make_float2 (0.0f);
    FKHit _S1411 = Hit_x24init_0(_S1410, 0U, 0U, 0U, 0.0f);
    Domain _S1412 = Domain_x24init_0(_S1409, _S1409, &_S1411, 0.0f, 0.0f, _S1410);
    Domain dom_7 = _S1412;
    bool _S1413 = (fcptCurrentDomain((_S1408), (&dom_7)));
    bool _S1414 = !_S1413;
    if(_S1414)
    {
        Reservoir _S1415 = (Reservoir{});
        fcptStoreReservoirInitial((_S1408), (_S1415), ((&dom_7)->hit));
        return;
    }
    uint _S1416 = global_invocation_id_2.x;
    uint2  _S1417 = (fcptRenderSize());
    uint _S1418 = _S1416 + _S1417.x * global_invocation_id_2.y;
    uint _S1419 = (fcptFrame());
    uint _S1420 = hash(_S1419);
    uint _S1421 = stream(_S1420, _S1418);
    Selection _S1422 = (Selection{});
    Selection initial_0 = _S1422;
    uint _S1423 = stream(_S1421, 193U);
    (&initial_0)->random_state = _S1423;
    bool _S1424 = (fcptRestirUsed());
    bool _S1425 = !_S1424;
    (&initial_0)->sums = _S1425;
    float _S1426 = (fcptClampDirect());
    float _S1427 = (fcptClampIndirect());
    float2  _S1428 = make_float2 (_S1426, _S1427);
    uint _S1429 = (fcptSamples());
    float2  _S1430 = _S1428 / make_float2 (float(_S1429));
    (&initial_0)->clamps = _S1430;
    uint _S1431 = stream(_S1421, 0U);
    (&(&initial_0)->r)->seed = _S1431;
    FKHit _S1432 = (&dom_7)->hit;
    uint _S1433 = (fcptSamples());
    float _S1434 = 1.0f / float(_S1433);
    FKHit hit_2 = _S1432;
    uint i_24 = 0U;
    float3  seen_1 = _S1409;
    for(;;)
    {
        uint _S1435 = (fcptSamples());
        if(i_24 < _S1435)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1436 = (Reservoir{});
        Reservoir r_8 = _S1436;
        uint _S1437 = (fcptFrame());
        uint _S1438 = (fcptSamples());
        uint _S1439 = _S1437 * _S1438 + i_24;
        uint _S1440 = noiseOrigin(_S1407, _S1439);
        (&r_8)->seed = _S1440;
        uint _S1441 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1442 = wavelengthStratum(_S1418, _S1439);
        uint _S1443 = insertBits_0(_S1441, _S1442, 25U, 7U);
        (&r_8)->path = _S1443;
        Domain path_0 = dom_7;
        bool _S1444 = seedDomain_0(_S1408, (&r_8)->seed, &path_0);
        bool _S1445 = !_S1444;
        if(_S1445)
        {
            float3  _S1446 = (fcptMissed((_S1408), (path_0), (_S1434)));
            float3  seen_2 = seen_1 + _S1446;
            seen_1 = seen_2;
            uint i_25 = i_24 + 1U;
            i_24 = i_25;
            continue;
        }
        Domain _S1447 = path_0;
        Reservoir _S1448 = r_8;
        Shift _S1449 = passWalk_0(&_S1447, &_S1448, false, _S1434, &initial_0);
        bool _S1450 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
        FKHit hit_3;
        if(_S1450)
        {
            FKHit _S1451 = (&path_0)->hit;
            hit_3 = _S1451;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_25 = i_24 + 1U;
        i_24 = i_25;
    }
    uint _S1452 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1452));
    float3  _S1453 = seen_3 + (&initial_0)->color;
    bool _S1454 = (&initial_0)->sums;
    float3  _S1455 = _slang_select(_S1454, _S1453,seen_3);
    fcptAddColor((_S1408), (make_float4 (_S1455.x, _S1455.y, _S1455.z, 1.0f)));
    Reservoir _S1456 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1408), (_S1456), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_5)
{
    NEEVertex _S1457;
    (&_S1457)->none = none_0;
    (&_S1457)->pdf = pdf_3;
    (&_S1457)->origin = origin_5;
    (&_S1457)->smooth_n = smooth_n_4;
    (&_S1457)->start = start_5;
    return _S1457;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1458;
    (&_S1458)->rough = rough_1;
    (&_S1458)->lobe = lobe_1;
    (&_S1458)->pdf = pdf_4;
    (&_S1458)->cos = cos_0;
    (&_S1458)->inside = inside_0;
    return _S1458;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1459 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1460 = 64U + bounce_0 * 17U;
    uint _S1461 = (fkBlueNoiseSize());
    uint2  _S1462 = noiseOffset(_S1460, _S1461);
    uint2  _S1463 = (_S1459 + _S1462) & make_uint2 (2047U);
    return ((_S1463.x) | ((_S1463.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1464 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1465 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1466 = _S1465 / make_float3 (_S1464.x + _S1464.y + _S1464.z);
    float3  _S1467 = scatter_0 * _S1465 / make_float3 (dot_0(scatter_0, _S1464));
    float3  _S1468 = _slang_select(scatters_0, _S1467,_S1466);
    return _S1468;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1469 = b_6 > 0U;
    uint _S1470 = _slang_select(_S1469, prev_lobe_0,3U);
    return _S1470;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1471;
    (&_S1471)->extinction_behind = extinction_behind_0;
    (&_S1471)->extinction_front = extinction_front_0;
    (&_S1471)->fillings = fillings_0;
    (&_S1471)->side = side_1;
    (&_S1471)->depth = depth_3;
    (&_S1471)->lobe = lobe_2;
    (&_S1471)->surface = surface_4;
    (&_S1471)->length = length_2;
    (&_S1471)->width = width_1;
    (&_S1471)->own = *own_2;
    (&_S1471)->fiber = fiber_0;
    return _S1471;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1472 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1472)
    {
        return 0.07957746833562851f;
    }
    float _S1473 = g_0 * g_0;
    float _S1474 = 1.0f + _S1473 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1473) * 0.25f * 0.31830987334251404f / (_S1474 * (F32_sqrt((_S1474))));
}

__device__ bool blurs(float filter_0, float min_pdf_0)
{
    bool _S1475 = filter_0 < 4.294967296e+09f;
    bool _S1476;
    if(_S1475)
    {
        _S1476 = (filter_0 * min_pdf_0) < 1.0f;
    }
    else
    {
        _S1476 = false;
    }
    return _S1476;
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1477 = drawPair(random_state_8, 11U);
    float _S1478 = 1.0f - 2.0f * _S1477.x;
    float _S1479 = (F32_sqrt(((F32_max((1.0f - _S1478 * _S1478), (0.0f))))));
    float _S1480 = 6.28318548202514648f * _S1477.y;
    return make_float3 (_S1479 * (F32_cos((_S1480))), _S1479 * (F32_sin((_S1480))), _S1478);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1481 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1481)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1482 = isotropic_0(random_state_9);
        return _S1482;
    }
    float2  _S1483 = drawPair(random_state_9, 11U);
    float _S1484 = g_1 * g_1;
    float _S1485 = 2.0f * g_1;
    float _S1486 = (1.0f - _S1484) / (1.0f - g_1 + _S1485 * _S1483.x);
    float _S1487 = clamp_0((1.0f + _S1484 - _S1486 * _S1486) / _S1485, -1.0f, 1.0f);
    float _S1488 = (F32_sqrt(((F32_max((1.0f - _S1487 * _S1487), (0.0f))))));
    float _S1489 = 6.28318548202514648f * _S1483.y;
    float _S1490 = phaseHG_0(g_1, _S1487);
    *pdf_5 = _S1490;
    float3  _S1491 = tangentToWorld(make_float3 (_S1488 * (F32_cos((_S1489))), _S1487, _S1488 * (F32_sin((_S1489)))), dir_12);
    float3  _S1492 = ((((_S1491)) * make_float3(rnorm3df(((_S1491)).x, ((_S1491)).y, ((_S1491)).z))));
    return _S1492;
}

__device__ uint counted(uint counts_4, uint kind_0)
{
    uint _S1493 = 1U << kind_0;
    uint _S1494 = extractBits_0(counts_4, kind_0, 5U);
    bool _S1495 = _S1494 < 31U;
    uint _S1496 = _slang_select(_S1495, _S1493,0U);
    return counts_4 + _S1496;
}

__device__ uint taken(uint counts_5, uint kind_1)
{
    uint _S1497 = counted(counts_5 & 3749574623U, kind_1);
    return _S1497 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1498;
    (&_S1498)->albedo = albedo_1;
    (&_S1498)->emissive = emissive_1;
    (&_S1498)->roughness = roughness_0;
    (&_S1498)->metallic = metallic_0;
    (&_S1498)->transmission = transmission_0;
    (&_S1498)->ior = ior_1;
    (&_S1498)->absorption = absorption_0;
    (&_S1498)->specular_tint = specular_tint_0;
    (&_S1498)->specular_level = specular_level_0;
    (&_S1498)->translucent = translucent_0;
    (&_S1498)->sheen = sheen_2;
    (&_S1498)->sheen_roughness = sheen_roughness_0;
    (&_S1498)->anisotropy = anisotropy_0;
    (&_S1498)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1498)->tangent = tangent_2;
    (&_S1498)->velvet = velvet_0;
    (&_S1498)->toon = toon_2;
    (&_S1498)->dispersion = dispersion_0;
    (&_S1498)->coat = coat_3;
    (&_S1498)->coat_roughness = coat_roughness_0;
    (&_S1498)->coat_ior = coat_ior_0;
    (&_S1498)->coat_tint = coat_tint_0;
    (&_S1498)->coat_normal = coat_normal_0;
    return _S1498;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1499;
    (&_S1499)->scatter = scatter_1;
    (&_S1499)->extinction = extinction_1;
    (&_S1499)->g = g_2;
    return _S1499;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1500;
    (&_S1500)->smooth_n = smooth_n_5;
    (&_S1500)->geometry_n = geometry_n_3;
    (&_S1500)->geometry_offset = geometry_offset_2;
    (&_S1500)->material = *material_18;
    (&_S1500)->skip = skip_0;
    (&_S1500)->random_state = random_state_10;
    (&_S1500)->coverage = coverage_0;
    (&_S1500)->encloses = encloses_0;
    (&_S1500)->volume = *volume_0;
    (&_S1500)->fills = fills_0;
    (&_S1500)->hair = hair_0;
    (&_S1500)->closure_offset = closure_offset_0;
    (&_S1500)->closure_count = closure_count_0;
    return _S1500;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1501 = surface_5->coverage;
    bool _S1502 = u_1 < _S1501;
    if(_S1502)
    {
        return *surface_5;
    }
    float3  _S1503 = make_float3 (0.0f);
    float3  _S1504 = make_float3 (1.0f);
    BSDFMaterial _S1505 = Material_x24init_0(_S1503, _S1503, 0.0f, 0.0f, 0.0f, 0.0f, _S1503, _S1504, 1.0f, _S1503, _S1503, 0.5f, 0.0f, 0.0f, _S1503, 0.0f, _S1503, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1504, _S1503);
    BSDFMaterial material_19 = _S1505;
    (&material_19)->albedo = _S1504;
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
    bool _S1506 = transmission_1 > 0.0f;
    bool _S1507;
    if(_S1506)
    {
        _S1507 = true;
    }
    else
    {
        _S1507 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1508 = _slang_select(_S1507, 1.0f,-1.0f);
    return _S1508;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_12)
{
    return (dot_0(dir_13, n_12)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1509 = surface_6->geometry_n;
    float _S1510 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1511 = surface_6->smooth_n * make_float3 (_S1510);
    (&faced_0)->smooth_n = _S1511;
    float3  _S1512 = _S1509 * make_float3 (_S1510);
    (&faced_0)->geometry_n = _S1512;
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
    float3  _S1513 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1513));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1514 = (material_20.dispersion) > 0.0f;
    bool _S1515;
    if(_S1514)
    {
        _S1515 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1515 = false;
    }
    return _S1515;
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
        uint _S1516 = (low_1 + high_1 + 1U) / 2U;
        bool _S1517 = (WAVELENGTH_CDF_0[_S1516]) <= u_2;
        if(_S1517)
        {
            low_1 = _S1516;
        }
        else
        {
            uint _S1518 = _S1516 - 1U;
            high_1 = _S1518;
        }
    }
    uint _S1519 = low_1;
    float _S1520 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1519]) / _S1520), _S1520 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1521 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1522 = (U32_min((uint(_S1521)), (79U)));
    uint _S1523 = 3U * _S1522;
    float3  _S1524 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1523], WAVELENGTH_WEIGHTS_0[_S1523 + 1U], WAVELENGTH_WEIGHTS_0[_S1523 + 2U]);
    float3  _S1525 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1523 + 3U], WAVELENGTH_WEIGHTS_0[_S1523 + 4U], WAVELENGTH_WEIGHTS_0[_S1523 + 5U]);
    return _S1524 + (_S1525 - _S1524) * make_float3 (_S1521 - float(_S1522));
}

__device__ float blurOf(float filter_1, float min_pdf_1)
{
    float _S1526 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_1))) * 0.5f)));
    bool _S1527 = blurs(filter_1, min_pdf_1);
    float _S1528 = _slang_select(_S1527, _S1526,0.0f);
    return _S1528;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1529 = rgb_to_greyscale(material_21->translucent);
    return _S1529 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1530 = !(dispersion_1 > 0.0f);
    if(_S1530)
    {
        return ior_2;
    }
    float _S1531 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1531 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1532 = n_dot_v_0 < 0.0f;
    float _S1533 = _slang_select(_S1532, material_22.ior,1.0f);
    float _S1534 = _slang_select(_S1532, 1.0f,material_22.ior);
    return make_float2 (_S1533, _S1534);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1535 = wavelength_9 > 0.0f;
    if(_S1535)
    {
        float _S1536 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1536;
    }
    float2  _S1537 = vertexEta(refractive_0, n_dot_v_1);
    return _S1537;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1538 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1539 = mix_0(make_float3 (_S1538), material_24.albedo, material_24.metallic);
    float _S1540 = rgb_to_greyscale(_S1539);
    float _S1541 = (F32_max(((1.0f - _S1540) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1542 = _S1541 > 0.03999999910593033f;
    bool _S1543;
    if(_S1542)
    {
        _S1543 = true;
    }
    else
    {
        _S1543 = (material_24.roughness) > 0.10000000149011612f;
    }
    return _S1543;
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
            BSDFMaterial _S1544 = (fkClosureMaterial((offset_3), (k_5)));
            BSDFMaterial _S1545 = pathMaterial(_S1544, wavelength_10);
            BSDFMaterial _S1546 = blurred(_S1545, blur_3);
            bool _S1547 = neeDecision(_S1546, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1547;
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
    MediumSides _S1548;
    (&_S1548)->behind = *behind_1;
    (&_S1548)->front = *front_0;
    (&_S1548)->fillings = fillings_1;
    (&_S1548)->face = face_1;
    return _S1548;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1549 = surface_7->geometry_n;
    MediumSides _S1550 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1550;
    bool _S1551 = surface_7->encloses;
    if(_S1551)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1552 = (dot_0(dir_15, _S1549)) > 0.0f;
        if(_S1552)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1553 = surface_8->geometry_n;
    ShadowContext _S1554 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1555 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1555)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1556 = - _S1553;
        float3  _S1557 = _slang_select(turned_0, _S1556,_S1553);
        (&faced_1)->geometry_n = _S1557;
        FKMedium _S1558 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1559 = faced_1;
        FKMedium _S1560 = _S1558;
        MediumSides _S1561 = mediumSides_0(&_S1559, &_S1560, filling_1, dir_16, outside_1);
        ShadowContext _S1562 = ShadowContext_x24init_0(_S1561.behind.extinction, _S1561.front.extinction, _S1561.fillings, _S1553, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1563 = _S1561.fillings;
            ShadowContext _S1564 = ShadowContext_x24init_0(_S1561.front.extinction, _S1561.behind.extinction, uint2 {_S1563.y, _S1563.x}, _S1553, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1564;
        }
        else
        {
            context_4 = _S1562;
        }
    }
    else
    {
        context_4 = _S1554;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_13, uint offset_4, uint count_7, float wavelength_11, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1565;
    uint i_28;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1566 = make_float3 (0.0f);
        _S1565 = _S1566;
        FixedArray<float3 , 6>  _S1567 = { { _S1566, _S1566, _S1566, _S1566, _S1566, _S1566 } };
        terms_4[int(0)] = _S1566;
        terms_4[int(1)] = _S1566;
        terms_4[int(2)] = _S1566;
        terms_4[int(3)] = _S1566;
        terms_4[int(4)] = _S1566;
        terms_4[int(5)] = _S1566;
        FixedArray<float, 6>  _S1568 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1569 = (fkClosureWeight((offset_4), (k_7)));
            float total_3 = total_2 + _S1569;
            uint k_8 = k_7 + 1U;
            k_7 = k_8;
            total_2 = total_3;
        }
        bool _S1570 = !(total_2 > 0.0f);
        if(_S1570)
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
            BSDFMaterial _S1571 = (fkClosureMaterial((offset_4), (k_7)));
            BSDFMaterial _S1572 = pathMaterial(_S1571, wavelength_11);
            BSDFMaterial _S1573 = blurred(_S1572, blur_4);
            Facets _S1574 = drawFacets(in_dir_8, n_13, _S1573, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_13, _S1573, eta_i_8, eta_o_7, refracted_6, _S1574, &throughputs_2, &lp_1);
            float _S1575 = (fkClosureWeight((offset_4), (k_7)));
            uint _S1576 = droppedLobes(mask_4, _S1573);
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
                bool _S1577 = (lp_1[i_28]) > 0.0f;
                if(_S1577)
                {
                    float3  _S1578 = make_float3 (_S1575) * throughputs_2[i_28] * make_float3 (lp_1[i_28]);
                    bool _S1579 = ((_S1576 >> i_28) & 1U) == 1U;
                    float3  _S1580 = _slang_select(_S1579, _S1566,_S1578);
                    float3  _S1581 = terms_4[i_28] + _S1580;
                    terms_4[i_28] = _S1581;
                    float _S1582 = _S1575 / total_2 * lp_1[i_28];
                    float _S1583 = pdfs_5[i_28] + _S1582;
                    pdfs_5[i_28] = _S1583;
                    float _S1584 = *density_6 + _S1582;
                    *density_6 = _S1584;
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
    float3  f_9 = _S1565;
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
    float3  _S1585 = light_2->dir;
    bool _S1586 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1587 = closuresBSDF(in_dir_9, _S1585, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, blur_5, mask_5, eta_3.x, eta_3.y, _S1586, surface_9->random_state, &density_7);
    bool _S1588;
    if(competing_4)
    {
        _S1588 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1588 = false;
    }
    float3  _S1589 = _S1587 * light_2->radiance;
    float _S1590 = light_2->density * light_2->density;
    float _S1591 = _S1590 / (_S1590 + density_7 * density_7);
    float _S1592 = _slang_select(_S1588, _S1591,1.0f);
    return _S1589 * make_float3 (_S1592);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_5, Facets * facets_3, uint mask_6)
{
    float3  _S1593 = light_3->dir;
    bool _S1594 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1593, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1594, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1595;
    if(competing_5)
    {
        _S1595 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1595 = false;
    }
    float3  _S1596 = make_float3 (0.0f);
    uint _S1597 = droppedLobes(mask_6, *material_25);
    uint i_31 = 0U;
    float3  f_11 = _S1596;
    for(;;)
    {
        if(i_31 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1598 = (pdfs_6[i_31]) > 0.0f;
        bool _S1599;
        if(_S1598)
        {
            _S1599 = ((_S1597 >> i_31) & 1U) == 0U;
        }
        else
        {
            _S1599 = false;
        }
        if(_S1599)
        {
            float3  f_12;
            if(_S1595)
            {
                float _S1600 = light_3->density;
                float _S1601 = pdfs_6[i_31] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_31] * make_float3 (pdfs_6[i_31]) / make_float3 (_S1600 * (1.0f + _S1601 * _S1601));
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
    float3  _S1602 = f_11 * light_3->radiance;
    float3  _S1603 = _S1602 * make_float3 (light_3->density);
    float3  _S1604 = _slang_select(_S1595, _S1603,_S1602);
    return _S1604;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1605;
    (&_S1605)->unit_direction = unit_direction_1;
    (&_S1605)->throughput = throughput_2;
    (&_S1605)->random_state = random_state_12;
    (&_S1605)->refracted = refracted_7;
    (&_S1605)->lobe = lobe_4;
    (&_S1605)->pdf = pdf_6;
    return _S1605;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1606;
    (&_S1606)->material_26 = *material_27;
    (&_S1606)->facets_4 = *facets_5;
    (&_S1606)->total_4 = total_5;
    return _S1606;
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
        float _S1607 = (fkClosureWeight((offset_5), (k_10)));
        float total_7 = total_6 + _S1607;
        uint k_11 = k_10 + 1U;
        k_10 = k_11;
        total_6 = total_7;
    }
    float3  _S1608 = make_float3 (0.0f);
    float3  _S1609 = make_float3 (1.0f);
    Facets _S1610 = Facets_x24init_0(_S1608, _S1608);
    BSDFMaterial _S1611 = Material_x24init_0(_S1608, _S1608, 0.0f, 0.0f, 0.0f, 0.0f, _S1608, _S1609, 1.0f, _S1608, _S1608, 0.5f, 0.0f, 0.0f, _S1608, 0.0f, _S1608, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1609, _S1608);
    Facets _S1612 = _S1610;
    ClosurePick_0 _S1613 = ClosurePick_x24init_0(&_S1611, &_S1612, 0.0f);
    ClosurePick_0 picked_0 = _S1613;
    (&picked_0)->total_4 = total_6;
    bool _S1614 = !(total_6 > 0.0f);
    if(_S1614)
    {
        return picked_0;
    }
    Random _S1615 = draw(random_state_13, 2147483650U);
    float _S1616 = _S1615.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1616;
    for(;;)
    {
        uint _S1617 = pick_2 + 1U;
        if(_S1617 < count_8)
        {
        }
        else
        {
            break;
        }
        float _S1618 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1619 = !(u_3 >= _S1618);
        if(_S1619)
        {
            break;
        }
        float u_4 = u_3 - _S1618;
        pick_2 = _S1617;
        u_3 = u_4;
    }
    BSDFMaterial _S1620 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1621 = pathMaterial(_S1620, wavelength_13);
    BSDFMaterial _S1622 = blurred(_S1621, blur_6);
    (&picked_0)->material_26 = _S1622;
    Facets _S1623 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1623;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_11, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_14, uint random_state_14)
{
    float2  _S1624 = drawPair(random_state_14, 3U);
    float _S1625 = _S1624.x;
    float _S1626 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1625 * _S1625))))));
    float _S1627 = 6.28318548202514648f * _S1624.y;
    float3  _S1628 = tangentToWorld(make_float3 (_S1626 * (F32_cos((_S1627))), _S1625, _S1626 * (F32_sin((_S1627)))), n_i_11);
    float3  _S1629 = _S1628 + v_11;
    float3  _S1630 = ((((_S1629)) * make_float3(rnorm3df(((_S1629)).x, ((_S1629)).y, ((_S1629)).z))));
    float3  _S1631 = sheenVelvetBSDF(_S1628, v_11, _S1630, n_i_11, material_28, w_14);
    float _S1632 = sheenVelvetPDF(_S1625, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1628, _S1631, random_state_14, false, 4U, _S1632);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_12, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1633 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1634 = ((((_S1633)) * make_float3(rnorm3df(((_S1633)).x, ((_S1633)).y, ((_S1633)).z))));
    float3  _S1635 = coatBSDF(w_15);
    float _S1636 = coatPDF(v_12, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1634, _S1635, random_state_15, false, 5U, _S1636);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1637 = (F32_sqrt((random_1_0)));
    float _S1638 = 6.28318548202514648f * random_2_0;
    float _S1639 = _S1637 * (F32_cos((_S1638)));
    float _S1640 = _S1637 * (F32_sin((_S1638)));
    float _S1641 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1639 * _S1639 - _S1640 * _S1640))))));
    return make_float3 (_S1639, _S1641, _S1640);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_16, uint random_state_16)
{
    float2  _S1642 = drawPair(random_state_16, 3U);
    float3  _S1643 = sampleCosWeightedHemisphere(_S1642.x, _S1642.y);
    bool _S1644 = u_5 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1645 = _S1643.y;
    float _S1646 = - _S1645;
    float _S1647 = _slang_select(_S1644, _S1646,_S1645);
    float3  _S1648 = tangentToWorld(make_float3 (_S1643.x, _S1647, _S1643.z), n_i_12);
    float3  _S1649 = diffuseBSDF(_S1648, n_i_12, material_29, w_16);
    float _S1650 = diffusePDF(_S1647, n_i_dot_v_4, material_29, w_16);
    return SampleBSDF_x24init_0(_S1648, _S1649, random_state_16, _S1644, 0U, _S1650);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1651 = drawPair(random_state_17, 3U);
    float _S1652 = _S1651.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1653 = (F32_acos((clamp_0(1.0f - _S1652, -1.0f, 1.0f))));
        core_0 = _S1653;
    }
    else
    {
        float _S1654 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1652)))), (1.0f))))));
        core_0 = _S1654;
    }
    float _S1655 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1656 = core_0 < (profile_3.a);
    float _S1657 = _slang_select(_S1656, core_0,_S1655);
    float t_15 = _S1657;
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
        float _S1658 = toonP(t_15, profile_3.a, profile_3.s);
        float _S1659 = _S1658 * (F32_sin((t_15)));
        float _S1660 = (F32_cos((t_15)));
        float _S1661 = _slang_select(profile_3.glossy, 1.0f,_S1660);
        float _S1662 = _S1659 * _S1661;
        float _S1663 = toonIntegral(t_15, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1664 = (_S1663 - _S1652) / _S1662;
        bool _S1665 = _S1662 > 0.0f;
        float _S1666 = _slang_select(_S1665, _S1664,0.0f);
        float _S1667 = clamp_0(t_15 - _S1666, 0.0f, profile_3.b);
        int k_13 = k_12 + int(1);
        t_15 = _S1667;
        k_12 = k_13;
    }
    float _S1668 = 6.28318548202514648f * _S1651.y;
    float _S1669 = (F32_sin((t_15)));
    float3  _S1670 = tangentToWorld(make_float3 (_S1669 * (F32_cos((_S1668))), (F32_cos((t_15))), _S1669 * (F32_sin((_S1668)))), profile_3.axis);
    float3  _S1671 = toonBSDF(_S1670, n_i_13, profile_3, w_17);
    bool _S1672 = (dot_0(n_i_13, _S1670)) < 0.0f;
    float _S1673 = toonPDF(_S1670, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1670, _S1671, random_state_17, _S1672, 6U, _S1673);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1674 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1675 = refractBSDF(_S1674, material_30, w_18);
    float _S1676 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1675, random_state_18, true, 1U, _S1676);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1677 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1678 = ((((_S1677)) * make_float3(rnorm3df(((_S1677)).x, ((_S1677)).y, ((_S1677)).z))));
    float _S1679 = maskingG1(_S1678, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1680 = reflectBSDF(_S1679, w_19);
    float _S1681 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1678, _S1680, random_state_19, false, 2U, _S1681);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_14, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1682 = negate_0(in_dir_14);
    float _S1683 = dot_0(n_14, _S1682);
    float _S1684 = sign_0(_S1683);
    float3  n_i_16 = n_14 * make_float3 (_S1684);
    float _S1685 = (F32_abs((_S1683)));
    float _S1686 = material_31.roughness;
    float _S1687 = _S1686 * _S1686;
    AnisotropicFrame _S1688 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1689 = sheenProfile(_S1682, n_i_16, material_31);
    CoatFrame _S1690 = coatFrame(material_31, n_i_16);
    float3  _S1691 = coatSeries(_S1690, material_31);
    Weights _S1692 = lobeWeights(in_dir_14, _S1682, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1688, _S1689, _S1690, _S1691, material_31, eta_i_11, eta_o_10);
    Random _S1693 = draw(random_init_0, 2U);
    bool _S1694 = (_S1693.value) < (_S1692.p_sheen_velvet);
    if(_S1694)
    {
        SampleBSDF _S1695 = sheenVelvetSample(_S1682, n_i_16, _S1685, material_31, _S1692, _S1693.state);
        return _S1695;
    }
    float _S1696 = _S1693.value - _S1692.p_sheen_velvet;
    bool _S1697 = _S1696 < (_S1692.p_coat);
    if(_S1697)
    {
        SampleBSDF _S1698 = coatSample(in_dir_14, _S1682, facets_6.coat_h, _S1690, _S1692, _S1693.state);
        return _S1698;
    }
    float _S1699 = _S1696 - _S1692.p_coat;
    bool _S1700 = _S1699 < (_S1692.p_diffuse);
    if(_S1700)
    {
        SampleBSDF _S1701 = diffuseSample(_S1699, n_i_16, _S1685, material_31, _S1692, _S1693.state);
        return _S1701;
    }
    bool _S1702 = _S1699 < (_S1692.p_diffuse + _S1692.p_toon);
    if(_S1702)
    {
        ToonProfile _S1703 = toonProfile(_S1682, n_i_16, material_31);
        SampleBSDF _S1704 = toonSample(n_i_16, _S1703, _S1692, _S1693.state);
        return _S1704;
    }
    float _S1705 = vndfPDF(_S1682, facets_6.h, n_i_16, _S1685, _S1687, _S1688, _S1692.v_dot_h);
    bool _S1706 = (_S1699 - _S1692.p_toon) < (_S1692.p_diffuse + _S1692.p_refract);
    if(_S1706)
    {
        SampleBSDF _S1707 = refractSample(facets_6.h, n_i_16, _S1687, _S1688, material_31, _S1692, _S1705, eta_i_11, eta_o_10, _S1693.state);
        return _S1707;
    }
    SampleBSDF _S1708 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1687, _S1688, _S1692, _S1705, _S1693.state);
    return _S1708;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_15, float eta_i_12, float eta_o_11)
{
    float3  _S1709 = negate_0(in_dir_15);
    float3  _S1710 = negate_0(make_float3 (eta_i_12) * _S1709 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1711 = ((((_S1710)) * make_float3(rnorm3df(((_S1710)).x, ((_S1710)).y, ((_S1710)).z))));
    float _S1712 = sign_0(dot_0(n_15, _S1709));
    float _S1713 = sign_0(dot_0(_S1710, n_15 * make_float3 (_S1712)));
    return _S1711 * make_float3 (_S1713);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_16, uint offset_6, uint count_9, float wavelength_14, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1714 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1715 = { { _S1714, _S1714, _S1714, _S1714, _S1714, _S1714 } };
        terms_5[int(0)] = _S1714;
        terms_5[int(1)] = _S1714;
        terms_5[int(2)] = _S1714;
        terms_5[int(3)] = _S1714;
        terms_5[int(4)] = _S1714;
        terms_5[int(5)] = _S1714;
        FixedArray<float, 6>  _S1716 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1717 = (fkClosureWeight((offset_6), (k_14)));
            float total_9 = total_8 + _S1717;
            uint k_15 = k_14 + 1U;
            k_14 = k_15;
            total_8 = total_9;
        }
        bool _S1718 = !(total_8 > 0.0f);
        if(_S1718)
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
            BSDFMaterial _S1719 = (fkClosureMaterial((offset_6), (k_14)));
            BSDFMaterial _S1720 = pathMaterial(_S1719, wavelength_14);
            BSDFMaterial _S1721 = blurred(_S1720, blur_7);
            Facets _S1722 = drawFacets(in_dir_16, n_16, _S1721, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_16, _S1721, eta_i_13, eta_o_12, refracted_8, _S1722, &throughputs_4, &lp_2);
            float _S1723 = (fkClosureWeight((offset_6), (k_14)));
            uint _S1724 = droppedLobes(0U, _S1721);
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
                bool _S1725 = (lp_2[i_33]) > 0.0f;
                if(_S1725)
                {
                    float3  _S1726 = make_float3 (_S1723) * throughputs_4[i_33] * make_float3 (lp_2[i_33]);
                    bool _S1727 = ((_S1724 >> i_33) & 1U) == 1U;
                    float3  _S1728 = _slang_select(_S1727, _S1714,_S1726);
                    float3  _S1729 = terms_5[i_33] + _S1728;
                    terms_5[i_33] = _S1729;
                    float _S1730 = _S1723 / total_8 * lp_2[i_33];
                    float _S1731 = pdfs_7[i_33] + _S1730;
                    pdfs_7[i_33] = _S1731;
                    float density_10 = density_8 + _S1730;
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
    uint _S1732 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1733 = (limits_1 | 545392672U) - (counts_6 & 3749574623U) - _S1732;
    uint _S1734 = extractBits_0(counts_6, 24U, 5U);
    uint _S1735 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1736 = _S1734 == _S1735;
    bool _S1737;
    if(_S1736)
    {
        _S1737 = (_S1733 & 545392672U) == 545392672U;
    }
    else
    {
        _S1737 = false;
    }
    return _S1737;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1738 = lobe_5 == 0U;
    bool _S1739;
    if(_S1738)
    {
        _S1739 = true;
    }
    else
    {
        _S1739 = lobe_5 == 4U;
    }
    if(_S1739)
    {
        _S1739 = true;
    }
    else
    {
        _S1739 = lobe_5 == 6U;
    }
    uint _S1740 = _slang_select(_S1739, 0U,6U);
    bool _S1741 = lobe_5 == 1U;
    if(_S1741)
    {
        _S1739 = true;
    }
    else
    {
        _S1739 = through_3;
    }
    uint _S1742 = _slang_select(_S1739, 12U,_S1740);
    return _S1742;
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
    bool _S1743;
    bool _S1744;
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
    int _S1745;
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
    float3  _S1746 = make_float3 (0.0f);
    Shift _S1747 = Shift_x24init_0(_S1746, 0.0f);
    uint _S1748 = r_9->path;
    uint _S1749 = extractBits_0(r_9->path, 0U, 5U);
    uint _S1750 = extractBits_0(_S1748, 5U, 5U);
    uint _S1751 = extractBits_0(_S1748, 10U, 2U);
    uint _S1752 = extractBits_0(_S1748, 12U, 3U);
    uint _S1753 = _S1750 - 1U;
    bool _S1754 = _S1752 == 3U;
    uint _S1755 = _slang_select(_S1754, 1U,0U);
    uint _S1756 = _S1749 + _S1755;
    bool _S1757 = _S1751 == 0U;
    uint _S1758 = _slang_select(_S1757, _S1756,_S1753);
    FKHit _S1759 = (fcptReservoirHit((*r_9)));
    float3  _S1760 = dom_8->x0;
    float3  _S1761 = dom_8->x1 - dom_8->x0;
    float3  _S1762 = ((((_S1761)) * make_float3(rnorm3df(((_S1761)).x, ((_S1761)).y, ((_S1761)).z))));
    FKRay _S1763 = Ray_x24init_0(dom_8->x1, _S1762);
    FKRay ray_3 = _S1763;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1746;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1746;
    float3  extinction_in_0 = _S1746;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1764 = dom_8->spread;
    float _S1765 = dom_8->width;
    float _S1766 = length_0(_S1761);
    NEEVertex _S1767 = NEEVertex_x24init_0(true, 0.0f, _S1746, _S1746, _S1746);
    NEEVertex nee_vertex_1 = _S1767;
    Vertex _S1768 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1768;
    Reservoir _S1769 = (Reservoir{});
    Reservoir chain_1 = _S1769;
    uint _S1770 = r_9->seed;
    (&chain_1)->seed = r_9->seed;
    uint _S1771 = extractBits_0(_S1748, 24U, 8U);
    uint _S1772 = insertBits_0(0U, _S1771, 24U, 8U);
    (&chain_1)->path = _S1772;
    uint _S1773 = (fcptMaxBounces());
    bool _S1774 = !sel_8->sums;
    uint last_b_0;
    if(_S1774)
    {
        uint _S1775 = (U32_min((_S1773), (30U)));
        last_b_0 = _S1775;
    }
    else
    {
        last_b_0 = _S1773;
    }
    float _S1776 = (fcptFilterGlossy());
    float _S1777 = 1.0f / _S1776;
    float _S1778 = (fcptFilterGlossy());
    bool _S1779 = _S1778 > 0.0f;
    float _S1780 = _slang_select(_S1779, _S1777,4.294967296e+09f);
    uint _S1781 = (fcptCaustics());
    bool _S1782 = (_S1781 & 1U) != 0U;
    uint _S1783 = _slang_select(_S1782, 0U,36U);
    bool _S1784 = (_S1781 & 2U) != 0U;
    uint _S1785 = _slang_select(_S1784, 0U,2U);
    uint _S1786 = _S1783 | _S1785;
    uint _S1787 = (fcptBounceLimits());
    uint _S1788 = extractBits_0(_S1787, 24U, 5U);
    bool _S1789 = _S1788 > 0U;
    uint limits_2;
    if(_S1789)
    {
        uint limits_3 = _S1787 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1787;
    }
    (&ray_3)->origin = _S1760;
    (&hit_4)->distance = _S1766;
    FKMedium _S1790 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1791 = filling_2;
    bool _S1792 = (fcptVaryingUsed());
    uint _S1793 = _slang_select(_S1792, _S1791,4294967295U);
    filling_2 = _S1793;
    scatter_in_0 = _S1790.scatter;
    extinction_in_0 = _S1790.extinction;
    g_in_0 = _S1790.g;
    Reservoir _S1794 = chain_1;
    uint _S1795 = filling_2;
    for(;;)
    {
        bool _S1796 = (fcptVaryingUsed());
        if(_S1796)
        {
            passed_0 = _S1795 != 4294967295U;
        }
        else
        {
            passed_0 = false;
        }
        if(passed_0)
        {
            float _S1797 = (fcptMajorant((_S1795)));
            bool _S1798 = _S1797 > 0.0f;
            collides_0 = _S1798;
        }
        else
        {
            bool _S1799 = any_1(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1799;
        }
        if(replay_2)
        {
            turned_1 = 4294967295U == _S1758;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1751 == 1U;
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
            ended_0 = _S1747;
            min_pdf_2 = 4.294967296e+09f;
            counts_7 = 0U;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1764;
            width_3 = _S1765;
            density_11 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passed_0 = true;
            break;
        }
        bool _S1800 = (&prev_1)->rough;
        if(_S1800)
        {
            turned_1 = !collides_0;
        }
        else
        {
            turned_1 = false;
        }
        (&prev_1)->rough = turned_1;
        uint _S1801 = stream(_S1770, 384U);
        uint tracking_0 = _S1801;
        weight_2 = throughput_4;
        glowed_0 = _S1746;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_11 = 1.0f;
        counts_7 = 0U;
        spread_1 = _S1764;
        width_3 = _S1765;
        min_pdf_2 = 4.294967296e+09f;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1745 = int(1);
                break;
            }
            float _S1802 = (&hit_4)->distance;
            if(passed_0)
            {
                float3  _S1803 = (&ray_3)->origin;
                float3  _S1804 = (&ray_3)->unit_direction;
                float _S1805 = (&hit_4)->distance;
                bool _S1806 = b_7 == 4294967295U;
                uint _S1807 = _slang_select(_S1806, 0U,b_7);
                uint _S1808 = (&prev_1)->lobe;
                uint _S1809 = _slang_select(_S1806, 3U,_S1808);
                float _S1810 = (fcptTrackMedium((_S1795), (_S1803), (_S1804), (_S1805), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1807), (_S1809), (_S1806)));
                wavelength_15 = _S1810;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1811 = noiseAddress(_S1770, b_7);
                    Random _S1812 = draw(_S1811, 10U);
                    float _S1813 = 3.0f * _S1812.value;
                    uint _S1814 = (U32_min((uint(_S1813)), (2U)));
                    float _S1815 = - (F32_log((1.0f - (_S1813 - float(_S1814))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1814);
                    wavelength_15 = _S1815;
                }
                else
                {
                    wavelength_15 = _S1802;
                }
            }
            bool _S1816 = !(wavelength_15 < ((&hit_4)->distance));
            if(_S1816)
            {
                _S1745 = int(1);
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
                float3  _S1817 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1818 = _S1817 / make_float3 (density_11);
                float3  _S1819 = sel_8->glow + _S1818;
                sel_8->glow = _S1819;
            }
            else
            {
            }
            glowed_0 = _S1746;
            uint b_9 = b_7 + 1U;
            bool _S1820 = b_9 > last_b_0;
            if(_S1820)
            {
                layered_0 = true;
            }
            else
            {
                bool _S1821 = withinLimits(counts_7, limits_2);
                layered_0 = !_S1821;
            }
            if(layered_0)
            {
                _S1745 = int(0);
                ended_0 = _S1747;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1822 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1822;
            bool _S1823 = !passed_0;
            if(_S1823)
            {
                float3  _S1824 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1825 = spectral_weight_1 * _S1824;
                throughput_3 = _S1825;
            }
            else
            {
                float3  _S1826 = spectral_weight_1 * weight_2;
                throughput_3 = _S1826;
            }
            uint _S1827 = stream(_S1770, b_9 + 320U);
            tracking_0 = _S1827;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_15;
            float _S1828 = spread_1 + 3.14159274101257324f;
            bool _S1829 = !replay_2;
            if(_S1829)
            {
                diffused_0 = true;
            }
            else
            {
                bool _S1830 = b_9 == _S1758;
                if(_S1830)
                {
                    diffused_0 = _S1823;
                }
                else
                {
                    diffused_0 = false;
                }
            }
            if(diffused_0)
            {
                float3  _S1831 = (&ray_3)->origin;
                float3  _S1832 = (&ray_3)->unit_direction;
                float3  _S1833 = (&ray_3)->unit_direction;
                uint _S1834 = noiseAddress(_S1770, b_9);
                float3  _S1835 = extinction_in_0;
                float3  _S1836 = extinction_in_0;
                uint2  _S1837 = make_uint2 (_S1795);
                float3  _S1838 = (&ray_3)->unit_direction;
                uint _S1839 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1840 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1841 = _S1840;
                ShadowContext _S1842 = ShadowContext_x24init_0(_S1835, _S1836, _S1837, _S1838, b_9, _S1839, false, wavelength_15, width_6, &_S1841, false);
                ShadowContext _S1843 = _S1842;
                TreeSample _S1844 = sampleLightTree_0(_S1831, _S1832, _S1833, 0.0f, true, _S1834, &_S1843);
                float _S1845 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1844.dir));
                bool _S1846 = b_9 < last_b_0;
                if(_S1846)
                {
                    viewed_0 = (_S1844.density) > 0.0f;
                }
                else
                {
                    viewed_0 = false;
                }
                float _S1847 = _slang_select(viewed_0, _S1845,0.0f);
                float3  _S1848 = throughput_3 * _S1844.radiance;
                float _S1849 = powerHeuristic(_S1844.density, _S1847);
                float3  _S1850 = pathColor(_S1848 * make_float3 (_S1845 * _S1849), throughput_4, 0.0f);
                chain_throughput_1 = _S1850;
            }
            else
            {
                chain_throughput_1 = _S1746;
            }
            if(replay_2)
            {
                viewed_0 = b_9 == _S1758;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                bool _S1851 = _S1751 == 2U;
                if(_S1851)
                {
                    float _S1852 = resamplingTarget(chain_throughput_1);
                    passed_0 = _S1852 > 0.0f;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    Shift _S1853 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1745 = int(0);
                    ended_0 = _S1853;
                    wavelength_15 = _S1828;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1745 = int(0);
                ended_0 = _S1747;
                wavelength_15 = _S1828;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                _S1743 = b_9 >= last_b_0;
            }
            else
            {
                _S1743 = false;
            }
            if(_S1743)
            {
                _S1745 = int(0);
                ended_0 = _S1747;
                wavelength_15 = _S1828;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1829)
            {
                Reservoir candidate_4 = _S1794;
                uint _S1854 = extractBits_0(_S1794.path, 24U, 8U);
                uint _S1855 = insertBits_0(0U, _S1854, 24U, 8U);
                uint _S1856 = extractBits_0(_S1794.path, 10U, 2U);
                bool _S1857 = _S1856 == 1U;
                if(_S1857)
                {
                    float3  _S1858 = safeDivide(chain_throughput_1, _S1746);
                    (&candidate_4)->radiance = _S1858;
                    bool _S1859 = blurs(_S1780, min_pdf_2);
                    uint _S1860 = suffixBounces(counts_7, _S1794.bounces, false, _S1859);
                    (&candidate_4)->bounces = _S1860;
                }
                else
                {
                    uint _S1861 = insertBits_0(_S1855, b_9 + 1U, 5U, 5U);
                    uint _S1862 = insertBits_0(_S1861, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1862;
                }
                Reservoir _S1863 = withEnd(candidate_4, 0U, b_9, chain_throughput_1, counts_7);
                offer(sel_8, _S1863, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_11));
                float _S1864 = survivalProbability(abs_0(throughput_3), density_11);
                bool _S1865 = b_9 >= last_b_0;
                if(_S1865)
                {
                    _S1744 = true;
                }
                else
                {
                    bool _S1866 = _S1864 < 1.0f;
                    if(_S1866)
                    {
                        uint _S1867 = noiseAddress(_S1770, b_9);
                        Random _S1868 = draw(_S1867, 8U);
                        _S1744 = _S1864 < (_S1868.value);
                    }
                    else
                    {
                        _S1744 = false;
                    }
                }
                if(_S1744)
                {
                    _S1745 = int(0);
                    ended_0 = _S1747;
                    wavelength_15 = _S1828;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1869 = density_11 * _S1864;
                density_11 = _S1869;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1870 = noiseAddress(_S1770, b_9);
            float3  _S1871 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1870, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1871;
            uint _S1872 = taken(counts_7, 18U);
            float _S1873 = (F32_min((min_pdf_2), (phase_pdf_0)));
            NEEVertex _S1874 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1746, (&ray_3)->origin);
            nee_vertex_1 = _S1874;
            Vertex _S1875 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1875;
            float _S1876 = (&prev_1)->pdf;
            FKRay _S1877 = ray_3;
            FKHit _S1878 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1879 = (fcptTraverseInstanceBVH((_S1877), (true), (4.294967296e+09f), (false), (_S1878), (false)));
            hit_4 = _S1879;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            counts_7 = _S1872;
            spread_1 = _S1828;
            width_3 = width_6;
            min_pdf_2 = _S1873;
            sky_pdf_1 = _S1876;
        }
        if(_S1745 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_7 = layer_1;
            passed_0 = true;
            break;
        }
        ended_0 = _S1747;
        throughput_3 = spectral_weight_1;
        passed_0 = false;
        break;
    }
    if(passed_0)
    {
        return ended_0;
    }
    bool _S1880 = b_7 == 4294967295U;
    bool _S1881 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1881)
    {
        bool _S1882 = blurs(_S1780, min_pdf_2);
        Reservoir _S1883 = chain_1;
        FKRay _S1884 = ray_3;
        Vertex _S1885 = prev_1;
        NEEVertex _S1886 = nee_vertex_1;
        Shift _S1887 = escape_0(r_9, replay_2, _S1758, _S1751, _S1749, _S1752, scale_4, _S1772, &_S1883, _S1746, b_7, &_S1884, throughput_3, density_11, &_S1885, &_S1886, sky_pdf_1, throughput_4, 0.0f, counts_7, _S1882, sel_8);
        return _S1887;
    }
    FKHit _S1888 = hit_4;
    uint _S1889 = filling_2;
    float3  _S1890 = scatter_in_0;
    float3  _S1891 = extinction_in_0;
    float3  _S1892 = weight_2;
    float3  _S1893 = glowed_0;
    float3  _S1894 = (&ray_3)->origin + make_float3 (_S1888.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1894;
    bool _S1895 = (fcptVaryingUsed());
    if(_S1895)
    {
        passed_0 = _S1889 != 4294967295U;
    }
    else
    {
        passed_0 = false;
    }
    if(passed_0)
    {
        bool _S1896 = !replay_2;
        if(_S1896)
        {
            float3  _S1897 = pathColor(throughput_3 * _S1893, throughput_4, 0.0f);
            float3  _S1898 = _S1897 / make_float3 (density_11);
            float3  _S1899 = sel_8->glow + _S1898;
            sel_8->glow = _S1899;
        }
        else
        {
        }
        float3  _S1900 = throughput_3 * _S1892;
        throughput_3 = _S1900;
    }
    else
    {
        bool _S1901 = any_1(_S1891 > _S1746);
        if(_S1901)
        {
            float3  _S1902 = flightWeight_0(_S1890, _S1891, _S1888.distance, false);
            float3  _S1903 = throughput_3 * _S1902;
            throughput_3 = _S1903;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1888.distance;
    float2  _S1904 = dom_8->raster;
    uint _S1905 = b_7 + 1U;
    float2  raster_1 = _S1904;
    b_7 = _S1905;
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
    chain_throughput_1 = _S1746;
    float3  reconnection_0 = _S1746;
    viewed_0 = _S1880;
    for(;;)
    {
        float2  _S1906 = make_float2 (-1.0f);
        bool _S1907 = (fcptLampsUsed());
        if(_S1907)
        {
            collides_0 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_2)
        {
            _S1743 = b_7 == _S1749;
        }
        else
        {
            _S1743 = false;
        }
        if(_S1743)
        {
            bool _S1908 = _S1752 == 1U;
            if(_S1908)
            {
                _S1744 = true;
            }
            else
            {
                _S1744 = _S1752 == 2U;
            }
            uint _S1909 = _slang_select(_S1744, 1U,0U);
            _S1744 = _S1749 > (last_b_0 + _S1909);
        }
        else
        {
            _S1744 = false;
        }
        if(_S1744)
        {
            return _S1747;
        }
        bool _S1910;
        if(replay_2)
        {
            _S1910 = _S1751 == 1U;
        }
        else
        {
            _S1910 = false;
        }
        bool _S1911;
        if(_S1910)
        {
            _S1911 = b_7 == _S1750;
        }
        else
        {
            _S1911 = false;
        }
        bool _S1912;
        if(_S1911)
        {
            bool _S1913 = ((&hit_4)->instance_index) != (_S1759.instance_index);
            if(_S1913)
            {
                _S1912 = true;
            }
            else
            {
                _S1912 = ((&hit_4)->triangle_index) != (_S1759.triangle_index);
            }
        }
        else
        {
            _S1912 = false;
        }
        if(_S1912)
        {
            return _S1747;
        }
        FKMedium _S1914 = Medium_x24init_0(_S1746, _S1746, 0.0f);
        BSDFMaterial _S1915 = Material_x24init_0(_S1746, _S1746, 0.0f, 0.0f, 0.0f, 0.0f, _S1746, throughput_4, 1.0f, _S1746, _S1746, 0.5f, 0.0f, 0.0f, _S1746, 0.0f, _S1746, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1746);
        FKMedium _S1916 = _S1914;
        FKSurface _S1917 = Surface_x24init_0(_S1746, _S1746, 0.0f, &_S1915, false, 0U, 1.0f, false, &_S1916, 4294967295U, _S1746, 0U, 0U);
        FKSurface surface_11 = _S1917;
        bool _S1918 = !collides_0;
        bool scatter_2;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1918)
        {
            uint _S1919 = noiseAddress(_S1770, b_7);
            uint _S1920 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1921 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1919), (width_3), (layer_1), (b_7), (_S1920), ((&ray_3)->unit_direction), (raster_1)));
            surface_11 = _S1921;
            float3  _S1922 = (&(&surface_11)->material)->emissive;
            float3  _S1923 = _slang_select(passed_0, _S1746,_S1922);
            (&(&surface_11)->material)->emissive = _S1923;
            uint _S1924 = noiseAddress(_S1770, b_7);
            Random _S1925 = draw(_S1924, 9U);
            FKSurface _S1926 = surface_11;
            FKSurface _S1927 = uncovered_0(&_S1926, _S1925.value);
            surface_11 = _S1927;
            float3  _S1928 = (&surface_11)->smooth_n;
            float _S1929 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1930 = _S1929 < 0.0f;
            bool _S1931 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1931)
            {
                bool _S1932 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1932;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1933 = surface_11;
            FKSurface _S1934 = facingRay_0(&_S1933, (&ray_3)->unit_direction);
            surface_11 = _S1934;
            if(passed_0)
            {
                bool _S1935 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_6 = _S1935;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S1936 = (&hit_4)->distance;
                float3  _S1937 = (&(&surface_11)->material)->absorption;
                float _S1938 = upsample((&(&surface_11)->material)->absorption, wavelength_15);
                float3  _S1939 = make_float3 (_S1938);
                bool _S1940 = wavelength_15 > 0.0f;
                float3  _S1941 = _slang_select(_S1940, _S1939,_S1937);
                float3  _S1942 = beerLambert(_S1936, _S1941);
                float3  _S1943 = throughput_3 * _S1942;
                throughput_5 = _S1943;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1944 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1945 = b_7 == _S1905;
            if(_S1945)
            {
                float _S1946 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1946;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1947 = geometry_density_0;
            scatter_2 = _S1944;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1947;
            front_n_0 = _S1928;
            turned_1 = _S1930;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1746;
            is_inside_6 = is_inside_5;
        }
        bool _S1948;
        if(scatter_2)
        {
            _S1948 = (&prev_1)->rough;
        }
        else
        {
            _S1948 = false;
        }
        bool _S1949;
        if(_S1948)
        {
            _S1949 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1949 = false;
        }
        bool _S1950;
        if(_S1949)
        {
            _S1950 = !layered_0;
        }
        else
        {
            _S1950 = false;
        }
        float _S1951 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1952 = (fcptDispersionUsed());
        bool _S1953;
        if(_S1952)
        {
            _S1953 = wavelength_15 == 0.0f;
        }
        else
        {
            _S1953 = false;
        }
        bool _S1954;
        if(_S1953)
        {
            _S1954 = scatter_2;
        }
        else
        {
            _S1954 = false;
        }
        bool _S1955;
        if(_S1954)
        {
            bool _S1956 = dispersive((&surface_11)->material);
            _S1955 = _S1956;
        }
        else
        {
            _S1955 = false;
        }
        float3  throughput_6;
        if(_S1955)
        {
            uint _S1957 = stream(_S1770, 512U);
            Random _S1958 = pcg(_S1957);
            uint _S1959 = extractBits_0(_S1748, 25U, 7U);
            float _S1960 = (float(_S1959) + _S1958.value) / 128.0f;
            uint _S1961 = extractBits_0(_S1748, 24U, 1U);
            bool _S1962 = _S1961 == 1U;
            float _S1963 = _slang_select(_S1962, _S1960,_S1958.value);
            float2  _S1964 = sampleWavelength(_S1963);
            float wavelength_16 = _S1964.x;
            float3  _S1965 = wavelengthWeights(wavelength_16);
            float3  _S1966 = _S1965 / make_float3 (_S1964.y);
            float _S1967 = upsample(throughput_5, wavelength_16);
            float3  _S1968 = make_float3 (_S1967);
            float _S1969 = upsample(scatter_in_0, wavelength_16);
            float3  _S1970 = make_float3 (_S1969);
            scatter_in_0 = _S1970;
            float _S1971 = upsample(extinction_in_0, wavelength_16);
            float3  _S1972 = make_float3 (_S1971);
            extinction_in_0 = _S1972;
            wavelength_15 = wavelength_16;
            throughput_6 = _S1968;
            spectral_weight_1 = _S1966;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        float _S1973 = blurOf(_S1780, min_pdf_2);
        BSDFMaterial _S1974 = blurred((&surface_11)->material, _S1973);
        (&surface_11)->material = _S1974;
        uint _S1975 = _slang_select(diffused_0, _S1786,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S1976 = (fcptHairUsed());
        bool _S1977;
        if(_S1976)
        {
            _S1977 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1977 = false;
        }
        bool _S1978;
        if(_S1977)
        {
            _S1978 = true;
        }
        else
        {
            BSDFMaterial _S1979 = material_32;
            bool _S1980 = isTranslucent_0(&_S1979);
            _S1978 = _S1980;
        }
        bool _S1981;
        if(_S1978)
        {
            _S1981 = true;
        }
        else
        {
            bool _S1982 = (material_32.transmission) > 0.0f;
            if(_S1982)
            {
                uint _S1983 = (fcptLayers((hit_4)));
                _S1981 = _S1983 == 1U;
            }
            else
            {
                _S1981 = false;
            }
        }
        float2  _S1984 = wavelengthEta(material_32, _S1951, wavelength_15);
        Facets facets_7;
        if(_S1977)
        {
            Facets _S1985 = Facets_x24init_0(_S1746, _S1746);
            facets_7 = _S1985;
        }
        else
        {
            Facets _S1986 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1986;
        }
        bool _S1987 = ((&surface_11)->closure_count) >= 2U;
        bool _S1988 = b_7 <= last_b_0;
        bool _S1989;
        if(_S1988)
        {
            bool _S1990 = withinLimits(counts_7, limits_2);
            _S1989 = _S1990;
        }
        else
        {
            _S1989 = false;
        }
        bool _S1991 = !_S1989;
        bool _S1992;
        if(_S1991)
        {
            _S1992 = b_7 < 30U;
        }
        else
        {
            _S1992 = false;
        }
        bool _S1993;
        if(_S1992)
        {
            uint _S1994 = extractBits_0(counts_7, 24U, 5U);
            uint _S1995 = extractBits_0(limits_2, 24U, 5U);
            _S1993 = _S1994 <= _S1995;
        }
        else
        {
            _S1993 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1989;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1996;
        if(nee_1)
        {
            _S1996 = _S1987;
        }
        else
        {
            _S1996 = false;
        }
        bool nee_2;
        if(_S1996)
        {
            bool _S1997 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1973, _S1951, _S1984.x, _S1984.y);
            nee_2 = _S1997;
        }
        else
        {
            if(nee_1)
            {
                bool _S1998 = neeDecision(material_32, _S1951, _S1984.x, _S1984.y);
                nee_2 = _S1998;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1999;
        if(passed_0)
        {
            _S1999 = true;
        }
        else
        {
            _S1999 = layer_1 != 0U;
        }
        bool nee_3;
        if(_S1999)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S2000 = emitted_0(material_32.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S2001 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            float3  _S2002 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_7), (_S2001), ((&hit_4)->distance)));
            emission_0 = _S2002;
        }
        else
        {
            emission_0 = _S2000;
        }
        bool _S2003 = !replay_2;
        bool _S2004;
        if(_S2003)
        {
            _S2004 = true;
        }
        else
        {
            _S2004 = b_7 >= _S1758;
        }
        bool _S2005;
        if(_S2004)
        {
            float _S2006 = rgb_to_greyscale(emission_0);
            _S2005 = _S2006 > 0.0f;
        }
        else
        {
            _S2005 = false;
        }
        float3  emission_1;
        if(_S2005)
        {
            NEEVertex _S2007 = nee_vertex_1;
            FKHit _S2008 = hit_4;
            float _S2009 = emissionWeight_0(&_S2007, &_S2008, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S2009);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S2010;
        if(replay_2)
        {
            _S2010 = _S1751 == 1U;
        }
        else
        {
            _S2010 = false;
        }
        bool _S2011;
        if(_S2010)
        {
            _S2011 = b_7 > _S1750;
        }
        else
        {
            _S2011 = false;
        }
        bool _S2012;
        if(_S2011)
        {
            _S2012 = b_7 == _S1749;
        }
        else
        {
            _S2012 = false;
        }
        bool _S2013;
        if(_S2012)
        {
            bool _S2014 = _S1752 == 1U;
            if(_S2014)
            {
                _S2013 = true;
            }
            else
            {
                _S2013 = _S1752 == 2U;
            }
        }
        else
        {
            _S2013 = false;
        }
        if(_S2013)
        {
            bool _S2015 = collides_0 != (_S1752 == 2U);
            if(_S2015)
            {
                return _S1747;
            }
            float3  _S2016 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S2016 / make_float3 (r_9->jac), density_11 / r_9->jac);
        }
        uint _S2017 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S2018 = _S2017 == 1U;
        Reservoir here_0 = chain_1;
        uint _S2019 = insertBits_0(_S1772, b_7, 5U, 5U);
        uint _S2020 = insertBits_0(_S2019, 1U, 10U, 2U);
        uint _S2021 = insertBits_0(_S2020, (&prev_1)->lobe, 15U, 3U);
        bool _S2022 = (&prev_1)->inside;
        uint _S2023 = _slang_select(_S2022, 1U,0U);
        uint _S2024 = insertBits_0(_S2021, _S2023, 22U, 1U);
        (&here_0)->path = _S2024;
        uint _S2025 = (&here_0)->path;
        bool _S2026 = wavelength_15 > 0.0f;
        uint _S2027 = _slang_select(_S2026, 1U,0U);
        uint _S2028 = insertBits_0(_S2025, _S2027, 23U, 1U);
        (&here_0)->path = _S2028;
        float _S2029 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S2029;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S2030;
        if(replay_2)
        {
            _S2030 = _S1751 == 1U;
        }
        else
        {
            _S2030 = false;
        }
        bool _S2031;
        if(_S2030)
        {
            _S2031 = b_7 == _S1750;
        }
        else
        {
            _S2031 = false;
        }
        bool _S2032 = b_7 == _S1758;
        bool _S2033;
        if(_S2032)
        {
            bool _S2034 = !scatter_2;
            if(_S2034)
            {
                _S2033 = true;
            }
            else
            {
                bool _S2035 = _S1751 != 1U;
                if(_S2035)
                {
                    _S2033 = _S1751 != 3U;
                }
                else
                {
                    _S2033 = false;
                }
            }
        }
        else
        {
            _S2033 = false;
        }
        bool _S2036;
        if(_S2033)
        {
            _S2036 = _S1751 == 2U;
        }
        else
        {
            _S2036 = false;
        }
        bool _S2037;
        if(_S2036)
        {
            _S2037 = !_S1950;
        }
        else
        {
            _S2037 = false;
        }
        bool _S2038;
        if(_S2037)
        {
            _S2038 = _S1752 != 4U;
        }
        else
        {
            _S2038 = false;
        }
        bool _S2039 = _S1750 == _S1749;
        bool _S2040;
        if(_S2039)
        {
            _S2040 = _S1752 == 0U;
        }
        else
        {
            _S2040 = false;
        }
        bool _S2041;
        if(_S2040)
        {
            _S2041 = ((&hit_4)->instance_index) == (_S1759.instance_index);
        }
        else
        {
            _S2041 = false;
        }
        bool _S2042;
        if(_S2041)
        {
            _S2042 = ((&hit_4)->triangle_index) == (_S1759.triangle_index);
        }
        else
        {
            _S2042 = false;
        }
        bool _S2043;
        if(_S2042)
        {
            _S2043 = _S1950;
        }
        else
        {
            _S2043 = false;
        }
        bool _S2044 = _slang_select(_S2031, _S2043,_S2038);
        bool _S2045;
        if(nee_3)
        {
            _S2045 = _slang_select(replay_2, _S2044,scatter_2);
        }
        else
        {
            _S2045 = false;
        }
        TreeSample _S2046 = TreeSample_x24init_0(_S1746, _S1746, 0.0f, 0U);
        uint2  _S2047 = make_uint2 (0U);
        float2  _S2048 = make_float2 (0.0f);
        FKHit _S2049 = Hit_x24init_0(_S2048, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S2050 = _S2049;
        ShadowContext _S2051 = ShadowContext_x24init_0(_S1746, _S1746, _S2047, _S1746, 0U, 0U, false, 0.0f, 0.0f, &_S2050, false);
        bool _S2052;
        if(nee_3)
        {
            _S2052 = _S2004;
        }
        else
        {
            _S2052 = false;
        }
        ShadowContext context_5;
        if(_S2052)
        {
            uint _S2053 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S2054 = (fcptOutsideMedium((hit_4)));
            FKSurface _S2055 = surface_11;
            FKHit _S2056 = hit_4;
            FKMedium _S2057 = _S2054;
            ShadowContext _S2058 = shadowContext_0(&_S2055, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S2053, (&hit_4)->distance, width_3, &_S2056, _S1977, &_S2057);
            context_5 = _S2058;
        }
        else
        {
            context_5 = _S2051;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S2045)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S2059 = _slang_select(_S1977, _S1746,light_n_0);
            uint _S2060 = noiseAddress(_S1770, b_7);
            ShadowContext _S2061 = context_5;
            TreeSample _S2062 = sampleLightTree_0((&ray_3)->origin, _S2059, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1981, _S2060, &_S2061);
            bool _S2063 = any_1((_S2062.radiance) != _S1746);
            if(_S2063)
            {
                bool _S2064 = b_7 < last_b_0;
                if(_S1977)
                {
                    FKSurface _S2065 = surface_11;
                    TreeSample _S2066 = _S2062;
                    float3  _S2067 = hairLight_0(&_S2065, (&ray_3)->unit_direction, &_S2066, _S2064);
                    lit_0 = _S2067;
                }
                else
                {
                    if(_S1987)
                    {
                        TreeSample _S2068 = _S2062;
                        FKSurface _S2069 = surface_11;
                        float3  _S2070 = closuresLight_0((&ray_3)->unit_direction, &_S2068, &_S2069, wavelength_15, _S1973, _S1975, _S1984, _S2064);
                        lit_0 = _S2070;
                    }
                    else
                    {
                        float _S2071 = _S1984.x;
                        float _S2072 = _S1984.y;
                        TreeSample _S2073 = _S2062;
                        BSDFMaterial _S2074 = material_32;
                        Facets _S2075 = facets_7;
                        float3  _S2076 = lightBSDF_0((&ray_3)->unit_direction, &_S2073, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S2074, _S2071, _S2072, _S2064, &_S2075, _S1975);
                        lit_0 = _S2076;
                    }
                }
            }
            else
            {
                lit_0 = _S1746;
            }
            light_4 = _S2062;
        }
        else
        {
            light_4 = _S2046;
            lit_0 = _S1746;
        }
        bool _S2077;
        bool passes_0;
        bool viewed_1;
        bool refracted_9;
        bool _S2078;
        float3  throughput_7;
        float density_13;
        if(_S2031)
        {
            bool _S2079 = !_S1950;
            if(_S2079)
            {
                return _S1747;
            }
            uint _S2080 = extractBits_0(_S1748, 23U, 1U);
            bool _S2081 = _S2026 != (_S2080 == 1U);
            if(_S2081)
            {
                return _S1747;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_14 = density_11 * geometry_density_0;
            if(_S2039)
            {
                _S2077 = _S1752 == 1U;
            }
            else
            {
                _S2077 = false;
            }
            if(_S2077)
            {
                float3  _S2082 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2082 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            if(_S2039)
            {
                passes_0 = _S1752 == 0U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                bool _S2083 = !nee_3;
                if(_S2083)
                {
                    passed_0 = true;
                }
                else
                {
                    float _S2084 = rgb_to_greyscale(light_4.radiance);
                    passed_0 = !(_S2084 > 0.0f);
                }
                if(passed_0)
                {
                    return _S1747;
                }
                float3  _S2085 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2085 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            if(_S2039)
            {
                viewed_1 = _S1752 == 4U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S2086 = !nee_3;
                if(_S2086)
                {
                    return _S1747;
                }
                if(_S1977)
                {
                    Facets _S2087 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S2087;
                }
                if(_S1987)
                {
                    float _S2088 = _S1984.x;
                    float _S2089 = _S1984.y;
                    float _S2090 = environmentPdf_0(r_9->dir);
                    float3  _S2091 = closuresSky_0((&ray_3)->unit_direction, r_9->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1973, _S1975, _S2088, _S2089, is_inside_6, (&surface_11)->random_state, _S2090, b_7 < last_b_0, b_7 + 1U);
                    float3  _S2092 = pathColor(throughput_8 * (_S2091 * r_9->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2092 / make_float3 (r_9->jac), density_14 / r_9->jac);
                }
                bool _S2093 = (fcptWorldReadsPath());
                if(_S2093)
                {
                    float3  _S2094 = r_9->dir;
                    float _S2095 = environmentPdf_0(r_9->dir);
                    bool _S2096 = b_7 < last_b_0;
                    FKSurface _S2097 = surface_11;
                    BSDFMaterial _S2098 = material_32;
                    Facets _S2099 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S2100 = skyLobes_0((&ray_3)->unit_direction, _S2094, &_S2097, &_S2098, _S1984, is_inside_6, &_S2099, _S2095, _S1975, _S2096, &terms_6, &pdfs_8);
                    uint _S2101 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S2102 = terms_6;
                    FixedArray<float, 6>  _S2103 = pdfs_8;
                    float3  _S2104 = skyColor_0(_S2094, &_S2102, &_S2103, _S2101);
                    float3  _S2105 = pathColor(throughput_8 * (_S2104 * r_9->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2105 / make_float3 (r_9->jac), density_14 / r_9->jac);
                }
                float _S2106 = environmentPdf_0(r_9->dir);
                bool _S2107 = b_7 < last_b_0;
                FKSurface _S2108 = surface_11;
                BSDFMaterial _S2109 = material_32;
                Facets _S2110 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S2111 = skyLobes_0((&ray_3)->unit_direction, r_9->dir, &_S2108, &_S2109, _S1984, is_inside_6, &_S2110, _S2106, _S1975, _S2107, &terms_7, &pdfs_9);
                float3  _S2112 = pathColor(throughput_8 * _S2111 * r_9->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2112 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            uint _S2113 = extractBits_0(_S1748, 21U, 1U);
            bool _S2114 = nee_3 != (_S2113 == 1U);
            if(_S2114)
            {
                return _S1747;
            }
            throughput_7 = throughput_8;
            density_13 = density_14;
        }
        else
        {
            if(replay_2)
            {
                _S2077 = _S2032;
            }
            else
            {
                _S2077 = false;
            }
            if(_S2077)
            {
                bool _S2115 = !scatter_2;
                if(_S2115)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S2116 = _S1751 != 1U;
                    if(_S2116)
                    {
                        passes_0 = _S1751 != 3U;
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
                bool _S2117 = _S1751 == 2U;
                if(_S2117)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S1950;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = _S1752 == 4U;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    if(_S1977)
                    {
                        return _S1747;
                    }
                    uint _S2118 = noiseAddress(_S1770, b_7);
                    bool _S2119 = b_7 < last_b_0;
                    FKRay _S2120 = ray_3;
                    FKSurface _S2121 = surface_11;
                    Facets _S2122 = facets_7;
                    ShadowContext _S2123 = context_5;
                    SkySample _S2124 = sampleSky_0(&_S2120, &_S2121, wavelength_15, _S1973, _S1975, _S1984, is_inside_6, _S2118, &_S2122, _S2119, &_S2123);
                    float3  _S2125 = pathColor(throughput_6 * _S2124.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2125, 1.0f);
                }
                if(_S2117)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S1950;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float _S2126 = rgb_to_greyscale(light_4.radiance);
                    bool _S2127 = !(_S2126 > 0.0f);
                    if(_S2127)
                    {
                        return _S1747;
                    }
                    float3  _S2128 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2128, 1.0f);
                }
                if(_S1757)
                {
                    passed_0 = _S1752 == 2U;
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
                    float3  _S2129 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2129, 1.0f);
                }
                if(_S1757)
                {
                    passed_0 = _S1752 == 1U;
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
                    passed_0 = !_S1950;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float3  _S2130 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2130, 1.0f);
                }
                return _S1747;
            }
            else
            {
                if(_S2003)
                {
                    viewed_1 = scatter_2;
                }
                else
                {
                    viewed_1 = false;
                }
                if(viewed_1)
                {
                    bool _S2131 = b_7 > 0U;
                    if(_S2131)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S2018)
                        {
                            float3  _S2132 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S2132;
                        }
                        else
                        {
                            if(_S1950)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S2133 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S2134 = withEnd(candidate_5, 1U, b_7, _S2133, counts_7);
                        offer(sel_8, _S2134, _S2133 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    else
                    {
                        float3  _S2135 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S2136 = clampContribution(_S2135, sel_8->clamps.x / scale_4);
                        float3  _S2137 = sel_8->glow + _S2136;
                        sel_8->glow = _S2137;
                    }
                    if(nee_3)
                    {
                        float3  _S2138 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S2018)
                        {
                            float3  _S2139 = safeDivide(_S2138, chain_throughput_1);
                            (&candidate_6)->radiance = _S2139;
                            bool _S2140 = blurs(_S1780, min_pdf_2);
                            uint _S2141 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2140);
                            (&candidate_6)->bounces = _S2141;
                        }
                        else
                        {
                            if(_S1950)
                            {
                                candidate_6 = here_0;
                                uint _S2142 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S2142;
                                (&candidate_6)->dir = light_4.dir;
                                (&candidate_6)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S2143 = insertBits_0(_S1772, b_7 + 1U, 5U, 5U);
                                uint _S2144 = insertBits_0(_S2143, 2U, 10U, 2U);
                                (&candidate_6)->path = _S2144;
                            }
                        }
                        Reservoir _S2145 = withEnd(candidate_6, 0U, b_7, _S2138, counts_7);
                        offer(sel_8, _S2145, _S2138 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1977;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S2146 = environmentMapped_0();
                        _S2078 = _S2146;
                    }
                    else
                    {
                        _S2078 = false;
                    }
                    if(_S2078)
                    {
                        uint _S2147 = noiseAddress(_S1770, b_7);
                        bool _S2148 = b_7 < last_b_0;
                        FKRay _S2149 = ray_3;
                        FKSurface _S2150 = surface_11;
                        Facets _S2151 = facets_7;
                        ShadowContext _S2152 = context_5;
                        SkySample _S2153 = sampleSky_0(&_S2149, &_S2150, wavelength_15, _S1973, _S1975, _S1984, is_inside_6, _S2147, &_S2151, _S2148, &_S2152);
                        float3  _S2154 = pathColor(throughput_6 * _S2153.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_7 = chain_1;
                        if(_S2018)
                        {
                            float3  _S2155 = safeDivide(_S2154, chain_throughput_1);
                            (&candidate_7)->radiance = _S2155;
                            bool _S2156 = blurs(_S1780, min_pdf_2);
                            uint _S2157 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2156);
                            (&candidate_7)->bounces = _S2157;
                        }
                        else
                        {
                            if(_S1950)
                            {
                                candidate_7 = here_0;
                                uint _S2158 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S2158;
                                (&candidate_7)->dir = _S2153.dir;
                                (&candidate_7)->radiance = _S2153.radiance;
                            }
                            else
                            {
                                uint _S2159 = insertBits_0(_S1772, b_7 + 1U, 5U, 5U);
                                uint _S2160 = insertBits_0(_S2159, 2U, 10U, 2U);
                                (&candidate_7)->path = _S2160;
                            }
                        }
                        Reservoir _S2161 = withEnd(candidate_7, 4U, b_7, _S2154, counts_7);
                        offer(sel_8, _S2161, _S2154 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_13 = density_11;
        }
        if(scatter_2)
        {
            if(_S1989)
            {
                _S2077 = true;
            }
            else
            {
                _S2077 = _S1993;
            }
        }
        else
        {
            _S2077 = false;
        }
        uint counts_9;
        uint counts_10;
        bool _S2162;
        bool wrong_side_0;
        bool _S2163;
        bool last_0;
        bool _S2164;
        bool _S2165;
        bool straight_0;
        bool _S2166;
        bool _S2167;
        bool _S2168;
        bool _S2169;
        bool _S2170;
        bool _S2171;
        bool _S2172;
        bool _S2173;
        bool _S2174;
        bool _S2175;
        bool _S2176;
        bool collides_1;
        bool _S2177;
        bool _S2178;
        bool _S2179;
        bool _S2180;
        bool diffused_1;
        bool _S2181;
        bool _S2182;
        bool _S2183;
        bool _S2184;
        bool _S2185;
        bool _S2186;
        bool _S2187;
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
        if(_S2077)
        {
            if(replay_2)
            {
                passes_0 = _S2032;
            }
            else
            {
                passes_0 = false;
            }
            uint _S2188 = extractBits_0(_S1748, 15U, 3U);
            uint _S2189 = extractBits_0(_S1748, 18U, 3U);
            uint _S2190 = _slang_select(_S2031, _S2189,_S2188);
            float3  _S2191 = r_9->dir;
            bool refracted_10 = _S2190 == 1U;
            SampleBSDF _S2192 = SampleBSDF_x24init_0(_S1746, _S1746, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S2192;
            if(_S1987)
            {
                viewed_1 = !_S1977;
            }
            else
            {
                viewed_1 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(viewed_1)
            {
                ClosurePick_0 _S2193 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1973, (&surface_11)->random_state);
                bool _S2194 = (_S2193.total_4) > 0.0f;
                if(_S2194)
                {
                    material_33 = _S2193.material_26;
                    facets_8 = _S2193.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_3 = _S2193.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_3 = 1.0f;
                facets_8 = facets_7;
            }
            if(passes_0)
            {
                uint _S2195 = extractBits_0(_S1748, 22U, 1U);
                bool _S2196 = is_inside_6 != (_S2195 == 1U);
                if(_S2196)
                {
                    return _S1747;
                }
                bool _S2197 = _S1751 == 1U;
                if(_S2197)
                {
                    float3  _S2198 = (fcptHitPosition((_S1759)));
                    throughput_9 = _S2198;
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
                    BSDFMaterial _S2199 = material_33;
                    bool _S2200 = isTranslucent_0(&_S2199);
                    if(_S2200)
                    {
                        refracted_9 = _S2190 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S2201 = (&surface_11)->smooth_n;
                        float3  _S2202 = throughput_9 - (&ray_3)->origin;
                        float3  _S2203 = _slang_select(_S2197, _S2202,_S2191);
                        _S2078 = (dot_0(_S2201, _S2203) * _S1951) < 0.0f;
                    }
                    else
                    {
                        _S2078 = false;
                    }
                    refracted_9 = _S2078;
                }
                if(_S2197)
                {
                    float3  _S2204 = (&ray_3)->origin;
                    float _S2205 = (&surface_11)->geometry_offset;
                    float3  _S2206 = (&surface_11)->smooth_n;
                    float3  _S2207 = - (&surface_11)->smooth_n;
                    bool _S2208 = is_inside_6 != refracted_9;
                    float3  _S2209 = _slang_select(_S2208, _S2207,_S2206);
                    float3  _S2210 = throughput_9 - (_S2204 + make_float3 (_S2205) * _S2209);
                    float3  _S2211 = ((((_S2210)) * make_float3(rnorm3df(((_S2210)).x, ((_S2210)).y, ((_S2210)).z))));
                    f_15 = _S2211;
                }
                else
                {
                    f_15 = _S2191;
                }
                bool _S2212 = !_S1977;
                if(_S2212)
                {
                    bool _S2213 = wrongSide_0(is_inside_6, refracted_9, f_15, (&surface_11)->geometry_n);
                    _S2078 = _S2213;
                }
                else
                {
                    _S2078 = false;
                }
                if(_S2078)
                {
                    return _S1747;
                }
                float3  _S2214 = throughput_9;
                throughput_9 = f_15;
                counts_9 = _S2190;
                wrong_side_0 = false;
                f_15 = _S2214;
            }
            else
            {
                bool _S2215 = !_S2031;
                if(_S2215)
                {
                    if(_S1987)
                    {
                        refracted_9 = !_S1977;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S2078 = !(sky_pdf_3 > 0.0f);
                    }
                    else
                    {
                        _S2078 = false;
                    }
                    if(_S2078)
                    {
                        if(replay_2)
                        {
                            return _S1747;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1977)
                    {
                        SampleBSDF _S2216 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S2216;
                    }
                    else
                    {
                        SampleBSDF _S2217 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_33, _S1984.x, _S1984.y, facets_8, (&surface_11)->random_state, _S2048);
                        bsdf_sampled_0 = _S2217;
                    }
                    if(_S1977)
                    {
                        _S2162 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S2162 = false;
                    }
                    if(_S2162)
                    {
                        if(replay_2)
                        {
                            return _S1747;
                        }
                        break;
                    }
                    bool _S2218 = !_S1977;
                    if(_S2218)
                    {
                        bool _S2219 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S2219;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S2163 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        _S2163 = false;
                    }
                    if(_S2163)
                    {
                        last_0 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        float _S2220 = _S1984.x;
                        float _S2221 = _S1984.y;
                        Facets _S2222 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2223 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S2220, _S2221, _S2222, (&bsdf_sampled_0)->random_state, _S2048);
                        (&bsdf_sampled_0)->unit_direction = _S2223.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2223.refracted;
                        (&bsdf_sampled_0)->throughput = _S2223.throughput;
                        (&bsdf_sampled_0)->lobe = _S2223.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2224 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2224;
                        }
                    }
                    if(_S1987)
                    {
                        _S2164 = _S2218;
                    }
                    else
                    {
                        _S2164 = false;
                    }
                    if(_S2164)
                    {
                        float3  _S2225 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_3);
                        (&bsdf_sampled_0)->throughput = _S2225;
                    }
                    uint _S2226 = (&bsdf_sampled_0)->lobe;
                    float3  _S2227 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2228 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S2229 = (&bsdf_sampled_0)->pdf;
                    float _S2230 = _slang_select(wrong_side_0, 0.0f,_S2229);
                    (&lobe_6)->pdf = _S2230;
                    throughput_9 = _S2227;
                    counts_9 = _S2226;
                    refracted_9 = _S2228;
                }
                else
                {
                    throughput_9 = _S2191;
                    counts_9 = _S2190;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_0;
            }
            if(passes_0)
            {
                _S2078 = true;
            }
            else
            {
                _S2078 = _S2031;
            }
            float3  chain_throughput_2;
            if(_S2078)
            {
                if(_S1977)
                {
                    SampleBSDF _S2231 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_6 = _S2231;
                }
                else
                {
                    bool _S2232 = !_S1987;
                    if(_S2232)
                    {
                        _S2162 = true;
                    }
                    else
                    {
                        _S2162 = sky_pdf_3 > 0.0f;
                    }
                    if(_S2162)
                    {
                        float3  _S2233 = (&ray_3)->unit_direction;
                        float3  _S2234 = negate_0(_S2233);
                        float _S2235 = sign_0(_S1951);
                        float3  _S2236 = (&surface_11)->smooth_n * make_float3 (_S2235);
                        float _S2237 = dot_0(_S2236, throughput_9);
                        float _S2238 = material_33.roughness;
                        float _S2239 = _S2238 * _S2238;
                        AnisotropicFrame _S2240 = anisotropicFrame(material_33, _S2236);
                        SheenProfile _S2241 = sheenProfile(_S2234, _S2236, material_33);
                        CoatFrame _S2242 = coatFrame(material_33, _S2236);
                        float3  _S2243 = coatSeries(_S2242, material_33);
                        float3  _S2244 = reflectedHalf(_S2233, throughput_9);
                        bool _S2245 = counts_9 == 1U;
                        if(_S2245)
                        {
                            float3  _S2246 = refractedHalf(_S2233, throughput_9, (&surface_11)->smooth_n, _S1984.x, _S1984.y);
                            throughput_10 = _S2246;
                        }
                        else
                        {
                            throughput_10 = _S2244;
                        }
                        Facets _S2247 = facets_8;
                        float3  _S2248 = facets_8.coat_h;
                        bool _S2249 = (dot_0(_S2248, _S2248)) > 0.0f;
                        float3  _S2250 = _slang_select(_S2249, _S2244,_S1746);
                        float _S2251 = _S1984.x;
                        float _S2252 = _S1984.y;
                        Weights _S2253 = lobeWeights(_S2233, _S2234, _S2236, facets_8.h, _S2247.coat_h, throughput_10, _S2250, _S2240, _S2241, _S2242, _S2243, material_33, _S2251, _S2252);
                        switch(counts_9)
                        {
                        case 0U:
                            {
                                float _S2254 = diffusePDF(_S2237, (F32_abs((_S1951))), material_33, _S2253);
                                float3  _S2255 = diffuseBSDF(throughput_9, _S2236, material_33, _S2253);
                                spread_4 = _S2254;
                                throughput_11 = _S2255;
                                break;
                            }
                        case 1U:
                            {
                                float _S2256 = dot_0(throughput_9, throughput_10);
                                float _S2257 = vndfPDF(_S2234, throughput_10, _S2236, (F32_abs((_S1951))), _S2239, _S2240, _S2253.v_dot_h);
                                float _S2258 = refractPDF(_S2256, _S2257, _S2253, _S2251, _S2252);
                                float _S2259 = maskingG1(throughput_9, _S2236, -1.0f, _S2239, _S2240);
                                float3  _S2260 = refractBSDF(_S2259, material_33, _S2253);
                                spread_4 = _S2258;
                                throughput_11 = _S2260;
                                break;
                            }
                        case 4U:
                            {
                                float _S2261 = sheenVelvetPDF(_S2237, (F32_abs((_S1951))), _S2253);
                                float3  _S2262 = sheenVelvetBSDF(throughput_9, _S2234, _S2244, _S2236, material_33, _S2253);
                                spread_4 = _S2261;
                                throughput_11 = _S2262;
                                break;
                            }
                        case 5U:
                            {
                                float _S2263 = coatPDF(_S2234, _S2250, _S2242, _S2253);
                                float3  _S2264 = coatBSDF(_S2253);
                                spread_4 = _S2263;
                                throughput_11 = _S2264;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2265 = toonProfile(_S2234, _S2236, material_33);
                                float _S2266 = toonPDF(throughput_9, _S2236, _S2265, _S2253);
                                float3  _S2267 = toonBSDF(throughput_9, _S2236, _S2265, _S2253);
                                spread_4 = _S2266;
                                throughput_11 = _S2267;
                                break;
                            }
                        default:
                            {
                                float _S2268 = vndfPDF(_S2234, throughput_10, _S2236, (F32_abs((_S1951))), _S2239, _S2240, _S2253.v_dot_h);
                                float _S2269 = reflectPDF(_S2268, _S2253);
                                float _S2270 = maskingG1(throughput_9, _S2236, 1.0f, _S2239, _S2240);
                                float3  _S2271 = reflectBSDF(_S2270, _S2253);
                                spread_4 = _S2269;
                                throughput_11 = _S2271;
                                break;
                            }
                        }
                        bool _S2272 = spread_4 > 0.0f;
                        if(_S2272)
                        {
                            if(_S1987)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_3);
                                chain_throughput_2 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_2 = throughput_11;
                            }
                            SampleBSDF _S2273 = SampleBSDF_x24init_0(throughput_9, chain_throughput_2, (&surface_11)->random_state, _S2245, counts_9, spread_4);
                            lobe_6 = _S2273;
                        }
                    }
                }
            }
            bool _S2274 = counts_9 == 0U;
            if(_S2274)
            {
                _S2162 = true;
            }
            else
            {
                _S2162 = counts_9 == 4U;
            }
            if(_S2162)
            {
                _S2163 = true;
            }
            else
            {
                _S2163 = counts_9 == 6U;
            }
            BSDFMaterial _S2275 = material_33;
            BSDFMaterial _S2276 = material_33;
            bool _S2277 = counts_9 == 5U;
            float _S2278 = _slang_select(_S2277, _S2276.coat_roughness,_S2275.roughness);
            bool _S2279 = !_S1977;
            if(_S2279)
            {
                last_0 = !_S2163;
            }
            else
            {
                last_0 = false;
            }
            if(last_0)
            {
                bool _S2280 = _S2278 == 0.0f;
                if(_S2280)
                {
                    _S2164 = true;
                }
                else
                {
                    bool _S2281 = counts_9 == 1U;
                    if(_S2281)
                    {
                        _S2164 = (_S1984.x) == (_S1984.y);
                    }
                    else
                    {
                        _S2164 = false;
                    }
                }
            }
            else
            {
                _S2164 = false;
            }
            if(_S2279)
            {
                _S2165 = counts_9 == 1U;
            }
            else
            {
                _S2165 = false;
            }
            if(_S2165)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S2166 = _S2279;
            }
            else
            {
                _S2166 = false;
            }
            if(_S2166)
            {
                _S2167 = counts_9 == 1U;
            }
            else
            {
                _S2167 = false;
            }
            if(_S2167)
            {
                _S2168 = (_S1984.x) == (_S1984.y);
            }
            else
            {
                _S2168 = false;
            }
            if(_S1991)
            {
                _S2169 = !straight_0;
            }
            else
            {
                _S2169 = false;
            }
            if(_S2169)
            {
                _S2170 = true;
            }
            else
            {
                if(_S2279)
                {
                    uint _S2282 = droppedLobes(_S1975, material_33);
                    _S2170 = ((_S2282 >> counts_9) & 1U) == 1U;
                }
                else
                {
                    _S2170 = false;
                }
            }
            if(_S2170)
            {
                if(replay_2)
                {
                    return _S1747;
                }
                break;
            }
            BSDFMaterial _S2283 = material_33;
            bool _S2284 = isTranslucent_0(&_S2283);
            if(_S2284)
            {
                _S2171 = _S2274;
            }
            else
            {
                _S2171 = false;
            }
            if(_S2171)
            {
                _S2172 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S2172 = false;
            }
            bool _S2285 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2285)
            {
                if(_S2163)
                {
                    _S2173 = true;
                }
                else
                {
                    _S2173 = ((&lobe_6)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S2173 = false;
            }
            bool _S2286 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2286)
            {
                if(_S2163)
                {
                    _S2174 = true;
                }
                else
                {
                    _S2174 = _S2278 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S2174 = false;
            }
            bool _S2287 = _S1752 == 1U;
            if(_S2287)
            {
                _S2175 = true;
            }
            else
            {
                _S2175 = _S1752 == 2U;
            }
            bool _S2288 = environmentMapped_0();
            if(nee_3)
            {
                _S2176 = !_S2164;
            }
            else
            {
                _S2176 = false;
            }
            if(_S2176)
            {
                collides_1 = !wrong_side_0;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S2177 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S2177 = false;
            }
            if(_S2177)
            {
                if(_S2031)
                {
                    _S2178 = _S2173;
                }
                else
                {
                    _S2178 = false;
                }
                if(_S2178)
                {
                    if(_S2175)
                    {
                        _S2179 = true;
                    }
                    else
                    {
                        if(_S2039)
                        {
                            _S2179 = _S1754;
                        }
                        else
                        {
                            _S2179 = false;
                        }
                        if(_S2179)
                        {
                            _S2180 = _S2288;
                        }
                        else
                        {
                            _S2180 = false;
                        }
                        _S2179 = _S2180;
                    }
                }
                else
                {
                    _S2179 = false;
                }
                if(_S2179)
                {
                    _S2180 = true;
                }
                else
                {
                    bool _S2289 = !_S2031;
                    if(_S2289)
                    {
                        _S2180 = b_7 < last_b_0;
                    }
                    else
                    {
                        _S2180 = false;
                    }
                    if(_S2180)
                    {
                        bool _S2290 = !passes_0;
                        if(_S2290)
                        {
                            diffused_1 = true;
                        }
                        else
                        {
                            if(_S2174)
                            {
                                if(_S2175)
                                {
                                    diffused_1 = true;
                                }
                                else
                                {
                                    bool _S2291 = _S1751 == 3U;
                                    if(_S2291)
                                    {
                                        diffused_1 = _S2288;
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
                    _S2180 = diffused_1;
                }
                _S2178 = _S2180;
            }
            else
            {
                _S2178 = false;
            }
            float _S2292 = (&lobe_6)->pdf;
            if(_S1987)
            {
                _S2179 = _S2279;
            }
            else
            {
                _S2179 = false;
            }
            if(_S2179)
            {
                if(_S2178)
                {
                    _S2180 = true;
                }
                else
                {
                    _S2180 = _S1780 < 4.294967296e+09f;
                }
            }
            else
            {
                _S2180 = false;
            }
            if(_S2180)
            {
                if(refracted_9)
                {
                    diffused_1 = true;
                }
                else
                {
                    BSDFMaterial _S2293 = material_33;
                    bool _S2294 = isTranslucent_0(&_S2293);
                    if(_S2294)
                    {
                        diffused_1 = _S2274;
                    }
                    else
                    {
                        diffused_1 = false;
                    }
                    if(diffused_1)
                    {
                        _S2181 = (dot_0((&surface_11)->smooth_n, throughput_9) * _S1951) < 0.0f;
                    }
                    else
                    {
                        _S2181 = false;
                    }
                    diffused_1 = _S2181;
                }
                float _S2295 = closuresDensity_0((&ray_3)->unit_direction, throughput_9, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1973, _S1984.x, _S1984.y, diffused_1, (&surface_11)->random_state);
                spread_4 = _S2295;
            }
            else
            {
                spread_4 = _S2292;
            }
            if(nee_3)
            {
                diffused_1 = !_S2164;
            }
            else
            {
                diffused_1 = false;
            }
            if(diffused_1)
            {
                _S2181 = !wrong_side_0;
            }
            else
            {
                _S2181 = false;
            }
            if(_S2181)
            {
                float3  _S2296 = (&surface_11)->smooth_n;
                float3  _S2297 = - (&surface_11)->smooth_n;
                float3  _S2298 = _slang_select(_S2172, _S2297,_S2296);
                float3  _S2299 = (&ray_3)->origin;
                float3  _S2300 = (&surface_11)->smooth_n;
                float3  _S2301 = _slang_select(_S1981, _S1746,_S2300);
                NEEVertex _S2302 = NEEVertex_x24init_0(false, spread_4, _S2299, _S2301, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2298);
                nee_vertex_1 = _S2302;
            }
            else
            {
                if(_S1977)
                {
                    _S2182 = true;
                }
                else
                {
                    _S2182 = counts_9 != 1U;
                }
                if(_S2182)
                {
                    _S2183 = true;
                }
                else
                {
                    _S2183 = (_S1984.x) != (_S1984.y);
                }
                if(_S2183)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S2031)
            {
                bool _S2303 = !_S2173;
                if(_S2303)
                {
                    return _S1747;
                }
                bool _S2304 = _S1752 != 1U;
                if(_S2304)
                {
                    _S2182 = _S1752 != 2U;
                }
                else
                {
                    _S2182 = false;
                }
                if(_S2182)
                {
                    if(_S2039)
                    {
                        passed_0 = _S1754;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        float _S2305 = _slang_select(nee_3, spread_4,0.0f);
                        float _S2306 = escapeWeight_0(_S2305, _S2191);
                        density_15 = _S2306;
                    }
                    else
                    {
                        density_15 = 1.0f;
                    }
                    bool _S2307 = _S1750 < _S1749;
                    if(_S2307)
                    {
                        bool _S2308 = suffixWithin(counts_7, r_9->bounces, limits_2);
                        passed_0 = !_S2308;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1747;
                    }
                    bool _S2309 = blurs(_S1780, (F32_min((min_pdf_2), (spread_4))));
                    if(_S2307)
                    {
                        if(_S2309)
                        {
                            passed_0 = true;
                        }
                        else
                        {
                            uint _S2310 = extractBits_0(r_9->bounces, 31U, 1U);
                            passed_0 = _S2310 == 1U;
                        }
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1747;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * r_9->radiance * make_float3 (density_15) / make_float3 (r_9->jac), density_13 * (&lobe_6)->pdf / r_9->jac);
                }
                float3  _S2311 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2312 = density_13 * (&lobe_6)->pdf;
                throughput_10 = _S2311;
                density_15 = _S2312;
            }
            else
            {
                throughput_10 = throughput_7;
                density_15 = density_13;
            }
            uint _S2313 = (fcptLayers((hit_4)));
            bool _S2314 = _S2313 > 1U;
            if(_S2314)
            {
                _S2182 = (counts_9 == 1U) != passed_0;
            }
            else
            {
                _S2182 = false;
            }
            if(passes_0)
            {
                _S2183 = _S2182;
            }
            else
            {
                _S2183 = false;
            }
            if(_S2183)
            {
                return _S1747;
            }
            if(replay_2)
            {
                _S2184 = b_7 <= _S1758;
            }
            else
            {
                _S2184 = false;
            }
            if(_S2184)
            {
                _S2185 = _S1950;
            }
            else
            {
                _S2185 = false;
            }
            if(_S2185)
            {
                _S2186 = _S2173;
            }
            else
            {
                _S2186 = false;
            }
            if(_S2186)
            {
                _S2187 = true;
            }
            else
            {
                if(passes_0)
                {
                    _S2187 = !_S2174;
                }
                else
                {
                    _S2187 = false;
                }
            }
            if(_S2187)
            {
                return _S1747;
            }
            if(passes_0)
            {
                float3  _S2315 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2316 = (&lobe_6)->pdf;
                throughput_11 = _S2315;
                density_16 = _S2316;
            }
            else
            {
                float3  _S2317 = throughput_10 * max_0((&lobe_6)->throughput, _S1746);
                throughput_11 = _S2317;
                density_16 = density_15;
            }
            bool _S2318;
            if(_S2003)
            {
                _S2318 = !_S2018;
            }
            else
            {
                _S2318 = false;
            }
            bool _S2319;
            if(_S2318)
            {
                _S2319 = _S1950;
            }
            else
            {
                _S2319 = false;
            }
            bool _S2320;
            if(_S2319)
            {
                _S2320 = _S2173;
            }
            else
            {
                _S2320 = false;
            }
            if(_S2320)
            {
                chain_1 = here_0;
                uint _S2321 = insertBits_0((&chain_1)->path, counts_9, 18U, 3U);
                uint _S2322 = _slang_select(nee_3, 1U,0U);
                uint _S2323 = insertBits_0(_S2321, _S2322, 21U, 1U);
                (&chain_1)->path = _S2323;
                float _S2324 = (&chain_1)->jac * (&lobe_6)->pdf;
                (&chain_1)->jac = _S2324;
                (&chain_1)->dir = throughput_9;
                uint _S2325 = counts_7 & 3749574623U;
                (&chain_1)->bounces = _S2325;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S2326 = Vertex_x24init_0(_S2174, counts_9, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S2326;
            bool _S2327 = !_S2164;
            bool _S2328;
            if(_S2327)
            {
                _S2328 = !straight_0;
            }
            else
            {
                _S2328 = false;
            }
            bool _S2329;
            if(_S2328)
            {
                _S2329 = !_S2182;
            }
            else
            {
                _S2329 = false;
            }
            if(_S2329)
            {
                float _S2330 = (F32_min((min_pdf_2), (spread_4)));
                min_pdf_4 = _S2330;
            }
            else
            {
                min_pdf_4 = min_pdf_2;
            }
            bool _S2331 = !straight_0;
            bool _S2332;
            if(_S2331)
            {
                _S2332 = !_S2182;
            }
            else
            {
                _S2332 = false;
            }
            if(_S2332)
            {
                uint _S2333 = bounceKind(counts_9, _S2172);
                uint _S2334 = taken(counts_7, _S2333);
                counts_10 = _S2334;
                diffused_2 = _S2163;
            }
            else
            {
                counts_10 = counts_7;
                diffused_2 = diffused_0;
            }
            bool _S2335 = counts_9 == 1U;
            bool _S2336;
            if(_S2335)
            {
                _S2336 = (_S1984.x) == (_S1984.y);
            }
            else
            {
                _S2336 = false;
            }
            float sky_pdf_4 = _slang_select(_S2336, sky_pdf_1,spread_4);
            float _S2337 = _slang_select(_S1977, 0.0f,sky_pdf_4);
            float _S2338 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2339 = _slang_select(_S2327, _S2338,0.0f);
            float _S2340 = spread_1 + _S2339;
            bool _S2341;
            if(refracted_9)
            {
                _S2341 = !_S2172;
            }
            else
            {
                _S2341 = false;
            }
            bool is_inside_7;
            if(_S2341)
            {
                bool _S2342 = !is_inside_6;
                is_inside_7 = _S2342;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S2343 = surface_11;
            bool _S2344 = boundsVolume_0(&_S2343);
            bool _S2345;
            if(_S2344)
            {
                _S2345 = !_S2182;
            }
            else
            {
                _S2345 = false;
            }
            if(_S2345)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2346 = (&surface_11)->geometry_n;
                float3  _S2347 = - (&surface_11)->geometry_n;
                float3  _S2348 = _slang_select(turned_1, _S2347,_S2346);
                (&faced_2)->geometry_n = _S2348;
                FKMedium _S2349 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2350 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2351 = faced_2;
                FKMedium _S2352 = _S2349;
                FKMedium _S2353 = _S2350;
                MediumSides _S2354 = mediumSides_0(&_S2351, &_S2352, filling_2, (&ray_3)->unit_direction, &_S2353);
                bool _S2355 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2356 = _slang_select(_S2355, _S2354.front.scatter,_S2354.behind.scatter);
                scatter_in_0 = _S2356;
                float3  _S2357 = scatter_in_0;
                float _S2358 = upsample(scatter_in_0, wavelength_15);
                float3  _S2359 = make_float3 (_S2358);
                float3  _S2360 = _slang_select(_S2026, _S2359,_S2357);
                scatter_in_0 = _S2360;
                float3  _S2361 = _slang_select(_S2355, _S2354.front.extinction,_S2354.behind.extinction);
                extinction_in_0 = _S2361;
                float3  _S2362 = extinction_in_0;
                float _S2363 = upsample(extinction_in_0, wavelength_15);
                float3  _S2364 = make_float3 (_S2363);
                float3  _S2365 = _slang_select(_S2026, _S2364,_S2362);
                extinction_in_0 = _S2365;
                float _S2366 = _slang_select(_S2355, _S2354.front.g,_S2354.behind.g);
                g_in_0 = _S2366;
                uint _S2367 = _S2354.fillings.x;
                uint _S2368 = _S2354.fillings.y;
                uint _S2369 = _slang_select(_S2355, _S2368,_S2367);
                bool _S2370 = (fcptVaryingUsed());
                uint _S2371 = _slang_select(_S2370, _S2369,4294967295U);
                filling_2 = _S2371;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2372 = !_S2182;
            if(_S2372)
            {
                float _S2373 = (&surface_11)->geometry_offset;
                float _S2374 = _slang_select(straight_0, 0.0f,_S2373);
                float3  _S2375 = (&surface_11)->smooth_n;
                float3  _S2376 = - (&surface_11)->smooth_n;
                bool _S2377 = is_inside_7 != _S2172;
                float3  _S2378 = _slang_select(_S2377, _S2376,_S2375);
                float3  _S2379 = (&ray_3)->origin + make_float3 (_S2374) * _S2378;
                (&ray_3)->origin = _S2379;
            }
            passes_0 = _S2182;
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_15 = density_16;
            viewed_1 = _S2168;
            sky_pdf_3 = _S2337;
            spread_4 = _S2340;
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
        bool _S2380 = !scatter_2;
        if(_S2380)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = straight_0;
        }
        if(refracted_9)
        {
            _S2078 = true;
        }
        else
        {
            _S2078 = passes_0;
        }
        if(_S2078)
        {
            _S2162 = last_b_0 < 30U;
        }
        else
        {
            _S2162 = false;
        }
        if(_S2162)
        {
            uint last_b_1 = last_b_0 + 1U;
            last_b_0 = last_b_1;
        }
        if(_S2380)
        {
            wrong_side_0 = true;
        }
        else
        {
            wrong_side_0 = straight_0;
        }
        if(wrong_side_0)
        {
            uint _S2381 = counted(counts_10, 24U);
            counts_9 = _S2381;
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
        bool _S2382 = b_7 >= last_b_0;
        if(_S2382)
        {
            if(nee_3)
            {
                _S2163 = true;
            }
            else
            {
                _S2163 = _S2380;
            }
        }
        else
        {
            _S2163 = false;
        }
        if(_S1991)
        {
            bool _S2383 = !_S1993;
            last_0 = _S2383;
        }
        else
        {
            last_0 = _S2163;
        }
        if(replay_2)
        {
            _S2164 = last_0;
        }
        else
        {
            _S2164 = false;
        }
        if(_S2164)
        {
            return _S1747;
        }
        if(_S2003)
        {
            if(collides_0)
            {
                float3  _S2384 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_8 = chain_1;
                uint _S2385 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2386 = _S2385 == 1U;
                if(_S2386)
                {
                    float3  _S2387 = safeDivide(_S2384, chain_throughput_1);
                    (&candidate_8)->radiance = _S2387;
                }
                Reservoir _S2388 = withEnd(candidate_8, 2U, b_7, _S2384, counts_9);
                offer(sel_8, _S2388, _S2384 * make_float3 (scale_4) / make_float3 (density_15));
            }
            if(collides_0)
            {
                _S2165 = true;
            }
            else
            {
                _S2165 = scatter_2;
            }
            if(_S2165)
            {
                float _S2389 = survivalProbability(abs_0(throughput_10), density_15);
                density_16 = _S2389;
            }
            else
            {
                density_16 = 1.0f;
            }
            if(last_0)
            {
                _S2166 = true;
            }
            else
            {
                bool _S2390 = density_16 < 1.0f;
                if(_S2390)
                {
                    uint _S2391 = noiseAddress(_S1770, b_7);
                    Random _S2392 = draw(_S2391, 8U);
                    _S2166 = density_16 < (_S2392.value);
                }
                else
                {
                    _S2166 = false;
                }
            }
            if(_S2166)
            {
                break;
            }
            float _S2393 = density_15 * density_16;
            density_16 = _S2393;
        }
        else
        {
            density_16 = density_15;
        }
        uint _S2394 = layer_1 ^ 1U;
        uint _S2395 = _slang_select(passes_0, _S2394,0U);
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
            uint _S2396 = b_10 + 1U;
            raster_1 = _S1906;
            b_7 = _S2396;
            layer_1 = _S2395;
            passed_0 = passes_0;
            diffused_0 = diffused_1;
            continue;
        }
        if(straight_0)
        {
            _S2165 = true;
        }
        else
        {
            _S2165 = _S1977;
        }
        if(_S2165)
        {
            _S2166 = true;
        }
        else
        {
            _S2166 = collides_0;
        }
        bool _S2397 = !_S2166;
        if(_S2397)
        {
            hit_4 = _S2049;
        }
        FKRay _S2398 = ray_3;
        float _S2399 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S2167 = _S2032;
        }
        else
        {
            _S2167 = false;
        }
        if(_S2167)
        {
            _S2168 = _S1751 == 1U;
        }
        else
        {
            _S2168 = false;
        }
        float _S2400 = _slang_select(_S2168, _S2399,4.294967296e+09f);
        FKHit _S2401 = (fcptTraverseInstanceBVH((_S2398), (_S1918), (_S2400), (!_S1977), (hit_4), (viewed_1)));
        hit_4 = _S2401;
        if(replay_2)
        {
            _S2169 = _S2032;
        }
        else
        {
            _S2169 = false;
        }
        if(_S2169)
        {
            _S2170 = _S1751 == 1U;
        }
        else
        {
            _S2170 = false;
        }
        if(_S2170)
        {
            _S2171 = ((&hit_4)->instance_index) == (_S1759.instance_index);
        }
        else
        {
            _S2171 = false;
        }
        if(_S2171)
        {
            _S2172 = ((&hit_4)->triangle_index) == (_S1759.triangle_index);
        }
        else
        {
            _S2172 = false;
        }
        if(_S2172)
        {
            (&hit_4)->uv = _S1759.uv;
            float _S2402 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2402;
        }
        if(replay_2)
        {
            _S2173 = _S2032;
        }
        else
        {
            _S2173 = false;
        }
        if(_S2173)
        {
            _S2174 = _S1751 == 3U;
        }
        else
        {
            _S2174 = false;
        }
        if(_S2174)
        {
            _S2175 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S2175 = false;
        }
        if(_S2175)
        {
            return _S1747;
        }
        Reservoir _S2403 = chain_1;
        uint _S2404 = filling_2;
        for(;;)
        {
            bool _S2405 = (fcptVaryingUsed());
            if(_S2405)
            {
                _S2176 = _S2404 != 4294967295U;
            }
            else
            {
                _S2176 = false;
            }
            if(_S2176)
            {
                float _S2406 = (fcptMajorant((_S2404)));
                bool _S2407 = _S2406 > 0.0f;
                collides_1 = _S2407;
            }
            else
            {
                bool _S2408 = any_1(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2408;
            }
            if(replay_2)
            {
                _S2177 = _S2032;
            }
            else
            {
                _S2177 = false;
            }
            if(_S2177)
            {
                _S2178 = _S1751 == 1U;
            }
            else
            {
                _S2178 = false;
            }
            if(_S2178)
            {
                _S2179 = collides_1;
            }
            else
            {
                _S2179 = false;
            }
            if(_S2179)
            {
                ended_0 = _S1747;
                diffused_1 = diffused_2;
                min_pdf_3 = min_pdf_4;
                counts_8 = counts_9;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_12 = density_16;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S2180 = true;
                break;
            }
            bool _S2409 = (&prev_1)->rough;
            if(_S2409)
            {
                _S2180 = !collides_1;
            }
            else
            {
                _S2180 = false;
            }
            (&prev_1)->rough = _S2180;
            uint _S2410 = b_7 + 320U;
            bool _S2411 = b_7 == 4294967295U;
            uint _S2412 = _slang_select(_S2411, 384U,_S2410);
            uint _S2413 = stream(_S1770, _S2412);
            uint tracking_1 = _S2413;
            weight_2 = throughput_4;
            glowed_0 = _S1746;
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
                    _S1745 = int(2);
                    break;
                }
                float _S2414 = (&hit_4)->distance;
                if(_S2176)
                {
                    float3  _S2415 = (&ray_3)->origin;
                    float3  _S2416 = (&ray_3)->unit_direction;
                    float _S2417 = (&hit_4)->distance;
                    bool _S2418 = b_10 == 4294967295U;
                    uint _S2419 = _slang_select(_S2418, 0U,b_10);
                    uint _S2420 = (&prev_1)->lobe;
                    uint _S2421 = _slang_select(_S2418, 3U,_S2420);
                    float _S2422 = (fcptTrackMedium((_S2404), (_S2415), (_S2416), (_S2417), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2419), (_S2421), (_S2418)));
                    spread_3 = _S2422;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2423 = noiseAddress(_S1770, b_10);
                        Random _S2424 = draw(_S2423, 10U);
                        float _S2425 = 3.0f * _S2424.value;
                        uint _S2426 = (U32_min((uint(_S2425)), (2U)));
                        float _S2427 = - (F32_log((1.0f - (_S2425 - float(_S2426))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2426);
                        spread_3 = _S2427;
                    }
                    else
                    {
                        spread_3 = _S2414;
                    }
                }
                bool _S2428 = !(spread_3 < ((&hit_4)->distance));
                if(_S2428)
                {
                    _S1745 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S2176)
                {
                    _S2181 = _S2003;
                }
                else
                {
                    _S2181 = false;
                }
                if(_S2181)
                {
                    _S2182 = (b_10 + 1U) <= last_b_0;
                }
                else
                {
                    _S2182 = false;
                }
                if(_S2182)
                {
                    float3  _S2429 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2430 = _S2429 / make_float3 (density_12);
                    float3  _S2431 = sel_8->glow + _S2430;
                    sel_8->glow = _S2431;
                }
                else
                {
                }
                glowed_0 = _S1746;
                uint b_11 = b_10 + 1U;
                bool _S2432 = b_11 > last_b_0;
                if(_S2432)
                {
                    _S2183 = true;
                }
                else
                {
                    bool _S2433 = withinLimits(counts_8, limits_2);
                    _S2183 = !_S2433;
                }
                if(_S2183)
                {
                    _S1745 = int(1);
                    ended_0 = _S1747;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S2434 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2434;
                bool _S2435 = !_S2176;
                if(_S2435)
                {
                    float3  _S2436 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2437 = throughput_11 * _S2436;
                    throughput_9 = _S2437;
                }
                else
                {
                    if(_S2026)
                    {
                        float _S2438 = upsample(weight_2, wavelength_15);
                        float3  _S2439 = throughput_11 * make_float3 (_S2438);
                        throughput_9 = _S2439;
                    }
                    else
                    {
                        float3  _S2440 = throughput_11 * weight_2;
                        throughput_9 = _S2440;
                    }
                }
                uint _S2441 = stream(_S1770, b_11 + 320U);
                tracking_1 = _S2441;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2442 = spread_2 + 3.14159274101257324f;
                if(_S2003)
                {
                    _S2184 = true;
                }
                else
                {
                    bool _S2443 = b_11 == _S1758;
                    if(_S2443)
                    {
                        _S2184 = _S2435;
                    }
                    else
                    {
                        _S2184 = false;
                    }
                }
                if(_S2184)
                {
                    float3  _S2444 = (&ray_3)->origin;
                    float3  _S2445 = (&ray_3)->unit_direction;
                    float3  _S2446 = (&ray_3)->unit_direction;
                    uint _S2447 = noiseAddress(_S1770, b_11);
                    float3  _S2448 = extinction_in_0;
                    float3  _S2449 = extinction_in_0;
                    uint2  _S2450 = make_uint2 (_S2404);
                    float3  _S2451 = (&ray_3)->unit_direction;
                    uint _S2452 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2453 = _S2049;
                    ShadowContext _S2454 = ShadowContext_x24init_0(_S2448, _S2449, _S2450, _S2451, b_11, _S2452, false, spread_3, width_8, &_S2453, false);
                    ShadowContext _S2455 = _S2454;
                    TreeSample _S2456 = sampleLightTree_0(_S2444, _S2445, _S2446, 0.0f, true, _S2447, &_S2455);
                    float _S2457 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2456.dir));
                    bool _S2458 = b_11 < last_b_0;
                    if(_S2458)
                    {
                        _S2185 = (_S2456.density) > 0.0f;
                    }
                    else
                    {
                        _S2185 = false;
                    }
                    float _S2459 = _slang_select(_S2185, _S2457,0.0f);
                    float3  _S2460 = throughput_9 * _S2456.radiance;
                    float _S2461 = powerHeuristic(_S2456.density, _S2459);
                    float3  _S2462 = pathColor(_S2460 * make_float3 (_S2457 * _S2461), spectral_weight_1, wavelength_15);
                    f_15 = _S2462;
                }
                else
                {
                    f_15 = _S1746;
                }
                if(replay_2)
                {
                    _S2185 = b_11 == _S1758;
                }
                else
                {
                    _S2185 = false;
                }
                if(_S2185)
                {
                    bool _S2463 = _S1751 == 2U;
                    if(_S2463)
                    {
                        float _S2464 = resamplingTarget(f_15);
                        _S2186 = _S2464 > 0.0f;
                    }
                    else
                    {
                        _S2186 = false;
                    }
                    if(_S2186)
                    {
                        Shift _S2465 = Shift_x24init_0(f_15, 1.0f);
                        _S1745 = int(1);
                        ended_0 = _S2465;
                        spread_3 = _S2442;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1745 = int(1);
                    ended_0 = _S1747;
                    spread_3 = _S2442;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    _S2186 = b_11 >= last_b_0;
                }
                else
                {
                    _S2186 = false;
                }
                if(_S2186)
                {
                    _S1745 = int(1);
                    ended_0 = _S1747;
                    spread_3 = _S2442;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S2003)
                {
                    Reservoir candidate_9 = _S2403;
                    uint _S2466 = extractBits_0(_S2403.path, 24U, 8U);
                    uint _S2467 = insertBits_0(0U, _S2466, 24U, 8U);
                    uint _S2468 = extractBits_0(_S2403.path, 10U, 2U);
                    bool _S2469 = _S2468 == 1U;
                    if(_S2469)
                    {
                        float3  _S2470 = safeDivide(f_15, chain_throughput_1);
                        (&candidate_9)->radiance = _S2470;
                        bool _S2471 = blurs(_S1780, min_pdf_3);
                        uint _S2472 = suffixBounces(counts_8, _S2403.bounces, false, _S2471);
                        (&candidate_9)->bounces = _S2472;
                    }
                    else
                    {
                        uint _S2473 = insertBits_0(_S2467, b_11 + 1U, 5U, 5U);
                        uint _S2474 = insertBits_0(_S2473, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2474;
                    }
                    Reservoir _S2475 = withEnd(candidate_9, 0U, b_11, f_15, counts_8);
                    offer(sel_8, _S2475, f_15 * make_float3 (scale_4) / make_float3 (density_12));
                    float _S2476 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2477 = b_11 >= last_b_0;
                    if(_S2477)
                    {
                        _S2187 = true;
                    }
                    else
                    {
                        bool _S2478 = _S2476 < 1.0f;
                        if(_S2478)
                        {
                            uint _S2479 = noiseAddress(_S1770, b_11);
                            Random _S2480 = draw(_S2479, 8U);
                            _S2187 = _S2476 < (_S2480.value);
                        }
                        else
                        {
                            _S2187 = false;
                        }
                    }
                    if(_S2187)
                    {
                        _S1745 = int(1);
                        ended_0 = _S1747;
                        spread_3 = _S2442;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2481 = density_12 * _S2476;
                    density_12 = _S2481;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2482 = noiseAddress(_S1770, b_11);
                float3  _S2483 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2482, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2483;
                uint _S2484 = taken(counts_8, 18U);
                float _S2485 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2486 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1746, (&ray_3)->origin);
                nee_vertex_1 = _S2486;
                Vertex _S2487 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2487;
                float _S2488 = (&prev_1)->pdf;
                FKRay _S2489 = ray_3;
                FKHit _S2490 = (fcptTraverseInstanceBVH((_S2489), (true), (4.294967296e+09f), (false), (_S2049), (false)));
                hit_4 = _S2490;
                b_10 = b_11;
                throughput_11 = throughput_9;
                counts_8 = _S2484;
                spread_2 = _S2442;
                width_4 = width_8;
                min_pdf_3 = _S2485;
                diffused_1 = false;
                sky_pdf_2 = _S2488;
            }
            if(_S1745 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S2180 = true;
                break;
            }
            ended_0 = _S1747;
            throughput_9 = throughput_11;
            _S2180 = false;
            break;
        }
        if(_S2180)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S2181 = b_10 == b_7;
        }
        else
        {
            _S2181 = false;
        }
        bool _S2491 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2491)
        {
            bool _S2492 = b_10 > last_b_0;
            if(_S2492)
            {
                passed_0 = !straight_0;
            }
            else
            {
                passed_0 = false;
            }
            if(passed_0)
            {
                return _S1747;
            }
            bool _S2493 = blurs(_S1780, min_pdf_3);
            Reservoir _S2494 = chain_1;
            FKRay _S2495 = ray_3;
            Vertex _S2496 = prev_1;
            NEEVertex _S2497 = nee_vertex_1;
            Shift _S2498 = escape_0(r_9, replay_2, _S1758, _S1751, _S1749, _S1752, scale_4, _S1772, &_S2494, chain_throughput_1, b_10, &_S2495, throughput_9, density_12, &_S2496, &_S2497, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2493, sel_8);
            return _S2498;
        }
        FKHit _S2499 = hit_4;
        uint _S2500 = filling_2;
        float3  _S2501 = scatter_in_0;
        float3  _S2502 = extinction_in_0;
        float3  _S2503 = weight_2;
        float3  _S2504 = glowed_0;
        bool _S2505 = b_10 >= last_b_0;
        float3  _S2506 = _slang_select(_S2505, _S1746,_S2504);
        float3  _S2507 = (&ray_3)->origin + make_float3 (_S2499.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2507;
        bool _S2508 = (fcptVaryingUsed());
        if(_S2508)
        {
            _S2182 = _S2500 != 4294967295U;
        }
        else
        {
            _S2182 = false;
        }
        if(_S2182)
        {
            if(_S2003)
            {
                float3  _S2509 = pathColor(throughput_9 * _S2506, spectral_weight_1, wavelength_15);
                float3  _S2510 = _S2509 / make_float3 (density_12);
                float3  _S2511 = sel_8->glow + _S2510;
                sel_8->glow = _S2511;
            }
            else
            {
            }
            float3  _S2512 = throughput_9 * _S2503;
            throughput_11 = _S2512;
        }
        else
        {
            bool _S2513 = any_1(_S2502 > _S1746);
            if(_S2513)
            {
                float3  _S2514 = flightWeight_0(_S2501, _S2502, _S2499.distance, false);
                float3  _S2515 = throughput_9 * _S2514;
                throughput_11 = _S2515;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2499.distance;
        viewed_0 = _S2181;
        width_3 = width_9;
        throughput_3 = throughput_11;
        min_pdf_2 = min_pdf_3;
        counts_7 = counts_8;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2396 = b_10 + 1U;
        raster_1 = _S1906;
        b_7 = _S2396;
        layer_1 = _S2395;
        passed_0 = passes_0;
        diffused_0 = diffused_1;
    }
    return _S1747;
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
    Random _S2516 = pcg(state_4);
    Random _S2517 = pcg(_S2516.state);
    float _S2518 = 6.28318548202514648f * _S2516.value;
    float _S2519 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2517.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2517.state, _S2519 * (F32_cos((_S2518))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2520;
    (&_S2520)->state = state_5;
    (&_S2520)->value = value_2;
    return _S2520;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2521 = normal_distribution(state_6);
    Random _S2522 = normal_distribution(_S2521.state);
    Random _S2523 = normal_distribution(_S2522.state);
    float3  _S2524 = make_float3 (_S2521.value, _S2522.value, _S2523.value);
    float3  _S2525 = ((((_S2524)) * make_float3(rnorm3df(((_S2524)).x, ((_S2524)).y, ((_S2524)).z))));
    return RandomSphere_x24init_0(_S2523.state, _S2525);
}

__device__ float3  worldToTangent(float3  v_13, float3  n_17)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2526 = (F32_abs((dot_0(n_17, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2526)
    {
        float3  _S2527 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2527;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2528 = cross_0(n_17, a_11);
    float3  _S2529 = ((((_S2528)) * make_float3(rnorm3df(((_S2528)).x, ((_S2528)).y, ((_S2528)).z))));
    float3  _S2530 = cross_0(n_17, _S2529);
    return make_float3 (dot_0(v_13, _S2529), dot_0(v_13, n_17), dot_0(v_13, _S2530));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_18)
{
    float3  t_16;
    float3  _S2531 = p1_0 - p0_0;
    float3  _S2532 = p2_0 - p0_0;
    float2  _S2533 = uv1_0 - uv0_0;
    float2  _S2534 = uv2_0 - uv0_0;
    float _S2535 = _S2533.x;
    float _S2536 = _S2534.y;
    float _S2537 = _S2533.y;
    float _S2538 = _S2534.x;
    float _S2539 = _S2535 * _S2536 - _S2537 * _S2538;
    float _S2540 = 1.0f / _S2539;
    float3  t_17 = (_S2531 * make_float3 (_S2536) - _S2532 * make_float3 (_S2537)) * make_float3 (_S2540);
    float3  _S2541 = (_S2532 * make_float3 (_S2535) - _S2531 * make_float3 (_S2538)) * make_float3 (_S2540);
    for(;;)
    {
        float3  _S2542 = t_17 - n_18 * make_float3 (dot_0(n_18, t_17));
        bool _S2543 = (dot_0(_S2542, _S2542)) > 0.0f;
        if(_S2543)
        {
            float3  _S2544 = ((((_S2542)) * make_float3(rnorm3df(((_S2542)).x, ((_S2542)).y, ((_S2542)).z))));
            t_16 = _S2544;
            break;
        }
        float3  _S2545 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_18);
        float3  _S2546 = ((((_S2545)) * make_float3(rnorm3df(((_S2545)).x, ((_S2545)).y, ((_S2545)).z))));
        t_16 = _S2546;
        break;
    }
    bool _S2547 = (dot_0(cross_0(n_18, t_16), _S2541)) > 0.0f;
    if(_S2547)
    {
        float3  _S2548 = negate_0(t_16);
        t_16 = _S2548;
    }
    float3  _S2549 = cross_0(n_18, t_16);
    return makeMatrix<float, 3, 3> (t_16, _S2549, n_18);
}

__device__ float3  tangentToWorldNormalMap(float3  v_14, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_14, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_1)
{
    float3  _S2550 = t1_0 - t0_0;
    float3  _S2551 = t2_2 - t0_0;
    float3  _S2552 = t2_2 - t1_0;
    float _S2553 = (F32_min((length_0(_S2550)), ((F32_min((length_0(_S2551)), (length_0(_S2552)))))));
    float3  _S2554 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2555 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2556 = dot_0(geometry_n_5, _S2555);
    float3  _S2557 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2558 = dot_0(geometry_n_5, _S2557);
    float3  _S2559 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2560 = acos_0(min_1(abs_0(make_float3 (_S2556, _S2558, dot_0(geometry_n_5, _S2559))), make_float3 (1.0f)));
    float3  _S2561 = clamp_1(tan_0(_S2560), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2554 * _S2561, uvw_0), 0.0f, _S2553 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2562 = transmission_2 > 0.0f;
    bool _S2563;
    if(_S2562)
    {
        _S2563 = true;
    }
    else
    {
        float _S2564 = rgb_to_greyscale(translucent_1);
        _S2563 = _S2564 > 0.0f;
    }
    return _S2563;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_19, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2565 = negate_0(in_dir_17);
    float _S2566 = sign_0(dot_0(n_19, _S2565));
    float3  _S2567 = n_19 * make_float3 (_S2566);
    CoatFrame _S2568 = coatFrame(material_34, _S2567);
    float3  _S2569 = make_float3 (0.0f);
    bool _S2570 = (material_34.coat) > 0.0f;
    float3  _S2571 = _slang_select(_S2570, _S2568.normal,_S2569);
    AnisotropicFrame _S2572 = anisotropicFrame(material_34, _S2567);
    SheenProfile _S2573 = sheenProfile(_S2565, _S2567, material_34);
    float3  _S2574 = coatSeries(_S2568, material_34);
    Weights _S2575 = lobeWeights(in_dir_17, _S2565, _S2567, _S2567, _S2571, _S2567, _S2571, _S2572, _S2573, _S2568, _S2574, material_34, eta_i_14, eta_o_13);
    return _S2575;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_20, float u_6)
{
    uint _S2576 = wavelengthStratum(pixel_1, n_20);
    return (float(_S2576) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_0(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_18, float3  out_dir_5, uint p_20, float w_20, float alpha_9, uint nt_0)
{
    uint _S2577 = p_20 % 4U;
    float _S2578 = w_20 * HAIR_WIDTHS_0[_S2577];
    float _S2579 = (F32_asin((clamp_0(dot_0(out_dir_5, t_18), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_18), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2577] * alpha_9;
    return ((F32_asinh((_S2579 / _S2578))) / (F32_asinh((3.14159274101257324f / _S2578))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_19, float3  out_dir_6, uint np_0)
{
    float3  _S2580 = worldToTangent(out_dir_6, t_19);
    float3  _S2581 = worldToTangent(in_dir_19, t_19);
    return (F32_frac((((F32_atan2((_S2580.z), (_S2580.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2581.z), (1.17549435082228751e-38f - _S2581.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_20, uint p_21, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2582 = worldToTangent(in_dir_20, t_20);
    uint _S2583 = p_21 % 4U;
    float _S2584 = w_21 * HAIR_WIDTHS_0[_S2583];
    float _S2585 = (F32_asin((clamp_0(dot_0(in_dir_20, t_20), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2583] * alpha_10 + _S2584 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2584))))));
    float _S2586 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2582.z), (1.17549435082228751e-38f - _S2582.x)));
    float _S2587 = (F32_cos((_S2585)));
    float3  _S2588 = tangentToWorld(make_float3 (_S2587 * (F32_cos((_S2586))), (F32_sin((_S2585))), _S2587 * (F32_sin((_S2586)))), t_20);
    return _S2588;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_21, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2589 = make_float3 (0.0f);
    bool _S2590 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2590)
    {
        float3  _S2591 = straightThrough(material_36);
        through_4 = _S2591;
    }
    else
    {
        through_4 = _S2589;
    }
    CoatFrame _S2592 = coatFrame(material_36, n_21);
    bool _S2593 = (_S2592.ior) > 0.0f;
    if(_S2593)
    {
        float _S2594 = fresnel((F32_abs((dot_0(_S2592.normal, toward_1)))), 1.0f, _S2592.ior);
        float3  _S2595 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2594) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2595;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_22, uint offset_7, uint count_10, float wavelength_17, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2596 = closuresPick_0(in_dir_21, n_22, offset_7, count_10, wavelength_17, 0.0f, random_init_1);
    float3  _S2597 = make_float3 (0.0f);
    SampleBSDF _S2598 = SampleBSDF_x24init_0(_S2597, _S2597, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2598;
    bool _S2599 = !((_S2596.total_4) > 0.0f);
    if(_S2599)
    {
        return sample_1;
    }
    SampleBSDF _S2600 = sampleBSDF(in_dir_21, n_22, _S2596.material_26, eta_i_15, eta_o_14, _S2596.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2600;
    float3  _S2601 = (&sample_1)->throughput * make_float3 (_S2596.total_4);
    (&sample_1)->throughput = _S2601;
    bool _S2602 = count_10 > 1U;
    bool _S2603;
    if(_S2602)
    {
        _S2603 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2603 = false;
    }
    if(_S2603)
    {
        float density_17;
        float3  _S2604 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_22, offset_7, count_10, wavelength_17, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_17);
        (&sample_1)->pdf = density_17;
    }
    return sample_1;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_12 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2605 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2606 = !((dot_0(a_12, a_12)) > 0.0f);
    bool _S2607;
    if(_S2606)
    {
        _S2607 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2607 = false;
    }
    float3  a_13;
    float3  b_12;
    if(_S2607)
    {
        Matrix<float, 3, 3>  _S2608 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2609 = _S2608.rows[int(1)] - _S2608.rows[int(0)];
        float3  _S2610 = _S2608.rows[int(2)] - _S2608.rows[int(0)];
        a_13 = _S2609;
        b_12 = _S2610;
    }
    else
    {
        a_13 = a_12;
        b_12 = _S2605;
    }
    float _S2611 = dot_0(a_13, a_13);
    bool _S2612 = !(_S2611 > 0.0f);
    if(_S2612)
    {
        FKRay _S2613 = ray_4;
        float _S2614 = raySphere_0(light_5.position, light_5.variance, &_S2613, max_len_1);
        return _S2614;
    }
    float3  _S2615 = cross_0(a_13, b_12);
    float _S2616 = dot_0(ray_4.unit_direction, _S2615);
    bool _S2617 = !(_S2616 > 0.0f);
    if(_S2617)
    {
        return 4.294967296e+09f;
    }
    float _S2618 = dot_0(light_5.position - ray_4.origin, _S2615) / _S2616;
    bool _S2619 = _S2618 > 0.0000152587890625f;
    if(_S2619)
    {
        _S2607 = _S2618 < max_len_1;
    }
    else
    {
        _S2607 = false;
    }
    bool _S2620 = !_S2607;
    if(_S2620)
    {
        return 4.294967296e+09f;
    }
    float3  _S2621 = ray_4.origin + make_float3 (_S2618) * ray_4.unit_direction - light_5.position;
    float _S2622 = dot_0(_S2621, a_13) / _S2611;
    float _S2623 = dot_0(_S2621, b_12) / dot_0(b_12, b_12);
    float2  _S2624 = make_float2 (_S2622, _S2623);
    float _S2625 = (F32_max((_S2622 * _S2622), (_S2623 * _S2623)));
    float _S2626 = dot_1(_S2624, _S2624);
    bool _S2627 = (a_row_0.w) > 0.0f;
    float _S2628 = _slang_select(_S2627, _S2626,_S2625);
    bool _S2629 = _S2628 <= 1.0f;
    float _S2630 = _slang_select(_S2629, _S2618,4.294967296e+09f);
    return _S2630;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_8, Facets facets_9, float pdf_7)
{
    FKSurface _S2631 = surface_12;
    BSDFMaterial _S2632 = material_37;
    Facets _S2633 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2634 = skyLobes_0(in_dir_22, dir_17, &_S2631, &_S2632, eta_4, is_inside_8, &_S2633, pdf_7, 0U, true, &terms_8, &pdfs_10);
    return _S2634;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_10, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2635 = dom_9;
    Reservoir _S2636 = r_10;
    Shift _S2637 = walk_0(&_S2635, &_S2636, replay_3, scale_5, sel_9);
    return _S2637;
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

__device__ uint noiseWhite(uint x_28, uint y_6, uint t_21, uint size_1)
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
        uint _S2638 = size_1 - 1U;
        uint _S2639 = (x_28 + size_1 / 2U) & _S2638;
        bool _S2640 = i_37 < 2U;
        uint _S2641 = _slang_select(_S2640, x_28,_S2639);
        uint l_5 = _S2641;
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
            uint _S2642 = hash(((r_11 ^ (t_21 << 16U)) ^ (k_17 << 28U)) ^ ((i_37 & 1U) << 31U));
            uint _S2643 = l_5 ^ (_S2642 & _S2638);
            uint k_18 = k_17 + 1U;
            l_5 = r_11;
            r_11 = _S2643;
            k_17 = k_18;
        }
        uint _S2644 = l_5 + r_11 * size_1;
        uint _S2645 = size_1 * size_1;
        bool _S2646 = _S2645 >= 65536U;
        if(_S2646)
        {
            uint _S2647 = _S2644 / (_S2645 / 65536U);
            ranks_0[i_37] = _S2647;
        }
        else
        {
            uint _S2648 = 65536U / _S2645;
            uint _S2649 = _S2644 * _S2648;
            ranks_0[i_37] = _S2649;
        }
        uint i_38 = i_37 + 1U;
        i_37 = i_38;
    }
    bool _S2650 = (ranks_0[int(0)]) == 65535U;
    bool _S2651;
    if(_S2650)
    {
        _S2651 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2651 = false;
    }
    bool _S2652 = (ranks_0[int(2)]) == 65535U;
    bool _S2653;
    if(_S2652)
    {
        _S2653 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2653 = false;
    }
    if(_S2651)
    {
        _S2651 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2651 = false;
    }
    if(_S2651)
    {
        _S2651 = true;
    }
    else
    {
        if(_S2653)
        {
            _S2651 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2651 = false;
        }
    }
    uint _S2654 = ranks_0[int(0)];
    uint _S2655 = ranks_0[int(1)];
    uint _S2656 = ranks_0[int(3)];
    uint _S2657 = _slang_select(_S2651, _S2656,_S2655);
    return _S2654 | (_S2657 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2658 = hash(sweep_0 * 7919U + 1U);
    uint _S2659 = size_2 / 16U;
    uint _S2660 = block_0 % _S2659;
    uint _S2661 = block_0 / _S2659;
    uint _S2662 = _S2661 % _S2659;
    uint _S2663 = block_0 / (_S2659 * _S2659);
    uint3  _S2664 = make_uint3 (_S2660, _S2662, _S2663);
    uint3  _S2665 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2664 * make_uint3 (16U) + _S2665 * make_uint3 (8U) + make_uint3 (_S2658 & 7U, (_S2658 >> 3U) & 7U, (_S2658 >> 6U) & 7U);
}

#undef Matrix
