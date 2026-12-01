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

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S380;
    (&_S380)->on = on_0;
    (&_S380)->albedo = albedo_0;
    return _S380;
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
    SheenProfile _S381 = SheenProfile_x24init_0(false, 0.0f);
    float _S382 = rgb_to_greyscale(material_3.sheen);
    bool _S383 = _S382 > 0.0f;
    SheenProfile profile_0;
    if(_S383)
    {
        float _S384 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S385 = (U32_min((uint(_S384)), (22U)));
        float _S386 = (F32_sqrt((0.05000000074505806f)));
        float _S387 = (F32_sqrt((0.00999999977648258f)));
        bool _S388 = (material_3.velvet) > 0.0f;
        float _S389 = _slang_select(_S388, _S387,_S386);
        float _S390 = (clamp_0((F32_sqrt(((F32_max((material_3.sheen_roughness), (0.0f)))))), _S389, 1.0f) - _S389) / (1.0f - _S389) * 23.0f;
        uint _S391 = (U32_min((uint(_S390)), (22U)));
        uint _S392 = _S385 * 24U + _S391;
        float _S393 = _S384 - float(_S385);
        float _S394 = _S390 - float(_S391);
        if(_S388)
        {
            uint _S395 = _S392 + 24U;
            float _S396 = VELVET_ALBEDO_0[_S392] + (VELVET_ALBEDO_0[_S395] - VELVET_ALBEDO_0[_S392]) * _S393;
            uint _S397 = _S392 + 1U;
            float _S398 = VELVET_ALBEDO_0[_S397] + (VELVET_ALBEDO_0[_S395 + 1U] - VELVET_ALBEDO_0[_S397]) * _S393;
            SheenProfile _S399 = SheenProfile_x24init_0(true, _S396 + (_S398 - _S396) * _S394);
            profile_0 = _S399;
        }
        else
        {
            uint _S400 = _S392 + 24U;
            float _S401 = SHEEN_ALBEDO_0[_S392] + (SHEEN_ALBEDO_0[_S400] - SHEEN_ALBEDO_0[_S392]) * _S393;
            uint _S402 = _S392 + 1U;
            float _S403 = SHEEN_ALBEDO_0[_S402] + (SHEEN_ALBEDO_0[_S400 + 1U] - SHEEN_ALBEDO_0[_S402]) * _S393;
            SheenProfile _S404 = SheenProfile_x24init_0(true, (F32_exp((_S401 + (_S403 - _S401) * _S394))));
            profile_0 = _S404;
        }
    }
    else
    {
        profile_0 = _S381;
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
    CoatFrame _S405;
    (&_S405)->normal = normal_3;
    (&_S405)->alpha = alpha_0;
    (&_S405)->ior = ior_0;
    return _S405;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_2)
{
    CoatFrame _S406 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S407 = (material_4.coat) > 0.0f;
    CoatFrame frame_0;
    if(_S407)
    {
        float3  _S408 = material_4.coat_normal;
        bool _S409 = (dot_0(_S408, _S408)) > 0.0f;
        float3  n_c_0;
        if(_S409)
        {
            float3  _S410 = material_4.coat_normal;
            float3  _S411 = ((((_S410)) * make_float3(rnorm3df(((_S410)).x, ((_S410)).y, ((_S410)).z))));
            n_c_0 = _S411;
        }
        else
        {
            n_c_0 = n_2;
        }
        float _S412 = sign_0(dot_0(n_c_0, n_2));
        float _S413 = material_4.coat_roughness;
        CoatFrame _S414 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S412), _S413 * _S413, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_0 = _S414;
    }
    else
    {
        frame_0 = _S406;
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
    float3  _S415 = make_float3 (0.0f);
    bool _S416 = (coat_frame_0.ior) > 0.0f;
    float3  series_0;
    if(_S416)
    {
        float _S417 = coat_frame_0.ior * coat_frame_0.ior;
        float _S418 = _S417 * _S417;
        float _S419 = coat_frame_0.ior - 1.0f;
        float _S420 = coat_frame_0.ior + 1.0f;
        float _S421 = _S417 - 1.0f;
        float _S422 = _S417 + 1.0f;
        float _S423 = _S418 - 1.0f;
        float _S424 = _S422 * _S423;
        float _S425 = 0.5f + _S419 * (3.0f * coat_frame_0.ior + 1.0f) / (6.0f * _S420 * _S420) + _S417 * _S421 * _S421 / (_S422 * _S422 * _S422) * (F32_log((_S419 / _S420))) - 2.0f * _S417 * coat_frame_0.ior * (_S417 + 2.0f * coat_frame_0.ior - 1.0f) / _S424 + 8.0f * _S418 * (_S418 + 1.0f) / (_S424 * _S423) * (F32_log((coat_frame_0.ior)));
        float _S426 = 1.0f - (1.0f - _S425) / _S417;
        float3  _S427 = make_float3 (1.0f) - material_5.albedo;
        float3  _S428 = clamp_1(material_5.albedo + _S427 / make_float3 (21.0f) - (make_float3 (1.0f) - material_5.specular_tint) * (material_5.albedo + _S427 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S415, make_float3 (1.0f));
        float3  _S429 = mix_0(material_5.albedo, _S428, material_5.metallic);
        float3  _S430 = material_5.coat_tint;
        float3  _S431 = _S430 * _S430 * make_float3 (1.0f - _S426) / (make_float3 (1.0f) - _S429 * make_float3 (_S426));
        series_0 = _S431;
    }
    else
    {
        series_0 = _S415;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_0, float3  out_dir_0)
{
    float3  _S432 = negate_0(in_dir_0);
    float3  _S433 = _S432 + out_dir_0;
    float3  _S434 = ((((_S433)) * make_float3(rnorm3df(((_S433)).x, ((_S433)).y, ((_S433)).z))));
    return _S434;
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
    float _S435 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S436 = eta_i_0 / eta_o_0 * _S435;
    bool _S437 = _S436 < 1.0f;
    float kr_0;
    if(_S437)
    {
        float _S438 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S436 * _S436))))));
        bool _S439 = eta_i_0 == eta_o_0;
        float _S440 = _slang_select(_S439, cos_theta_0,_S438);
        float _S441 = eta_o_0 * cos_theta_0;
        float _S442 = eta_i_0 * _S440;
        float _S443 = (_S441 - _S442) / (_S441 + _S442);
        float _S444 = eta_i_0 * cos_theta_0;
        float _S445 = eta_o_0 * _S440;
        float _S446 = (_S444 - _S445) / (_S444 + _S445);
        float _S447 = (_S443 * _S443 + _S446 * _S446) / 2.0f;
        kr_0 = _S447;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_7, float3  n_3, float eta_0)
{
    float _S448 = dot_0(n_3, i_7);
    float _S449 = 1.0f - eta_0 * eta_0 * (1.0f - _S448 * _S448);
    if(_S449 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S448 + (F32_sqrt((_S449)))) * n_3;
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
    float _S450 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S450 / (_S450 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S450)));
}

__device__ float smithG1(float alpha_1, float n_dot_x_0)
{
    bool _S451 = !(alpha_1 > 0.0f);
    if(_S451)
    {
        return 1.0f;
    }
    float _S452 = alpha_1 * alpha_1;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S452 + (1.0f - _S452) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_2, float side_0, float alpha_2, AnisotropicFrame frame_1)
{
    bool _S453 = (frame_1.alphas.x) > 0.0f;
    if(_S453)
    {
        float3  _S454 = anisotropicLocal(l_0, frame_1.tangent, n_i_2 * make_float3 (side_0));
        float _S455 = anisotropicG1(_S454, frame_1.alphas);
        return _S455;
    }
    float _S456 = smithG1(alpha_2, (F32_max((side_0 * dot_0(n_i_2, l_0)), (0.0f))));
    return _S456;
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
    HalfTerms_0 _S457;
    (&_S457)->v_dot_h_0 = v_dot_h_1;
    (&_S457)->refracted_1 = refracted_2;
    (&_S457)->F_dielectric_0 = F_dielectric_1;
    (&_S457)->G1_l_0 = G1_l_1;
    return _S457;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S458;
    (&_S458)->coat_0 = coat_1;
    (&_S458)->up_0 = up_1;
    (&_S458)->through_0 = through_1;
    return _S458;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_1, float3  v_2, float3  coat_h_0, CoatFrame coat_frame_1, float eta_i_1, bool behind_0)
{
    float _S459 = dot_0(coat_frame_1.normal, reflect_0(in_dir_1, coat_h_0));
    float _S460 = (F32_abs((dot_0(v_2, coat_h_0))));
    float _S461 = eta_i_1 / coat_frame_1.ior * (F32_sqrt(((F32_max((1.0f - _S460 * _S460), (0.0f))))));
    float _S462 = (F32_sqrt(((F32_max((1.0f - _S461 * _S461), (0.0f))))));
    float _S463 = _slang_select(behind_0, _S462,_S460);
    float _S464 = _slang_select(behind_0, coat_frame_1.ior,1.0f);
    float _S465 = _slang_select(behind_0, 1.0f,coat_frame_1.ior);
    float _S466 = fresnel(_S463, _S464, _S465);
    float _S467 = smithG1(coat_frame_1.alpha, _S459);
    float _S468 = _S466 * _S467;
    bool _S469 = _S459 > 0.0f;
    float _S470 = _slang_select(_S469, _S468,0.0f);
    return _S470;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S471;
    (&_S471)->v_dot_h = v_dot_h_2;
    (&_S471)->refracted = refracted_3;
    (&_S471)->F = F_0;
    (&_S471)->reflect_weight = reflect_weight_0;
    (&_S471)->diffuse_weight = diffuse_weight_0;
    (&_S471)->refract_weight = refract_weight_0;
    (&_S471)->p_diffuse = p_diffuse_0;
    (&_S471)->p_reflect = p_reflect_0;
    (&_S471)->p_refract = p_refract_0;
    (&_S471)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S471)->p_toon = p_toon_0;
    (&_S471)->sheen = sheen_0;
    (&_S471)->toon = toon_0;
    (&_S471)->coat = coat_2;
    (&_S471)->p_coat = p_coat_0;
    (&_S471)->translucent_share = translucent_share_0;
    return _S471;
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
    float _S472 = rgb_to_greyscale(material_6.translucent);
    float _S473 = rgb_to_greyscale(material_6.albedo);
    float _S474 = _S472 / (_S473 + _S472);
    bool _S475 = _S472 > 0.0f;
    float _S476 = _slang_select(_S475, _S474,0.0f);
    return _S476;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_3, float3  n_i_3, float3  h_0, float3  coat_h_1, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, CoatFrame coat_frame_2, float3  coat_series_0, BSDFMaterial material_7, float eta_i_2, float eta_o_1)
{
    float _S477 = (F32_min(((F32_sqrt((material_7.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S478 = _S477 * _S477;
    float _S479 = (1.0f + _S477) / (1.0f - _S477);
    float3  _S480 = make_float3 (1.0f);
    float3  _S481 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S482 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S483 = make_float3 (1.0f) - material_7.sheen * make_float3 (_S482);
        float _S484 = rgb_to_greyscale(material_7.sheen);
        float _S485 = _S484 * _S482;
        float3  _S486 = material_7.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S485;
        sheen_1 = _S486;
        scale_1 = _S483;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S481;
        scale_1 = _S480;
    }
    float _S487 = (F32_abs((material_7.toon.x)));
    bool _S488 = _S487 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S488)
    {
        float _S489 = (F32_min((_S487), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S489);
        float _S490 = rgb_to_greyscale(material_7.albedo);
        float _S491 = _S489 * _S490;
        float3  _S492 = make_float3 (_S489) * material_7.albedo;
        toon_component_0 = _S491;
        toon_1 = _S492;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S481;
    }
    bool _S493 = (material_7.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S493)
    {
        float _S494 = frame_2.alphas.x;
        float _S495 = (F32_sqrt(((F32_min((_S494), (frame_2.alphas.y))))));
        bool _S496 = _S494 > 0.0f;
        float _S497 = _slang_select(_S496, _S495,material_7.roughness);
        float _S498 = _S497 * _S497;
        float _S499 = (F32_pow((_S498), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S498) / (1.0f + 1.28094995021820068f * _S498);
        bool _S500 = _S498 > 0.0f;
        float _S501 = _slang_select(_S500, _S499,0.0f);
        float _S502 = clamp_0(dot_0(n_i_3, v_3), 0.0f, 1.0f);
        float _S503 = _S498 * _S497;
        float _S504 = (F32_min((1.00064504146575928f - _S497 * (0.00375499995425344f + _S502 * (-0.04133399948477745f + _S502 * (-0.90938502550125122f + _S502 * 0.35275399684906006f))) - _S498 * (0.27602800726890564f + _S502 * (1.27023398876190186f + _S502 * 0.04740000143647194f)) - _S503 * (0.31452900171279907f - _S502 * 0.34830701351165771f) + _S503 * _S497 * 0.27229699492454529f), (1.0f)));
        float3  _S505 = make_float3 (1.0f) - material_7.albedo;
        float3  _S506 = clamp_1(material_7.albedo + _S505 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S505 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S481, _S480);
        float3  _S507 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S506 * make_float3 (_S501)), make_float3 (1.0f / (F32_max((_S504), (0.0000152587890625f)))));
        rebounce_0 = _S507;
    }
    else
    {
        rebounce_0 = _S480;
    }
    float _S508 = dot_0(h_0, v_3);
    float _S509 = (F32_abs((_S508)));
    bool _S510 = eta_i_2 > eta_o_1;
    float _S511 = _slang_select(_S510, _S479,1.0f);
    float _S512 = _slang_select(_S510, 1.0f,_S479);
    float _S513 = fresnel(_S509, _S511, _S512);
    float _S514 = eta_i_2 * eta_i_2;
    float _S515 = eta_o_1 * eta_o_1;
    bool _S516 = (_S514 * (1.0f - _S508 * _S508)) >= _S515;
    float3  _S517 = material_7.specular_tint * make_float3 (_S478);
    float3  _S518 = make_float3 (1.0f) - _S517;
    float _S519 = 1.0f - _S478;
    float3  _S520 = _S517 + _S518 * make_float3 (_S513 - _S478) / make_float3 (_S519);
    float3  _S521 = _slang_select(_S516, _S480,_S520);
    bool _S522 = (material_7.transmission) > 0.0f;
    bool _S523;
    if(_S522)
    {
        _S523 = !_S516;
    }
    else
    {
        _S523 = false;
    }
    float3  refracted_4;
    if(_S523)
    {
        float _S524 = eta_i_2 / eta_o_1;
        float3  _S525 = refract_0(in_dir_2, h_0, _S524);
        float3  _S526 = ((((_S525)) * make_float3(rnorm3df(((_S525)).x, ((_S525)).y, ((_S525)).z))));
        refracted_4 = _S526;
    }
    else
    {
        refracted_4 = _S481;
    }
    float _S527 = 1.0f - material_7.metallic;
    float _S528 = (1.0f - material_7.transmission) * _S527;
    bool _S529 = _S528 > 0.0f;
    float G1_l_2;
    if(_S529)
    {
        float _S530 = material_7.roughness;
        float _S531 = maskingG1(reflect_0(in_dir_2, h_0), n_i_3, 1.0f, _S530 * _S530, frame_2);
        G1_l_2 = _S531;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S532 = HalfTerms_x24init_0(_S508, refracted_4, _S521, G1_l_2);
    CoatLayer_0 _S533 = CoatLayer_x24init_0(_S481, _S480, _S480);
    bool _S534 = (dot_0(coat_h_1, coat_h_1)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S534)
    {
        float _S535 = coatFresnel(in_dir_2, v_3, coat_h_1, coat_frame_2, eta_i_2, _S510);
        float _S536 = material_7.coat * _S535;
        float3  _S537 = material_7.coat_tint;
        float3  _S538 = _S537 * _S537;
        float3  _S539 = _slang_select(_S510, _S538,_S480);
        float3  _S540 = make_float3 (_S536) * _S539;
        float _S541 = 1.0f - _S535;
        bool _S542 = !_S510;
        float3  _S543 = _slang_select(_S542, coat_series_0,_S480);
        float3  _S544 = mix_0(_S480, make_float3 (_S541) * _S543, material_7.coat);
        float3  _S545 = mix_0(_S480, make_float3 (_S541) * material_7.coat_tint, material_7.coat);
        CoatLayer_0 _S546 = CoatLayer_x24init_0(_S540, _S544, _S545);
        layer_0 = _S546;
    }
    else
    {
        layer_0 = _S533;
    }
    float3  _S547 = scale_1 * layer_0.coat_0;
    float _S548 = rgb_to_greyscale(_S547);
    float3  F_metal_0;
    if(_S493)
    {
        float _S549 = (F32_min(((F32_abs((_S532.v_dot_h_0)))), (1.0f)));
        float _S550 = 1.0f - _S549;
        float _S551 = _S550 * _S550;
        float3  _S552 = make_float3 (1.0f) - material_7.albedo;
        float3  _S553 = material_7.albedo + _S552 * make_float3 (0.46266436576843262f);
        float3  _S554 = clamp_1(material_7.albedo + _S552 * make_float3 (_S551) * make_float3 (_S551) * make_float3 (_S550) - (make_float3 (1.0f) - material_7.specular_tint) * _S553 * make_float3 (_S549) * make_float3 (_S551) * make_float3 (_S551) * make_float3 (_S551) * make_float3 (17.65138435363769531f), _S481, _S480);
        F_metal_0 = _S554;
    }
    else
    {
        F_metal_0 = _S481;
    }
    float3  _S555 = mix_0(_S532.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
    CoatLayer_0 _S556 = layer_0;
    float3  F_1 = _S555 * scale_1 * layer_0.up_0;
    float _S557 = rgb_to_greyscale(F_1);
    float3  _S558 = make_float3 (_S528) * (make_float3 (1.0f) - _S532.F_dielectric_0 * make_float3 (_S532.G1_l_0)) * scale_1;
    float3  _S559 = _S558 * _S556.up_0;
    float _S560 = material_7.transmission * _S527;
    float3  _S561 = make_float3 (_S560) * (make_float3 (1.0f) - _S532.F_dielectric_0) * scale_1;
    CoatLayer_0 _S562 = layer_0;
    float3  _S563 = _S561 * layer_0.through_0;
    float _S564 = (F32_max((_S557), (0.0f)));
    float _S565 = rgb_to_greyscale(_S559);
    float _S566 = (F32_max((_S565), (0.0f)));
    float _S567 = rgb_to_greyscale(_S563);
    float _S568 = length_0(_S532.refracted_1);
    float _S569 = sign_0(_S568);
    float _S570 = (F32_max((_S567 * _S569), (0.0f)));
    float _S571 = _S564 + _S566 + _S570 + toon_component_0 + _S548;
    float _S572 = (F32_min((sheen_component_0), (1.0f)));
    bool _S573 = sheen_component_0 > 0.0f;
    if(_S573)
    {
        _S523 = !(_S571 > 0.0f);
    }
    else
    {
        _S523 = false;
    }
    float _S574 = _slang_select(_S523, 1.0f,_S572);
    float _S575 = (1.0f - _S574) / (F32_max((_S571), (0.0000152587890625f)));
    float _S576 = _S566 * _S575;
    float _S577 = _S564 * _S575;
    float _S578 = _S570 * _S575;
    Weights _S579 = Weights_x24init_0(_S532.v_dot_h_0, _S532.refracted_1, F_1, 1.0f, _S559, _S563, _S576, _S577, _S578, _S574, toon_component_0 * _S575, sheen_1, toon_1, _S547, _S548 * _S575, 0.0f);
    bool _S580 = any_1(ggx_n_0 != h_0);
    Weights leaving_0;
    if(_S580)
    {
        float _S581 = dot_0(ggx_n_0, v_3);
        float _S582 = (F32_abs((_S581)));
        float _S583 = _slang_select(_S510, _S479,1.0f);
        float _S584 = _slang_select(_S510, 1.0f,_S479);
        float _S585 = fresnel(_S582, _S583, _S584);
        bool _S586 = (_S514 * (1.0f - _S581 * _S581)) >= _S515;
        float3  _S587 = _S517 + _S518 * make_float3 (_S585 - _S478) / make_float3 (_S519);
        float3  _S588 = _slang_select(_S586, _S480,_S587);
        if(_S522)
        {
            _S523 = !_S586;
        }
        else
        {
            _S523 = false;
        }
        if(_S523)
        {
            float _S589 = eta_i_2 / eta_o_1;
            float3  _S590 = refract_0(in_dir_2, ggx_n_0, _S589);
            float3  _S591 = ((((_S590)) * make_float3(rnorm3df(((_S590)).x, ((_S590)).y, ((_S590)).z))));
            refracted_4 = _S591;
        }
        else
        {
            refracted_4 = _S481;
        }
        if(_S529)
        {
            float _S592 = material_7.roughness;
            float _S593 = maskingG1(reflect_0(in_dir_2, ggx_n_0), n_i_3, 1.0f, _S592 * _S592, frame_2);
            G1_l_2 = _S593;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S594 = HalfTerms_x24init_0(_S581, refracted_4, _S588, G1_l_2);
        float _S595 = rgb_to_greyscale(_S547);
        if(_S493)
        {
            float _S596 = (F32_min(((F32_abs((_S594.v_dot_h_0)))), (1.0f)));
            float _S597 = 1.0f - _S596;
            float _S598 = _S597 * _S597;
            float3  _S599 = make_float3 (1.0f) - material_7.albedo;
            float3  _S600 = material_7.albedo + _S599 * make_float3 (0.46266436576843262f);
            float3  _S601 = clamp_1(material_7.albedo + _S599 * make_float3 (_S598) * make_float3 (_S598) * make_float3 (_S597) - (make_float3 (1.0f) - material_7.specular_tint) * _S600 * make_float3 (_S596) * make_float3 (_S598) * make_float3 (_S598) * make_float3 (_S598) * make_float3 (17.65138435363769531f), _S481, _S480);
            F_metal_0 = _S601;
        }
        else
        {
            F_metal_0 = _S481;
        }
        float3  _S602 = mix_0(_S594.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
        float3  F_2 = _S602 * scale_1 * _S556.up_0;
        float _S603 = rgb_to_greyscale(F_2);
        float3  _S604 = make_float3 (_S528) * (make_float3 (1.0f) - _S594.F_dielectric_0 * make_float3 (_S594.G1_l_0)) * scale_1 * _S556.up_0;
        float3  _S605 = make_float3 (_S560) * (make_float3 (1.0f) - _S594.F_dielectric_0) * scale_1 * _S562.through_0;
        float _S606 = (F32_max((_S603), (0.0f)));
        float _S607 = rgb_to_greyscale(_S604);
        float _S608 = (F32_max((_S607), (0.0f)));
        float _S609 = rgb_to_greyscale(_S605);
        float _S610 = sign_0(length_0(_S594.refracted_1));
        float _S611 = (F32_max((_S609 * _S610), (0.0f)));
        float _S612 = _S606 + _S608 + _S611 + toon_component_0 + _S595;
        if(_S573)
        {
            _S523 = !(_S612 > 0.0f);
        }
        else
        {
            _S523 = false;
        }
        float _S613 = _slang_select(_S523, 1.0f,_S572);
        float _S614 = (1.0f - _S613) / (F32_max((_S612), (0.0000152587890625f)));
        float _S615 = _S608 * _S614;
        float _S616 = _S606 * _S614;
        float _S617 = _S611 * _S614;
        Weights _S618 = Weights_x24init_0(_S594.v_dot_h_0, _S594.refracted_1, F_2, 1.0f, _S604, _S605, _S615, _S616, _S617, _S613, toon_component_0 * _S614, sheen_1, toon_1, _S547, _S595 * _S614, 0.0f);
        leaving_0 = _S618;
    }
    else
    {
        leaving_0 = _S579;
    }
    bool _S619 = any_1(coat_n_0 != coat_h_1);
    if(_S619)
    {
        _S523 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S523 = false;
    }
    Weights coated_0;
    if(_S523)
    {
        bool _S620 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S620)
        {
            float _S621 = coatFresnel(in_dir_2, v_3, coat_n_0, coat_frame_2, eta_i_2, _S510);
            float _S622 = material_7.coat * _S621;
            float3  _S623 = material_7.coat_tint;
            float3  _S624 = _S623 * _S623;
            float3  _S625 = _slang_select(_S510, _S624,_S480);
            float3  _S626 = make_float3 (_S622) * _S625;
            float _S627 = 1.0f - _S621;
            bool _S628 = !_S510;
            float3  _S629 = _slang_select(_S628, coat_series_0,_S480);
            float3  _S630 = mix_0(_S480, make_float3 (_S627) * _S629, material_7.coat);
            float3  _S631 = mix_0(_S480, make_float3 (_S627) * material_7.coat_tint, material_7.coat);
            CoatLayer_0 _S632 = CoatLayer_x24init_0(_S626, _S630, _S631);
            layer_0 = _S632;
        }
        else
        {
            layer_0 = _S533;
        }
        float3  _S633 = scale_1 * layer_0.coat_0;
        float _S634 = rgb_to_greyscale(_S633);
        if(_S493)
        {
            float _S635 = (F32_min(((F32_abs((_S532.v_dot_h_0)))), (1.0f)));
            float _S636 = 1.0f - _S635;
            float _S637 = _S636 * _S636;
            float3  _S638 = make_float3 (1.0f) - material_7.albedo;
            float3  _S639 = material_7.albedo + _S638 * make_float3 (0.46266436576843262f);
            float3  _S640 = clamp_1(material_7.albedo + _S638 * make_float3 (_S637) * make_float3 (_S637) * make_float3 (_S636) - (make_float3 (1.0f) - material_7.specular_tint) * _S639 * make_float3 (_S635) * make_float3 (_S637) * make_float3 (_S637) * make_float3 (_S637) * make_float3 (17.65138435363769531f), _S481, _S480);
            F_metal_0 = _S640;
        }
        else
        {
            F_metal_0 = _S481;
        }
        float3  _S641 = mix_0(_S532.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
        CoatLayer_0 _S642 = layer_0;
        float3  F_3 = _S641 * scale_1 * layer_0.up_0;
        float _S643 = rgb_to_greyscale(F_3);
        float3  _S644 = _S558 * _S642.up_0;
        float3  _S645 = _S561 * layer_0.through_0;
        float _S646 = (F32_max((_S643), (0.0f)));
        float _S647 = rgb_to_greyscale(_S644);
        float _S648 = (F32_max((_S647), (0.0f)));
        float _S649 = rgb_to_greyscale(_S645);
        float _S650 = sign_0(_S568);
        float _S651 = (F32_max((_S649 * _S650), (0.0f)));
        float _S652 = _S646 + _S648 + _S651 + toon_component_0 + _S634;
        if(_S573)
        {
            _S523 = !(_S652 > 0.0f);
        }
        else
        {
            _S523 = false;
        }
        float _S653 = _slang_select(_S523, 1.0f,_S572);
        float _S654 = (1.0f - _S653) / (F32_max((_S652), (0.0000152587890625f)));
        float _S655 = _S648 * _S654;
        float _S656 = _S646 * _S654;
        float _S657 = _S651 * _S654;
        Weights _S658 = Weights_x24init_0(_S532.v_dot_h_0, _S532.refracted_1, F_3, 1.0f, _S644, _S645, _S655, _S656, _S657, _S653, toon_component_0 * _S654, sheen_1, toon_1, _S633, _S634 * _S654, 0.0f);
        coated_0 = _S658;
    }
    else
    {
        coated_0 = _S579;
    }
    float _S659 = translucentShare(material_7);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S579.diffuse_weight, leaving_0.refract_weight, _S579.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S579.p_sheen_velvet, _S579.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S659);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_8, Weights w_2)
{
    float _S660 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S661 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S662 = 1.0f - w_2.translucent_share;
    bool _S663 = n_i_dot_l_0 < 0.0f;
    float _S664 = _slang_select(_S663, w_2.translucent_share,_S662);
    float _S665 = _S661 * _S664;
    bool _S666 = (w_2.translucent_share) > 0.0f;
    float _S667 = _slang_select(_S666, _S665,_S660);
    bool _S668 = n_i_dot_v_0 > 0.0f;
    float _S669 = _slang_select(_S668, _S667,0.0f);
    return _S669;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_4, BSDFMaterial material_9, Weights w_3)
{
    bool _S670 = (dot_0(n_i_4, l_1)) < 0.0f;
    float3  _S671 = _slang_select(_S670, material_9.translucent,material_9.albedo);
    float _S672 = 1.0f - w_3.translucent_share;
    float _S673 = _slang_select(_S670, w_3.translucent_share,_S672);
    float3  _S674 = _S671 / make_float3 (_S673);
    bool _S675 = (w_3.translucent_share) > 0.0f;
    float3  _S676 = _slang_select(_S675, _S674,material_9.albedo);
    return w_3.diffuse_weight * _S676 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_1, float2  alphas_2)
{
    float _S677 = alphas_2.x;
    float _S678 = h_1.x / _S677;
    float _S679 = alphas_2.y;
    float _S680 = h_1.y / _S679;
    float _S681 = h_1.z;
    float _S682 = _S678 * _S678 + _S680 * _S680 + _S681 * _S681;
    return 1.0f / (F32_max((3.14159274101257324f * _S677 * _S679 * _S682 * _S682), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_3, float n_dot_h_0)
{
    float _S683 = alpha_3 * alpha_3;
    float _S684 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S683 * n_dot_h_0 * n_dot_h_0;
    return _S683 / (F32_max((3.14159274101257324f * _S684 * _S684), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_4, float3  h_2, float3  n_i_5, float n_i_dot_v_1, float alpha_4, AnisotropicFrame frame_3, float v_dot_h_3)
{
    float _S685 = dot_0(n_i_5, h_2);
    bool _S686 = (frame_3.alphas.x) > 0.0f;
    bool _S687;
    if(_S686)
    {
        float3  _S688 = anisotropicLocal(v_4, frame_3.tangent, n_i_5);
        float _S689 = anisotropicG1(_S688, frame_3.alphas);
        float3  _S690 = anisotropicLocal(h_2, frame_3.tangent, n_i_5);
        float _S691 = anisotropicD(_S690, frame_3.alphas);
        float _S692 = _S689 * _S691;
        float _S693 = _S692 * v_dot_h_3 / n_i_dot_v_1;
        bool _S694 = v_dot_h_3 > 0.0f;
        if(_S694)
        {
            _S687 = _S685 > 0.0f;
        }
        else
        {
            _S687 = false;
        }
        if(_S687)
        {
            _S687 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S687 = false;
        }
        float _S695 = _slang_select(_S687, _S693,0.0f);
        return _S695;
    }
    float _S696 = smithG1(alpha_4, n_i_dot_v_1);
    float _S697 = _S696 * v_dot_h_3;
    float _S698 = trowbridgeReitz(alpha_4, _S685);
    float _S699 = _S697 * _S698 / n_i_dot_v_1;
    bool _S700 = alpha_4 > 0.0f;
    if(_S700)
    {
        _S687 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S687 = false;
    }
    if(_S687)
    {
        _S687 = _S685 > 0.0f;
    }
    else
    {
        _S687 = false;
    }
    if(_S687)
    {
        _S687 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S687 = false;
    }
    float _S701 = _slang_select(_S687, _S699,0.0f);
    return _S701;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S702 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S703 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S702 * _S702);
    bool _S704 = eta_i_3 != eta_o_2;
    bool _S705;
    if(_S704)
    {
        _S705 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S705 = false;
    }
    float _S706 = _slang_select(_S705, _S703,0.0f);
    return _S706;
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
    bool _S707 = (material_10.ior) == 1.0f;
    float _S708 = _slang_select(_S707, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S708) * sqrt_0(material_10.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S709 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S710 = pdf_h_1 > 0.0f;
    float _S711 = _slang_select(_S710, _S709,0.0f);
    return _S711;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S712 = make_float3 (0.0f);
    float3  _S713 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S714 = (w_7.p_reflect) > 0.0f;
    float3  _S715 = _slang_select(_S714, _S713,_S712);
    return _S715;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S716 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S717 = n_i_dot_l_1 > 0.0f;
    bool _S718;
    if(_S717)
    {
        _S718 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S718 = false;
    }
    float _S719 = _slang_select(_S718, _S716,0.0f);
    return _S719;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_5, float3  h_3, float3  n_i_6, BSDFMaterial material_11, Weights w_9)
{
    float _S720 = dot_0(n_i_6, h_3);
    float _S721 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S722 = (F32_max((dot_0(n_i_6, v_5)), (0.0f)));
    bool _S723 = (material_11.velvet) > 0.0f;
    float f_1;
    if(_S723)
    {
        float _S724 = (F32_max((material_11.sheen_roughness), (0.00999999977648258f)));
        float _S725 = _S724 * _S724;
        float _S726 = (F32_max((1.0f - _S720 * _S720), (0.0000152587890625f)));
        float _S727 = (F32_exp((- _S720 * _S720 / (_S726 * _S725)))) / (3.14159274101257324f * _S725 * _S726 * _S726) * (F32_min((1.0f), (2.0f * _S720 * (F32_min((_S721), (_S722))) / (F32_max(((F32_abs((dot_0(h_3, v_5))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S721 * _S722), (0.0000152587890625f)));
        f_1 = _S727;
    }
    else
    {
        float _S728 = 1.0f / (F32_max((material_11.sheen_roughness), (0.05000000074505806f)));
        float _S729 = (2.0f + _S728) * (F32_pow(((F32_max((1.0f - _S720 * _S720), (0.0f)))), (0.5f * _S728))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S721 + _S722 - _S721 * _S722)), (0.0000152587890625f)));
        f_1 = _S729;
    }
    return w_9.sheen * make_float3 (f_1 * _S721 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S730 = (F32_max((1.0f - (t_5 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S731 = t_5 < a_3;
    float _S732 = _slang_select(_S731, 1.0f,_S730);
    return _S732;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_4, float s_1, bool glossy_0)
{
    float _S733 = (F32_min((t_6), (a_4)));
    float _S734 = (F32_sin((_S733)));
    float _S735 = _S734 * _S734 / 2.0f;
    float _S736 = 1.0f - (F32_cos((_S733)));
    float _S737 = _slang_select(glossy_0, _S736,_S735);
    bool _S738 = t_6 > a_4;
    bool _S739;
    if(_S738)
    {
        _S739 = s_1 > 0.0f;
    }
    else
    {
        _S739 = false;
    }
    float integral_0;
    if(_S739)
    {
        if(glossy_0)
        {
            float _S740 = (F32_cos((a_4)));
            float _S741 = (F32_cos((t_6)));
            float integral_1 = _S737 + ((1.0f + a_4 / s_1) * (_S740 - _S741) - ((F32_sin((t_6))) - t_6 * _S741 - ((F32_sin((a_4))) - a_4 * _S740)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S742 = 2.0f * a_4;
            float _S743 = (F32_cos((_S742)));
            float _S744 = 2.0f * t_6;
            float _S745 = (F32_cos((_S744)));
            float integral_2 = _S737 + ((1.0f + a_4 / s_1) * (_S743 - _S745) / 4.0f - ((F32_sin((_S744))) / 8.0f - t_6 * _S745 / 4.0f - ((F32_sin((_S742))) / 8.0f - a_4 * _S743 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S737;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S746;
    (&_S746)->glossy = glossy_1;
    (&_S746)->a = a_5;
    (&_S746)->s = s_2;
    (&_S746)->b = b_1;
    (&_S746)->norm = norm_0;
    (&_S746)->view = view_0;
    (&_S746)->axis = axis_0;
    return _S746;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_6, float3  n_i_7, BSDFMaterial material_12)
{
    float _S747 = material_12.toon.x;
    bool _S748 = _S747 < 0.0f;
    float _S749 = clamp_0(material_12.toon.y / _S747, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S750 = clamp_0(material_12.toon.z / _S747, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S751 = (F32_min((_S749 + _S750), (1.57079637050628662f)));
    float _S752 = dot_0(n_i_7, v_6);
    float _S753 = toonP((F32_acos(((F32_min((_S752), (1.0f)))))), _S749, _S750);
    float3  axis_1;
    if(_S748)
    {
        float3  _S754 = make_float3 (2.0f * _S752) * n_i_7 - v_6;
        float3  _S755 = ((((_S754)) * make_float3(rnorm3df(((_S754)).x, ((_S754)).y, ((_S754)).z))));
        axis_1 = _S755;
    }
    else
    {
        axis_1 = n_i_7;
    }
    float _S756 = toonIntegral(_S751, _S749, _S750, _S748);
    return ToonProfile_x24init_0(_S748, _S749, _S750, _S751, 6.28318548202514648f * _S756, _S753, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_8, ToonProfile profile_1, Weights w_10)
{
    float _S757 = dot_0(n_i_8, l_3);
    float _S758 = dot_0(l_3, profile_1.axis);
    float _S759 = _slang_select(profile_1.glossy, _S758,_S757);
    float _S760 = (F32_acos((clamp_0(_S759, -1.0f, 1.0f))));
    float _S761 = toonP(_S760, profile_1.a, profile_1.s);
    float _S762 = w_10.p_toon * _S761;
    float _S763 = _slang_select(profile_1.glossy, 1.0f,_S757);
    float _S764 = _S762 * _S763 / profile_1.norm;
    bool _S765;
    if(profile_1.glossy)
    {
        _S765 = true;
    }
    else
    {
        _S765 = _S757 > 0.0f;
    }
    float _S766 = _slang_select(_S765, _S764,0.0f);
    return _S766;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_9, ToonProfile profile_2, Weights w_11)
{
    float _S767 = (F32_max((dot_0(n_i_9, l_4)), (0.0f)));
    float _S768 = _slang_select(profile_2.glossy, _S767,profile_2.view);
    return w_11.toon * make_float3 (_S768) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_7, float3  coat_h_2, CoatFrame coat_frame_3, Weights w_12)
{
    bool _S769 = !((coat_frame_3.alpha) > 0.0f);
    if(_S769)
    {
        return 0.0f;
    }
    float _S770 = dot_0(coat_frame_3.normal, v_7);
    float _S771 = smithG1(coat_frame_3.alpha, _S770);
    float _S772 = trowbridgeReitz(coat_frame_3.alpha, dot_0(coat_frame_3.normal, coat_h_2));
    return w_12.p_coat * (_S771 * _S772 / (4.0f * _S770));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_3, float3  out_dir_1, float3  n_6, BSDFMaterial material_13, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S773 = negate_0(in_dir_3);
    float _S774 = dot_0(n_6, _S773);
    float _S775 = sign_0(_S774);
    float3  _S776 = n_6 * make_float3 (_S775);
    float _S777 = dot_0(_S776, out_dir_1);
    float _S778 = material_13.roughness;
    float _S779 = _S778 * _S778;
    AnisotropicFrame _S780 = anisotropicFrame(material_13, _S776);
    SheenProfile _S781 = sheenProfile(_S773, _S776, material_13);
    CoatFrame _S782 = coatFrame(material_13, _S776);
    float3  _S783 = coatSeries(_S782, material_13);
    float _S784 = rgb_to_greyscale(material_13.translucent);
    bool _S785 = _S784 > 0.0f;
    bool _S786 = (dot_0(n_6, out_dir_1) * _S774) < 0.0f;
    bool _S787 = (F32_abs((material_13.toon.x))) > 0.0f;
    float3  _S788 = facets_0.coat_h;
    bool _S789 = (dot_0(_S788, _S788)) > 0.0f;
    bool _S790;
    if(_S785)
    {
        _S790 = _S786;
    }
    else
    {
        _S790 = false;
    }
    bool _S791 = _S790 == refracted_5;
    bool _S792 = !refracted_5;
    if(_S792)
    {
        _S790 = _S787;
    }
    else
    {
        _S790 = false;
    }
    bool _S793;
    if(_S792)
    {
        _S793 = _S789;
    }
    else
    {
        _S793 = false;
    }
    float3  _S794 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S795 = negate_0(make_float3 (eta_i_4) * _S773 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S796 = ((((_S795)) * make_float3(rnorm3df(((_S795)).x, ((_S795)).y, ((_S795)).z))));
        float _S797 = sign_0(dot_0(_S796, _S776));
        float3  _S798 = _S796 * make_float3 (_S797);
        ggx_n_1 = _S798;
    }
    else
    {
        float3  _S799 = reflectedHalf(in_dir_3, out_dir_1);
        ggx_n_1 = _S799;
    }
    float3  _S800 = _slang_select(_S793, ggx_n_1,_S794);
    Weights _S801 = lobeWeights(in_dir_3, _S773, _S776, facets_0.h, facets_0.coat_h, ggx_n_1, _S800, _S780, _S781, _S782, _S783, material_13, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S802 = { { _S794, _S794, _S794, _S794, _S794, _S794 } };
    (*throughputs_0)[int(0)] = _S794;
    (*throughputs_0)[int(1)] = _S794;
    (*throughputs_0)[int(2)] = _S794;
    (*throughputs_0)[int(3)] = _S794;
    (*throughputs_0)[int(4)] = _S794;
    (*throughputs_0)[int(5)] = _S794;
    FixedArray<float, 6>  _S803 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S804;
    if(_S791)
    {
        _S804 = (_S801.p_diffuse) > 0.0f;
    }
    else
    {
        _S804 = false;
    }
    if(_S804)
    {
        float _S805 = diffusePDF(_S777, (F32_abs((_S774))), material_13, _S801);
        (*pdfs_0)[int(0)] = _S805;
        float3  _S806 = diffuseBSDF(out_dir_1, _S776, material_13, _S801);
        (*throughputs_0)[int(0)] = _S806;
    }
    float _S807 = _slang_select(refracted_5, _S801.p_refract,_S801.p_reflect);
    bool _S808 = _S807 > 0.0f;
    if(_S808)
    {
        float _S809 = vndfPDF(_S773, ggx_n_1, _S776, (F32_abs((_S774))), _S779, _S780, _S801.v_dot_h);
        if(refracted_5)
        {
            float _S810 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S809, _S801, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S810;
            float _S811 = maskingG1(out_dir_1, _S776, -1.0f, _S779, _S780);
            float3  _S812 = refractBSDF(_S811, material_13, _S801);
            (*throughputs_0)[int(1)] = _S812;
        }
        else
        {
            float _S813 = reflectPDF(_S809, _S801);
            (*pdfs_0)[int(2)] = _S813;
            float _S814 = maskingG1(out_dir_1, _S776, 1.0f, _S779, _S780);
            float3  _S815 = reflectBSDF(_S814, _S801);
            (*throughputs_0)[int(2)] = _S815;
        }
    }
    if(_S792)
    {
        _S804 = (_S801.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S804 = false;
    }
    if(_S804)
    {
        float _S816 = sheenVelvetPDF(_S777, (F32_abs((_S774))), _S801);
        (*pdfs_0)[int(3)] = _S816;
        float3  _S817 = sheenVelvetBSDF(out_dir_1, _S773, ggx_n_1, _S776, material_13, _S801);
        (*throughputs_0)[int(3)] = _S817;
    }
    if(_S790)
    {
        _S790 = (_S801.p_toon) > 0.0f;
    }
    else
    {
        _S790 = false;
    }
    if(_S790)
    {
        ToonProfile _S818 = toonProfile(_S773, _S776, material_13);
        float _S819 = toonPDF(out_dir_1, _S776, _S818, _S801);
        (*pdfs_0)[int(4)] = _S819;
        float3  _S820 = toonBSDF(out_dir_1, _S776, _S818, _S801);
        (*throughputs_0)[int(4)] = _S820;
    }
    if(_S793)
    {
        _S790 = (_S801.p_coat) > 0.0f;
    }
    else
    {
        _S790 = false;
    }
    if(_S790)
    {
        float _S821 = coatPDF(_S773, _S800, _S782, _S801);
        (*pdfs_0)[int(5)] = _S821;
        float3  _S822 = coatBSDF(_S801);
        (*throughputs_0)[int(5)] = _S822;
    }
    return;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_4, float3  dir_7, FKSurface * surface_1, BSDFMaterial * material_14, float2  eta_1, bool is_inside_2, Facets * facets_1, float pdf_1, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1)
{
    bool _S823 = wrongSide_0(is_inside_2, false, dir_7, surface_1->geometry_n);
    BSDF(in_dir_4, dir_7, surface_1->smooth_n, *material_14, eta_1.x, eta_1.y, _S823, *facets_1, terms_0, pdfs_1);
    float3  _S824 = make_float3 (0.0f);
    uint i_11 = 0U;
    float3  f_2 = _S824;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S825 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S825)
        {
            float3  _S826 = (*terms_0)[i_11] * make_float3 ((*pdfs_1)[i_11]) / make_float3 ((*pdfs_1)[i_11] + pdf_1);
            (*terms_0)[i_11] = _S826;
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
    float3  _S827 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S827;
    uint i_13 = 0U;
    float3  color_1 = _S827;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S828 = ((*pdfs_2)[i_13]) > 0.0f;
        if(_S828)
        {
            bool _S829 = (fcptWorldReadsPath());
            bool _S830;
            if(_S829)
            {
                _S830 = true;
            }
            else
            {
                _S830 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S830)
            {
                bool _S831 = i_13 == 5U;
                uint _S832 = _slang_select(_S831, 5U,i_13);
                bool _S833 = i_13 == 4U;
                uint _S834 = _slang_select(_S833, 6U,_S832);
                bool _S835 = i_13 == 3U;
                uint _S836 = _slang_select(_S835, 4U,_S834);
                float3  _S837 = (fcptEnvMapSample((dir_8), (depth_1), (_S836)));
                world_2 = _S837;
                shaded_1 = true;
            }
            else
            {
                world_2 = world_1;
                shaded_1 = shaded_0;
            }
            float3  color_2 = color_1 + (*terms_1)[i_13] * world_2;
            shaded_0 = shaded_1;
            world_1 = world_2;
            color_1 = color_2;
        }
        uint i_14 = i_13 + 1U;
        i_13 = i_14;
    }
    return color_1;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_3, float2  eta_2, bool is_inside_3, uint init_random_state_0, Facets * facets_2, ShadowContext * context_2)
{
    uint2  _S838 = (fcptEnvironmentCdfSize());
    uint2  _S839 = make_uint2 (1U, 0U);
    uint2  _S840 = _S838 - _S839;
    float2  _S841 = drawPair(init_random_state_0, 6U);
    float2  _S842 = drawPair(init_random_state_0, 7U);
    uint _S843 = _S840.x;
    uint _S844 = searchCDF_0(make_uint2 (_S843, 0U), make_uint2 (0U, 1U), _S840.y, _S841.x);
    uint _S845 = searchCDF_0(make_uint2 (0U, _S844), _S839, _S843, _S841.y);
    float2  _S846 = make_float2 ((float)_S840.x, (float)_S840.y);
    float2  _S847 = (make_float2 (float(_S845), float(_S844)) + _S842) / _S846 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S848 = _S847.y;
    float _S849 = (F32_sin((_S848)));
    float _S850 = _S847.x;
    float3  _S851 = skyFrame_0(make_float3 (_S849 * (F32_cos((_S850))), (F32_cos((_S848))), _S849 * (F32_sin((_S850)))));
    float _S852 = environmentPdf_0(_S851);
    bool _S853 = !(_S852 > 0.0f);
    if(_S853)
    {
        float3  _S854 = make_float3 (0.0f);
        return SkySample_x24init_0(_S851, _S854, _S854, init_random_state_0);
    }
    BSDFMaterial _S855 = pathMaterial(surface_2->material, wavelength_3);
    BSDFMaterial _S856 = _S855;
    FixedArray<float3 , 6>  terms_2;
    FixedArray<float, 6>  pdfs_3;
    float3  _S857 = skyLobes_0(ray_0->unit_direction, _S851, surface_2, &_S856, eta_2, is_inside_3, facets_2, _S852, &terms_2, &pdfs_3);
    float3  _S858 = make_float3 (0.0f);
    bool _S859 = all_1(_S857 == _S858);
    if(_S859)
    {
        return SkySample_x24init_0(_S851, _S858, _S858, init_random_state_0);
    }
    bool _S860 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S860)
    {
        uint _S861 = context_2->depth + 1U;
        FixedArray<float3 , 6>  _S862 = terms_2;
        FixedArray<float, 6>  _S863 = pdfs_3;
        float3  _S864 = skyColor_0(_S851, &_S862, &_S863, _S861);
        seen_0 = _S864;
    }
    else
    {
        seen_0 = _S857;
    }
    float3  _S865 = skyRadiance_0(ray_0->origin, surface_2, is_inside_3, _S851, context_2, init_random_state_0);
    return SkySample_x24init_0(_S851, _S865, seen_0 * _S865, init_random_state_0);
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
    SampleBSDF _S866 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_5), (light_1->dir)));
    float3  _S867 = _S866.throughput * make_float3 (_S866.pdf);
    float _S868 = light_1->density;
    float _S869 = 1.0f + _S866.pdf * _S866.pdf / (light_1->density * light_1->density);
    bool _S870;
    if(competing_0)
    {
        _S870 = _S868 > 0.0f;
    }
    else
    {
        _S870 = false;
    }
    float _S871 = _slang_select(_S870, _S869,1.0f);
    return _S867 / make_float3 (_S871) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S872 = noiseTexel_0(address_2, variable_2);
    bool _S873 = (variable_2 & 2147483648U) != 0U;
    bool _S874 = _S872 == 4294967295U;
    if(_S874)
    {
        uint _S875 = stream(address_2, variable_2 & 2147483647U);
        Random _S876 = pcg(_S875);
        if(_S873)
        {
            Random _S877 = pcg(_S876.state);
            return Random_x24init_0(address_2, _S877.value);
        }
        return Random_x24init_0(address_2, _S876.value);
    }
    uint _S878 = _slang_select(_S873, 16U,0U);
    float _S879 = noiseValue_0(_S872 >> _S878);
    return Random_x24init_0(address_2, _S879);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_9, float3  radiance_1, float density_0, uint random_state_3)
{
    TreeSample _S880;
    (&_S880)->dir = dir_9;
    (&_S880)->radiance = radiance_1;
    (&_S880)->density = density_0;
    (&_S880)->random_state = random_state_3;
    return _S880;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_13, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S881 = importance(first_1, p_13, normal_4);
    float _S882 = importance(second_1, p_13, normal_4);
    float2  _S883 = make_float2 (_S881, _S882);
    bool _S884 = _S881 == 0.0f;
    bool _S885;
    if(_S884)
    {
        _S885 = _S882 == 0.0f;
    }
    else
    {
        _S885 = false;
    }
    if(_S885)
    {
        return 2U;
    }
    float _S886 = _S881 + _S882;
    bool _S887 = _S882 > 0.0f;
    if(_S887)
    {
        _S885 = (*pick_0 * _S886) >= _S881;
    }
    else
    {
        _S885 = false;
    }
    uint _S888 = uint(_S885);
    float _S889 = (F32_min(((*pick_0 * _S886 - float(_S888) * _S881) / _slang_vector_get_element(_S883, _S888)), (0.99999994039535522f)));
    *pick_0 = _S889;
    float _S890 = *probability_3 * (_slang_vector_get_element(_S883, _S888) / _S886);
    *probability_3 = _S890;
    return _S888;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S891 = center_1 - p_14;
    float _S892 = radius_1 * radius_1 / dot_0(_S891, _S891);
    float _S893 = u1_0 * _S892 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S892), (0.0f)))))));
    float _S894 = 2.0f * u1_0;
    bool _S895 = _S892 >= 1.0f;
    float _S896 = _slang_select(_S895, _S894,_S893);
    float _S897 = (F32_sqrt(((F32_max((_S896 * (2.0f - _S896)), (0.0f))))));
    float _S898 = 6.28318548202514648f * u2_0;
    float3  _S899 = make_float3 (_S897 * (F32_cos((_S898))), 1.0f - _S896, _S897 * (F32_sin((_S898))));
    float3  _S900 = ((((_S891)) * make_float3(rnorm3df(((_S891)).x, ((_S891)).y, ((_S891)).z))));
    float3  _S901 = tangentToWorld(_S899, _S900);
    return _S901;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S902 = center_2 - ray_1->origin;
    float3  _S903 = ray_1->unit_direction;
    float _S904 = dot_0(_S902, ray_1->unit_direction);
    float3  _S905 = _S902 - make_float3 (_S904) * _S903;
    float _S906 = dot_0(_S905, _S905);
    float _S907 = radius_3 * radius_3;
    bool _S908 = _S906 > _S907;
    if(_S908)
    {
        return 4.294967296e+09f;
    }
    float _S909 = (F32_sqrt((_S907 - _S906)));
    float _S910 = _S904 - _S909;
    float _S911 = _S904 + _S909;
    bool _S912 = _S910 > 0.0000152587890625f;
    bool _S913;
    if(_S912)
    {
        _S913 = _S910 < max_len_0;
    }
    else
    {
        _S913 = false;
    }
    if(_S913)
    {
        return _S910;
    }
    bool _S914 = _S911 > 0.0000152587890625f;
    if(_S914)
    {
        _S913 = _S911 < max_len_0;
    }
    else
    {
        _S913 = false;
    }
    if(_S913)
    {
        return _S911;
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
            float sum_1 = sum_0 + _slang_vector_get_element(left_2, i_15) * _slang_vector_get_element(right_1.rows[i_15], j_1);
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
    float _S915 = sign_0(dot_0(- dir_10, n_7));
    float3  _S916 = emissive_0 * make_float3 ((F32_max((_S915), (0.0f))));
    bool _S917 = ((true));
    float3  _S918 = _slang_select(_S917, emissive_0,_S916);
    return _S918;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S919 = draw(init_random_state_1, 4U);
    float3  _S920 = make_float3 (0.0f);
    TreeSample _S921 = TreeSample_x24init_0(_S920, _S920, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S921;
    float3  _S922 = _slang_select(sided_0, _S920,smooth_n_2);
    float3  _S923 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S919.value;
    float probability_4 = 1.0f;
    uint n_8 = 0U;
    for(;;)
    {
        uint4  _S924 = (fcptLightNode((n_8)));
        if((_S924.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S925 = (fcptLightSecond((n_8)));
        uint _S926 = n_8 + 1U;
        LightNode _S927 = (fcptLightBounds((_S926)));
        LightNode _S928 = (fcptLightBounds((_S925)));
        uint _S929 = pickChild(_S927, _S928, origin_4, _S922, &pick_1, &probability_4);
        bool _S930 = _S929 > 1U;
        if(_S930)
        {
            return sample_0;
        }
        bool _S931 = _S929 == 1U;
        uint _S932 = _slang_select(_S931, _S925,_S926);
        n_8 = _S932;
    }
    bool _S933 = n_8 == 0U;
    bool _S934;
    if(_S933)
    {
        LightNode _S935 = (fcptLightBounds((0U)));
        float _S936 = importance(_S935, origin_4, _S922);
        _S934 = !(_S936 > 0.0f);
    }
    else
    {
        _S934 = false;
    }
    if(_S934)
    {
        return sample_0;
    }
    uint4  _S937 = (fcptLightNode((n_8)));
    bool _S938 = (fcptLampsUsed());
    if(_S938)
    {
        _S934 = (_S937.x) == 2U;
    }
    else
    {
        _S934 = false;
    }
    uint _S939 = _S937.w;
    bool _S940 = (fcptLampsUsed());
    uint _S941 = _slang_select(_S940, _S939,0U);
    float2  _S942 = make_float2 (0.0f);
    FKHit _S943 = Hit_x24init_0(_S942, 4294967295U, 0U, 0U, 0.0f);
    bool _S944;
    if(_S934)
    {
        _S944 = _S941 == 0U;
    }
    else
    {
        _S944 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S944)
    {
        uint _S945 = _S937.y;
        FKLight _S946 = (fcptLight((_S945)));
        if(sided_0)
        {
            float _S947 = sign_0(dot_0(geometry_n_1, _S946.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S947);
            float3  _S948 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S948;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S923;
            lift_n_0 = smooth_n_2;
        }
        bool _S949 = (_S946.variance) == 0.0f;
        if(_S949)
        {
            float3  _S950 = _S946.position - start_4;
            float3  _S951 = ((((_S950)) * make_float3(rnorm3df(((_S950)).x, ((_S950)).y, ((_S950)).z))));
            (&sample_0)->dir = _S951;
            float3  _S952 = _S946.color * make_float3 (_S946.intensity) / make_float3 (dot_0(_S950, _S950) * probability_4);
            (&sample_0)->radiance = _S952;
            shadow_1 = _S950;
            emitter_0 = _S943;
            emitter_point_0 = _S920;
        }
        else
        {
            float2  _S953 = drawPair(init_random_state_1, 5U);
            float3  _S954 = sampleSphere(_S946.position, _S946.variance, start_4, _S953.x, _S953.y);
            (&sample_0)->dir = _S954;
            float _S955 = sphereDensity(_S946.position, _S946.variance, start_4);
            float _S956 = probability_4 * _S955;
            (&sample_0)->density = _S956;
            float3  _S957 = pointLightRadiance(_S946.color, _S946.intensity, _S946.variance);
            float3  _S958 = _S957 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S958;
            FKRay _S959 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S960 = raySphere_0(_S946.position, _S946.variance, &_S959, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S960);
            FKHit _S961 = Hit_x24init_0(_S942, _S945, 0U, 1U, 0.0f);
            float3  _S962 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S961;
            emitter_point_0 = _S962;
        }
    }
    else
    {
        bool _S963 = !_S934;
        uint triangle_index_3;
        if(_S963)
        {
            uint _S964 = (fcptTriangleOffset((_S937.y)));
            uint _S965 = _S964 + _S937.z;
            triangle_index_3 = _S965;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S966 = _S941 == 3U;
        if(_S966)
        {
            _S944 = sided_0;
        }
        else
        {
            _S944 = false;
        }
        if(_S944)
        {
            FKLight _S967 = (fcptLight((_S937.y)));
            float _S968 = sign_0(dot_0(geometry_n_1, _S967.position - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S968);
            float3  _S969 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S969;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_4 = _S923;
            lift_n_0 = smooth_n_2;
        }
        Matrix<float, 3, 3>  _S970 = lightShape_0(_S937, triangle_index_3, _S941, start_4);
        float2  _S971 = drawPair(init_random_state_1, 5U);
        float _S972 = (F32_sqrt((_S971.x)));
        float _S973 = _S971.y;
        float2  _S974 = make_float2 (_S972 * (1.0f - _S973), _S972 * _S973);
        bool _S975 = _S941 == 1U;
        float2  uv_1;
        if(_S975)
        {
            float2  _S976 = make_float2 (2.0f) * _S971 - make_float2 (1.0f);
            uv_1 = _S976;
        }
        else
        {
            bool _S977 = _S941 >= 2U;
            if(_S977)
            {
                float _S978 = 6.28318548202514648f * _S973;
                float2  _S979 = make_float2 (_S972) * make_float2 ((F32_cos((_S978))), (F32_sin((_S978))));
                uv_1 = _S979;
            }
            else
            {
                uv_1 = _S974;
            }
        }
        float _S980 = 1.0f - uv_1.x - uv_1.y;
        float _S981 = 1.0f - _S972;
        bool _S982 = _S941 == 0U;
        float _S983 = _slang_select(_S982, _S981,_S980);
        float3  _S984 = mul_0(make_float3 (_S983, uv_1.x, uv_1.y), _S970);
        float3  _S985 = cross_0(_S970.rows[int(1)] - _S970.rows[int(0)], _S970.rows[int(2)] - _S970.rows[int(0)]);
        if(_S934)
        {
            _S944 = !((dot_0(_S985, _S984 - origin_4)) > 0.0f);
        }
        else
        {
            _S944 = false;
        }
        if(_S944)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S986 = sign_0(dot_0(geometry_n_1, _S984 - origin_4));
            float3  _S987 = smooth_n_2 * make_float3 (_S986);
            float3  _S988 = _slang_select(_S966, lift_n_0,_S987);
            float3  _S989 = origin_4 + make_float3 (geometry_offset_1) * _S988;
            start_4 = _S989;
            lift_n_0 = _S988;
        }
        else
        {
            bool _S990 = !((dot_0(smooth_n_2, _S984 - origin_4)) > 0.0f);
            if(_S990)
            {
                return sample_0;
            }
        }
        FKHit _S991 = Hit_x24init_0(uv_1, _S937.y, triangle_index_3, uint(_S934), 0.0f);
        float3  _S992 = _S984 - start_4;
        float3  _S993 = ((((_S992)) * make_float3(rnorm3df(((_S992)).x, ((_S992)).y, ((_S992)).z))));
        (&sample_0)->dir = _S993;
        float _S994 = probability_4;
        float _S995 = _slang_select(_S975, 8.0f,1.0f);
        bool _S996 = _S941 >= 2U;
        float _S997 = _slang_select(_S996, 6.28318548202514648f,_S995);
        float _S998 = solidAngle(_S994, _S985 * make_float3 (_S997), _S992);
        (&sample_0)->density = _S998;
        shadow_1 = _S992;
        emitter_0 = _S991;
        emitter_point_0 = _S984;
    }
    FKHit _S999 = emitter_0;
    float3  _S1000 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S999);
    bool _S1001 = (emitter_0.instance_index) != 4294967295U;
    if(_S1001)
    {
        bool _S1002 = (fcptShadowFirst());
        bool _S1003 = !_S1002;
        if(_S1003)
        {
            _S934 = true;
        }
        else
        {
            _S934 = !all_1(_S1000 == _S920);
        }
    }
    else
    {
        _S934 = false;
    }
    if(_S934)
    {
        FKSurface _S1004 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1004.random_state;
        float3  _S1005 = emitted_0(_S1004.material.emissive, (&sample_0)->dir, _S1004.smooth_n);
        float3  _S1006 = _slang_select(_S1004.skip, _S920,_S1005);
        float3  _S1007 = _S1006 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1007;
    }
    float3  _S1008 = (&sample_0)->radiance * _S1000;
    bool _S1009 = all_1(_S1000 == _S920);
    float3  _S1010 = _slang_select(_S1009, _S920,_S1008);
    (&sample_0)->radiance = _S1010;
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
    float _S1011 = 1.0f / (1.0f + b_2 / a_6 * (b_2 / a_6));
    bool _S1012 = b_2 > 0.0f;
    float _S1013 = _slang_select(_S1012, _S1011,1.0f);
    return _S1013;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S1014 = vertex_0->none;
    if(_S1014)
    {
        return 1.0f;
    }
    uint _S1015 = (fcptLightSlot((*hit_1)));
    float _S1016 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1015, light_point_1);
    float _S1017 = powerHeuristic(vertex_0->pdf, _S1016);
    return _S1017;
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
    bool _S1018 = wavelength_4 > 0.0f;
    if(_S1018)
    {
        float _S1019 = upsample(f_4, wavelength_4);
        return weight_0 * make_float3 (_S1019);
    }
    return f_4;
}

static __device__ uint extractBits_0(uint e_1, uint offset_0, uint count_1)
{
    return (e_1 >> offset_0) & ((1U << count_1) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_3)
{
    float3  _S1020 = a_7 / b_3;
    float3  _S1021 = make_float3 (0.0f);
    bool3  _S1022 = b_3 == _S1021;
    float3  _S1023 = _slang_select(_S1022, _S1021,_S1020);
    return _S1023;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S1024 = (1U << count_2) - 1U;
    return (e_2 & (~(_S1024 << offset_1))) | ((newbits_0 & _S1024) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_5)
{
    Reservoir candidate_0 = r_3;
    uint _S1025 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1026 = insertBits_0(_S1025, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1026;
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
    float _S1027 = rgb_to_greyscale(abs_0(f_6));
    return _S1027;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1028 = resamplingTarget(weight_1);
    bool _S1029 = _S1028 > 0.0f;
    bool _S1030;
    if(_S1029)
    {
        _S1030 = _S1028 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1030 = false;
    }
    bool _S1031 = !_S1030;
    if(_S1031)
    {
        return;
    }
    bool _S1032 = sel_2->sums;
    if(_S1032)
    {
        float3  _S1033 = sel_2->color + weight_1;
        sel_2->color = _S1033;
        return;
    }
    float _S1034 = sel_2->w_sum + _S1028;
    sel_2->w_sum = _S1034;
    float3  _S1035 = sel_2->color + weight_1;
    sel_2->color = _S1035;
    Random _S1036 = pcg(sel_2->random_state);
    sel_2->random_state = _S1036.state;
    bool _S1037 = (_S1036.value * sel_2->w_sum) <= _S1028;
    if(_S1037)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_1, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_5, Selection * sel_3)
{
    Shift _S1038 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1039 = !nee_vertex_0->none;
    float _S1040 = _slang_select(_S1039, sky_pdf_0,0.0f);
    float3  _S1041 = ray_2->unit_direction;
    float _S1042 = escapeWeight_0(_S1040, ray_2->unit_direction);
    uint _S1043 = prev_0->lobe;
    bool _S1044 = (fcptFlagsEscapes());
    float3  _S1045 = environment_0(_S1041, b_4, (prev_0->lobe) | _slang_select(_S1044, 8U,0U));
    float3  _S1046 = pathColor(throughput_0 * _S1045, spectral_weight_0, wavelength_5);
    if(replay_1)
    {
        bool _S1047 = b_4 == stop_0;
        bool _S1048;
        if(_S1047)
        {
            _S1048 = rc_0 == 3U;
        }
        else
        {
            _S1048 = false;
        }
        if(_S1048)
        {
            return Shift_x24init_0(_S1046 * make_float3 (_S1042) / make_float3 (r_4->jac), density_1 / r_4->jac);
        }
        bool _S1049 = rc_0 == 0U;
        if(_S1049)
        {
            _S1048 = end_type_1 == 3U;
        }
        else
        {
            _S1048 = false;
        }
        if(_S1048)
        {
            _S1048 = b_4 == end_1;
        }
        else
        {
            _S1048 = false;
        }
        if(_S1048)
        {
            _S1048 = !prev_0->rough;
        }
        else
        {
            _S1048 = false;
        }
        if(_S1048)
        {
            return Shift_x24init_0(_S1046 * make_float3 (_S1042), 1.0f);
        }
        return _S1038;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1050 = chain_0->path;
    uint _S1051 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1052 = _S1051 == 1U;
    if(_S1052)
    {
        uint _S1053 = extractBits_0(_S1050, 5U, 5U);
        bool _S1054 = _S1053 == b_4;
        float _S1055 = _slang_select(_S1054, 1.0f,_S1042);
        float3  _S1056 = safeDivide(_S1046 * make_float3 (_S1055), chain_throughput_0);
        (&candidate_2)->radiance = _S1056;
    }
    else
    {
        bool _S1057 = prev_0->rough;
        if(_S1057)
        {
            uint _S1058 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1059 = insertBits_0(_S1058, 3U, 10U, 2U);
            uint _S1060 = insertBits_0(_S1059, _S1043, 15U, 3U);
            bool _S1061 = prev_0->inside;
            uint _S1062 = _slang_select(_S1061, 1U,0U);
            uint _S1063 = insertBits_0(_S1060, _S1062, 22U, 1U);
            (&candidate_2)->path = _S1063;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1041;
        }
    }
    float3  _S1064 = _S1046 * make_float3 (_S1042);
    Reservoir _S1065 = withEnd(candidate_2, 3U, b_4, _S1064);
    offer(sel_3, _S1065, _S1064 * make_float3 (scale_3) / make_float3 (density_1));
    return _S1038;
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

__device__ void offerShifted(Selection * sel_4, Reservoir r_5, Shift shifted_0, float mis_0)
{
    Reservoir candidate_3 = r_5;
    float3  _S1066 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1066;
    float _S1067 = r_5.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1067;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_2)
{
    Reservoir r_6 = sel_5.r;
    float _S1068 = resamplingTarget((&r_6)->f);
    float _S1069 = sel_5.w_sum / _S1068;
    bool _S1070 = _S1068 > 0.0f;
    float _S1071 = _slang_select(_S1070, _S1069,0.0f);
    (&r_6)->w = _S1071;
    (&r_6)->c = c_2;
    return r_6;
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
    uint2  _S1072 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1073 = make_int2 ((int)_S1072.x, (int)_S1072.y);
    float3  _S1074 = make_float3 (0.0f);
    float2  _S1075 = make_float2 (0.0f);
    FKHit _S1076 = Hit_x24init_0(_S1075, 0U, 0U, 0U, 0.0f);
    Domain _S1077 = Domain_x24init_0(_S1074, _S1074, &_S1076, 0.0f, 0.0f, _S1075);
    Domain dom_5 = _S1077;
    bool _S1078 = (fcptCurrentDomain((_S1073), (&dom_5)));
    bool _S1079 = !_S1078;
    if(_S1079)
    {
        Reservoir _S1080 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1073), (_S1080), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1081 = (fcptLoadReservoirTemporal((_S1073)));
    FixedArray<int2 , 3>  partners_0;
    FixedArray<float, 3>  c_n_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_3 = 0.0f;
    float c_sum_0 = _S1081.c;
    for(;;)
    {
        uint _S1082 = (fcptRestirNeighbours());
        if(t_7 < _S1082)
        {
        }
        else
        {
            break;
        }
        int2  _S1083 = partner_0(_S1073, t_7);
        partners_0[t_7] = _S1083;
        Domain neighbor_0 = _S1077;
        bool _S1084 = (fcptCurrentDomain((_S1083), (&neighbor_0)));
        if(_S1084)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_4 = count_3 + 1.0f;
            uint4  _S1085 = (fcptReservoirTemporal((_S1083), (0U)));
            float _S1086 = (U32_asfloat((_S1085.w)));
            c_n_0[t_7] = _S1086;
            float c_sum_1 = c_sum_0 + c_n_0[t_7];
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1087 = _S1081.c / (F32_max((count_3), (1.0f)));
    float _S1088 = resamplingTarget(_S1081.f);
    bool _S1089 = count_3 == 0.0f;
    float _S1090 = _slang_select(_S1089, 1.0f,0.0f);
    Selection _S1091 = (Selection{});
    Selection sel_6 = _S1091;
    uint _S1092 = (fcptFrame());
    uint _S1093 = hash(_S1092);
    uint _S1094 = global_invocation_id_0.x;
    uint2  _S1095 = (fcptRenderSize());
    uint _S1096 = stream(_S1093, _S1094 + _S1095.x * global_invocation_id_0.y);
    uint _S1097 = stream(_S1096, 195U);
    (&sel_6)->random_state = _S1097;
    t_7 = 0U;
    float canonical_mis_0 = _S1090;
    for(;;)
    {
        uint _S1098 = (fcptRestirNeighbours());
        if(t_7 < _S1098)
        {
        }
        else
        {
            break;
        }
        int2  _S1099 = partners_0[t_7];
        bool _S1100 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1100)
        {
            float _S1101 = (c_n_0[t_7] + _S1087) / c_sum_0;
            bool _S1102 = _S1088 > 0.0f;
            float canonical_mis_1;
            if(_S1102)
            {
                uint4  _S1103 = (fcptShiftData((_S1073), (t_7)));
                float4  _S1104 = asfloat_0(_S1103);
                float _S1105 = _S1101 * _S1087 * _S1088;
                float _S1106 = _S1087 * _S1088;
                float _S1107 = resamplingTarget(float3 {_S1104.x, _S1104.y, _S1104.z});
                float canonical_mis_2 = canonical_mis_0 + _S1105 / (_S1106 + c_n_0[t_7] * _S1107);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            uint4  _S1108 = (fcptShiftData((_S1099), (t_7)));
            float4  _S1109 = asfloat_0(_S1108);
            float3  _S1110 = float3 {_S1109.x, _S1109.y, _S1109.z};
            bool _S1111 = any_1(_S1110 != _S1074);
            bool _S1112;
            if(_S1111)
            {
                _S1112 = (c_n_0[t_7]) > 0.0f;
            }
            else
            {
                _S1112 = false;
            }
            if(_S1112)
            {
                Reservoir _S1113 = (fcptLoadReservoirTemporal((_S1099)));
                float _S1114 = resamplingTarget(_S1113.f);
                Shift _S1115 = Shift_x24init_0(_S1110, _S1109.w);
                float _S1116 = _S1101 * c_n_0[t_7] * _S1114;
                float _S1117 = c_n_0[t_7] * _S1114;
                float _S1118 = resamplingTarget(_S1110);
                offerShifted(&sel_6, _S1113, _S1115, _S1116 / (_S1117 + _S1087 * _S1118));
            }
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1081, Shift_x24init_0(_S1081.f, 1.0f), canonical_mis_0);
    Reservoir _S1119 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1073), (_S1119), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1073), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1073), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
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
    uint _S1120 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1121 = _S1120 != 4294967295U;
    if(_S1121)
    {
        uint2  _S1122 = make_uint2 (_S1120, _S1120 >> 14U) & make_uint2 (16383U);
        int2  _S1123 = make_int2 ((int)_S1122.x, (int)_S1122.y);
        ShiftJob _S1124 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1124;
        Shift _S1125 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1126 = _S1120 >> 28U;
        bool _S1127 = spatialJob_0(_S1123, _S1126, &shift_job_0, true);
        Shift shifted_1;
        if(_S1127)
        {
            Domain _S1128 = (&shift_job_0)->dom;
            Reservoir _S1129 = (&shift_job_0)->r;
            Shift _S1130 = passShift_0(&_S1128, &_S1129);
            shifted_1 = _S1130;
        }
        else
        {
            shifted_1 = _S1125;
        }
        fcptStoreShiftData((_S1123), (_S1126), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1131 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1132 = _S1131 != 4294967295U;
    if(_S1132)
    {
        uint2  _S1133 = make_uint2 (_S1131, _S1131 >> 14U) & make_uint2 (16383U);
        int2  _S1134 = make_int2 ((int)_S1133.x, (int)_S1133.y);
        int2  _S1135 = storedNeighbor_0(_S1134);
        uint _S1136 = _S1131 >> 28U;
        Shift _S1137 = temporalShiftAt_0(_S1134, _S1135, _S1136);
        fcptStoreTemporalShift((_S1134), (_S1136), (make_uint4 (asuint_1(_S1137.f).x, asuint_1(_S1137.f).y, asuint_1(_S1137.f).z, (F32_asuint((_S1137.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_8, float b_5, float t_10)
{
    return a_8 + (b_5 - a_8) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1138 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1139 = make_int2 ((int)_S1138.x, (int)_S1138.y);
    float3  _S1140 = make_float3 (0.0f);
    float2  _S1141 = make_float2 (0.0f);
    FKHit _S1142 = Hit_x24init_0(_S1141, 0U, 0U, 0U, 0.0f);
    Domain _S1143 = Domain_x24init_0(_S1140, _S1140, &_S1142, 0.0f, 0.0f, _S1141);
    Domain dom_6 = _S1143;
    bool _S1144 = (fcptCurrentDomain((_S1139), (&dom_6)));
    bool _S1145 = !_S1144;
    if(_S1145)
    {
        Reservoir _S1146 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1139), (_S1146), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1147 = (fcptLoadReservoirInitial((_S1139)));
    bool _S1148 = (fcptTemporalQueued());
    bool _S1149 = (fcptSceneUnchanged());
    bool _S1150;
    if(_S1149)
    {
        _S1150 = true;
    }
    else
    {
        _S1150 = !_S1148;
    }
    int2  q_3;
    if(_S1150)
    {
        int2  _S1151 = sampleNeighbor_0(_S1139, _S1147.seed);
        q_3 = _S1151;
    }
    else
    {
        int2  _S1152 = storedNeighbor_0(_S1139);
        q_3 = _S1152;
    }
    bool _S1153 = (q_3.x) >= int(0);
    Reservoir r_7;
    if(_S1153)
    {
        Reservoir _S1154 = (fcptLoadReservoirPrevious((q_3)));
        float _S1155 = (F32_min((_S1154.c), (20.0f)));
        uint _S1156 = (fcptRestirDecorrelation());
        bool _S1157 = _S1156 == 1U;
        float c_t_0;
        if(_S1157)
        {
            uint4  _S1158 = (fcptDuplication((q_3)));
            float _S1159 = (U32_asfloat((_S1158.x)));
            float _S1160 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1159), (0.10000000149011612f))));
            float _S1161 = (F32_min((_S1154.c), (_S1160)));
            c_t_0 = _S1161;
        }
        else
        {
            c_t_0 = _S1155;
        }
        bool _S1162 = (fcptSceneUnchanged());
        float4  _S1163 = make_float4 (_S1154.f.x, _S1154.f.y, _S1154.f.z, 1.0f);
        bool _S1164 = !_S1162;
        if(_S1164)
        {
            _S1150 = _S1148;
        }
        else
        {
            _S1150 = false;
        }
        float4  to_current_0;
        if(_S1150)
        {
            uint4  _S1165 = (fcptTemporalShift((_S1139), (0U)));
            float4  _S1166 = asfloat_0(_S1165);
            to_current_0 = _S1166;
        }
        else
        {
            if(_S1164)
            {
                _S1150 = !_S1148;
            }
            else
            {
                _S1150 = false;
            }
            if(_S1150)
            {
                Shift _S1167 = temporalShiftAt_0(_S1139, q_3, 0U);
                float4  _S1168 = make_float4 (_S1167.f.x, _S1167.f.y, _S1167.f.z, _S1167.jac);
                to_current_0 = _S1168;
            }
            else
            {
                to_current_0 = _S1163;
            }
        }
        Domain own_1 = _S1143;
        if(_S1162)
        {
            _S1150 = true;
        }
        else
        {
            bool _S1169 = (fcptPreviousScenes());
            bool _S1170 = !_S1169;
            if(_S1170)
            {
                _S1150 = (_S1147.w) > 0.0f;
            }
            else
            {
                _S1150 = false;
            }
            if(_S1150)
            {
                bool _S1171 = (fcptStoredDomainInitial((_S1139), (_S1147.seed), (&own_1)));
                _S1150 = _S1171;
            }
            else
            {
                _S1150 = false;
            }
            if(_S1150)
            {
                Domain _S1172 = (fcptPreviousDomain((q_3), (_S1147.seed)));
                Domain _S1173 = _S1172;
                Domain _S1174 = own_1;
                bool _S1175 = sameDomain_0(&_S1173, &_S1174);
                _S1150 = _S1175;
            }
            else
            {
                _S1150 = false;
            }
        }
        float4  _S1176 = make_float4 (_S1147.f.x, _S1147.f.y, _S1147.f.z, 1.0f);
        bool _S1177 = !_S1150;
        if(_S1177)
        {
            _S1150 = _S1148;
        }
        else
        {
            _S1150 = false;
        }
        float4  to_previous_0;
        if(_S1150)
        {
            uint4  _S1178 = (fcptTemporalShift((_S1139), (1U)));
            float4  _S1179 = asfloat_0(_S1178);
            to_previous_0 = _S1179;
        }
        else
        {
            if(_S1177)
            {
                _S1150 = !_S1148;
            }
            else
            {
                _S1150 = false;
            }
            if(_S1150)
            {
                Shift _S1180 = temporalShiftAt_0(_S1139, q_3, 1U);
                float4  _S1181 = make_float4 (_S1180.f.x, _S1180.f.y, _S1180.f.z, _S1180.jac);
                to_previous_0 = _S1181;
            }
            else
            {
                to_previous_0 = _S1176;
            }
        }
        float _S1182 = resamplingTarget(_S1147.f);
        float _S1183 = resamplingTarget(_S1154.f);
        Selection _S1184 = (Selection{});
        Selection sel_7 = _S1184;
        uint _S1185 = (fcptFrame());
        uint _S1186 = hash(_S1185);
        uint _S1187 = global_invocation_id_1.x;
        uint2  _S1188 = (fcptRenderSize());
        uint _S1189 = stream(_S1186, _S1187 + _S1188.x * global_invocation_id_1.y);
        uint _S1190 = stream(_S1189, 194U);
        (&sel_7)->random_state = _S1190;
        float _S1191 = _S1147.c * _S1182;
        float4  _S1192 = to_previous_0;
        float _S1193 = resamplingTarget(float3 {_S1192.x, _S1192.y, _S1192.z});
        float _S1194 = _S1191 / (_S1191 + c_t_0 * _S1193);
        float _S1195 = c_t_0 * _S1183;
        float4  _S1196 = to_current_0;
        float3  _S1197 = float3 {_S1196.x, _S1196.y, _S1196.z};
        float _S1198 = resamplingTarget(_S1197);
        float _S1199 = _S1195 / (_S1195 + _S1147.c * _S1198);
        float2  _S1200 = make_float2 (_S1194, _S1199);
        offerShifted(&sel_7, _S1147, Shift_x24init_0(_S1147.f, 1.0f), _S1194);
        offerShifted(&sel_7, _S1154, Shift_x24init_0(_S1197, to_current_0.w), _S1199);
        Reservoir _S1201 = finalize(sel_7, _S1147.c + c_t_0);
        r_7 = _S1201;
    }
    else
    {
        r_7 = _S1147;
    }
    fcptStoreReservoirTemporal((_S1139), (r_7), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_15, uint k_1)
{
    uint _S1202 = ((p_15.x) >> 11U) | (((p_15.y) >> 11U) << 4U);
    uint _S1203 = 8192U + (k_1 >> 10U) + (_S1202 << 20U);
    uint _S1204 = (fkBlueNoiseSize());
    uint2  _S1205 = noiseOffset(_S1203, _S1204);
    uint2  _S1206 = (p_15 + _S1205) & make_uint2 (2047U);
    return ((_S1206.x) | ((_S1206.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_9)
{
    uint _S1207 = stream(pixel_0, 512U);
    return (_S1207 + n_9 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1208 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1209 = make_int2 ((int)_S1208.x, (int)_S1208.y);
    float3  _S1210 = make_float3 (0.0f);
    float2  _S1211 = make_float2 (0.0f);
    FKHit _S1212 = Hit_x24init_0(_S1211, 0U, 0U, 0U, 0.0f);
    Domain _S1213 = Domain_x24init_0(_S1210, _S1210, &_S1212, 0.0f, 0.0f, _S1211);
    Domain dom_7 = _S1213;
    bool _S1214 = (fcptCurrentDomain((_S1209), (&dom_7)));
    bool _S1215 = !_S1214;
    if(_S1215)
    {
        Reservoir _S1216 = (Reservoir{});
        fcptStoreReservoirInitial((_S1209), (_S1216), ((&dom_7)->hit));
        return;
    }
    uint _S1217 = global_invocation_id_2.x;
    uint2  _S1218 = (fcptRenderSize());
    uint _S1219 = _S1217 + _S1218.x * global_invocation_id_2.y;
    uint _S1220 = (fcptFrame());
    uint _S1221 = hash(_S1220);
    uint _S1222 = stream(_S1221, _S1219);
    Selection _S1223 = (Selection{});
    Selection initial_0 = _S1223;
    uint _S1224 = stream(_S1222, 193U);
    (&initial_0)->random_state = _S1224;
    bool _S1225 = (fcptRestirUsed());
    bool _S1226 = !_S1225;
    (&initial_0)->sums = _S1226;
    uint _S1227 = stream(_S1222, 0U);
    (&(&initial_0)->r)->seed = _S1227;
    FKHit _S1228 = (&dom_7)->hit;
    uint _S1229 = (fcptSamples());
    float _S1230 = 1.0f / float(_S1229);
    FKHit hit_2 = _S1228;
    uint i_20 = 0U;
    float3  seen_1 = _S1210;
    for(;;)
    {
        uint _S1231 = (fcptSamples());
        if(i_20 < _S1231)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1232 = (Reservoir{});
        Reservoir r_8 = _S1232;
        uint _S1233 = (fcptFrame());
        uint _S1234 = (fcptSamples());
        uint _S1235 = _S1233 * _S1234 + i_20;
        uint _S1236 = noiseOrigin(_S1208, _S1235);
        (&r_8)->seed = _S1236;
        uint _S1237 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1238 = wavelengthStratum(_S1219, _S1235);
        uint _S1239 = insertBits_0(_S1237, _S1238, 25U, 7U);
        (&r_8)->path = _S1239;
        Domain path_0 = dom_7;
        bool _S1240 = seedDomain_0(_S1209, (&r_8)->seed, &path_0);
        bool _S1241 = !_S1240;
        if(_S1241)
        {
            float3  _S1242 = (fcptMissed((_S1209), (path_0), (_S1230)));
            float3  seen_2 = seen_1 + _S1242;
            seen_1 = seen_2;
            uint i_21 = i_20 + 1U;
            i_20 = i_21;
            continue;
        }
        Domain _S1243 = path_0;
        Reservoir _S1244 = r_8;
        Shift _S1245 = passWalk_0(&_S1243, &_S1244, false, _S1230, &initial_0);
        bool _S1246 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
        FKHit hit_3;
        if(_S1246)
        {
            FKHit _S1247 = (&path_0)->hit;
            hit_3 = _S1247;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_21 = i_20 + 1U;
        i_20 = i_21;
    }
    uint _S1248 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1248));
    float3  _S1249 = seen_3 + (&initial_0)->color;
    bool _S1250 = (&initial_0)->sums;
    float3  _S1251 = _slang_select(_S1250, _S1249,seen_3);
    fcptAddColor((_S1209), (make_float4 (_S1251.x, _S1251.y, _S1251.z, 1.0f)));
    Reservoir _S1252 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1209), (_S1252), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_2, float3  origin_5, float3  smooth_n_3, float3  start_5)
{
    NEEVertex _S1253;
    (&_S1253)->none = none_0;
    (&_S1253)->pdf = pdf_2;
    (&_S1253)->origin = origin_5;
    (&_S1253)->smooth_n = smooth_n_3;
    (&_S1253)->start = start_5;
    return _S1253;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_3, float cos_0, bool inside_0)
{
    Vertex _S1254;
    (&_S1254)->rough = rough_0;
    (&_S1254)->lobe = lobe_1;
    (&_S1254)->pdf = pdf_3;
    (&_S1254)->cos = cos_0;
    (&_S1254)->inside = inside_0;
    return _S1254;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1255 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1256 = 64U + bounce_0 * 17U;
    uint _S1257 = (fkBlueNoiseSize());
    uint2  _S1258 = noiseOffset(_S1256, _S1257);
    uint2  _S1259 = (_S1255 + _S1258) & make_uint2 (2047U);
    return ((_S1259.x) | ((_S1259.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1260 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1261 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1262 = _S1261 / make_float3 (_S1260.x + _S1260.y + _S1260.z);
    float3  _S1263 = scatter_0 * _S1261 / make_float3 (dot_0(scatter_0, _S1260));
    float3  _S1264 = _slang_select(scatters_0, _S1263,_S1262);
    return _S1264;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1265 = b_6 > 0U;
    uint _S1266 = _slang_select(_S1265, prev_lobe_0,3U);
    return _S1266;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_2, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1267;
    (&_S1267)->extinction_behind = extinction_behind_0;
    (&_S1267)->extinction_front = extinction_front_0;
    (&_S1267)->fillings = fillings_0;
    (&_S1267)->side = side_1;
    (&_S1267)->depth = depth_2;
    (&_S1267)->lobe = lobe_2;
    (&_S1267)->surface = surface_4;
    (&_S1267)->length = length_2;
    (&_S1267)->width = width_1;
    (&_S1267)->own = *own_2;
    (&_S1267)->fiber = fiber_0;
    return _S1267;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1268 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1268)
    {
        return 0.07957746833562851f;
    }
    float _S1269 = g_0 * g_0;
    float _S1270 = 1.0f + _S1269 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1269) * 0.25f * 0.31830987334251404f / (_S1270 * (F32_sqrt((_S1270))));
}

__device__ float survivalProbability(float3  throughput_1, float density_2)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_2), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_4)
{
    float2  _S1271 = drawPair(random_state_4, 11U);
    float _S1272 = 1.0f - 2.0f * _S1271.x;
    float _S1273 = (F32_sqrt(((F32_max((1.0f - _S1272 * _S1272), (0.0f))))));
    float _S1274 = 6.28318548202514648f * _S1271.y;
    return make_float3 (_S1273 * (F32_cos((_S1274))), _S1273 * (F32_sin((_S1274))), _S1272);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_5, float * pdf_4)
{
    bool _S1275 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1275)
    {
        *pdf_4 = 0.07957746833562851f;
        float3  _S1276 = isotropic_0(random_state_5);
        return _S1276;
    }
    float2  _S1277 = drawPair(random_state_5, 11U);
    float _S1278 = g_1 * g_1;
    float _S1279 = 2.0f * g_1;
    float _S1280 = (1.0f - _S1278) / (1.0f - g_1 + _S1279 * _S1277.x);
    float _S1281 = clamp_0((1.0f + _S1278 - _S1280 * _S1280) / _S1279, -1.0f, 1.0f);
    float _S1282 = (F32_sqrt(((F32_max((1.0f - _S1281 * _S1281), (0.0f))))));
    float _S1283 = 6.28318548202514648f * _S1277.y;
    float _S1284 = phaseHG_0(g_1, _S1281);
    *pdf_4 = _S1284;
    float3  _S1285 = tangentToWorld(make_float3 (_S1282 * (F32_cos((_S1283))), _S1281, _S1282 * (F32_sin((_S1283)))), dir_11);
    float3  _S1286 = ((((_S1285)) * make_float3(rnorm3df(((_S1285)).x, ((_S1285)).y, ((_S1285)).z))));
    return _S1286;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1287;
    (&_S1287)->albedo = albedo_1;
    (&_S1287)->emissive = emissive_1;
    (&_S1287)->roughness = roughness_0;
    (&_S1287)->metallic = metallic_0;
    (&_S1287)->transmission = transmission_0;
    (&_S1287)->ior = ior_1;
    (&_S1287)->absorption = absorption_0;
    (&_S1287)->specular_tint = specular_tint_0;
    (&_S1287)->specular_level = specular_level_0;
    (&_S1287)->translucent = translucent_0;
    (&_S1287)->sheen = sheen_2;
    (&_S1287)->sheen_roughness = sheen_roughness_0;
    (&_S1287)->anisotropy = anisotropy_0;
    (&_S1287)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1287)->tangent = tangent_1;
    (&_S1287)->velvet = velvet_0;
    (&_S1287)->toon = toon_2;
    (&_S1287)->dispersion = dispersion_0;
    (&_S1287)->coat = coat_3;
    (&_S1287)->coat_roughness = coat_roughness_0;
    (&_S1287)->coat_ior = coat_ior_0;
    (&_S1287)->coat_tint = coat_tint_0;
    (&_S1287)->coat_normal = coat_normal_0;
    return _S1287;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1288;
    (&_S1288)->scatter = scatter_1;
    (&_S1288)->extinction = extinction_1;
    (&_S1288)->g = g_2;
    return _S1288;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_15, bool skip_0, uint random_state_6, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1289;
    (&_S1289)->smooth_n = smooth_n_4;
    (&_S1289)->geometry_n = geometry_n_2;
    (&_S1289)->geometry_offset = geometry_offset_2;
    (&_S1289)->material = *material_15;
    (&_S1289)->skip = skip_0;
    (&_S1289)->random_state = random_state_6;
    (&_S1289)->coverage = coverage_0;
    (&_S1289)->encloses = encloses_0;
    (&_S1289)->volume = *volume_0;
    (&_S1289)->fills = fills_0;
    (&_S1289)->hair = hair_0;
    (&_S1289)->closure_offset = closure_offset_0;
    (&_S1289)->closure_count = closure_count_0;
    return _S1289;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1290 = surface_5->coverage;
    bool _S1291 = u_1 < _S1290;
    if(_S1291)
    {
        return *surface_5;
    }
    float3  _S1292 = make_float3 (0.0f);
    float3  _S1293 = make_float3 (1.0f);
    BSDFMaterial _S1294 = Material_x24init_0(_S1292, _S1292, 0.0f, 0.0f, 0.0f, 0.0f, _S1292, _S1293, 1.0f, _S1292, _S1292, 0.5f, 0.0f, 0.0f, _S1292, 0.0f, _S1292, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1293, _S1292);
    BSDFMaterial material_16 = _S1294;
    (&material_16)->albedo = _S1293;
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
    bool _S1295 = transmission_1 > 0.0f;
    bool _S1296;
    if(_S1295)
    {
        _S1296 = true;
    }
    else
    {
        _S1296 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1297 = _slang_select(_S1296, 1.0f,-1.0f);
    return _S1297;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_10)
{
    return (dot_0(dir_12, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_13)
{
    float3  _S1298 = surface_6->geometry_n;
    float _S1299 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_13);
    FKSurface faced_0 = *surface_6;
    float3  _S1300 = surface_6->smooth_n * make_float3 (_S1299);
    (&faced_0)->smooth_n = _S1300;
    float3  _S1301 = _S1298 * make_float3 (_S1299);
    (&faced_0)->geometry_n = _S1301;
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
    float3  _S1302 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1302));
}

__device__ bool dispersive(BSDFMaterial material_17)
{
    bool _S1303 = (material_17.dispersion) > 0.0f;
    bool _S1304;
    if(_S1303)
    {
        _S1304 = (material_17.ior) != 1.0f;
    }
    else
    {
        _S1304 = false;
    }
    return _S1304;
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
        uint _S1305 = (low_1 + high_1 + 1U) / 2U;
        bool _S1306 = (WAVELENGTH_CDF_0[_S1305]) <= u_2;
        if(_S1306)
        {
            low_1 = _S1305;
        }
        else
        {
            uint _S1307 = _S1305 - 1U;
            high_1 = _S1307;
        }
    }
    uint _S1308 = low_1;
    float _S1309 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1308]) / _S1309), _S1309 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_6)
{
    float _S1310 = clamp_0((wavelength_6 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1311 = (U32_min((uint(_S1310)), (79U)));
    uint _S1312 = 3U * _S1311;
    float3  _S1313 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1312], WAVELENGTH_WEIGHTS_0[_S1312 + 1U], WAVELENGTH_WEIGHTS_0[_S1312 + 2U]);
    float3  _S1314 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1312 + 3U], WAVELENGTH_WEIGHTS_0[_S1312 + 4U], WAVELENGTH_WEIGHTS_0[_S1312 + 5U]);
    return _S1313 + (_S1314 - _S1313) * make_float3 (_S1310 - float(_S1311));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_18)
{
    float _S1315 = rgb_to_greyscale(material_18->translucent);
    return _S1315 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_7)
{
    bool _S1316 = !(dispersion_1 > 0.0f);
    if(_S1316)
    {
        return ior_2;
    }
    float _S1317 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1317 * (1.0f / (wavelength_7 * wavelength_7) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_19, float n_dot_v_0)
{
    bool _S1318 = n_dot_v_0 < 0.0f;
    float _S1319 = _slang_select(_S1318, material_19.ior,1.0f);
    float _S1320 = _slang_select(_S1318, 1.0f,material_19.ior);
    return make_float2 (_S1319, _S1320);
}

__device__ float2  wavelengthEta(BSDFMaterial material_20, float n_dot_v_1, float wavelength_8)
{
    BSDFMaterial refractive_0 = material_20;
    bool _S1321 = wavelength_8 > 0.0f;
    if(_S1321)
    {
        float _S1322 = dispersedIor(material_20.ior, material_20.dispersion, wavelength_8);
        (&refractive_0)->ior = _S1322;
    }
    float2  _S1323 = vertexEta(refractive_0, n_dot_v_1);
    return _S1323;
}

static __device__ Facets Facets_x24init_0(float3  h_4, float3  coat_h_3)
{
    Facets _S1324;
    (&_S1324)->h = h_4;
    (&_S1324)->coat_h = coat_h_3;
    return _S1324;
}

static __device__ float unshared_0(float x_24)
{
    return x_24;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_5, float U1_0, float U2_0)
{
    float3  _S1325 = make_float3 (alpha_5 * Ve_0.x, alpha_5 * Ve_0.y, Ve_0.z);
    float3  _S1326 = ((((_S1325)) * make_float3(rnorm3df(((_S1325)).x, ((_S1325)).y, ((_S1325)).z))));
    float _S1327 = _S1326.x;
    float _S1328 = _S1326.y;
    float _S1329 = _S1327 * _S1327 + _S1328 * _S1328;
    float3  _S1330 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S1331 = make_float3 (- _S1328, _S1327, 0.0f);
    float _S1332 = (rsqrtf((_S1329)));
    float3  _S1333 = _S1331 * make_float3 (_S1332);
    bool _S1334 = _S1329 > 0.0f;
    float3  _S1335 = _slang_select(_S1334, _S1333,_S1330);
    float3  _S1336 = cross_0(_S1326, _S1335);
    float _S1337 = (F32_sqrt((U1_0)));
    float _S1338 = 6.28318548202514648f * U2_0;
    float _S1339 = _S1337 * (F32_cos((_S1338)));
    float t2_0 = _S1337 * (F32_sin((_S1338)));
    float _S1340 = 0.5f * (1.0f + _S1326.z);
    float t2_1 = (1.0f - _S1340) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S1339 * _S1339)))))) + _S1340 * t2_0;
    float3  _S1341 = make_float3 (_S1339) * _S1335 + make_float3 (t2_1) * _S1336;
    float _S1342 = unshared_0(_S1339);
    float _S1343 = unshared_0(_S1339);
    float3  _S1344 = _S1341 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S1342 * _S1343 - t2_1 * t2_1))))))) * _S1326;
    float3  _S1345 = make_float3 (alpha_5 * _S1344.x, alpha_5 * _S1344.y, (F32_max((0.0f), (_S1344.z))));
    float3  _S1346 = ((((_S1345)) * make_float3(rnorm3df(((_S1345)).x, ((_S1345)).y, ((_S1345)).z))));
    return _S1346;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_8, float3  n_i_10, float alpha_6, AnisotropicFrame frame_4, uint * random_state_7, uint first_2)
{
    float2  _S1347 = drawPair(*random_state_7, first_2);
    bool _S1348 = !((frame_4.alphas.x) > 0.0f);
    float3  tangent_2;
    float2  alphas_3;
    if(_S1348)
    {
        float3  a_9 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S1349 = (F32_abs((dot_0(n_i_10, a_9)))) > 0.9999847412109375f;
        if(_S1349)
        {
            float3  _S1350 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_2 = _S1350;
        }
        else
        {
            tangent_2 = a_9;
        }
        float3  _S1351 = cross_0(n_i_10, tangent_2);
        float3  _S1352 = ((((_S1351)) * make_float3(rnorm3df(((_S1351)).x, ((_S1351)).y, ((_S1351)).z))));
        float2  _S1353 = make_float2 (alpha_6);
        tangent_2 = _S1352;
        alphas_3 = _S1353;
    }
    else
    {
        tangent_2 = frame_4.tangent;
        alphas_3 = frame_4.alphas;
    }
    float3  _S1354 = anisotropicLocal(v_8, tangent_2, n_i_10);
    float _S1355 = alphas_3.x;
    float _S1356 = alphas_3.y;
    float3  _S1357 = sampleGGXVNDF(make_float3 (_S1355 * _S1354.x, _S1356 * _S1354.y, _S1354.z), 1.0f, _S1347.x, _S1347.y);
    float3  _S1358 = make_float3 (_S1355 * _S1357.x, _S1356 * _S1357.y, _S1357.z);
    float3  _S1359 = ((((_S1358)) * make_float3(rnorm3df(((_S1358)).x, ((_S1358)).y, ((_S1358)).z))));
    return make_float3 (_S1359.x) * tangent_2 + make_float3 (_S1359.y) * cross_0(n_i_10, tangent_2) + make_float3 (_S1359.z) * n_i_10;
}

__device__ __forceinline__ float3  coatHalf(float3  v_9, CoatFrame coat_frame_4, uint random_state_8)
{
    bool _S1360 = !((dot_0(coat_frame_4.normal, v_9)) > 0.0f);
    if(_S1360)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_8;
    float3  _S1361 = sampleHalfVector(v_9, coat_frame_4.normal, coat_frame_4.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S1361;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_6, float3  n_11, BSDFMaterial material_21, uint random_state_9)
{
    float3  _S1362 = negate_0(in_dir_6);
    float _S1363 = sign_0(dot_0(n_11, _S1362));
    float3  _S1364 = n_11 * make_float3 (_S1363);
    uint state_3 = random_state_9;
    float _S1365 = material_21.roughness;
    float _S1366 = _S1365 * _S1365;
    AnisotropicFrame _S1367 = anisotropicFrame(material_21, _S1364);
    float3  _S1368 = sampleHalfVector(_S1362, _S1364, _S1366, _S1367, &state_3, 0U);
    CoatFrame _S1369 = coatFrame(material_21, _S1364);
    float3  _S1370 = coatHalf(_S1362, _S1369, random_state_9);
    return Facets_x24init_0(_S1368, _S1370);
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_5, float eta_o_4)
{
    float _S1371 = fresnel((F32_abs((n_dot_v_2))), eta_i_5, eta_o_4);
    float3  _S1372 = mix_0(make_float3 (_S1371), material_22.albedo, material_22.metallic);
    float _S1373 = rgb_to_greyscale(_S1372);
    float _S1374 = (F32_max(((1.0f - _S1373) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1375 = _S1374 > 0.03999999910593033f;
    bool _S1376;
    if(_S1375)
    {
        _S1376 = true;
    }
    else
    {
        _S1376 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1376;
}

__device__ bool closuresNEE(uint offset_2, uint count_5, float wavelength_9, float n_dot_v_3, float eta_i_6, float eta_o_5)
{
    bool nee_0 = false;
    uint k_2 = 0U;
    for(;;)
    {
        if(k_2 < count_5)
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
            BSDFMaterial _S1377 = (fkClosureMaterial((offset_2), (k_2)));
            BSDFMaterial _S1378 = pathMaterial(_S1377, wavelength_9);
            bool _S1379 = neeDecision(_S1378, n_dot_v_3, eta_i_6, eta_o_5);
            nee_0 = _S1379;
        }
        uint k_3 = k_2 + 1U;
        k_2 = k_3;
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
    MediumSides _S1380;
    (&_S1380)->behind = *behind_1;
    (&_S1380)->front = *front_0;
    (&_S1380)->fillings = fillings_1;
    (&_S1380)->face = face_1;
    return _S1380;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1381 = surface_7->geometry_n;
    MediumSides _S1382 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1382;
    bool _S1383 = surface_7->encloses;
    if(_S1383)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1384 = (dot_0(dir_14, _S1381)) > 0.0f;
        if(_S1384)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1385 = surface_8->geometry_n;
    ShadowContext _S1386 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1387 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1387)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1388 = - _S1385;
        float3  _S1389 = _slang_select(turned_0, _S1388,_S1385);
        (&faced_1)->geometry_n = _S1389;
        FKMedium _S1390 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1391 = faced_1;
        FKMedium _S1392 = _S1390;
        MediumSides _S1393 = mediumSides_0(&_S1391, &_S1392, filling_1, dir_15, outside_1);
        ShadowContext _S1394 = ShadowContext_x24init_0(_S1393.behind.extinction, _S1393.front.extinction, _S1393.fillings, _S1385, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1395 = _S1393.fillings;
            ShadowContext _S1396 = ShadowContext_x24init_0(_S1393.front.extinction, _S1393.behind.extinction, uint2 {_S1395.y, _S1395.x}, _S1385, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1396;
        }
        else
        {
            context_4 = _S1394;
        }
    }
    else
    {
        context_4 = _S1386;
    }
    return context_4;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_7, float3  out_dir_2, float3  n_12, float eta_i_7, float eta_o_6)
{
    float3  _S1397 = negate_0(in_dir_7);
    float3  _S1398 = negate_0(make_float3 (eta_i_7) * _S1397 + make_float3 (eta_o_6) * out_dir_2);
    float3  _S1399 = ((((_S1398)) * make_float3(rnorm3df(((_S1398)).x, ((_S1398)).y, ((_S1398)).z))));
    float _S1400 = sign_0(dot_0(n_12, _S1397));
    float _S1401 = sign_0(dot_0(_S1398, n_12 * make_float3 (_S1400)));
    return _S1399 * make_float3 (_S1401);
}

__device__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_3, float3  n_13, uint offset_3, uint count_6, float wavelength_10, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_10, float * density_3)
{
    uint k_4 = 0U;
    float total_0 = 0.0f;
    for(;;)
    {
        if(k_4 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1402 = (fkClosureWeight((offset_3), (k_4)));
        float total_1 = total_0 + _S1402;
        uint k_5 = k_4 + 1U;
        k_4 = k_5;
        total_0 = total_1;
    }
    float3  _S1403 = reflectedHalf(in_dir_8, out_dir_3);
    float3  _S1404 = refractedHalf(in_dir_8, out_dir_3, n_13, eta_i_8, eta_o_7);
    float3  _S1405 = _slang_select(refracted_6, _S1404,_S1403);
    float3  _S1406 = make_float3 (0.0f);
    *density_3 = 0.0f;
    k_4 = 0U;
    float3  f_7 = _S1406;
    for(;;)
    {
        if(k_4 < count_6)
        {
        }
        else
        {
            break;
        }
        BSDFMaterial _S1407 = (fkClosureMaterial((offset_3), (k_4)));
        BSDFMaterial _S1408 = pathMaterial(_S1407, wavelength_10);
        Facets _S1409 = drawFacets(in_dir_8, n_13, _S1408, random_state_10);
        float3  _S1410 = _S1409.coat_h;
        bool _S1411 = (dot_0(_S1410, _S1410)) > 0.0f;
        float3  _S1412 = reflectedHalf(in_dir_8, out_dir_3);
        float3  _S1413 = _slang_select(_S1411, _S1412,_S1406);
        Facets _S1414 = Facets_x24init_0(_S1405, _S1413);
        FixedArray<float3 , 6>  throughputs_1;
        FixedArray<float, 6>  pdfs_4;
        BSDF(in_dir_8, out_dir_3, n_13, _S1408, eta_i_8, eta_o_7, refracted_6, _S1414, &throughputs_1, &pdfs_4);
        float _S1415 = (fkClosureWeight((offset_3), (k_4)));
        uint i_24 = 0U;
        float3  f_8 = f_7;
        for(;;)
        {
            if(i_24 < 6U)
            {
            }
            else
            {
                break;
            }
            bool _S1416 = (pdfs_4[i_24]) > 0.0f;
            if(_S1416)
            {
                float3  f_9 = f_8 + make_float3 (_S1415) * throughputs_1[i_24] * make_float3 (pdfs_4[i_24]);
                float _S1417 = *density_3 + _S1415 / total_0 * pdfs_4[i_24];
                *density_3 = _S1417;
                f_8 = f_9;
            }
            uint i_25 = i_24 + 1U;
            i_24 = i_25;
        }
        uint k_6 = k_4 + 1U;
        k_4 = k_6;
        f_7 = f_8;
    }
    return f_7;
}

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_11, float2  eta_3, bool competing_1)
{
    float3  _S1418 = light_2->dir;
    bool _S1419 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_4;
    float3  _S1420 = closuresBSDF(in_dir_9, _S1418, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_11, eta_3.x, eta_3.y, _S1419, surface_9->random_state, &density_4);
    bool _S1421;
    if(competing_1)
    {
        _S1421 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1421 = false;
    }
    float3  _S1422 = _S1420 * light_2->radiance;
    float _S1423 = light_2->density * light_2->density;
    float _S1424 = _S1423 / (_S1423 + density_4 * density_4);
    float _S1425 = _slang_select(_S1421, _S1424,1.0f);
    return _S1422 * make_float3 (_S1425);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_23, float eta_i_9, float eta_o_8, bool competing_2, Facets * facets_3)
{
    float3  _S1426 = light_3->dir;
    bool _S1427 = (dot_0(geometry_n_3, - in_dir_10) * dot_0(geometry_n_3, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_2;
    FixedArray<float, 6>  pdfs_5;
    BSDF(in_dir_10, _S1426, smooth_n_5, *material_23, eta_i_9, eta_o_8, _S1427, *facets_3, &throughputs_2, &pdfs_5);
    bool _S1428;
    if(competing_2)
    {
        _S1428 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1428 = false;
    }
    float3  _S1429 = make_float3 (0.0f);
    uint i_26 = 0U;
    float3  f_10 = _S1429;
    for(;;)
    {
        if(i_26 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1430 = (pdfs_5[i_26]) > 0.0f;
        if(_S1430)
        {
            float3  f_11;
            if(_S1428)
            {
                float _S1431 = light_3->density;
                float _S1432 = pdfs_5[i_26] / light_3->density;
                float3  f_12 = f_10 + throughputs_2[i_26] * make_float3 (pdfs_5[i_26]) / make_float3 (_S1431 * (1.0f + _S1432 * _S1432));
                f_11 = f_12;
            }
            else
            {
                float3  f_13 = f_10 + throughputs_2[i_26] * make_float3 (pdfs_5[i_26]);
                f_11 = f_13;
            }
            f_10 = f_11;
        }
        uint i_27 = i_26 + 1U;
        i_26 = i_27;
    }
    float3  _S1433 = f_10 * light_3->radiance;
    float3  _S1434 = _S1433 * make_float3 (light_3->density);
    float3  _S1435 = _slang_select(_S1428, _S1434,_S1433);
    return _S1435;
}

__device__ float3  skyBSDF(float3  in_dir_11, float3  dir_16, FKSurface surface_10, BSDFMaterial material_24, float2  eta_4, bool is_inside_4, Facets facets_4, float pdf_5)
{
    FKSurface _S1436 = surface_10;
    BSDFMaterial _S1437 = material_24;
    Facets _S1438 = facets_4;
    FixedArray<float3 , 6>  terms_3;
    FixedArray<float, 6>  pdfs_6;
    float3  _S1439 = skyLobes_0(in_dir_11, dir_16, &_S1436, &_S1437, eta_4, is_inside_4, &_S1438, pdf_5, &terms_3, &pdfs_6);
    return _S1439;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_11, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1440;
    (&_S1440)->unit_direction = unit_direction_1;
    (&_S1440)->throughput = throughput_2;
    (&_S1440)->random_state = random_state_11;
    (&_S1440)->refracted = refracted_7;
    (&_S1440)->lobe = lobe_4;
    (&_S1440)->pdf = pdf_6;
    return _S1440;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_25, Weights w_14, uint random_state_12)
{
    float2  _S1441 = drawPair(random_state_12, 3U);
    float _S1442 = _S1441.x;
    float _S1443 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1442 * _S1442))))));
    float _S1444 = 6.28318548202514648f * _S1441.y;
    float3  _S1445 = tangentToWorld(make_float3 (_S1443 * (F32_cos((_S1444))), _S1442, _S1443 * (F32_sin((_S1444)))), n_i_11);
    float3  _S1446 = _S1445 + v_10;
    float3  _S1447 = ((((_S1446)) * make_float3(rnorm3df(((_S1446)).x, ((_S1446)).y, ((_S1446)).z))));
    float3  _S1448 = sheenVelvetBSDF(_S1445, v_10, _S1447, n_i_11, material_25, w_14);
    float _S1449 = sheenVelvetPDF(_S1442, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1445, _S1448, random_state_12, false, 4U, _S1449);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_13)
{
    float3  _S1450 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1451 = ((((_S1450)) * make_float3(rnorm3df(((_S1450)).x, ((_S1450)).y, ((_S1450)).z))));
    float3  _S1452 = coatBSDF(w_15);
    float _S1453 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1451, _S1452, random_state_13, false, 5U, _S1453);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1454 = (F32_sqrt((random_1_0)));
    float _S1455 = 6.28318548202514648f * random_2_0;
    float _S1456 = _S1454 * (F32_cos((_S1455)));
    float _S1457 = _S1454 * (F32_sin((_S1455)));
    float _S1458 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1456 * _S1456 - _S1457 * _S1457))))));
    return make_float3 (_S1456, _S1458, _S1457);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_26, Weights w_16, uint random_state_14)
{
    float2  _S1459 = drawPair(random_state_14, 3U);
    float3  _S1460 = sampleCosWeightedHemisphere(_S1459.x, _S1459.y);
    bool _S1461 = u_3 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1462 = _S1460.y;
    float _S1463 = - _S1462;
    float _S1464 = _slang_select(_S1461, _S1463,_S1462);
    float3  _S1465 = tangentToWorld(make_float3 (_S1460.x, _S1464, _S1460.z), n_i_12);
    float3  _S1466 = diffuseBSDF(_S1465, n_i_12, material_26, w_16);
    float _S1467 = diffusePDF(_S1464, n_i_dot_v_4, material_26, w_16);
    return SampleBSDF_x24init_0(_S1465, _S1466, random_state_14, _S1461, 0U, _S1467);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_15)
{
    float2  _S1468 = drawPair(random_state_15, 3U);
    float _S1469 = _S1468.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1470 = (F32_acos((clamp_0(1.0f - _S1469, -1.0f, 1.0f))));
        core_0 = _S1470;
    }
    else
    {
        float _S1471 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1469)))), (1.0f))))));
        core_0 = _S1471;
    }
    float _S1472 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1473 = core_0 < (profile_3.a);
    float _S1474 = _slang_select(_S1473, core_0,_S1472);
    float t_11 = _S1474;
    int k_7 = int(0);
    for(;;)
    {
        if(k_7 < int(8))
        {
        }
        else
        {
            break;
        }
        float _S1475 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1476 = _S1475 * (F32_sin((t_11)));
        float _S1477 = (F32_cos((t_11)));
        float _S1478 = _slang_select(profile_3.glossy, 1.0f,_S1477);
        float _S1479 = _S1476 * _S1478;
        float _S1480 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1481 = (_S1480 - _S1469) / _S1479;
        bool _S1482 = _S1479 > 0.0f;
        float _S1483 = _slang_select(_S1482, _S1481,0.0f);
        float _S1484 = clamp_0(t_11 - _S1483, 0.0f, profile_3.b);
        int k_8 = k_7 + int(1);
        t_11 = _S1484;
        k_7 = k_8;
    }
    float _S1485 = 6.28318548202514648f * _S1468.y;
    float _S1486 = (F32_sin((t_11)));
    float3  _S1487 = tangentToWorld(make_float3 (_S1486 * (F32_cos((_S1485))), (F32_cos((t_11))), _S1486 * (F32_sin((_S1485)))), profile_3.axis);
    float3  _S1488 = toonBSDF(_S1487, n_i_13, profile_3, w_17);
    bool _S1489 = (dot_0(n_i_13, _S1487)) < 0.0f;
    float _S1490 = toonPDF(_S1487, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1487, _S1488, random_state_15, _S1489, 6U, _S1490);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_27, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_16)
{
    float _S1491 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1492 = refractBSDF(_S1491, material_27, w_18);
    float _S1493 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1492, random_state_16, true, 1U, _S1493);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_17)
{
    float3  _S1494 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1495 = ((((_S1494)) * make_float3(rnorm3df(((_S1494)).x, ((_S1494)).y, ((_S1494)).z))));
    float _S1496 = maskingG1(_S1495, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1497 = reflectBSDF(_S1496, w_19);
    float _S1498 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1495, _S1497, random_state_17, false, 2U, _S1498);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_14, BSDFMaterial material_28, float eta_i_11, float eta_o_10, Facets facets_5, uint random_init_0, float2  screen_space_0)
{
    float3  _S1499 = negate_0(in_dir_14);
    float _S1500 = dot_0(n_14, _S1499);
    float _S1501 = sign_0(_S1500);
    float3  n_i_16 = n_14 * make_float3 (_S1501);
    float _S1502 = (F32_abs((_S1500)));
    float _S1503 = material_28.roughness;
    float _S1504 = _S1503 * _S1503;
    AnisotropicFrame _S1505 = anisotropicFrame(material_28, n_i_16);
    SheenProfile _S1506 = sheenProfile(_S1499, n_i_16, material_28);
    CoatFrame _S1507 = coatFrame(material_28, n_i_16);
    float3  _S1508 = coatSeries(_S1507, material_28);
    Weights _S1509 = lobeWeights(in_dir_14, _S1499, n_i_16, facets_5.h, facets_5.coat_h, facets_5.h, facets_5.coat_h, _S1505, _S1506, _S1507, _S1508, material_28, eta_i_11, eta_o_10);
    Random _S1510 = draw(random_init_0, 2U);
    bool _S1511 = (_S1510.value) < (_S1509.p_sheen_velvet);
    if(_S1511)
    {
        SampleBSDF _S1512 = sheenVelvetSample(_S1499, n_i_16, _S1502, material_28, _S1509, _S1510.state);
        return _S1512;
    }
    float _S1513 = _S1510.value - _S1509.p_sheen_velvet;
    bool _S1514 = _S1513 < (_S1509.p_coat);
    if(_S1514)
    {
        SampleBSDF _S1515 = coatSample(in_dir_14, _S1499, facets_5.coat_h, _S1507, _S1509, _S1510.state);
        return _S1515;
    }
    float _S1516 = _S1513 - _S1509.p_coat;
    bool _S1517 = _S1516 < (_S1509.p_diffuse);
    if(_S1517)
    {
        SampleBSDF _S1518 = diffuseSample(_S1516, n_i_16, _S1502, material_28, _S1509, _S1510.state);
        return _S1518;
    }
    bool _S1519 = _S1516 < (_S1509.p_diffuse + _S1509.p_toon);
    if(_S1519)
    {
        ToonProfile _S1520 = toonProfile(_S1499, n_i_16, material_28);
        SampleBSDF _S1521 = toonSample(n_i_16, _S1520, _S1509, _S1510.state);
        return _S1521;
    }
    float _S1522 = vndfPDF(_S1499, facets_5.h, n_i_16, _S1502, _S1504, _S1505, _S1509.v_dot_h);
    bool _S1523 = (_S1516 - _S1509.p_toon) < (_S1509.p_diffuse + _S1509.p_refract);
    if(_S1523)
    {
        SampleBSDF _S1524 = refractSample(facets_5.h, n_i_16, _S1504, _S1505, material_28, _S1509, _S1522, eta_i_11, eta_o_10, _S1510.state);
        return _S1524;
    }
    SampleBSDF _S1525 = reflectSample(in_dir_14, facets_5.h, n_i_16, _S1504, _S1505, _S1509, _S1522, _S1510.state);
    return _S1525;
}

__device__ SampleBSDF sampleClosures(float3  in_dir_15, float3  n_15, uint offset_4, uint count_7, float wavelength_12, float eta_i_12, float eta_o_11, uint random_init_1)
{
    bool _S1526;
    uint k_9 = 0U;
    float total_2 = 0.0f;
    for(;;)
    {
        if(k_9 < count_7)
        {
        }
        else
        {
            break;
        }
        float _S1527 = (fkClosureWeight((offset_4), (k_9)));
        float total_3 = total_2 + _S1527;
        uint k_10 = k_9 + 1U;
        k_9 = k_10;
        total_2 = total_3;
    }
    Random _S1528 = draw(random_init_1, 2147483650U);
    float _S1529 = _S1528.value * total_2;
    uint pick_2 = 0U;
    float u_4 = _S1529;
    for(;;)
    {
        uint _S1530 = pick_2 + 1U;
        bool _S1531 = _S1530 < count_7;
        if(_S1531)
        {
            float _S1532 = (fkClosureWeight((offset_4), (pick_2)));
            _S1526 = u_4 >= _S1532;
        }
        else
        {
            _S1526 = false;
        }
        if(_S1526)
        {
        }
        else
        {
            break;
        }
        float _S1533 = (fkClosureWeight((offset_4), (pick_2)));
        float u_5 = u_4 - _S1533;
        pick_2 = _S1530;
        u_4 = u_5;
    }
    BSDFMaterial _S1534 = (fkClosureMaterial((offset_4), (pick_2)));
    BSDFMaterial _S1535 = pathMaterial(_S1534, wavelength_12);
    Facets _S1536 = drawFacets(in_dir_15, n_15, _S1535, random_init_1);
    SampleBSDF _S1537 = sampleBSDF(in_dir_15, n_15, _S1535, eta_i_12, eta_o_11, _S1536, random_init_1, make_float2 (0.0f));
    SampleBSDF sample_1 = _S1537;
    float3  _S1538 = (&sample_1)->throughput * make_float3 (total_2);
    (&sample_1)->throughput = _S1538;
    bool _S1539 = count_7 > 1U;
    if(_S1539)
    {
        _S1526 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S1526 = false;
    }
    if(_S1526)
    {
        float density_5;
        float3  _S1540 = closuresBSDF(in_dir_15, (&sample_1)->unit_direction, n_15, offset_4, count_7, wavelength_12, eta_i_12, eta_o_11, (&sample_1)->refracted, random_init_1, &density_5);
        (&sample_1)->pdf = density_5;
    }
    return sample_1;
}

static __device__ bool boundsVolume_0(FKSurface * surface_11)
{
    return surface_11->encloses;
}

static __device__ Shift walk_0(Domain * dom_8, Reservoir * r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    bool collides_0;
    bool turned_1;
    bool is_inside_5;
    bool viewed_0;
    bool _S1541;
    bool _S1542;
    bool _S1543;
    uint b_7;
    uint layer_1;
    float3  spectral_weight_1;
    float3  throughput_3;
    float3  chain_throughput_1;
    float density_6;
    float spread_1;
    float width_3;
    float sky_pdf_1;
    float wavelength_13;
    float threshold_0;
    int _S1544;
    Shift ended_0;
    float density_7;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_8;
    float spread_3;
    float width_5;
    float3  _S1545 = make_float3 (0.0f);
    Shift _S1546 = Shift_x24init_0(_S1545, 0.0f);
    uint _S1547 = r_9->path;
    uint _S1548 = extractBits_0(r_9->path, 0U, 5U);
    uint _S1549 = extractBits_0(_S1547, 5U, 5U);
    uint _S1550 = extractBits_0(_S1547, 10U, 2U);
    uint _S1551 = extractBits_0(_S1547, 12U, 3U);
    bool passes_0;
    if(replay_2)
    {
        bool _S1552 = _S1551 == 4U;
        uint _S1553 = _slang_select(_S1552, 1U,0U);
        uint _S1554 = _S1548 + _S1553;
        uint _S1555 = (fcptMaxBounces());
        bool _S1556 = _S1551 == 1U;
        if(_S1556)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1551 == 2U;
        }
        uint _S1557 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1554 > (_S1555 + _S1557);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1546;
    }
    uint _S1558 = _S1549 - 1U;
    bool _S1559 = _S1551 == 3U;
    uint _S1560 = _slang_select(_S1559, 1U,0U);
    uint _S1561 = _S1548 + _S1560;
    bool _S1562 = _S1550 == 0U;
    uint _S1563 = _slang_select(_S1562, _S1561,_S1558);
    FKHit _S1564 = (fcptReservoirHit((*r_9)));
    float3  _S1565 = dom_8->x0;
    float3  _S1566 = dom_8->x1 - dom_8->x0;
    float3  _S1567 = ((((_S1566)) * make_float3(rnorm3df(((_S1566)).x, ((_S1566)).y, ((_S1566)).z))));
    FKRay _S1568 = Ray_x24init_0(dom_8->x1, _S1567);
    FKRay ray_3 = _S1568;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1545;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1545;
    float3  extinction_in_0 = _S1545;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1569 = dom_8->spread;
    float _S1570 = dom_8->width;
    float _S1571 = length_0(_S1566);
    NEEVertex _S1572 = NEEVertex_x24init_0(true, 0.0f, _S1545, _S1545, _S1545);
    NEEVertex nee_vertex_1 = _S1572;
    Vertex _S1573 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1573;
    Reservoir _S1574 = (Reservoir{});
    Reservoir chain_1 = _S1574;
    uint _S1575 = r_9->seed;
    (&chain_1)->seed = r_9->seed;
    uint _S1576 = extractBits_0(_S1547, 24U, 8U);
    uint _S1577 = insertBits_0(0U, _S1576, 24U, 8U);
    (&chain_1)->path = _S1577;
    (&ray_3)->origin = _S1565;
    (&hit_4)->distance = _S1571;
    FKMedium _S1578 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1579 = filling_2;
    bool _S1580 = (fcptVaryingUsed());
    uint _S1581 = _slang_select(_S1580, _S1579,4294967295U);
    filling_2 = _S1581;
    scatter_in_0 = _S1578.scatter;
    extinction_in_0 = _S1578.extinction;
    g_in_0 = _S1578.g;
    Reservoir _S1582 = chain_1;
    uint _S1583 = filling_2;
    for(;;)
    {
        bool _S1584 = (fcptVaryingUsed());
        if(_S1584)
        {
            passes_0 = _S1583 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1585 = (fcptMajorant((_S1583)));
            bool _S1586 = _S1585 > 0.0f;
            collides_0 = _S1586;
        }
        else
        {
            bool _S1587 = any_1(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1587;
        }
        if(replay_2)
        {
            turned_1 = 4294967295U == _S1563;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1550 == 1U;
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
            ended_0 = _S1546;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1569;
            width_3 = _S1570;
            density_6 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1588 = (&prev_1)->rough;
        if(_S1588)
        {
            turned_1 = !collides_0;
        }
        else
        {
            turned_1 = false;
        }
        (&prev_1)->rough = turned_1;
        uint _S1589 = stream(_S1575, 384U);
        uint tracking_0 = _S1589;
        weight_2 = throughput_4;
        glowed_0 = _S1545;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_6 = 1.0f;
        spread_1 = _S1569;
        width_3 = _S1570;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1544 = int(1);
                break;
            }
            float _S1590 = (&hit_4)->distance;
            if(passes_0)
            {
                float3  _S1591 = (&ray_3)->origin;
                float3  _S1592 = (&ray_3)->unit_direction;
                float _S1593 = (&hit_4)->distance;
                bool _S1594 = b_7 == 4294967295U;
                uint _S1595 = _slang_select(_S1594, 0U,b_7);
                uint _S1596 = (&prev_1)->lobe;
                uint _S1597 = _slang_select(_S1594, 3U,_S1596);
                float _S1598 = (fcptTrackMedium((_S1583), (_S1591), (_S1592), (_S1593), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1595), (_S1597), (_S1594)));
                wavelength_13 = _S1598;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1599 = noiseAddress(_S1575, b_7);
                    Random _S1600 = draw(_S1599, 10U);
                    float _S1601 = 3.0f * _S1600.value;
                    uint _S1602 = (U32_min((uint(_S1601)), (2U)));
                    float _S1603 = - (F32_log((1.0f - (_S1601 - float(_S1602))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1602);
                    wavelength_13 = _S1603;
                }
                else
                {
                    wavelength_13 = _S1590;
                }
            }
            bool _S1604 = !(wavelength_13 < ((&hit_4)->distance));
            if(_S1604)
            {
                _S1544 = int(1);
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
                uint _S1605 = b_7 + 1U;
                uint _S1606 = (fcptMaxBounces());
                is_inside_5 = _S1605 <= _S1606;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                float3  _S1607 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1608 = _S1607 / make_float3 (density_6);
                float3  _S1609 = sel_8->glow + _S1608;
                sel_8->glow = _S1609;
            }
            else
            {
            }
            glowed_0 = _S1545;
            uint b_9 = b_7 + 1U;
            uint _S1610 = (fcptMaxBounces());
            bool _S1611 = b_9 > _S1610;
            if(_S1611)
            {
                _S1544 = int(0);
                ended_0 = _S1546;
                wavelength_13 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1612 = (&ray_3)->origin + make_float3 (wavelength_13) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1612;
            bool _S1613 = !passes_0;
            if(_S1613)
            {
                float3  _S1614 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_13, true);
                float3  _S1615 = spectral_weight_1 * _S1614;
                throughput_3 = _S1615;
            }
            else
            {
                float3  _S1616 = spectral_weight_1 * weight_2;
                throughput_3 = _S1616;
            }
            uint _S1617 = stream(_S1575, b_9 + 320U);
            tracking_0 = _S1617;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_13;
            float _S1618 = spread_1 + 3.14159274101257324f;
            bool _S1619 = !replay_2;
            if(_S1619)
            {
                viewed_0 = true;
            }
            else
            {
                bool _S1620 = b_9 == _S1563;
                if(_S1620)
                {
                    viewed_0 = _S1613;
                }
                else
                {
                    viewed_0 = false;
                }
            }
            if(viewed_0)
            {
                float3  _S1621 = (&ray_3)->origin;
                float3  _S1622 = (&ray_3)->unit_direction;
                float3  _S1623 = (&ray_3)->unit_direction;
                uint _S1624 = noiseAddress(_S1575, b_9);
                float3  _S1625 = extinction_in_0;
                float3  _S1626 = extinction_in_0;
                uint2  _S1627 = make_uint2 (_S1583);
                float3  _S1628 = (&ray_3)->unit_direction;
                uint _S1629 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1630 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1631 = _S1630;
                ShadowContext _S1632 = ShadowContext_x24init_0(_S1625, _S1626, _S1627, _S1628, b_9, _S1629, false, wavelength_13, width_6, &_S1631, false);
                ShadowContext _S1633 = _S1632;
                TreeSample _S1634 = sampleLightTree_0(_S1621, _S1622, _S1623, 0.0f, true, _S1624, &_S1633);
                float _S1635 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1634.dir));
                uint _S1636 = (fcptMaxBounces());
                bool _S1637 = b_9 < _S1636;
                if(_S1637)
                {
                    _S1541 = (_S1634.density) > 0.0f;
                }
                else
                {
                    _S1541 = false;
                }
                float _S1638 = _slang_select(_S1541, _S1635,0.0f);
                float3  _S1639 = throughput_3 * _S1634.radiance;
                float _S1640 = powerHeuristic(_S1634.density, _S1638);
                float3  _S1641 = pathColor(_S1639 * make_float3 (_S1635 * _S1640), throughput_4, 0.0f);
                chain_throughput_1 = _S1641;
            }
            else
            {
                chain_throughput_1 = _S1545;
            }
            if(replay_2)
            {
                _S1541 = b_9 == _S1563;
            }
            else
            {
                _S1541 = false;
            }
            if(_S1541)
            {
                bool _S1642 = _S1550 == 2U;
                if(_S1642)
                {
                    float _S1643 = resamplingTarget(chain_throughput_1);
                    passes_0 = _S1643 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1644 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1544 = int(0);
                    ended_0 = _S1644;
                    wavelength_13 = _S1618;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1544 = int(0);
                ended_0 = _S1546;
                wavelength_13 = _S1618;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                uint _S1645 = (fcptMaxBounces());
                _S1542 = b_9 >= _S1645;
            }
            else
            {
                _S1542 = false;
            }
            if(_S1542)
            {
                _S1544 = int(0);
                ended_0 = _S1546;
                wavelength_13 = _S1618;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1619)
            {
                Reservoir candidate_4 = _S1582;
                uint _S1646 = extractBits_0(_S1582.path, 24U, 8U);
                uint _S1647 = insertBits_0(0U, _S1646, 24U, 8U);
                uint _S1648 = extractBits_0(_S1582.path, 10U, 2U);
                bool _S1649 = _S1648 == 1U;
                if(_S1649)
                {
                    float3  _S1650 = safeDivide(chain_throughput_1, _S1545);
                    (&candidate_4)->radiance = _S1650;
                }
                else
                {
                    uint _S1651 = insertBits_0(_S1647, b_9 + 1U, 5U, 5U);
                    uint _S1652 = insertBits_0(_S1651, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1652;
                }
                Reservoir _S1653 = withEnd(candidate_4, 0U, b_9, chain_throughput_1);
                offer(sel_8, _S1653, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_6));
                float _S1654 = survivalProbability(abs_0(throughput_3), density_6);
                uint _S1655 = (fcptMaxBounces());
                bool _S1656 = b_9 >= _S1655;
                if(_S1656)
                {
                    _S1543 = true;
                }
                else
                {
                    bool _S1657 = _S1654 < 1.0f;
                    if(_S1657)
                    {
                        uint _S1658 = noiseAddress(_S1575, b_9);
                        Random _S1659 = draw(_S1658, 8U);
                        _S1543 = _S1654 < (_S1659.value);
                    }
                    else
                    {
                        _S1543 = false;
                    }
                }
                if(_S1543)
                {
                    _S1544 = int(0);
                    ended_0 = _S1546;
                    wavelength_13 = _S1618;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1660 = density_6 * _S1654;
                density_6 = _S1660;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1661 = noiseAddress(_S1575, b_9);
            float3  _S1662 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1661, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1662;
            NEEVertex _S1663 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1545, (&ray_3)->origin);
            nee_vertex_1 = _S1663;
            Vertex _S1664 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1664;
            float _S1665 = (&prev_1)->pdf;
            FKRay _S1666 = ray_3;
            FKHit _S1667 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1668 = (fcptTraverseInstanceBVH((_S1666), (true), (4.294967296e+09f), (false), (_S1667), (false)));
            hit_4 = _S1668;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1618;
            width_3 = width_6;
            sky_pdf_1 = _S1665;
        }
        if(_S1544 != int(1))
        {
            spread_1 = wavelength_13;
            width_3 = threshold_0;
            b_7 = layer_1;
            passes_0 = true;
            break;
        }
        ended_0 = _S1546;
        throughput_3 = spectral_weight_1;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1669 = b_7 == 4294967295U;
    bool _S1670 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1670)
    {
        Reservoir _S1671 = chain_1;
        FKRay _S1672 = ray_3;
        Vertex _S1673 = prev_1;
        NEEVertex _S1674 = nee_vertex_1;
        Shift _S1675 = escape_0(r_9, replay_2, _S1563, _S1550, _S1548, _S1551, scale_4, _S1577, &_S1671, _S1545, b_7, &_S1672, throughput_3, density_6, &_S1673, &_S1674, sky_pdf_1, throughput_4, 0.0f, sel_8);
        return _S1675;
    }
    FKHit _S1676 = hit_4;
    uint _S1677 = filling_2;
    float3  _S1678 = scatter_in_0;
    float3  _S1679 = extinction_in_0;
    float3  _S1680 = weight_2;
    float3  _S1681 = glowed_0;
    float3  _S1682 = (&ray_3)->origin + make_float3 (_S1676.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1682;
    bool _S1683 = (fcptVaryingUsed());
    if(_S1683)
    {
        passes_0 = _S1677 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1684 = !replay_2;
        if(_S1684)
        {
            float3  _S1685 = pathColor(throughput_3 * _S1681, throughput_4, 0.0f);
            float3  _S1686 = _S1685 / make_float3 (density_6);
            float3  _S1687 = sel_8->glow + _S1686;
            sel_8->glow = _S1687;
        }
        else
        {
        }
        float3  _S1688 = throughput_3 * _S1680;
        throughput_3 = _S1688;
    }
    else
    {
        bool _S1689 = any_1(_S1679 > _S1545);
        if(_S1689)
        {
            float3  _S1690 = flightWeight_0(_S1678, _S1679, _S1676.distance, false);
            float3  _S1691 = throughput_3 * _S1690;
            throughput_3 = _S1691;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1676.distance;
    float2  _S1692 = dom_8->raster;
    uint _S1693 = b_7 + 1U;
    float2  raster_1 = _S1692;
    b_7 = _S1693;
    layer_1 = 0U;
    width_3 = width_7;
    passes_0 = false;
    wavelength_13 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    spectral_weight_1 = throughput_4;
    chain_throughput_1 = _S1545;
    float3  reconnection_0 = _S1545;
    viewed_0 = _S1669;
    for(;;)
    {
        float2  _S1694 = make_float2 (-1.0f);
        bool _S1695 = (fcptLampsUsed());
        if(_S1695)
        {
            collides_0 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_2)
        {
            _S1541 = _S1550 == 1U;
        }
        else
        {
            _S1541 = false;
        }
        if(_S1541)
        {
            _S1542 = b_7 == _S1549;
        }
        else
        {
            _S1542 = false;
        }
        if(_S1542)
        {
            bool _S1696 = ((&hit_4)->instance_index) != (_S1564.instance_index);
            if(_S1696)
            {
                _S1543 = true;
            }
            else
            {
                _S1543 = ((&hit_4)->triangle_index) != (_S1564.triangle_index);
            }
        }
        else
        {
            _S1543 = false;
        }
        if(_S1543)
        {
            return _S1546;
        }
        FKMedium _S1697 = Medium_x24init_0(_S1545, _S1545, 0.0f);
        BSDFMaterial _S1698 = Material_x24init_0(_S1545, _S1545, 0.0f, 0.0f, 0.0f, 0.0f, _S1545, throughput_4, 1.0f, _S1545, _S1545, 0.5f, 0.0f, 0.0f, _S1545, 0.0f, _S1545, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1545);
        FKMedium _S1699 = _S1697;
        FKSurface _S1700 = Surface_x24init_0(_S1545, _S1545, 0.0f, &_S1698, false, 0U, 1.0f, false, &_S1699, 4294967295U, _S1545, 0U, 0U);
        FKSurface surface_12 = _S1700;
        bool _S1701 = !collides_0;
        bool scatter_2;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1701)
        {
            uint _S1702 = noiseAddress(_S1575, b_7);
            uint _S1703 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1704 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1702), (width_3), (layer_1), (b_7), (_S1703), ((&ray_3)->unit_direction), (raster_1)));
            surface_12 = _S1704;
            float3  _S1705 = (&(&surface_12)->material)->emissive;
            float3  _S1706 = _slang_select(passes_0, _S1545,_S1705);
            (&(&surface_12)->material)->emissive = _S1706;
            uint _S1707 = noiseAddress(_S1575, b_7);
            Random _S1708 = draw(_S1707, 9U);
            FKSurface _S1709 = surface_12;
            FKSurface _S1710 = uncovered_0(&_S1709, _S1708.value);
            surface_12 = _S1710;
            float3  _S1711 = (&surface_12)->smooth_n;
            float _S1712 = facingSign((&(&surface_12)->material)->transmission, (&surface_12)->geometry_n, (&ray_3)->unit_direction);
            bool _S1713 = _S1712 < 0.0f;
            bool _S1714 = ((&(&surface_12)->material)->transmission) > 0.0f;
            if(_S1714)
            {
                bool _S1715 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_12)->geometry_n);
                scatter_2 = _S1715;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1716 = surface_12;
            FKSurface _S1717 = facingRay_0(&_S1716, (&ray_3)->unit_direction);
            surface_12 = _S1717;
            if(passes_0)
            {
                bool _S1718 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_12)->geometry_n);
                is_inside_6 = _S1718;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S1719 = (&hit_4)->distance;
                float3  _S1720 = (&(&surface_12)->material)->absorption;
                float _S1721 = upsample((&(&surface_12)->material)->absorption, wavelength_13);
                float3  _S1722 = make_float3 (_S1721);
                bool _S1723 = wavelength_13 > 0.0f;
                float3  _S1724 = _slang_select(_S1723, _S1722,_S1720);
                float3  _S1725 = beerLambert(_S1719, _S1724);
                float3  _S1726 = throughput_3 * _S1725;
                throughput_5 = _S1726;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1727 = !(&surface_12)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_12)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1728 = b_7 == _S1693;
            if(_S1728)
            {
                float _S1729 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1729;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1730 = geometry_density_0;
            scatter_2 = _S1727;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1730;
            front_n_0 = _S1711;
            turned_1 = _S1713;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1545;
            is_inside_6 = is_inside_5;
        }
        bool _S1731;
        if(scatter_2)
        {
            _S1731 = (&prev_1)->rough;
        }
        else
        {
            _S1731 = false;
        }
        bool _S1732;
        if(_S1731)
        {
            _S1732 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1732 = false;
        }
        float _S1733 = dot_0((&surface_12)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1734 = (fcptDispersionUsed());
        bool _S1735;
        if(_S1734)
        {
            _S1735 = wavelength_13 == 0.0f;
        }
        else
        {
            _S1735 = false;
        }
        bool _S1736;
        if(_S1735)
        {
            _S1736 = scatter_2;
        }
        else
        {
            _S1736 = false;
        }
        bool _S1737;
        if(_S1736)
        {
            bool _S1738 = dispersive((&surface_12)->material);
            _S1737 = _S1738;
        }
        else
        {
            _S1737 = false;
        }
        float3  throughput_6;
        if(_S1737)
        {
            uint _S1739 = stream(_S1575, 512U);
            Random _S1740 = pcg(_S1739);
            uint _S1741 = extractBits_0(_S1547, 25U, 7U);
            float _S1742 = (float(_S1741) + _S1740.value) / 128.0f;
            uint _S1743 = extractBits_0(_S1547, 24U, 1U);
            bool _S1744 = _S1743 == 1U;
            float _S1745 = _slang_select(_S1744, _S1742,_S1740.value);
            float2  _S1746 = sampleWavelength(_S1745);
            float wavelength_14 = _S1746.x;
            float3  _S1747 = wavelengthWeights(wavelength_14);
            float3  _S1748 = _S1747 / make_float3 (_S1746.y);
            float _S1749 = upsample(throughput_5, wavelength_14);
            float3  _S1750 = make_float3 (_S1749);
            float _S1751 = upsample(scatter_in_0, wavelength_14);
            float3  _S1752 = make_float3 (_S1751);
            scatter_in_0 = _S1752;
            float _S1753 = upsample(extinction_in_0, wavelength_14);
            float3  _S1754 = make_float3 (_S1753);
            extinction_in_0 = _S1754;
            wavelength_13 = wavelength_14;
            throughput_6 = _S1750;
            spectral_weight_1 = _S1748;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial _S1755 = pathMaterial((&surface_12)->material, wavelength_13);
        bool _S1756 = (fcptHairUsed());
        bool _S1757;
        if(_S1756)
        {
            _S1757 = (dot_0((&surface_12)->hair, (&surface_12)->hair)) > 0.0f;
        }
        else
        {
            _S1757 = false;
        }
        bool _S1758;
        if(_S1757)
        {
            _S1758 = true;
        }
        else
        {
            BSDFMaterial _S1759 = _S1755;
            bool _S1760 = isTranslucent_0(&_S1759);
            _S1758 = _S1760;
        }
        bool _S1761;
        if(_S1758)
        {
            _S1761 = true;
        }
        else
        {
            bool _S1762 = (_S1755.transmission) > 0.0f;
            if(_S1762)
            {
                uint _S1763 = (fcptLayers((hit_4)));
                _S1761 = _S1763 == 1U;
            }
            else
            {
                _S1761 = false;
            }
        }
        float2  _S1764 = wavelengthEta(_S1755, _S1733, wavelength_13);
        Facets facets_6;
        if(_S1757)
        {
            Facets _S1765 = Facets_x24init_0(_S1545, _S1545);
            facets_6 = _S1765;
        }
        else
        {
            Facets _S1766 = drawFacets((&ray_3)->unit_direction, (&surface_12)->smooth_n, _S1755, (&surface_12)->random_state);
            facets_6 = _S1766;
        }
        bool _S1767 = ((&surface_12)->closure_count) >= 2U;
        bool nee_1;
        if(scatter_2)
        {
            uint _S1768 = (fcptMaxBounces());
            nee_1 = b_7 <= _S1768;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1769;
        if(nee_1)
        {
            _S1769 = _S1767;
        }
        else
        {
            _S1769 = false;
        }
        bool nee_2;
        if(_S1769)
        {
            bool _S1770 = closuresNEE((&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_13, _S1733, _S1764.x, _S1764.y);
            nee_2 = _S1770;
        }
        else
        {
            if(nee_1)
            {
                bool _S1771 = neeDecision(_S1755, _S1733, _S1764.x, _S1764.y);
                nee_2 = _S1771;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1772;
        if(passes_0)
        {
            _S1772 = true;
        }
        else
        {
            _S1772 = layer_1 != 0U;
        }
        bool nee_3;
        if(_S1772)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1773 = emitted_0(_S1755.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1774 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            float3  _S1775 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_7), (_S1774), ((&hit_4)->distance)));
            emission_0 = _S1775;
        }
        else
        {
            emission_0 = _S1773;
        }
        bool _S1776 = !replay_2;
        bool _S1777;
        if(_S1776)
        {
            _S1777 = true;
        }
        else
        {
            _S1777 = b_7 >= _S1563;
        }
        bool _S1778;
        if(_S1777)
        {
            float _S1779 = rgb_to_greyscale(emission_0);
            _S1778 = _S1779 > 0.0f;
        }
        else
        {
            _S1778 = false;
        }
        float3  emission_1;
        if(_S1778)
        {
            NEEVertex _S1780 = nee_vertex_1;
            FKHit _S1781 = hit_4;
            float _S1782 = emissionWeight_0(&_S1780, &_S1781, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1782);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1783;
        if(replay_2)
        {
            _S1783 = _S1550 == 1U;
        }
        else
        {
            _S1783 = false;
        }
        bool _S1784;
        if(_S1783)
        {
            _S1784 = b_7 > _S1549;
        }
        else
        {
            _S1784 = false;
        }
        bool _S1785;
        if(_S1784)
        {
            _S1785 = b_7 == _S1548;
        }
        else
        {
            _S1785 = false;
        }
        bool _S1786;
        if(_S1785)
        {
            bool _S1787 = _S1551 == 1U;
            if(_S1787)
            {
                _S1786 = true;
            }
            else
            {
                _S1786 = _S1551 == 2U;
            }
        }
        else
        {
            _S1786 = false;
        }
        if(_S1786)
        {
            bool _S1788 = collides_0 != (_S1551 == 2U);
            if(_S1788)
            {
                return _S1546;
            }
            float3  _S1789 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_13);
            return Shift_x24init_0(_S1789 / make_float3 (r_9->jac), density_6 / r_9->jac);
        }
        uint _S1790 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1791 = _S1790 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1792 = insertBits_0(_S1577, b_7, 5U, 5U);
        uint _S1793 = insertBits_0(_S1792, 1U, 10U, 2U);
        uint _S1794 = insertBits_0(_S1793, (&prev_1)->lobe, 15U, 3U);
        bool _S1795 = (&prev_1)->inside;
        uint _S1796 = _slang_select(_S1795, 1U,0U);
        uint _S1797 = insertBits_0(_S1794, _S1796, 22U, 1U);
        (&here_0)->path = _S1797;
        uint _S1798 = (&here_0)->path;
        bool _S1799 = wavelength_13 > 0.0f;
        uint _S1800 = _slang_select(_S1799, 1U,0U);
        uint _S1801 = insertBits_0(_S1798, _S1800, 23U, 1U);
        (&here_0)->path = _S1801;
        float _S1802 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1802;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1803;
        if(replay_2)
        {
            _S1803 = _S1550 == 1U;
        }
        else
        {
            _S1803 = false;
        }
        bool _S1804;
        if(_S1803)
        {
            _S1804 = b_7 == _S1549;
        }
        else
        {
            _S1804 = false;
        }
        bool _S1805 = b_7 == _S1563;
        bool _S1806;
        if(_S1805)
        {
            bool _S1807 = !scatter_2;
            if(_S1807)
            {
                _S1806 = true;
            }
            else
            {
                bool _S1808 = _S1550 != 1U;
                if(_S1808)
                {
                    _S1806 = _S1550 != 3U;
                }
                else
                {
                    _S1806 = false;
                }
            }
        }
        else
        {
            _S1806 = false;
        }
        bool _S1809;
        if(_S1806)
        {
            _S1809 = _S1550 == 2U;
        }
        else
        {
            _S1809 = false;
        }
        bool _S1810;
        if(_S1809)
        {
            _S1810 = !_S1732;
        }
        else
        {
            _S1810 = false;
        }
        bool _S1811;
        if(_S1810)
        {
            _S1811 = _S1551 != 4U;
        }
        else
        {
            _S1811 = false;
        }
        bool _S1812 = _S1549 == _S1548;
        bool _S1813;
        if(_S1812)
        {
            _S1813 = _S1551 == 0U;
        }
        else
        {
            _S1813 = false;
        }
        bool _S1814;
        if(_S1813)
        {
            _S1814 = ((&hit_4)->instance_index) == (_S1564.instance_index);
        }
        else
        {
            _S1814 = false;
        }
        bool _S1815;
        if(_S1814)
        {
            _S1815 = ((&hit_4)->triangle_index) == (_S1564.triangle_index);
        }
        else
        {
            _S1815 = false;
        }
        bool _S1816;
        if(_S1815)
        {
            _S1816 = _S1732;
        }
        else
        {
            _S1816 = false;
        }
        bool _S1817 = _slang_select(_S1804, _S1816,_S1811);
        bool _S1818;
        if(nee_3)
        {
            _S1818 = _slang_select(replay_2, _S1817,scatter_2);
        }
        else
        {
            _S1818 = false;
        }
        TreeSample _S1819 = TreeSample_x24init_0(_S1545, _S1545, 0.0f, 0U);
        uint2  _S1820 = make_uint2 (0U);
        float2  _S1821 = make_float2 (0.0f);
        FKHit _S1822 = Hit_x24init_0(_S1821, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1823 = _S1822;
        ShadowContext _S1824 = ShadowContext_x24init_0(_S1545, _S1545, _S1820, _S1545, 0U, 0U, false, 0.0f, 0.0f, &_S1823, false);
        bool _S1825;
        if(nee_3)
        {
            _S1825 = _S1777;
        }
        else
        {
            _S1825 = false;
        }
        ShadowContext context_5;
        if(_S1825)
        {
            uint _S1826 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1827 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1828 = surface_12;
            FKHit _S1829 = hit_4;
            FKMedium _S1830 = _S1827;
            ShadowContext _S1831 = shadowContext_0(&_S1828, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1826, (&hit_4)->distance, width_3, &_S1829, _S1757, &_S1830);
            context_5 = _S1831;
        }
        else
        {
            context_5 = _S1824;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1818)
        {
            float3  light_n_0 = (&surface_12)->smooth_n;
            float3  _S1832 = _slang_select(_S1757, _S1545,light_n_0);
            uint _S1833 = noiseAddress(_S1575, b_7);
            ShadowContext _S1834 = context_5;
            TreeSample _S1835 = sampleLightTree_0((&ray_3)->origin, _S1832, (&surface_12)->geometry_n, (&surface_12)->geometry_offset, _S1761, _S1833, &_S1834);
            bool _S1836 = any_1((_S1835.radiance) != _S1545);
            if(_S1836)
            {
                uint _S1837 = (fcptMaxBounces());
                bool _S1838 = b_7 < _S1837;
                if(_S1757)
                {
                    FKSurface _S1839 = surface_12;
                    TreeSample _S1840 = _S1835;
                    float3  _S1841 = hairLight_0(&_S1839, (&ray_3)->unit_direction, &_S1840, _S1838);
                    lit_0 = _S1841;
                }
                else
                {
                    if(_S1767)
                    {
                        TreeSample _S1842 = _S1835;
                        FKSurface _S1843 = surface_12;
                        float3  _S1844 = closuresLight_0((&ray_3)->unit_direction, &_S1842, &_S1843, wavelength_13, _S1764, _S1838);
                        lit_0 = _S1844;
                    }
                    else
                    {
                        float _S1845 = _S1764.x;
                        float _S1846 = _S1764.y;
                        TreeSample _S1847 = _S1835;
                        BSDFMaterial _S1848 = _S1755;
                        Facets _S1849 = facets_6;
                        float3  _S1850 = lightBSDF_0((&ray_3)->unit_direction, &_S1847, (&surface_12)->smooth_n, (&surface_12)->geometry_n, &_S1848, _S1845, _S1846, _S1838, &_S1849);
                        lit_0 = _S1850;
                    }
                }
            }
            else
            {
                lit_0 = _S1545;
            }
            light_4 = _S1835;
        }
        else
        {
            light_4 = _S1819;
            lit_0 = _S1545;
        }
        bool _S1851;
        bool viewed_1;
        bool refracted_8;
        bool wrong_side_0;
        bool _S1852;
        bool _S1853;
        bool _S1854;
        float3  throughput_7;
        float density_8;
        if(_S1804)
        {
            bool _S1855 = !_S1732;
            if(_S1855)
            {
                return _S1546;
            }
            uint _S1856 = extractBits_0(_S1547, 23U, 1U);
            bool _S1857 = _S1799 != (_S1856 == 1U);
            if(_S1857)
            {
                return _S1546;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_9 = density_6 * geometry_density_0;
            if(_S1812)
            {
                _S1851 = _S1551 == 1U;
            }
            else
            {
                _S1851 = false;
            }
            if(_S1851)
            {
                float3  _S1858 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_13);
                return Shift_x24init_0(_S1858 / make_float3 (r_9->jac), density_9 / r_9->jac);
            }
            if(_S1812)
            {
                viewed_1 = _S1551 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1859 = !nee_3;
                if(_S1859)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1860 = rgb_to_greyscale(light_4.radiance);
                    passes_0 = !(_S1860 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1546;
                }
                float3  _S1861 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_13);
                return Shift_x24init_0(_S1861 / make_float3 (r_9->jac), density_9 / r_9->jac);
            }
            if(_S1812)
            {
                refracted_8 = _S1551 == 4U;
            }
            else
            {
                refracted_8 = false;
            }
            if(refracted_8)
            {
                bool _S1862 = !nee_3;
                if(_S1862)
                {
                    return _S1546;
                }
                if(_S1757)
                {
                    Facets _S1863 = drawFacets((&ray_3)->unit_direction, (&surface_12)->smooth_n, _S1755, (&surface_12)->random_state);
                    facets_6 = _S1863;
                }
                bool _S1864 = (fcptWorldReadsPath());
                if(_S1864)
                {
                    float3  _S1865 = r_9->dir;
                    float _S1866 = environmentPdf_0(r_9->dir);
                    FKSurface _S1867 = surface_12;
                    BSDFMaterial _S1868 = _S1755;
                    Facets _S1869 = facets_6;
                    FixedArray<float3 , 6>  terms_4;
                    FixedArray<float, 6>  pdfs_7;
                    float3  _S1870 = skyLobes_0((&ray_3)->unit_direction, _S1865, &_S1867, &_S1868, _S1764, is_inside_6, &_S1869, _S1866, &terms_4, &pdfs_7);
                    uint _S1871 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1872 = terms_4;
                    FixedArray<float, 6>  _S1873 = pdfs_7;
                    float3  _S1874 = skyColor_0(_S1865, &_S1872, &_S1873, _S1871);
                    float3  _S1875 = pathColor(throughput_8 * (_S1874 * r_9->radiance), spectral_weight_1, wavelength_13);
                    return Shift_x24init_0(_S1875 / make_float3 (r_9->jac), density_9 / r_9->jac);
                }
                float _S1876 = environmentPdf_0(r_9->dir);
                float3  _S1877 = skyBSDF((&ray_3)->unit_direction, r_9->dir, surface_12, _S1755, _S1764, is_inside_6, facets_6, _S1876);
                float3  _S1878 = pathColor(throughput_8 * _S1877 * r_9->radiance, spectral_weight_1, wavelength_13);
                return Shift_x24init_0(_S1878 / make_float3 (r_9->jac), density_9 / r_9->jac);
            }
            uint _S1879 = extractBits_0(_S1547, 21U, 1U);
            bool _S1880 = nee_3 != (_S1879 == 1U);
            if(_S1880)
            {
                return _S1546;
            }
            throughput_7 = throughput_8;
            density_8 = density_9;
        }
        else
        {
            if(replay_2)
            {
                _S1851 = _S1805;
            }
            else
            {
                _S1851 = false;
            }
            if(_S1851)
            {
                bool _S1881 = !scatter_2;
                if(_S1881)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1882 = _S1550 != 1U;
                    if(_S1882)
                    {
                        viewed_1 = _S1550 != 3U;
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
                bool _S1883 = _S1550 == 2U;
                if(_S1883)
                {
                    passes_0 = nee_3;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1732;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1551 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1757)
                    {
                        return _S1546;
                    }
                    uint _S1884 = noiseAddress(_S1575, b_7);
                    FKRay _S1885 = ray_3;
                    FKSurface _S1886 = surface_12;
                    Facets _S1887 = facets_6;
                    ShadowContext _S1888 = context_5;
                    SkySample _S1889 = sampleSky_0(&_S1885, &_S1886, wavelength_13, _S1764, is_inside_6, _S1884, &_S1887, &_S1888);
                    float3  _S1890 = pathColor(throughput_6 * _S1889.color, spectral_weight_1, wavelength_13);
                    return Shift_x24init_0(_S1890, 1.0f);
                }
                if(_S1883)
                {
                    passes_0 = nee_3;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1732;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1891 = rgb_to_greyscale(light_4.radiance);
                    bool _S1892 = !(_S1891 > 0.0f);
                    if(_S1892)
                    {
                        return _S1546;
                    }
                    float3  _S1893 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_13);
                    return Shift_x24init_0(_S1893, 1.0f);
                }
                if(_S1562)
                {
                    passes_0 = _S1551 == 2U;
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
                    float3  _S1894 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_13);
                    return Shift_x24init_0(_S1894, 1.0f);
                }
                if(_S1562)
                {
                    passes_0 = _S1551 == 1U;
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
                    passes_0 = !_S1732;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1895 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_13);
                    return Shift_x24init_0(_S1895, 1.0f);
                }
                return _S1546;
            }
            else
            {
                if(_S1776)
                {
                    refracted_8 = scatter_2;
                }
                else
                {
                    refracted_8 = false;
                }
                if(refracted_8)
                {
                    bool _S1896 = b_7 > 0U;
                    if(_S1896)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1791)
                        {
                            float3  _S1897 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S1897;
                        }
                        else
                        {
                            if(_S1732)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1898 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_13);
                        Reservoir _S1899 = withEnd(candidate_5, 1U, b_7, _S1898);
                        offer(sel_8, _S1899, _S1898 * make_float3 (scale_4) / make_float3 (density_6));
                    }
                    else
                    {
                        float3  _S1900 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_13);
                        float3  _S1901 = sel_8->glow + _S1900;
                        sel_8->glow = _S1901;
                    }
                    if(nee_3)
                    {
                        float3  _S1902 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_13);
                        Reservoir candidate_6 = chain_1;
                        if(_S1791)
                        {
                            float3  _S1903 = safeDivide(_S1902, chain_throughput_1);
                            (&candidate_6)->radiance = _S1903;
                        }
                        else
                        {
                            if(_S1732)
                            {
                                candidate_6 = here_0;
                                uint _S1904 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1904;
                                (&candidate_6)->dir = light_4.dir;
                                (&candidate_6)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1905 = insertBits_0(_S1577, b_7 + 1U, 5U, 5U);
                                uint _S1906 = insertBits_0(_S1905, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1906;
                            }
                        }
                        Reservoir _S1907 = withEnd(candidate_6, 0U, b_7, _S1902);
                        offer(sel_8, _S1907, _S1902 * make_float3 (scale_4) / make_float3 (density_6));
                    }
                    if(nee_3)
                    {
                        wrong_side_0 = !_S1757;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        bool _S1908 = environmentMapped_0();
                        _S1852 = _S1908;
                    }
                    else
                    {
                        _S1852 = false;
                    }
                    if(_S1852)
                    {
                        uint _S1909 = (fcptMaxBounces());
                        _S1853 = b_7 < _S1909;
                    }
                    else
                    {
                        _S1853 = false;
                    }
                    if(_S1853)
                    {
                        _S1854 = !_S1767;
                    }
                    else
                    {
                        _S1854 = false;
                    }
                    if(_S1854)
                    {
                        uint _S1910 = noiseAddress(_S1575, b_7);
                        FKRay _S1911 = ray_3;
                        FKSurface _S1912 = surface_12;
                        Facets _S1913 = facets_6;
                        ShadowContext _S1914 = context_5;
                        SkySample _S1915 = sampleSky_0(&_S1911, &_S1912, wavelength_13, _S1764, is_inside_6, _S1910, &_S1913, &_S1914);
                        float3  _S1916 = pathColor(throughput_6 * _S1915.color, spectral_weight_1, wavelength_13);
                        Reservoir candidate_7 = chain_1;
                        if(_S1791)
                        {
                            float3  _S1917 = safeDivide(_S1916, chain_throughput_1);
                            (&candidate_7)->radiance = _S1917;
                        }
                        else
                        {
                            if(_S1732)
                            {
                                candidate_7 = here_0;
                                uint _S1918 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1918;
                                (&candidate_7)->dir = _S1915.dir;
                                (&candidate_7)->radiance = _S1915.radiance;
                            }
                            else
                            {
                                uint _S1919 = insertBits_0(_S1577, b_7 + 1U, 5U, 5U);
                                uint _S1920 = insertBits_0(_S1919, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1920;
                            }
                        }
                        Reservoir _S1921 = withEnd(candidate_7, 4U, b_7, _S1916);
                        offer(sel_8, _S1921, _S1916 * make_float3 (scale_4) / make_float3 (density_6));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_8 = density_6;
        }
        if(scatter_2)
        {
            uint _S1922 = (fcptMaxBounces());
            _S1851 = b_7 <= _S1922;
        }
        else
        {
            _S1851 = false;
        }
        bool _S1923;
        bool _S1924;
        bool _S1925;
        bool straight_0;
        bool _S1926;
        bool _S1927;
        bool _S1928;
        bool _S1929;
        bool _S1930;
        bool _S1931;
        bool collides_1;
        bool _S1932;
        bool _S1933;
        bool _S1934;
        bool _S1935;
        bool _S1936;
        bool _S1937;
        bool _S1938;
        bool _S1939;
        bool _S1940;
        bool _S1941;
        uint b_10;
        float3  throughput_9;
        float3  f_14;
        float3  throughput_10;
        float3  throughput_11;
        float density_10;
        float sky_pdf_3;
        float spread_4;
        if(_S1851)
        {
            if(replay_2)
            {
                viewed_1 = _S1805;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1942 = extractBits_0(_S1547, 15U, 3U);
            uint _S1943 = extractBits_0(_S1547, 18U, 3U);
            uint _S1944 = _slang_select(_S1804, _S1943,_S1942);
            float3  _S1945 = r_9->dir;
            bool refracted_9 = _S1944 == 1U;
            SampleBSDF _S1946 = SampleBSDF_x24init_0(_S1545, _S1545, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1946;
            if(viewed_1)
            {
                uint _S1947 = extractBits_0(_S1547, 22U, 1U);
                bool _S1948 = is_inside_6 != (_S1947 == 1U);
                if(_S1948)
                {
                    return _S1546;
                }
                bool _S1949 = _S1550 == 1U;
                if(_S1949)
                {
                    float3  _S1950 = (fcptHitPosition((_S1564)));
                    throughput_9 = _S1950;
                }
                else
                {
                    throughput_9 = reconnection_0;
                }
                if(refracted_9)
                {
                    refracted_8 = true;
                }
                else
                {
                    BSDFMaterial _S1951 = _S1755;
                    bool _S1952 = isTranslucent_0(&_S1951);
                    if(_S1952)
                    {
                        refracted_8 = _S1944 == 0U;
                    }
                    else
                    {
                        refracted_8 = false;
                    }
                    if(refracted_8)
                    {
                        float3  _S1953 = (&surface_12)->smooth_n;
                        float3  _S1954 = throughput_9 - (&ray_3)->origin;
                        float3  _S1955 = _slang_select(_S1949, _S1954,_S1945);
                        wrong_side_0 = (dot_0(_S1953, _S1955) * _S1733) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_8 = wrong_side_0;
                }
                if(_S1949)
                {
                    float3  _S1956 = (&ray_3)->origin;
                    float _S1957 = (&surface_12)->geometry_offset;
                    float3  _S1958 = (&surface_12)->smooth_n;
                    float3  _S1959 = - (&surface_12)->smooth_n;
                    bool _S1960 = is_inside_6 != refracted_8;
                    float3  _S1961 = _slang_select(_S1960, _S1959,_S1958);
                    float3  _S1962 = throughput_9 - (_S1956 + make_float3 (_S1957) * _S1961);
                    float3  _S1963 = ((((_S1962)) * make_float3(rnorm3df(((_S1962)).x, ((_S1962)).y, ((_S1962)).z))));
                    f_14 = _S1963;
                }
                else
                {
                    f_14 = _S1945;
                }
                bool _S1964 = !_S1757;
                if(_S1964)
                {
                    bool _S1965 = wrongSide_0(is_inside_6, refracted_8, f_14, (&surface_12)->geometry_n);
                    wrong_side_0 = _S1965;
                }
                else
                {
                    wrong_side_0 = false;
                }
                if(wrong_side_0)
                {
                    return _S1546;
                }
                float3  _S1966 = throughput_9;
                throughput_9 = f_14;
                b_10 = _S1944;
                wrong_side_0 = false;
                f_14 = _S1966;
            }
            else
            {
                bool _S1967 = !_S1804;
                if(_S1967)
                {
                    SampleBSDF bsdf_sampled_0;
                    if(_S1757)
                    {
                        SampleBSDF _S1968 = (fcptSampleHair(((&surface_12)->hair), (_S1755.albedo), (_S1755.specular_tint), ((&ray_3)->unit_direction), ((&surface_12)->random_state)));
                        bsdf_sampled_0 = _S1968;
                    }
                    else
                    {
                        if(_S1767)
                        {
                            SampleBSDF _S1969 = sampleClosures((&ray_3)->unit_direction, (&surface_12)->smooth_n, (&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_13, _S1764.x, _S1764.y, (&surface_12)->random_state);
                            bsdf_sampled_0 = _S1969;
                        }
                        else
                        {
                            SampleBSDF _S1970 = sampleBSDF((&ray_3)->unit_direction, (&surface_12)->smooth_n, _S1755, _S1764.x, _S1764.y, facets_6, (&surface_12)->random_state, _S1821);
                            bsdf_sampled_0 = _S1970;
                        }
                    }
                    if(_S1757)
                    {
                        refracted_8 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        refracted_8 = false;
                    }
                    if(refracted_8)
                    {
                        if(replay_2)
                        {
                            return _S1546;
                        }
                        break;
                    }
                    bool _S1971 = !_S1757;
                    if(_S1971)
                    {
                        bool _S1972 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n);
                        wrong_side_0 = _S1972;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S1852 = (_S1755.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1852 = false;
                    }
                    if(_S1852)
                    {
                        _S1853 = (_S1755.roughness) > 0.0f;
                    }
                    else
                    {
                        _S1853 = false;
                    }
                    if(_S1853)
                    {
                        float _S1973 = _S1764.x;
                        float _S1974 = _S1764.y;
                        Facets _S1975 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n, _S1755, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1976 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n, _S1755, _S1973, _S1974, _S1975, (&bsdf_sampled_0)->random_state, _S1821);
                        (&bsdf_sampled_0)->unit_direction = _S1976.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1976.refracted;
                        (&bsdf_sampled_0)->throughput = _S1976.throughput;
                        (&bsdf_sampled_0)->lobe = _S1976.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1977 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n)) * (&surface_12)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1977;
                        }
                    }
                    uint _S1978 = (&bsdf_sampled_0)->lobe;
                    float3  _S1979 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1980 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1981 = (&bsdf_sampled_0)->pdf;
                    float _S1982 = _slang_select(wrong_side_0, 0.0f,_S1981);
                    (&lobe_5)->pdf = _S1982;
                    throughput_9 = _S1979;
                    b_10 = _S1978;
                    refracted_8 = _S1980;
                }
                else
                {
                    throughput_9 = _S1945;
                    b_10 = _S1944;
                    wrong_side_0 = false;
                    refracted_8 = refracted_9;
                }
                f_14 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1852 = true;
            }
            else
            {
                _S1852 = _S1804;
            }
            if(_S1852)
            {
                if(_S1757)
                {
                    SampleBSDF _S1983 = (fcptConnectHair(((&surface_12)->hair), (_S1755.albedo), (_S1755.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_5 = _S1983;
                }
                else
                {
                    float3  _S1984 = (&ray_3)->unit_direction;
                    float3  _S1985 = negate_0(_S1984);
                    float _S1986 = sign_0(_S1733);
                    float3  _S1987 = (&surface_12)->smooth_n * make_float3 (_S1986);
                    float _S1988 = dot_0(_S1987, throughput_9);
                    float _S1989 = _S1755.roughness;
                    float _S1990 = _S1989 * _S1989;
                    AnisotropicFrame _S1991 = anisotropicFrame(_S1755, _S1987);
                    SheenProfile _S1992 = sheenProfile(_S1985, _S1987, _S1755);
                    CoatFrame _S1993 = coatFrame(_S1755, _S1987);
                    float3  _S1994 = coatSeries(_S1993, _S1755);
                    float3  _S1995 = reflectedHalf(_S1984, throughput_9);
                    bool _S1996 = b_10 == 1U;
                    if(_S1996)
                    {
                        float3  _S1997 = refractedHalf(_S1984, throughput_9, (&surface_12)->smooth_n, _S1764.x, _S1764.y);
                        throughput_10 = _S1997;
                    }
                    else
                    {
                        throughput_10 = _S1995;
                    }
                    Facets _S1998 = facets_6;
                    float3  _S1999 = facets_6.coat_h;
                    bool _S2000 = (dot_0(_S1999, _S1999)) > 0.0f;
                    float3  _S2001 = _slang_select(_S2000, _S1995,_S1545);
                    float _S2002 = _S1764.x;
                    float _S2003 = _S1764.y;
                    Weights _S2004 = lobeWeights(_S1984, _S1985, _S1987, facets_6.h, _S1998.coat_h, throughput_10, _S2001, _S1991, _S1992, _S1993, _S1994, _S1755, _S2002, _S2003);
                    switch(b_10)
                    {
                    case 0U:
                        {
                            float _S2005 = diffusePDF(_S1988, (F32_abs((_S1733))), _S1755, _S2004);
                            float3  _S2006 = diffuseBSDF(throughput_9, _S1987, _S1755, _S2004);
                            density_10 = _S2005;
                            throughput_11 = _S2006;
                            break;
                        }
                    case 1U:
                        {
                            float _S2007 = dot_0(throughput_9, throughput_10);
                            float _S2008 = vndfPDF(_S1985, throughput_10, _S1987, (F32_abs((_S1733))), _S1990, _S1991, _S2004.v_dot_h);
                            float _S2009 = refractPDF(_S2007, _S2008, _S2004, _S2002, _S2003);
                            float _S2010 = maskingG1(throughput_9, _S1987, -1.0f, _S1990, _S1991);
                            float3  _S2011 = refractBSDF(_S2010, _S1755, _S2004);
                            density_10 = _S2009;
                            throughput_11 = _S2011;
                            break;
                        }
                    case 4U:
                        {
                            float _S2012 = sheenVelvetPDF(_S1988, (F32_abs((_S1733))), _S2004);
                            float3  _S2013 = sheenVelvetBSDF(throughput_9, _S1985, _S1995, _S1987, _S1755, _S2004);
                            density_10 = _S2012;
                            throughput_11 = _S2013;
                            break;
                        }
                    case 5U:
                        {
                            float _S2014 = coatPDF(_S1985, _S2001, _S1993, _S2004);
                            float3  _S2015 = coatBSDF(_S2004);
                            density_10 = _S2014;
                            throughput_11 = _S2015;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S2016 = toonProfile(_S1985, _S1987, _S1755);
                            float _S2017 = toonPDF(throughput_9, _S1987, _S2016, _S2004);
                            float3  _S2018 = toonBSDF(throughput_9, _S1987, _S2016, _S2004);
                            density_10 = _S2017;
                            throughput_11 = _S2018;
                            break;
                        }
                    default:
                        {
                            float _S2019 = vndfPDF(_S1985, throughput_10, _S1987, (F32_abs((_S1733))), _S1990, _S1991, _S2004.v_dot_h);
                            float _S2020 = reflectPDF(_S2019, _S2004);
                            float _S2021 = maskingG1(throughput_9, _S1987, 1.0f, _S1990, _S1991);
                            float3  _S2022 = reflectBSDF(_S2021, _S2004);
                            density_10 = _S2020;
                            throughput_11 = _S2022;
                            break;
                        }
                    }
                    bool _S2023 = density_10 > 0.0f;
                    if(_S2023)
                    {
                        SampleBSDF _S2024 = SampleBSDF_x24init_0(throughput_9, throughput_11, (&surface_12)->random_state, _S1996, b_10, density_10);
                        lobe_5 = _S2024;
                    }
                }
            }
            bool _S2025 = b_10 == 0U;
            if(_S2025)
            {
                _S1853 = true;
            }
            else
            {
                _S1853 = b_10 == 4U;
            }
            if(_S1853)
            {
                _S1854 = true;
            }
            else
            {
                _S1854 = b_10 == 6U;
            }
            bool _S2026 = b_10 == 5U;
            float _S2027 = _slang_select(_S2026, _S1755.coat_roughness,_S1755.roughness);
            bool _S2028 = !_S1757;
            if(_S2028)
            {
                _S1923 = !_S1854;
            }
            else
            {
                _S1923 = false;
            }
            if(_S1923)
            {
                bool _S2029 = _S2027 == 0.0f;
                if(_S2029)
                {
                    _S1924 = true;
                }
                else
                {
                    bool _S2030 = b_10 == 1U;
                    if(_S2030)
                    {
                        _S1924 = (_S1764.x) == (_S1764.y);
                    }
                    else
                    {
                        _S1924 = false;
                    }
                }
            }
            else
            {
                _S1924 = false;
            }
            if(_S2028)
            {
                _S1925 = b_10 == 1U;
            }
            else
            {
                _S1925 = false;
            }
            if(_S1925)
            {
                straight_0 = (_S1755.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1926 = _S2028;
            }
            else
            {
                _S1926 = false;
            }
            if(_S1926)
            {
                _S1927 = b_10 == 1U;
            }
            else
            {
                _S1927 = false;
            }
            if(_S1927)
            {
                _S1928 = (_S1764.x) == (_S1764.y);
            }
            else
            {
                _S1928 = false;
            }
            BSDFMaterial _S2031 = _S1755;
            bool _S2032 = isTranslucent_0(&_S2031);
            if(_S2032)
            {
                _S1929 = _S2025;
            }
            else
            {
                _S1929 = false;
            }
            if(_S1929)
            {
                _S1930 = (dot_0(throughput_9, (&surface_12)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1930 = false;
            }
            if(nee_3)
            {
                _S1931 = !_S1924;
            }
            else
            {
                _S1931 = false;
            }
            if(_S1931)
            {
                collides_1 = !wrong_side_0;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                float _S2033 = (&lobe_5)->pdf;
                float3  _S2034 = (&ray_3)->origin;
                float3  _S2035 = (&surface_12)->smooth_n;
                float3  _S2036 = _slang_select(_S1761, _S1545,_S2035);
                float3  _S2037 = (&ray_3)->origin;
                float _S2038 = (&surface_12)->geometry_offset;
                float3  _S2039 = (&surface_12)->smooth_n;
                float3  _S2040 = - (&surface_12)->smooth_n;
                float3  _S2041 = _slang_select(_S1930, _S2040,_S2039);
                NEEVertex _S2042 = NEEVertex_x24init_0(false, _S2033, _S2034, _S2036, _S2037 + make_float3 (_S2038) * _S2041);
                nee_vertex_1 = _S2042;
            }
            else
            {
                if(_S1757)
                {
                    _S1932 = true;
                }
                else
                {
                    _S1932 = b_10 != 1U;
                }
                if(_S1932)
                {
                    _S1933 = true;
                }
                else
                {
                    _S1933 = (_S1764.x) != (_S1764.y);
                }
                if(_S1933)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            bool _S2043 = !_S1767;
            if(_S2043)
            {
                _S1932 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S1932 = false;
            }
            if(_S1932)
            {
                if(_S1854)
                {
                    _S1933 = true;
                }
                else
                {
                    _S1933 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1933 = false;
            }
            if(_S2043)
            {
                _S1934 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S1934 = false;
            }
            if(_S1934)
            {
                if(_S1854)
                {
                    _S1935 = true;
                }
                else
                {
                    _S1935 = _S2027 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1935 = false;
            }
            if(_S1804)
            {
                bool _S2044 = !_S1933;
                if(_S2044)
                {
                    return _S1546;
                }
                bool _S2045 = _S1551 != 1U;
                if(_S2045)
                {
                    _S1936 = _S1551 != 2U;
                }
                else
                {
                    _S1936 = false;
                }
                if(_S1936)
                {
                    if(_S1812)
                    {
                        passes_0 = _S1559;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S2046 = (&lobe_5)->pdf;
                        float _S2047 = _slang_select(nee_3, _S2046,0.0f);
                        float _S2048 = escapeWeight_0(_S2047, _S1945);
                        density_10 = _S2048;
                    }
                    else
                    {
                        density_10 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_9->radiance * make_float3 (density_10) / make_float3 (r_9->jac), density_8 * (&lobe_5)->pdf / r_9->jac);
                }
                float3  _S2049 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S2050 = density_8 * (&lobe_5)->pdf;
                throughput_10 = _S2049;
                density_10 = _S2050;
            }
            else
            {
                throughput_10 = throughput_7;
                density_10 = density_8;
            }
            uint _S2051 = (fcptLayers((hit_4)));
            bool _S2052 = _S2051 > 1U;
            if(_S2052)
            {
                _S1936 = (b_10 == 1U) != passes_0;
            }
            else
            {
                _S1936 = false;
            }
            if(viewed_1)
            {
                _S1937 = _S1936;
            }
            else
            {
                _S1937 = false;
            }
            if(_S1937)
            {
                return _S1546;
            }
            if(replay_2)
            {
                _S1938 = b_7 <= _S1563;
            }
            else
            {
                _S1938 = false;
            }
            if(_S1938)
            {
                _S1939 = _S1732;
            }
            else
            {
                _S1939 = false;
            }
            if(_S1939)
            {
                _S1940 = _S1933;
            }
            else
            {
                _S1940 = false;
            }
            if(_S1940)
            {
                _S1941 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1941 = !_S1935;
                }
                else
                {
                    _S1941 = false;
                }
            }
            if(_S1941)
            {
                return _S1546;
            }
            if(viewed_1)
            {
                float3  _S2053 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S2054 = (&lobe_5)->pdf;
                throughput_11 = _S2053;
                sky_pdf_3 = _S2054;
            }
            else
            {
                float3  _S2055 = throughput_10 * max_0((&lobe_5)->throughput, _S1545);
                throughput_11 = _S2055;
                sky_pdf_3 = density_10;
            }
            bool _S2056;
            if(_S1776)
            {
                _S2056 = !_S1791;
            }
            else
            {
                _S2056 = false;
            }
            bool _S2057;
            if(_S2056)
            {
                _S2057 = _S1732;
            }
            else
            {
                _S2057 = false;
            }
            bool _S2058;
            if(_S2057)
            {
                _S2058 = _S1933;
            }
            else
            {
                _S2058 = false;
            }
            float3  chain_throughput_2;
            if(_S2058)
            {
                chain_1 = here_0;
                uint _S2059 = insertBits_0((&chain_1)->path, b_10, 18U, 3U);
                uint _S2060 = _slang_select(nee_3, 1U,0U);
                uint _S2061 = insertBits_0(_S2059, _S2060, 21U, 1U);
                (&chain_1)->path = _S2061;
                float _S2062 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S2062;
                (&chain_1)->dir = throughput_9;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S2063 = Vertex_x24init_0(_S1935, b_10, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_12)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S2063;
            float _S2064 = (&lobe_5)->pdf;
            bool _S2065 = b_10 == 1U;
            bool _S2066;
            if(_S2065)
            {
                _S2066 = (_S1764.x) == (_S1764.y);
            }
            else
            {
                _S2066 = false;
            }
            float sky_pdf_4 = _slang_select(_S2066, sky_pdf_1,_S2064);
            float sky_pdf_5 = _slang_select(_S1767, 0.0f,sky_pdf_4);
            float _S2067 = _slang_select(_S1757, 0.0f,sky_pdf_5);
            float _S2068 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S2069 = !_S1924;
            float _S2070 = _slang_select(_S2069, _S2068,0.0f);
            float _S2071 = spread_1 + _S2070;
            bool _S2072;
            if(refracted_8)
            {
                _S2072 = !_S1930;
            }
            else
            {
                _S2072 = false;
            }
            bool is_inside_7;
            if(_S2072)
            {
                bool _S2073 = !is_inside_6;
                is_inside_7 = _S2073;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S2074 = surface_12;
            bool _S2075 = boundsVolume_0(&_S2074);
            bool _S2076;
            if(_S2075)
            {
                _S2076 = !_S1936;
            }
            else
            {
                _S2076 = false;
            }
            if(_S2076)
            {
                FKSurface faced_2 = surface_12;
                float3  _S2077 = (&surface_12)->geometry_n;
                float3  _S2078 = - (&surface_12)->geometry_n;
                float3  _S2079 = _slang_select(turned_1, _S2078,_S2077);
                (&faced_2)->geometry_n = _S2079;
                FKMedium _S2080 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2081 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2082 = faced_2;
                FKMedium _S2083 = _S2080;
                FKMedium _S2084 = _S2081;
                MediumSides _S2085 = mediumSides_0(&_S2082, &_S2083, filling_2, (&ray_3)->unit_direction, &_S2084);
                bool _S2086 = ((dot_0(throughput_9, (&surface_12)->geometry_n)) > 0.0f) == ((dot_0((&surface_12)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2087 = _slang_select(_S2086, _S2085.front.scatter,_S2085.behind.scatter);
                scatter_in_0 = _S2087;
                float3  _S2088 = scatter_in_0;
                float _S2089 = upsample(scatter_in_0, wavelength_13);
                float3  _S2090 = make_float3 (_S2089);
                float3  _S2091 = _slang_select(_S1799, _S2090,_S2088);
                scatter_in_0 = _S2091;
                float3  _S2092 = _slang_select(_S2086, _S2085.front.extinction,_S2085.behind.extinction);
                extinction_in_0 = _S2092;
                float3  _S2093 = extinction_in_0;
                float _S2094 = upsample(extinction_in_0, wavelength_13);
                float3  _S2095 = make_float3 (_S2094);
                float3  _S2096 = _slang_select(_S1799, _S2095,_S2093);
                extinction_in_0 = _S2096;
                float _S2097 = _slang_select(_S2086, _S2085.front.g,_S2085.behind.g);
                g_in_0 = _S2097;
                uint _S2098 = _S2085.fillings.x;
                uint _S2099 = _S2085.fillings.y;
                uint _S2100 = _slang_select(_S2086, _S2099,_S2098);
                bool _S2101 = (fcptVaryingUsed());
                uint _S2102 = _slang_select(_S2101, _S2100,4294967295U);
                filling_2 = _S2102;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2103 = !_S1936;
            if(_S2103)
            {
                float _S2104 = (&surface_12)->geometry_offset;
                float _S2105 = _slang_select(straight_0, 0.0f,_S2104);
                float3  _S2106 = (&surface_12)->smooth_n;
                float3  _S2107 = - (&surface_12)->smooth_n;
                bool _S2108 = is_inside_7 != _S1930;
                float3  _S2109 = _slang_select(_S2108, _S2107,_S2106);
                float3  _S2110 = (&ray_3)->origin + make_float3 (_S2105) * _S2109;
                (&ray_3)->origin = _S2110;
            }
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_10 = sky_pdf_3;
            passes_0 = _S1936;
            viewed_1 = _S1928;
            sky_pdf_3 = _S2067;
            spread_4 = _S2071;
            reconnection_0 = f_14;
            is_inside_5 = is_inside_7;
        }
        else
        {
            (&prev_1)->rough = false;
            (&prev_1)->pdf = 0.0f;
            throughput_10 = throughput_7;
            density_10 = density_8;
            passes_0 = false;
            viewed_1 = viewed_0;
            sky_pdf_3 = 0.0f;
            spread_4 = spread_1;
            straight_0 = false;
            is_inside_5 = is_inside_6;
        }
        uint _S2111 = (fcptMaxBounces());
        bool _S2112 = b_7 >= _S2111;
        if(_S2112)
        {
            if(nee_3)
            {
                refracted_8 = true;
            }
            else
            {
                refracted_8 = !scatter_2;
            }
            if(refracted_8)
            {
                wrong_side_0 = true;
            }
            else
            {
                uint _S2113 = (fcptMaxBounces());
                wrong_side_0 = b_7 > _S2113;
            }
            refracted_8 = wrong_side_0;
        }
        else
        {
            refracted_8 = false;
        }
        if(replay_2)
        {
            wrong_side_0 = refracted_8;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            return _S1546;
        }
        float density_11;
        if(_S1776)
        {
            if(collides_0)
            {
                float3  _S2114 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_13);
                Reservoir candidate_8 = chain_1;
                uint _S2115 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2116 = _S2115 == 1U;
                if(_S2116)
                {
                    float3  _S2117 = safeDivide(_S2114, chain_throughput_1);
                    (&candidate_8)->radiance = _S2117;
                }
                Reservoir _S2118 = withEnd(candidate_8, 2U, b_7, _S2114);
                offer(sel_8, _S2118, _S2114 * make_float3 (scale_4) / make_float3 (density_10));
            }
            if(collides_0)
            {
                _S1852 = true;
            }
            else
            {
                _S1852 = scatter_2;
            }
            if(_S1852)
            {
                float _S2119 = survivalProbability(abs_0(throughput_10), density_10);
                density_11 = _S2119;
            }
            else
            {
                density_11 = 1.0f;
            }
            if(refracted_8)
            {
                _S1853 = true;
            }
            else
            {
                bool _S2120 = density_11 < 1.0f;
                if(_S2120)
                {
                    uint _S2121 = noiseAddress(_S1575, b_7);
                    Random _S2122 = draw(_S2121, 8U);
                    _S1853 = density_11 < (_S2122.value);
                }
                else
                {
                    _S1853 = false;
                }
            }
            if(_S1853)
            {
                break;
            }
            float _S2123 = density_10 * density_11;
            density_11 = _S2123;
        }
        else
        {
            density_11 = density_10;
        }
        uint _S2124 = layer_1 ^ 1U;
        uint _S2125 = _slang_select(passes_0, _S2124,0U);
        if(passes_0)
        {
            (&prev_1)->rough = false;
            (&hit_4)->distance = 0.0f;
            b_10 = b_7;
            viewed_0 = viewed_1;
            throughput_3 = throughput_10;
            density_6 = density_11;
            sky_pdf_1 = sky_pdf_3;
            spread_1 = spread_4;
            uint _S2126 = b_10 + 1U;
            raster_1 = _S1694;
            b_7 = _S2126;
            layer_1 = _S2125;
            continue;
        }
        if(straight_0)
        {
            _S1852 = true;
        }
        else
        {
            _S1852 = _S1757;
        }
        if(_S1852)
        {
            _S1853 = true;
        }
        else
        {
            _S1853 = collides_0;
        }
        bool _S2127 = !_S1853;
        if(_S2127)
        {
            hit_4 = _S1822;
        }
        FKRay _S2128 = ray_3;
        float _S2129 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S1854 = _S1805;
        }
        else
        {
            _S1854 = false;
        }
        if(_S1854)
        {
            _S1923 = _S1550 == 1U;
        }
        else
        {
            _S1923 = false;
        }
        float _S2130 = _slang_select(_S1923, _S2129,4.294967296e+09f);
        FKHit _S2131 = (fcptTraverseInstanceBVH((_S2128), (_S1701), (_S2130), (!_S1757), (hit_4), (viewed_1)));
        hit_4 = _S2131;
        if(replay_2)
        {
            _S1924 = _S1805;
        }
        else
        {
            _S1924 = false;
        }
        if(_S1924)
        {
            _S1925 = _S1550 == 1U;
        }
        else
        {
            _S1925 = false;
        }
        if(_S1925)
        {
            _S1926 = ((&hit_4)->instance_index) == (_S1564.instance_index);
        }
        else
        {
            _S1926 = false;
        }
        if(_S1926)
        {
            _S1927 = ((&hit_4)->triangle_index) == (_S1564.triangle_index);
        }
        else
        {
            _S1927 = false;
        }
        if(_S1927)
        {
            (&hit_4)->uv = _S1564.uv;
            float _S2132 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2132;
        }
        if(replay_2)
        {
            _S1928 = _S1805;
        }
        else
        {
            _S1928 = false;
        }
        if(_S1928)
        {
            _S1929 = _S1550 == 3U;
        }
        else
        {
            _S1929 = false;
        }
        if(_S1929)
        {
            _S1930 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1930 = false;
        }
        if(_S1930)
        {
            return _S1546;
        }
        Reservoir _S2133 = chain_1;
        uint _S2134 = filling_2;
        for(;;)
        {
            bool _S2135 = (fcptVaryingUsed());
            if(_S2135)
            {
                _S1931 = _S2134 != 4294967295U;
            }
            else
            {
                _S1931 = false;
            }
            if(_S1931)
            {
                float _S2136 = (fcptMajorant((_S2134)));
                bool _S2137 = _S2136 > 0.0f;
                collides_1 = _S2137;
            }
            else
            {
                bool _S2138 = any_1(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2138;
            }
            if(replay_2)
            {
                _S1932 = _S1805;
            }
            else
            {
                _S1932 = false;
            }
            if(_S1932)
            {
                _S1933 = _S1550 == 1U;
            }
            else
            {
                _S1933 = false;
            }
            if(_S1933)
            {
                _S1934 = collides_1;
            }
            else
            {
                _S1934 = false;
            }
            if(_S1934)
            {
                ended_0 = _S1546;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_7 = density_11;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S1935 = true;
                break;
            }
            bool _S2139 = (&prev_1)->rough;
            if(_S2139)
            {
                _S1935 = !collides_1;
            }
            else
            {
                _S1935 = false;
            }
            (&prev_1)->rough = _S1935;
            uint _S2140 = b_7 + 320U;
            bool _S2141 = b_7 == 4294967295U;
            uint _S2142 = _slang_select(_S2141, 384U,_S2140);
            uint _S2143 = stream(_S1575, _S2142);
            uint tracking_1 = _S2143;
            weight_2 = throughput_4;
            glowed_0 = _S1545;
            b_10 = b_7;
            throughput_11 = throughput_10;
            density_7 = density_11;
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
                    _S1544 = int(2);
                    break;
                }
                float _S2144 = (&hit_4)->distance;
                if(_S1931)
                {
                    float3  _S2145 = (&ray_3)->origin;
                    float3  _S2146 = (&ray_3)->unit_direction;
                    float _S2147 = (&hit_4)->distance;
                    bool _S2148 = b_10 == 4294967295U;
                    uint _S2149 = _slang_select(_S2148, 0U,b_10);
                    uint _S2150 = (&prev_1)->lobe;
                    uint _S2151 = _slang_select(_S2148, 3U,_S2150);
                    float _S2152 = (fcptTrackMedium((_S2134), (_S2145), (_S2146), (_S2147), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2149), (_S2151), (_S2148)));
                    spread_3 = _S2152;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2153 = noiseAddress(_S1575, b_10);
                        Random _S2154 = draw(_S2153, 10U);
                        float _S2155 = 3.0f * _S2154.value;
                        uint _S2156 = (U32_min((uint(_S2155)), (2U)));
                        float _S2157 = - (F32_log((1.0f - (_S2155 - float(_S2156))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2156);
                        spread_3 = _S2157;
                    }
                    else
                    {
                        spread_3 = _S2144;
                    }
                }
                bool _S2158 = !(spread_3 < ((&hit_4)->distance));
                if(_S2158)
                {
                    _S1544 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1931)
                {
                    _S1936 = _S1776;
                }
                else
                {
                    _S1936 = false;
                }
                if(_S1936)
                {
                    uint _S2159 = b_10 + 1U;
                    uint _S2160 = (fcptMaxBounces());
                    _S1937 = _S2159 <= _S2160;
                }
                else
                {
                    _S1937 = false;
                }
                if(_S1937)
                {
                    float3  _S2161 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_13);
                    float3  _S2162 = _S2161 / make_float3 (density_7);
                    float3  _S2163 = sel_8->glow + _S2162;
                    sel_8->glow = _S2163;
                }
                else
                {
                }
                glowed_0 = _S1545;
                uint b_11 = b_10 + 1U;
                uint _S2164 = (fcptMaxBounces());
                bool _S2165 = b_11 > _S2164;
                if(_S2165)
                {
                    _S1544 = int(1);
                    ended_0 = _S1546;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S2166 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2166;
                bool _S2167 = !_S1931;
                if(_S2167)
                {
                    float3  _S2168 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2169 = throughput_11 * _S2168;
                    throughput_9 = _S2169;
                }
                else
                {
                    if(_S1799)
                    {
                        float _S2170 = upsample(weight_2, wavelength_13);
                        float3  _S2171 = throughput_11 * make_float3 (_S2170);
                        throughput_9 = _S2171;
                    }
                    else
                    {
                        float3  _S2172 = throughput_11 * weight_2;
                        throughput_9 = _S2172;
                    }
                }
                uint _S2173 = stream(_S1575, b_11 + 320U);
                tracking_1 = _S2173;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2174 = spread_2 + 3.14159274101257324f;
                if(_S1776)
                {
                    _S1938 = true;
                }
                else
                {
                    bool _S2175 = b_11 == _S1563;
                    if(_S2175)
                    {
                        _S1938 = _S2167;
                    }
                    else
                    {
                        _S1938 = false;
                    }
                }
                if(_S1938)
                {
                    float3  _S2176 = (&ray_3)->origin;
                    float3  _S2177 = (&ray_3)->unit_direction;
                    float3  _S2178 = (&ray_3)->unit_direction;
                    uint _S2179 = noiseAddress(_S1575, b_11);
                    float3  _S2180 = extinction_in_0;
                    float3  _S2181 = extinction_in_0;
                    uint2  _S2182 = make_uint2 (_S2134);
                    float3  _S2183 = (&ray_3)->unit_direction;
                    uint _S2184 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2185 = _S1822;
                    ShadowContext _S2186 = ShadowContext_x24init_0(_S2180, _S2181, _S2182, _S2183, b_11, _S2184, false, spread_3, width_8, &_S2185, false);
                    ShadowContext _S2187 = _S2186;
                    TreeSample _S2188 = sampleLightTree_0(_S2176, _S2177, _S2178, 0.0f, true, _S2179, &_S2187);
                    float _S2189 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2188.dir));
                    uint _S2190 = (fcptMaxBounces());
                    bool _S2191 = b_11 < _S2190;
                    if(_S2191)
                    {
                        _S1939 = (_S2188.density) > 0.0f;
                    }
                    else
                    {
                        _S1939 = false;
                    }
                    float _S2192 = _slang_select(_S1939, _S2189,0.0f);
                    float3  _S2193 = throughput_9 * _S2188.radiance;
                    float _S2194 = powerHeuristic(_S2188.density, _S2192);
                    float3  _S2195 = pathColor(_S2193 * make_float3 (_S2189 * _S2194), spectral_weight_1, wavelength_13);
                    f_14 = _S2195;
                }
                else
                {
                    f_14 = _S1545;
                }
                if(replay_2)
                {
                    _S1939 = b_11 == _S1563;
                }
                else
                {
                    _S1939 = false;
                }
                if(_S1939)
                {
                    bool _S2196 = _S1550 == 2U;
                    if(_S2196)
                    {
                        float _S2197 = resamplingTarget(f_14);
                        _S1940 = _S2197 > 0.0f;
                    }
                    else
                    {
                        _S1940 = false;
                    }
                    if(_S1940)
                    {
                        Shift _S2198 = Shift_x24init_0(f_14, 1.0f);
                        _S1544 = int(1);
                        ended_0 = _S2198;
                        spread_3 = _S2174;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1544 = int(1);
                    ended_0 = _S1546;
                    spread_3 = _S2174;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    uint _S2199 = (fcptMaxBounces());
                    _S1940 = b_11 >= _S2199;
                }
                else
                {
                    _S1940 = false;
                }
                if(_S1940)
                {
                    _S1544 = int(1);
                    ended_0 = _S1546;
                    spread_3 = _S2174;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1776)
                {
                    Reservoir candidate_9 = _S2133;
                    uint _S2200 = extractBits_0(_S2133.path, 24U, 8U);
                    uint _S2201 = insertBits_0(0U, _S2200, 24U, 8U);
                    uint _S2202 = extractBits_0(_S2133.path, 10U, 2U);
                    bool _S2203 = _S2202 == 1U;
                    if(_S2203)
                    {
                        float3  _S2204 = safeDivide(f_14, chain_throughput_1);
                        (&candidate_9)->radiance = _S2204;
                    }
                    else
                    {
                        uint _S2205 = insertBits_0(_S2201, b_11 + 1U, 5U, 5U);
                        uint _S2206 = insertBits_0(_S2205, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2206;
                    }
                    Reservoir _S2207 = withEnd(candidate_9, 0U, b_11, f_14);
                    offer(sel_8, _S2207, f_14 * make_float3 (scale_4) / make_float3 (density_7));
                    float _S2208 = survivalProbability(abs_0(throughput_9), density_7);
                    uint _S2209 = (fcptMaxBounces());
                    bool _S2210 = b_11 >= _S2209;
                    if(_S2210)
                    {
                        _S1941 = true;
                    }
                    else
                    {
                        bool _S2211 = _S2208 < 1.0f;
                        if(_S2211)
                        {
                            uint _S2212 = noiseAddress(_S1575, b_11);
                            Random _S2213 = draw(_S2212, 8U);
                            _S1941 = _S2208 < (_S2213.value);
                        }
                        else
                        {
                            _S1941 = false;
                        }
                    }
                    if(_S1941)
                    {
                        _S1544 = int(1);
                        ended_0 = _S1546;
                        spread_3 = _S2174;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2214 = density_7 * _S2208;
                    density_7 = _S2214;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2215 = noiseAddress(_S1575, b_11);
                float3  _S2216 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2215, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2216;
                NEEVertex _S2217 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1545, (&ray_3)->origin);
                nee_vertex_1 = _S2217;
                Vertex _S2218 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2218;
                float _S2219 = (&prev_1)->pdf;
                FKRay _S2220 = ray_3;
                FKHit _S2221 = (fcptTraverseInstanceBVH((_S2220), (true), (4.294967296e+09f), (false), (_S1822), (false)));
                hit_4 = _S2221;
                b_10 = b_11;
                throughput_11 = throughput_9;
                spread_2 = _S2174;
                width_4 = width_8;
                sky_pdf_2 = _S2219;
            }
            if(_S1544 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S1935 = true;
                break;
            }
            ended_0 = _S1546;
            throughput_9 = throughput_11;
            _S1935 = false;
            break;
        }
        if(_S1935)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1936 = b_10 == b_7;
        }
        else
        {
            _S1936 = false;
        }
        bool _S2222 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2222)
        {
            uint _S2223 = (fcptMaxBounces());
            bool _S2224 = b_10 >= _S2223;
            if(_S2224)
            {
                passes_0 = !straight_0;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return _S1546;
            }
            Reservoir _S2225 = chain_1;
            FKRay _S2226 = ray_3;
            Vertex _S2227 = prev_1;
            NEEVertex _S2228 = nee_vertex_1;
            Shift _S2229 = escape_0(r_9, replay_2, _S1563, _S1550, _S1548, _S1551, scale_4, _S1577, &_S2225, chain_throughput_1, b_10, &_S2226, throughput_9, density_7, &_S2227, &_S2228, sky_pdf_2, spectral_weight_1, wavelength_13, sel_8);
            return _S2229;
        }
        FKHit _S2230 = hit_4;
        uint _S2231 = filling_2;
        float3  _S2232 = scatter_in_0;
        float3  _S2233 = extinction_in_0;
        float3  _S2234 = weight_2;
        float3  _S2235 = glowed_0;
        uint _S2236 = (fcptMaxBounces());
        bool _S2237 = b_10 >= _S2236;
        float3  _S2238 = _slang_select(_S2237, _S1545,_S2235);
        float3  _S2239 = (&ray_3)->origin + make_float3 (_S2230.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2239;
        bool _S2240 = (fcptVaryingUsed());
        if(_S2240)
        {
            _S1937 = _S2231 != 4294967295U;
        }
        else
        {
            _S1937 = false;
        }
        if(_S1937)
        {
            if(_S1776)
            {
                float3  _S2241 = pathColor(throughput_9 * _S2238, spectral_weight_1, wavelength_13);
                float3  _S2242 = _S2241 / make_float3 (density_7);
                float3  _S2243 = sel_8->glow + _S2242;
                sel_8->glow = _S2243;
            }
            else
            {
            }
            float3  _S2244 = throughput_9 * _S2234;
            throughput_11 = _S2244;
        }
        else
        {
            bool _S2245 = any_1(_S2233 > _S1545);
            if(_S2245)
            {
                float3  _S2246 = flightWeight_0(_S2232, _S2233, _S2230.distance, false);
                float3  _S2247 = throughput_9 * _S2246;
                throughput_11 = _S2247;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2230.distance;
        viewed_0 = _S1936;
        width_3 = width_9;
        throughput_3 = throughput_11;
        density_6 = density_7;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2126 = b_10 + 1U;
        raster_1 = _S1694;
        b_7 = _S2126;
        layer_1 = _S2125;
    }
    return _S1546;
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
        *_slang_vector_get_element_ptr(&result_16, i_28) = (F32_tan((_slang_vector_get_element(x_25, i_28))));
        i_28 = i_28 + int(1);
    }
    return result_16;
}

static __device__ float3  acos_0(float3  x_26)
{
    float3  result_17;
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
        *_slang_vector_get_element_ptr(&result_17, i_29) = (F32_acos((_slang_vector_get_element(x_26, i_29))));
        i_29 = i_29 + int(1);
    }
    return result_17;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2248 = pcg(state_4);
    Random _S2249 = pcg(_S2248.state);
    float _S2250 = 6.28318548202514648f * _S2248.value;
    float _S2251 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2249.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2249.state, _S2251 * (F32_cos((_S2250))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2252;
    (&_S2252)->state = state_5;
    (&_S2252)->value = value_2;
    return _S2252;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2253 = normal_distribution(state_6);
    Random _S2254 = normal_distribution(_S2253.state);
    Random _S2255 = normal_distribution(_S2254.state);
    float3  _S2256 = make_float3 (_S2253.value, _S2254.value, _S2255.value);
    float3  _S2257 = ((((_S2256)) * make_float3(rnorm3df(((_S2256)).x, ((_S2256)).y, ((_S2256)).z))));
    return RandomSphere_x24init_0(_S2255.state, _S2257);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_16)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2258 = (F32_abs((dot_0(n_16, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2258)
    {
        float3  _S2259 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2259;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2260 = cross_0(n_16, a_11);
    float3  _S2261 = ((((_S2260)) * make_float3(rnorm3df(((_S2260)).x, ((_S2260)).y, ((_S2260)).z))));
    float3  _S2262 = cross_0(n_16, _S2261);
    return make_float3 (dot_0(v_12, _S2261), dot_0(v_12, n_16), dot_0(v_12, _S2262));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_12;
    float3  _S2263 = p1_0 - p0_0;
    float3  _S2264 = p2_0 - p0_0;
    float2  _S2265 = uv1_0 - uv0_0;
    float2  _S2266 = uv2_0 - uv0_0;
    float _S2267 = _S2265.x;
    float _S2268 = _S2266.y;
    float _S2269 = _S2265.y;
    float _S2270 = _S2266.x;
    float _S2271 = _S2267 * _S2268 - _S2269 * _S2270;
    float _S2272 = 1.0f / _S2271;
    float3  t_13 = (_S2263 * make_float3 (_S2268) - _S2264 * make_float3 (_S2269)) * make_float3 (_S2272);
    float3  _S2273 = (_S2264 * make_float3 (_S2267) - _S2263 * make_float3 (_S2270)) * make_float3 (_S2272);
    for(;;)
    {
        float3  _S2274 = t_13 - n_17 * make_float3 (dot_0(n_17, t_13));
        bool _S2275 = (dot_0(_S2274, _S2274)) > 0.0f;
        if(_S2275)
        {
            float3  _S2276 = ((((_S2274)) * make_float3(rnorm3df(((_S2274)).x, ((_S2274)).y, ((_S2274)).z))));
            t_12 = _S2276;
            break;
        }
        float3  _S2277 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2278 = ((((_S2277)) * make_float3(rnorm3df(((_S2277)).x, ((_S2277)).y, ((_S2277)).z))));
        t_12 = _S2278;
        break;
    }
    bool _S2279 = (dot_0(cross_0(n_17, t_12), _S2273)) > 0.0f;
    if(_S2279)
    {
        float3  _S2280 = negate_0(t_12);
        t_12 = _S2280;
    }
    float3  _S2281 = cross_0(n_17, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2281, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S2282 = t1_0 - t0_0;
    float3  _S2283 = t2_2 - t0_0;
    float3  _S2284 = t2_2 - t1_0;
    float _S2285 = (F32_min((length_0(_S2282)), ((F32_min((length_0(_S2283)), (length_0(_S2284)))))));
    float3  _S2286 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2287 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2288 = dot_0(geometry_n_4, _S2287);
    float3  _S2289 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2290 = dot_0(geometry_n_4, _S2289);
    float3  _S2291 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2292 = acos_0(min_1(abs_0(make_float3 (_S2288, _S2290, dot_0(geometry_n_4, _S2291))), make_float3 (1.0f)));
    float3  _S2293 = clamp_1(tan_0(_S2292), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2286 * _S2293, uvw_0), 0.0f, _S2285 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2294 = transmission_2 > 0.0f;
    bool _S2295;
    if(_S2294)
    {
        _S2295 = true;
    }
    else
    {
        float _S2296 = rgb_to_greyscale(translucent_1);
        _S2295 = _S2296 > 0.0f;
    }
    return _S2295;
}

__device__ Weights normalWeights(float3  in_dir_16, float3  n_18, BSDFMaterial material_29, float eta_i_13, float eta_o_12)
{
    float3  _S2297 = negate_0(in_dir_16);
    float _S2298 = sign_0(dot_0(n_18, _S2297));
    float3  _S2299 = n_18 * make_float3 (_S2298);
    CoatFrame _S2300 = coatFrame(material_29, _S2299);
    float3  _S2301 = make_float3 (0.0f);
    bool _S2302 = (material_29.coat) > 0.0f;
    float3  _S2303 = _slang_select(_S2302, _S2300.normal,_S2301);
    AnisotropicFrame _S2304 = anisotropicFrame(material_29, _S2299);
    SheenProfile _S2305 = sheenProfile(_S2297, _S2299, material_29);
    float3  _S2306 = coatSeries(_S2300, material_29);
    Weights _S2307 = lobeWeights(in_dir_16, _S2297, _S2299, _S2299, _S2303, _S2299, _S2303, _S2304, _S2305, _S2300, _S2306, material_29, eta_i_13, eta_o_12);
    return _S2307;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_19, float u_6)
{
    uint _S2308 = wavelengthStratum(pixel_1, n_19);
    return (float(_S2308) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_30)
{
    return make_float3 (material_30.transmission * (1.0f - material_30.metallic)) * sqrt_0(material_30.albedo);
}

__device__ float hairRow(float3  in_dir_17, float3  t_14, float3  out_dir_4, uint p_16, float w_20, float alpha_9, uint nt_0)
{
    uint _S2309 = p_16 % 4U;
    float _S2310 = w_20 * HAIR_WIDTHS_0[_S2309];
    float _S2311 = (F32_asin((clamp_0(dot_0(out_dir_4, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_17, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2309] * alpha_9;
    return ((F32_asinh((_S2311 / _S2310))) / (F32_asinh((3.14159274101257324f / _S2310))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_18, float3  t_15, float3  out_dir_5, uint np_0)
{
    float3  _S2312 = worldToTangent(out_dir_5, t_15);
    float3  _S2313 = worldToTangent(in_dir_18, t_15);
    return (F32_frac((((F32_atan2((_S2312.z), (_S2312.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2313.z), (1.17549435082228751e-38f - _S2313.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_19, float3  t_16, uint p_17, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2314 = worldToTangent(in_dir_19, t_16);
    uint _S2315 = p_17 % 4U;
    float _S2316 = w_21 * HAIR_WIDTHS_0[_S2315];
    float _S2317 = (F32_asin((clamp_0(dot_0(in_dir_19, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2315] * alpha_10 + _S2316 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2316))))));
    float _S2318 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2314.z), (1.17549435082228751e-38f - _S2314.x)));
    float _S2319 = (F32_cos((_S2317)));
    float3  _S2320 = tangentToWorld(make_float3 (_S2319 * (F32_cos((_S2318))), (F32_sin((_S2317))), _S2319 * (F32_sin((_S2318)))), t_16);
    return _S2320;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_31, float coverage_1)
{
    float3  _S2321 = make_float3 (0.0f);
    bool _S2322 = (material_31.ior) == 1.0f;
    float3  through_3;
    if(_S2322)
    {
        float3  _S2323 = straightThrough(material_31);
        through_3 = _S2323;
    }
    else
    {
        through_3 = _S2321;
    }
    CoatFrame _S2324 = coatFrame(material_31, n_20);
    bool _S2325 = (_S2324.ior) > 0.0f;
    if(_S2325)
    {
        float _S2326 = fresnel((F32_abs((dot_0(_S2324.normal, toward_1)))), 1.0f, _S2324.ior);
        float3  _S2327 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2326) * material_31.coat_tint, material_31.coat);
        float3  through_4 = through_3 * _S2327;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_12 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2328 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2329 = !((dot_0(a_12, a_12)) > 0.0f);
    bool _S2330;
    if(_S2329)
    {
        _S2330 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2330 = false;
    }
    float3  a_13;
    float3  b_12;
    if(_S2330)
    {
        Matrix<float, 3, 3>  _S2331 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2332 = _S2331.rows[int(1)] - _S2331.rows[int(0)];
        float3  _S2333 = _S2331.rows[int(2)] - _S2331.rows[int(0)];
        a_13 = _S2332;
        b_12 = _S2333;
    }
    else
    {
        a_13 = a_12;
        b_12 = _S2328;
    }
    float _S2334 = dot_0(a_13, a_13);
    bool _S2335 = !(_S2334 > 0.0f);
    if(_S2335)
    {
        FKRay _S2336 = ray_4;
        float _S2337 = raySphere_0(light_5.position, light_5.variance, &_S2336, max_len_1);
        return _S2337;
    }
    float3  _S2338 = cross_0(a_13, b_12);
    float _S2339 = dot_0(ray_4.unit_direction, _S2338);
    bool _S2340 = !(_S2339 > 0.0f);
    if(_S2340)
    {
        return 4.294967296e+09f;
    }
    float _S2341 = dot_0(light_5.position - ray_4.origin, _S2338) / _S2339;
    bool _S2342 = _S2341 > 0.0000152587890625f;
    if(_S2342)
    {
        _S2330 = _S2341 < max_len_1;
    }
    else
    {
        _S2330 = false;
    }
    bool _S2343 = !_S2330;
    if(_S2343)
    {
        return 4.294967296e+09f;
    }
    float3  _S2344 = ray_4.origin + make_float3 (_S2341) * ray_4.unit_direction - light_5.position;
    float _S2345 = dot_0(_S2344, a_13) / _S2334;
    float _S2346 = dot_0(_S2344, b_12) / dot_0(b_12, b_12);
    float2  _S2347 = make_float2 (_S2345, _S2346);
    float _S2348 = (F32_max((_S2345 * _S2345), (_S2346 * _S2346)));
    float _S2349 = dot_1(_S2347, _S2347);
    bool _S2350 = (a_row_0.w) > 0.0f;
    float _S2351 = _slang_select(_S2350, _S2349,_S2348);
    bool _S2352 = _S2351 <= 1.0f;
    float _S2353 = _slang_select(_S2352, _S2341,4.294967296e+09f);
    return _S2353;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_10, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2354 = dom_9;
    Reservoir _S2355 = r_10;
    Shift _S2356 = walk_0(&_S2354, &_S2355, replay_3, scale_5, sel_9);
    return _S2356;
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
    uint i_30 = 0U;
    for(;;)
    {
        if(i_30 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2357 = size_1 - 1U;
        uint _S2358 = (x_27 + size_1 / 2U) & _S2357;
        bool _S2359 = i_30 < 2U;
        uint _S2360 = _slang_select(_S2359, x_27,_S2358);
        uint l_5 = _S2360;
        uint r_11 = y_6;
        uint k_11 = 0U;
        for(;;)
        {
            if(k_11 < 4U)
            {
            }
            else
            {
                break;
            }
            uint _S2361 = hash(((r_11 ^ (t_17 << 16U)) ^ (k_11 << 28U)) ^ ((i_30 & 1U) << 31U));
            uint _S2362 = l_5 ^ (_S2361 & _S2357);
            uint k_12 = k_11 + 1U;
            l_5 = r_11;
            r_11 = _S2362;
            k_11 = k_12;
        }
        uint _S2363 = l_5 + r_11 * size_1;
        uint _S2364 = size_1 * size_1;
        bool _S2365 = _S2364 >= 65536U;
        if(_S2365)
        {
            uint _S2366 = _S2363 / (_S2364 / 65536U);
            ranks_0[i_30] = _S2366;
        }
        else
        {
            uint _S2367 = 65536U / _S2364;
            uint _S2368 = _S2363 * _S2367;
            ranks_0[i_30] = _S2368;
        }
        uint i_31 = i_30 + 1U;
        i_30 = i_31;
    }
    bool _S2369 = (ranks_0[int(0)]) == 65535U;
    bool _S2370;
    if(_S2369)
    {
        _S2370 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2370 = false;
    }
    bool _S2371 = (ranks_0[int(2)]) == 65535U;
    bool _S2372;
    if(_S2371)
    {
        _S2372 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2372 = false;
    }
    if(_S2370)
    {
        _S2370 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2370 = false;
    }
    if(_S2370)
    {
        _S2370 = true;
    }
    else
    {
        if(_S2372)
        {
            _S2370 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2370 = false;
        }
    }
    uint _S2373 = ranks_0[int(0)];
    uint _S2374 = ranks_0[int(1)];
    uint _S2375 = ranks_0[int(3)];
    uint _S2376 = _slang_select(_S2370, _S2375,_S2374);
    return _S2373 | (_S2376 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2377 = hash(sweep_0 * 7919U + 1U);
    uint _S2378 = size_2 / 16U;
    uint _S2379 = block_0 % _S2378;
    uint _S2380 = block_0 / _S2378;
    uint _S2381 = _S2380 % _S2378;
    uint _S2382 = block_0 / (_S2378 * _S2378);
    uint3  _S2383 = make_uint3 (_S2379, _S2381, _S2382);
    uint3  _S2384 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2383 * make_uint3 (16U) + _S2384 * make_uint3 (8U) + make_uint3 (_S2377 & 7U, (_S2377 >> 3U) & 7U, (_S2377 >> 6U) & 7U);
}

#undef Matrix
