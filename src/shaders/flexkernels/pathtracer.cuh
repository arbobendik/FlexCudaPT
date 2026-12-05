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
    uint item;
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
    FKRay _S138;
    (&_S138)->origin = origin_0;
    (&_S138)->unit_direction = unit_direction_0;
    return _S138;
}

static __device__ float3  skyRadiance_0(float3  origin_1, FKSurface * surface_0, bool is_inside_1, float3  dir_1, ShadowContext * context_0, uint random_state_0)
{
    bool _S139 = wrongSide_0(is_inside_1, false, dir_1, surface_0->geometry_n);
    bool _S140 = is_inside_1 != _S139;
    float _S141 = surface_0->geometry_offset;
    float3  _S142 = surface_0->smooth_n;
    float3  _S143 = - surface_0->smooth_n;
    float3  _S144 = _slang_select(_S140, _S143,_S142);
    FKRay _S145 = Ray_x24init_0(origin_1 + make_float3 (_S141) * _S144, dir_1);
    bool _S146 = (dot_0(context_0->side, dir_1)) > 0.0f;
    bool _S147 = (fcptWorldReadsPath());
    float3  world_0;
    if(_S147)
    {
        float3  _S148 = make_float3 (1.0f);
        world_0 = _S148;
    }
    else
    {
        float3  _S149 = (fcptEnvMapSample((dir_1), (0U), (3U)));
        world_0 = _S149;
    }
    float3  _S150 = context_0->extinction_behind;
    float3  _S151 = context_0->extinction_front;
    float3  _S152 = _slang_select(_S146, _S151,_S150);
    uint _S153 = context_0->fillings.x;
    uint _S154 = context_0->fillings.y;
    uint _S155 = _slang_select(_S146, _S154,_S153);
    uint _S156 = context_0->depth;
    uint _S157 = context_0->lobe;
    bool _S158 = context_0->surface;
    bool _S159;
    if(_S158)
    {
        _S159 = !context_0->fiber;
    }
    else
    {
        _S159 = false;
    }
    float _S160 = context_0->length;
    float _S161 = context_0->width;
    FKHit _S162 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S163 = (fcptShadowTransmittanceIn((_S145), (4.294967296e+09f), (_S152), (_S155), (random_state_0), (_S156), (_S157), (_S159), (_S160), (_S161), (_S162), (_S162)));
    return world_0 * _S163;
}

static __device__ uint searchCDF_0(uint2  start_2, uint2  step_0, uint count_0, float u_0)
{
    uint _S164 = count_0 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S164;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S165 = (low_0 + high_0) / 2U;
        float4  _S166 = (fcptEnvironmentCdf((start_2 + step_0 * make_uint2 (_S165))));
        bool _S167 = (_S166.x) > u_0;
        if(_S167)
        {
            high_0 = _S165;
        }
        else
        {
            uint _S168 = _S165 + 1U;
            low_0 = _S168;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S169 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S170 = ((true));
    float3  _S171 = _slang_select(_S170, _S169,dir_2);
    return _S171;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_0, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S172 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S173 = (dot_0(smooth_n_0, _S172)) < 0.0f;
    if(_S173)
    {
        return make_float3 (0.0f);
    }
    float3  _S174 = make_float3 (geometry_offset_0) * smooth_n_0;
    float3  _S175 = origin_2 + _S174;
    FKRay _S176 = Ray_x24init_0(_S175, _S172);
    bool _S177 = (dot_0(context_1->side, light_dir_0 + _S174)) > 0.0f;
    bool _S178 = context_1->fiber;
    FKHit left_0;
    if(_S178)
    {
        FKHit _S179 = context_1->own;
        left_0 = _S179;
    }
    else
    {
        FKHit _S180 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
        left_0 = _S180;
    }
    float _S181 = shadowLength(light_dir_0);
    float3  _S182 = context_1->extinction_behind;
    float3  _S183 = context_1->extinction_front;
    float3  _S184 = _slang_select(_S177, _S183,_S182);
    uint _S185 = context_1->fillings.x;
    uint _S186 = context_1->fillings.y;
    uint _S187 = _slang_select(_S177, _S186,_S185);
    uint _S188 = context_1->depth;
    uint _S189 = context_1->lobe;
    bool _S190 = context_1->surface;
    bool _S191;
    if(_S190)
    {
        _S191 = !_S178;
    }
    else
    {
        _S191 = false;
    }
    float3  _S192 = (fcptShadowTransmittanceIn((_S176), (_S181), (_S184), (_S187), (random_state_1), (_S188), (_S189), (_S191), (context_1->length), (context_1->width), (left_0), (*light_0)));
    return _S192;
}

static __device__ float3  cross_0(float3  left_1, float3  right_0)
{
    float _S193 = left_1.y;
    float _S194 = right_0.z;
    float _S195 = left_1.z;
    float _S196 = right_0.y;
    float _S197 = right_0.x;
    float _S198 = left_1.x;
    return make_float3 (_S193 * _S194 - _S195 * _S196, _S195 * _S197 - _S198 * _S194, _S198 * _S196 - _S193 * _S197);
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_0)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S199 = (F32_abs((dot_0(n_0, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S199)
    {
        float3  _S200 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S200;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S201 = cross_0(n_0, a_2);
    float3  _S202 = ((((_S201)) * make_float3(rnorm3df(((_S201)).x, ((_S201)).y, ((_S201)).z))));
    float3  _S203 = cross_0(n_0, _S202);
    return make_float3 (v_0.x) * _S202 + make_float3 (v_0.y) * n_0 + make_float3 (v_0.z) * _S203;
}

__device__ Matrix<float, 3, 3>  softDisk(float3  c_0, float r_2, float3  p_7)
{
    float3  _S204 = c_0 - p_7;
    float3  _S205 = ((((_S204)) * make_float3(rnorm3df(((_S204)).x, ((_S204)).y, ((_S204)).z))));
    float3  _S206 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), _S205);
    float3  _S207 = c_0 + make_float3 (r_2) * _S206;
    float3  _S208 = tangentToWorld(make_float3 (0.0f, 0.0f, 1.0f), _S205);
    return makeMatrix<float, 3, 3> (c_0, _S207, c_0 + make_float3 (r_2) * _S208);
}

static __device__ Matrix<float, 3, 3>  lightShape_0(uint4  leaf_0, uint triangle_index_1, uint shape_0, float3  p_8)
{
    bool _S209 = shape_0 == 3U;
    if(_S209)
    {
        FKLight _S210 = (fcptLight((leaf_0.y)));
        Matrix<float, 3, 3>  _S211 = softDisk(_S210.position, _S210.variance, p_8);
        return _S211;
    }
    Matrix<float, 3, 3>  _S212 = (fcptWorldTriangle((leaf_0.y), (triangle_index_1)));
    return _S212;
}

__device__ float sine(float c_1)
{
    return (F32_sqrt(((F32_max((1.0f - c_1 * c_1), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S213 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S214 = cos_a_0 > cos_b_0;
    float _S215 = _slang_select(_S214, 1.0f,_S213);
    return _S215;
}

__device__ float importance(LightNode node_0, float3  p_9, float3  normal_0)
{
    float3  _S216 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S217 = node_0.high - node_0.low;
    float3  _S218 = p_9 - _S216;
    float3  _S219 = ((((_S218)) * make_float3(rnorm3df(((_S218)).x, ((_S218)).y, ((_S218)).z))));
    float _S220 = dot_0(_S218, _S218);
    float _S221 = dot_0(_S217, _S217) / 4.0f;
    float _S222 = (F32_abs((dot_0(node_0.w, _S219))));
    float _S223 = sine(node_0.cos_theta_o);
    float _S224 = (F32_sqrt(((F32_max((1.0f - _S221 / _S220), (0.0f))))));
    bool _S225 = _S220 < _S221;
    float _S226 = _slang_select(_S225, -1.0f,_S224);
    float _S227 = sine(_S226);
    float _S228 = sine(_S222);
    float _S229 = cosSubClamped(_S228, _S222, _S223, node_0.cos_theta_o);
    float _S230 = sine(_S222);
    float _S231 = _S230 * node_0.cos_theta_o - _S222 * _S223;
    bool _S232 = _S222 > (node_0.cos_theta_o);
    float _S233 = _slang_select(_S232, 0.0f,_S231);
    float _S234 = cosSubClamped(_S233, _S229, _S227, _S226);
    bool _S235 = _S234 <= 0.0f;
    if(_S235)
    {
        return 0.0f;
    }
    float _S236 = - dot_0(_S219, normal_0);
    float _S237 = node_0.phi * _S234 / (F32_max((_S220), (_S221)));
    float _S238 = sine(_S236);
    float _S239 = cosSubClamped(_S238, _S236, _S227, _S226);
    bool _S240 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S241 = _slang_select(_S240, 1.0f,_S239);
    return (F32_max((_S237 * _S241), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_10, float3  normal_1, uint child_0)
{
    float _S242 = importance(first_0, p_10, normal_1);
    float _S243 = importance(second_0, p_10, normal_1);
    float2  _S244 = make_float2 (_S242, _S243);
    float _S245 = _slang_vector_get_element(_S244, child_0) / (_S242 + _S243);
    bool _S246 = _slang_vector_get_element(_S244, child_0) > 0.0f;
    float _S247 = _slang_select(_S246, _S245,0.0f);
    return _S247;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_11)
{
    float3  _S248 = center_0 - p_11;
    float _S249 = radius_0 * radius_0 / dot_0(_S248, _S248);
    bool _S250 = _S249 >= 1.0f;
    if(_S250)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S249)))) / (6.28318548202514648f * _S249);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S251 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S251 * (F32_sqrt((_S251))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_3, uint j_0, float3  light_point_0)
{
    bool _S252 = j_0 == 4294967295U;
    if(_S252)
    {
        return 0.0f;
    }
    uint4  _S253 = (fcptLightTrail((j_0)));
    uint2  _S254 = uint2 {_S253.x, _S253.y};
    uint n_1 = 0U;
    uint2  trail_0 = _S254;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S255 = (fcptLightNode((n_1)));
        if((_S255.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S256 = (fcptLightSecond((n_1)));
        uint _S257 = n_1 + 1U;
        LightNode _S258 = (fcptLightBounds((_S257)));
        LightNode _S259 = (fcptLightBounds((_S256)));
        uint _S260 = trail_0.x;
        uint _S261 = _S260 & 1U;
        float _S262 = childShare(_S258, _S259, origin_3, smooth_n_1, _S261);
        float probability_2 = probability_1 * _S262;
        bool _S263 = _S261 == 1U;
        uint _S264 = _slang_select(_S263, _S256,_S257);
        uint _S265 = trail_0.y;
        uint2  _S266 = make_uint2 ((_S260 >> 1U) | (_S265 << 31U), _S265 >> 1U);
        n_1 = _S264;
        trail_0 = _S266;
        probability_1 = probability_2;
    }
    bool _S267 = (fcptSlotLeaf((n_1), (j_0)));
    bool _S268 = !_S267;
    bool _S269;
    if(_S268)
    {
        _S269 = true;
    }
    else
    {
        LightNode _S270 = (fcptLightBounds((n_1)));
        float _S271 = importance(_S270, origin_3, smooth_n_1);
        _S269 = !(_S271 > 0.0f);
    }
    if(_S269)
    {
        _S269 = true;
    }
    else
    {
        bool _S272 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S272)
        {
            _S269 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S269 = false;
        }
    }
    if(_S269)
    {
        return 0.0f;
    }
    uint4  _S273 = (fcptLightNode((n_1)));
    bool _S274 = (fcptLampsUsed());
    if(_S274)
    {
        _S269 = (_S273.x) == 2U;
    }
    else
    {
        _S269 = false;
    }
    uint _S275 = _S273.w;
    bool _S276 = (fcptLampsUsed());
    uint _S277 = _slang_select(_S276, _S275,0U);
    bool _S278;
    if(_S269)
    {
        _S278 = _S277 == 0U;
    }
    else
    {
        _S278 = false;
    }
    if(_S278)
    {
        FKLight _S279 = (fcptLight((_S273.y)));
        float _S280 = sphereDensity(_S279.position, _S279.variance, start_3);
        return probability_1 * _S280;
    }
    bool _S281 = !_S269;
    uint triangle_index_2;
    if(_S281)
    {
        uint _S282 = (fcptTriangleOffset((_S273.y)));
        uint _S283 = _S282 + _S273.z;
        triangle_index_2 = _S283;
    }
    else
    {
        triangle_index_2 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S284 = lightShape_0(_S273, triangle_index_2, _S277, start_3);
    float3  _S285 = cross_0(_S284.rows[int(1)] - _S284.rows[int(0)], _S284.rows[int(2)] - _S284.rows[int(0)]);
    bool _S286 = _S277 == 1U;
    float _S287 = _slang_select(_S286, 8.0f,1.0f);
    bool _S288 = _S277 >= 2U;
    float _S289 = _slang_select(_S288, 6.28318548202514648f,_S287);
    float _S290 = solidAngle(probability_1, _S285 * make_float3 (_S289), light_point_0 - start_3);
    return _S290;
}

static __device__ bool seedDomain_0(int2  p_12, uint seed_2, Domain * dom_4)
{
    bool _S291 = (fcptStoredDomainInitial((p_12), (seed_2), (dom_4)));
    return _S291;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

__device__ uint noiseOrigin(uint2  p_13, uint k_1)
{
    uint _S292 = ((p_13.x) >> 11U) | (((p_13.y) >> 11U) << 4U);
    uint _S293 = 8192U + (k_1 >> 10U) + (_S292 << 20U);
    uint _S294 = (fkBlueNoiseSize());
    uint2  _S295 = noiseOffset(_S293, _S294);
    uint2  _S296 = (p_13 + _S295) & make_uint2 (2047U);
    return ((_S296.x) | ((_S296.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

static __device__ uint insertBits_0(uint e_0, uint newbits_0, uint offset_0, uint count_1)
{
    uint _S297 = (1U << count_1) - 1U;
    return (e_0 & (~(_S297 << offset_0))) | ((newbits_0 & _S297) << offset_0);
}

__device__ uint stream(uint seed_3, uint index_0)
{
    uint _S298 = hash(index_0);
    uint _S299 = hash(seed_3 ^ _S298);
    return _S299;
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_2)
{
    uint _S300 = stream(pixel_0, 512U);
    return (_S300 + n_2 * 2654435769U) >> 25U;
}

static __device__ bool beginPath_0(int2  p_14, uint pixel_1, uint k_2, Domain * dom_5, float scale_1, Reservoir * r_3, Domain * path_0, float3  * seen_0)
{
    Reservoir _S301 = (Reservoir{});
    *r_3 = _S301;
    uint2  _S302 = make_uint2 ((uint)p_14.x, (uint)p_14.y);
    uint _S303 = noiseOrigin(_S302, k_2);
    r_3->seed = _S303;
    uint _S304 = insertBits_0(0U, 1U, 24U, 1U);
    uint _S305 = wavelengthStratum(pixel_1, k_2);
    uint _S306 = insertBits_0(_S304, _S305, 25U, 7U);
    r_3->path = _S306;
    *path_0 = *dom_5;
    bool _S307 = seedDomain_0(p_14, r_3->seed, path_0);
    if(_S307)
    {
        return true;
    }
    float3  _S308 = (fcptMissed((p_14), (*path_0), (scale_1)));
    float3  _S309 = *seen_0 + _S308;
    *seen_0 = _S309;
    return false;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S310 = (fcptEnvironmentMapSize());
    bool _S311 = all_0(_S310 > make_uint2 (1U));
    if(_S311)
    {
        float3  _S312 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S312;
    }
    float3  _S313 = (fcptAmbient());
    return _S313;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S314 = (fcptEnvironmentCdfSize());
    bool _S315 = !all_0(_S314 > make_uint2 (1U));
    if(_S315)
    {
        return false;
    }
    uint2  _S316 = (fcptEnvironmentMapSize());
    return all_0(_S316 > make_uint2 (1U));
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
    uint2  _S317 = (fcptEnvironmentCdfSize());
    uint2  _S318 = _S317 - make_uint2 (1U, 0U);
    float3  _S319 = skyFrame_0(dir_4);
    float2  _S320 = make_float2 ((F32_atan2((- _S319.z), (- _S319.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S319.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S321 = make_float2 ((float)_S318.x, (float)_S318.y);
    float2  _S322 = _S320 * _S321;
    uint2  _S323 = make_uint2 ((uint)_S322.x, (uint)_S322.y);
    uint2  _S324 = min_0(_S323, _S318 - make_uint2 (1U));
    float4  _S325 = (fcptEnvironmentCdf((_S324)));
    float _S326 = _S325.y;
    uint _S327 = _S318.x;
    float4  _S328 = (fcptEnvironmentCdf((make_uint2 (_S327, _S324.y))));
    float _S329 = _S326 * _S328.y;
    return _S329 * float(_S327 * _S318.y) / (19.73921012878417969f * length_1(float2 {_S319.x, _S319.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S330 = pdf_0 <= 0.0f;
    bool _S331;
    if(_S330)
    {
        _S331 = true;
    }
    else
    {
        bool _S332 = environmentMapped_0();
        _S331 = !_S332;
    }
    if(_S331)
    {
        return 1.0f;
    }
    float _S333 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S333);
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

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S334 = address_0 >> 22U;
    uint _S335 = _S334 / 32U;
    uint _S336 = (fkBlueNoiseSize());
    uint _S337 = variable_0 & 2147483647U;
    uint _S338 = stream(_S335, _S337);
    uint2  _S339 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S340 = noiseOffset(_S337, _S336);
    uint2  _S341 = _S339 + _S340;
    uint2  _S342 = noiseOffset(4096U + _S335, _S336);
    uint2  _S343 = (_S341 + _S342 + make_uint2 (_S338, _S338 >> 16U)) & make_uint2 (_S336 - 1U);
    uint _S344 = (fkBlueNoise((_S343.x), (_S343.y), ((_S334 + ((_S335 * 2654435769U) >> 27U)) % 32U)));
    return _S344;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S345;
    (&_S345)->state = state_0;
    (&_S345)->value = value_0;
    return _S345;
}

__device__ Random pcg(uint state_1)
{
    uint _S346 = hash(state_1);
    float value_1 = float(_S346 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S346, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S347 = noiseTexel_0(address_1, variable_1);
    bool _S348 = _S347 == 4294967295U;
    if(_S348)
    {
        uint _S349 = stream(address_1, variable_1);
        Random _S350 = pcg(_S349);
        Random _S351 = pcg(_S350.state);
        return make_float2 (_S350.value, _S351.value);
    }
    float _S352 = noiseValue_0(_S347);
    float _S353 = noiseValue_0(_S347 >> 16U);
    return make_float2 (_S352, _S353);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S354;
    (&_S354)->dir = dir_6;
    (&_S354)->radiance = radiance_0;
    (&_S354)->color = color_0;
    (&_S354)->random_state = random_state_2;
    return _S354;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S355 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S356 = (U32_min((uint(_S355)), (79U)));
    uint _S357 = 3U * _S356;
    float3  _S358 = make_float3 (SPECTRAL_PRIMARIES_0[_S357], SPECTRAL_PRIMARIES_0[_S357 + 1U], SPECTRAL_PRIMARIES_0[_S357 + 2U]);
    float3  _S359 = make_float3 (SPECTRAL_PRIMARIES_0[_S357 + 3U], SPECTRAL_PRIMARIES_0[_S357 + 4U], SPECTRAL_PRIMARIES_0[_S357 + 5U]);
    return dot_0(rgb_0, _S358 + (_S359 - _S358) * make_float3 (_S355 - float(_S356)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S360 = upsample(material_0.albedo, wavelength_1);
    float3  _S361 = make_float3 (_S360);
    (&at_0)->albedo = _S361;
    float _S362 = upsample(material_0.emissive, wavelength_1);
    float3  _S363 = make_float3 (_S362);
    (&at_0)->emissive = _S363;
    float _S364 = upsample(material_0.absorption, wavelength_1);
    float3  _S365 = make_float3 (_S364);
    (&at_0)->absorption = _S365;
    float _S366 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S367 = make_float3 (_S366);
    (&at_0)->specular_tint = _S367;
    float _S368 = upsample(material_0.translucent, wavelength_1);
    float3  _S369 = make_float3 (_S368);
    (&at_0)->translucent = _S369;
    float _S370 = upsample(material_0.sheen, wavelength_1);
    float3  _S371 = make_float3 (_S370);
    (&at_0)->sheen = _S371;
    float _S372 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S373 = make_float3 (_S372);
    (&at_0)->coat_tint = _S373;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S374 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S374)
    {
        BSDFMaterial _S375 = atWavelength(material_1, wavelength_2);
        at_1 = _S375;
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

static __device__ float sign_0(float e_1)
{
    bool _S376 = e_1 < 0.0f;
    float _S377 = _slang_select(_S376, -1.0f,0.0f);
    bool _S378 = e_1 > 0.0f;
    float _S379 = _slang_select(_S378, 1.0f,_S377);
    return _S379;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S380;
    (&_S380)->tangent = tangent_0;
    (&_S380)->alphas = alphas_0;
    return _S380;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float3  _S381;
    float _S382 = material_2.roughness;
    float _S383 = _S382 * _S382;
    bool _S384 = (material_2.anisotropy) == 0.0f;
    bool _S385;
    if(_S384)
    {
        _S385 = true;
    }
    else
    {
        _S385 = !(_S383 > 0.0f);
    }
    if(_S385)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S386 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
        bool _S387 = (dot_0(_S386, _S386)) > 0.0f;
        if(_S387)
        {
            float3  _S388 = ((((_S386)) * make_float3(rnorm3df(((_S386)).x, ((_S386)).y, ((_S386)).z))));
            _S381 = _S388;
            break;
        }
        float3  _S389 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S390 = ((((_S389)) * make_float3(rnorm3df(((_S389)).x, ((_S389)).y, ((_S389)).z))));
        _S381 = _S390;
        break;
    }
    float _S391 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S392 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S393 = 1.0f / _S392;
    bool _S394 = (material_2.anisotropy) < 0.0f;
    float _S395 = _slang_select(_S394, _S393,_S392);
    return AnisotropicFrame_x24init_0(_S381 * make_float3 ((F32_cos((_S391)))) + cross_0(n_i_0, _S381) * make_float3 ((F32_sin((_S391)))), make_float2 (_S383 / _S395, _S383 * _S395));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_4, float3  n_3)
{
    return make_float3 (dot_0(w_0, t_4), dot_0(w_0, cross_0(n_3, t_4)), dot_0(w_0, n_3));
}

static __device__ float unshared_0(float x_13)
{
    return x_13;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S396 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S397 = ((((_S396)) * make_float3(rnorm3df(((_S396)).x, ((_S396)).y, ((_S396)).z))));
    float _S398 = _S397.x;
    float _S399 = _S397.y;
    float _S400 = _S398 * _S398 + _S399 * _S399;
    float3  _S401 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S402 = make_float3 (- _S399, _S398, 0.0f);
    float _S403 = (rsqrtf((_S400)));
    float3  _S404 = _S402 * make_float3 (_S403);
    bool _S405 = _S400 > 0.0f;
    float3  _S406 = _slang_select(_S405, _S404,_S401);
    float3  _S407 = cross_0(_S397, _S406);
    float _S408 = (F32_sqrt((U1_0)));
    float _S409 = 6.28318548202514648f * U2_0;
    float _S410 = _S408 * (F32_cos((_S409)));
    float t2_0 = _S408 * (F32_sin((_S409)));
    float _S411 = 0.5f * (1.0f + _S397.z);
    float t2_1 = (1.0f - _S411) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S410 * _S410)))))) + _S411 * t2_0;
    float3  _S412 = make_float3 (_S410) * _S406 + make_float3 (t2_1) * _S407;
    float _S413 = unshared_0(_S410);
    float _S414 = unshared_0(_S410);
    float3  _S415 = _S412 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S413 * _S414 - t2_1 * t2_1))))))) * _S397;
    float3  _S416 = make_float3 (alpha_0 * _S415.x, alpha_0 * _S415.y, (F32_max((0.0f), (_S415.z))));
    float3  _S417 = ((((_S416)) * make_float3(rnorm3df(((_S416)).x, ((_S416)).y, ((_S416)).z))));
    return _S417;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_1, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S418 = drawPair(*random_state_3, first_1);
    bool _S419 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S419)
    {
        float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S420 = (F32_abs((dot_0(n_i_1, a_3)))) > 0.9999847412109375f;
        if(_S420)
        {
            float3  _S421 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S421;
        }
        else
        {
            tangent_1 = a_3;
        }
        float3  _S422 = cross_0(n_i_1, tangent_1);
        float3  _S423 = ((((_S422)) * make_float3(rnorm3df(((_S422)).x, ((_S422)).y, ((_S422)).z))));
        float2  _S424 = make_float2 (alpha_1);
        tangent_1 = _S423;
        alphas_1 = _S424;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S425 = anisotropicLocal(v_1, tangent_1, n_i_1);
    float _S426 = alphas_1.x;
    float _S427 = alphas_1.y;
    float3  _S428 = sampleGGXVNDF(make_float3 (_S426 * _S425.x, _S427 * _S425.y, _S425.z), 1.0f, _S418.x, _S418.y);
    float3  _S429 = make_float3 (_S426 * _S428.x, _S427 * _S428.y, _S428.z);
    float3  _S430 = ((((_S429)) * make_float3(rnorm3df(((_S429)).x, ((_S429)).y, ((_S429)).z))));
    return make_float3 (_S430.x) * tangent_1 + make_float3 (_S430.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S430.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S431;
    (&_S431)->normal = normal_3;
    (&_S431)->alpha = alpha_2;
    (&_S431)->ior = ior_0;
    return _S431;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_3, float3  n_4)
{
    CoatFrame _S432 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S433 = (material_3.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S433)
    {
        float3  _S434 = material_3.coat_normal;
        bool _S435 = (dot_0(_S434, _S434)) > 0.0f;
        float3  n_c_0;
        if(_S435)
        {
            float3  _S436 = material_3.coat_normal;
            float3  _S437 = ((((_S436)) * make_float3(rnorm3df(((_S436)).x, ((_S436)).y, ((_S436)).z))));
            n_c_0 = _S437;
        }
        else
        {
            n_c_0 = n_4;
        }
        float _S438 = sign_0(dot_0(n_c_0, n_4));
        float _S439 = material_3.coat_roughness;
        CoatFrame _S440 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S438), _S439 * _S439, (F32_max((material_3.coat_ior), (1.00999999046325684f))));
        frame_1 = _S440;
    }
    else
    {
        frame_1 = _S432;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_2, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S441 = !((dot_0(coat_frame_0.normal, v_2)) > 0.0f);
    if(_S441)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S442 = sampleHalfVector(v_2, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S442;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S443;
    (&_S443)->h = h_0;
    (&_S443)->coat_h = coat_h_0;
    return _S443;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_5, BSDFMaterial material_4, uint random_state_5)
{
    float3  _S444 = negate_0(in_dir_0);
    float _S445 = sign_0(dot_0(n_5, _S444));
    float3  _S446 = n_5 * make_float3 (_S445);
    uint state_3 = random_state_5;
    float _S447 = material_4.roughness;
    float _S448 = _S447 * _S447;
    AnisotropicFrame _S449 = anisotropicFrame(material_4, _S446);
    float3  _S450 = sampleHalfVector(_S444, _S446, _S448, _S449, &state_3, 0U);
    CoatFrame _S451 = coatFrame(material_4, _S446);
    float3  _S452 = coatHalf(_S444, _S451, random_state_5);
    return Facets_x24init_0(_S450, _S452);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S453;
    (&_S453)->on = on_0;
    (&_S453)->albedo = albedo_0;
    return _S453;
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
    SheenProfile _S454 = SheenProfile_x24init_0(false, 0.0f);
    float _S455 = rgb_to_greyscale(material_5.sheen);
    bool _S456 = _S455 > 0.0f;
    SheenProfile profile_0;
    if(_S456)
    {
        float _S457 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_3)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S458 = (U32_min((uint(_S457)), (22U)));
        float _S459 = (F32_sqrt((0.05000000074505806f)));
        float _S460 = (F32_sqrt((0.00999999977648258f)));
        bool _S461 = (material_5.velvet) > 0.0f;
        float _S462 = _slang_select(_S461, _S460,_S459);
        float _S463 = (clamp_0((F32_sqrt(((F32_max((material_5.sheen_roughness), (0.0f)))))), _S462, 1.0f) - _S462) / (1.0f - _S462) * 23.0f;
        uint _S464 = (U32_min((uint(_S463)), (22U)));
        uint _S465 = _S458 * 24U + _S464;
        float _S466 = _S457 - float(_S458);
        float _S467 = _S463 - float(_S464);
        if(_S461)
        {
            uint _S468 = _S465 + 24U;
            float _S469 = VELVET_ALBEDO_0[_S465] + (VELVET_ALBEDO_0[_S468] - VELVET_ALBEDO_0[_S465]) * _S466;
            uint _S470 = _S465 + 1U;
            float _S471 = VELVET_ALBEDO_0[_S470] + (VELVET_ALBEDO_0[_S468 + 1U] - VELVET_ALBEDO_0[_S470]) * _S466;
            SheenProfile _S472 = SheenProfile_x24init_0(true, _S469 + (_S471 - _S469) * _S467);
            profile_0 = _S472;
        }
        else
        {
            uint _S473 = _S465 + 24U;
            float _S474 = SHEEN_ALBEDO_0[_S465] + (SHEEN_ALBEDO_0[_S473] - SHEEN_ALBEDO_0[_S465]) * _S466;
            uint _S475 = _S465 + 1U;
            float _S476 = SHEEN_ALBEDO_0[_S475] + (SHEEN_ALBEDO_0[_S473 + 1U] - SHEEN_ALBEDO_0[_S475]) * _S466;
            SheenProfile _S477 = SheenProfile_x24init_0(true, (F32_exp((_S474 + (_S476 - _S474) * _S467))));
            profile_0 = _S477;
        }
    }
    else
    {
        profile_0 = _S454;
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
    float3  _S478 = make_float3 (0.0f);
    bool _S479 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S479)
    {
        float _S480 = coat_frame_1.ior * coat_frame_1.ior;
        float _S481 = _S480 * _S480;
        float _S482 = coat_frame_1.ior - 1.0f;
        float _S483 = coat_frame_1.ior + 1.0f;
        float _S484 = _S480 - 1.0f;
        float _S485 = _S480 + 1.0f;
        float _S486 = _S481 - 1.0f;
        float _S487 = _S485 * _S486;
        float _S488 = 0.5f + _S482 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S483 * _S483) + _S480 * _S484 * _S484 / (_S485 * _S485 * _S485) * (F32_log((_S482 / _S483))) - 2.0f * _S480 * coat_frame_1.ior * (_S480 + 2.0f * coat_frame_1.ior - 1.0f) / _S487 + 8.0f * _S481 * (_S481 + 1.0f) / (_S487 * _S486) * (F32_log((coat_frame_1.ior)));
        float _S489 = 1.0f - (1.0f - _S488) / _S480;
        float3  _S490 = make_float3 (1.0f) - material_6.albedo;
        float3  _S491 = clamp_1(material_6.albedo + _S490 / make_float3 (21.0f) - (make_float3 (1.0f) - material_6.specular_tint) * (material_6.albedo + _S490 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S478, make_float3 (1.0f));
        float3  _S492 = mix_0(material_6.albedo, _S491, material_6.metallic);
        float3  _S493 = material_6.coat_tint;
        float3  _S494 = _S493 * _S493 * make_float3 (1.0f - _S489) / (make_float3 (1.0f) - _S492 * make_float3 (_S489));
        series_0 = _S494;
    }
    else
    {
        series_0 = _S478;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S495 = negate_0(in_dir_1);
    float3  _S496 = _S495 + out_dir_0;
    float3  _S497 = ((((_S496)) * make_float3(rnorm3df(((_S496)).x, ((_S496)).y, ((_S496)).z))));
    return _S497;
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
    float _S498 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S499 = eta_i_0 / eta_o_0 * _S498;
    bool _S500 = _S499 < 1.0f;
    float kr_0;
    if(_S500)
    {
        float _S501 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S499 * _S499))))));
        bool _S502 = eta_i_0 == eta_o_0;
        float _S503 = _slang_select(_S502, cos_theta_0,_S501);
        float _S504 = eta_o_0 * cos_theta_0;
        float _S505 = eta_i_0 * _S503;
        float _S506 = (_S504 - _S505) / (_S504 + _S505);
        float _S507 = eta_i_0 * cos_theta_0;
        float _S508 = eta_o_0 * _S503;
        float _S509 = (_S507 - _S508) / (_S507 + _S508);
        float _S510 = (_S506 * _S506 + _S509 * _S509) / 2.0f;
        kr_0 = _S510;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_7, float3  n_6, float eta_0)
{
    float _S511 = dot_0(n_6, i_7);
    float _S512 = 1.0f - eta_0 * eta_0 * (1.0f - _S511 * _S511);
    if(_S512 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S511 + (F32_sqrt((_S512)))) * n_6;
}

static __device__ float3  reflect_0(float3  i_8, float3  n_7)
{
    return i_8 - make_float3 (2.0f * dot_0(n_7, i_8)) * n_7;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S513 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S513 / (_S513 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S513)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S514 = !(alpha_3 > 0.0f);
    if(_S514)
    {
        return 1.0f;
    }
    float _S515 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S515 + (1.0f - _S515) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S516 = (frame_2.alphas.x) > 0.0f;
    if(_S516)
    {
        float3  _S517 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S518 = anisotropicG1(_S517, frame_2.alphas);
        return _S518;
    }
    float _S519 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S519;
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
    HalfTerms_0 _S520;
    (&_S520)->v_dot_h_0 = v_dot_h_1;
    (&_S520)->refracted_1 = refracted_2;
    (&_S520)->F_dielectric_0 = F_dielectric_1;
    (&_S520)->G1_l_0 = G1_l_1;
    return _S520;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S521;
    (&_S521)->coat_0 = coat_1;
    (&_S521)->up_0 = up_1;
    (&_S521)->through_0 = through_1;
    return _S521;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_4, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S522 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S523 = (F32_abs((dot_0(v_4, coat_h_1))));
    float _S524 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S523 * _S523), (0.0f))))));
    float _S525 = (F32_sqrt(((F32_max((1.0f - _S524 * _S524), (0.0f))))));
    float _S526 = _slang_select(behind_0, _S525,_S523);
    float _S527 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S528 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S529 = fresnel(_S526, _S527, _S528);
    float _S530 = smithG1(coat_frame_2.alpha, _S522);
    float _S531 = _S529 * _S530;
    bool _S532 = _S522 > 0.0f;
    float _S533 = _slang_select(_S532, _S531,0.0f);
    return _S533;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S534;
    (&_S534)->v_dot_h = v_dot_h_2;
    (&_S534)->refracted = refracted_3;
    (&_S534)->F = F_0;
    (&_S534)->reflect_weight = reflect_weight_0;
    (&_S534)->diffuse_weight = diffuse_weight_0;
    (&_S534)->refract_weight = refract_weight_0;
    (&_S534)->p_diffuse = p_diffuse_0;
    (&_S534)->p_reflect = p_reflect_0;
    (&_S534)->p_refract = p_refract_0;
    (&_S534)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S534)->p_toon = p_toon_0;
    (&_S534)->sheen = sheen_0;
    (&_S534)->toon = toon_0;
    (&_S534)->coat = coat_2;
    (&_S534)->p_coat = p_coat_0;
    (&_S534)->translucent_share = translucent_share_0;
    return _S534;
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
    float _S535 = rgb_to_greyscale(material_7.translucent);
    float _S536 = rgb_to_greyscale(material_7.albedo);
    float _S537 = _S535 / (_S536 + _S535);
    bool _S538 = _S535 > 0.0f;
    float _S539 = _slang_select(_S538, _S537,0.0f);
    return _S539;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_5, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_8, float eta_i_2, float eta_o_1)
{
    float _S540 = (F32_min(((F32_sqrt((material_8.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S541 = _S540 * _S540;
    float _S542 = (1.0f + _S540) / (1.0f - _S540);
    float3  _S543 = make_float3 (1.0f);
    float3  _S544 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_2;
    if(sheen_profile_0.on)
    {
        float _S545 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S546 = make_float3 (1.0f) - material_8.sheen * make_float3 (_S545);
        float _S547 = rgb_to_greyscale(material_8.sheen);
        float _S548 = _S547 * _S545;
        float3  _S549 = material_8.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S548;
        sheen_1 = _S549;
        scale_2 = _S546;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S544;
        scale_2 = _S543;
    }
    float _S550 = (F32_abs((material_8.toon.x)));
    bool _S551 = _S550 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S551)
    {
        float _S552 = (F32_min((_S550), (1.0f)));
        float3  scale_3 = scale_2 * make_float3 (1.0f - _S552);
        float _S553 = rgb_to_greyscale(material_8.albedo);
        float _S554 = _S552 * _S553;
        float3  _S555 = make_float3 (_S552) * material_8.albedo;
        toon_component_0 = _S554;
        toon_1 = _S555;
        scale_2 = scale_3;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S544;
    }
    bool _S556 = (material_8.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S556)
    {
        float _S557 = frame_3.alphas.x;
        float _S558 = (F32_sqrt(((F32_min((_S557), (frame_3.alphas.y))))));
        bool _S559 = _S557 > 0.0f;
        float _S560 = _slang_select(_S559, _S558,material_8.roughness);
        float _S561 = _S560 * _S560;
        float _S562 = (F32_pow((_S561), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S561) / (1.0f + 1.28094995021820068f * _S561);
        bool _S563 = _S561 > 0.0f;
        float _S564 = _slang_select(_S563, _S562,0.0f);
        float _S565 = clamp_0(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S566 = _S561 * _S560;
        float _S567 = (F32_min((1.00064504146575928f - _S560 * (0.00375499995425344f + _S565 * (-0.04133399948477745f + _S565 * (-0.90938502550125122f + _S565 * 0.35275399684906006f))) - _S561 * (0.27602800726890564f + _S565 * (1.27023398876190186f + _S565 * 0.04740000143647194f)) - _S566 * (0.31452900171279907f - _S565 * 0.34830701351165771f) + _S566 * _S560 * 0.27229699492454529f), (1.0f)));
        float3  _S568 = make_float3 (1.0f) - material_8.albedo;
        float3  _S569 = clamp_1(material_8.albedo + _S568 / make_float3 (21.0f) - (make_float3 (1.0f) - material_8.specular_tint) * (material_8.albedo + _S568 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S544, _S543);
        float3  _S570 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S569 * make_float3 (_S564)), make_float3 (1.0f / (F32_max((_S567), (0.0000152587890625f)))));
        rebounce_0 = _S570;
    }
    else
    {
        rebounce_0 = _S543;
    }
    float _S571 = dot_0(h_1, v_5);
    float _S572 = (F32_abs((_S571)));
    bool _S573 = eta_i_2 > eta_o_1;
    float _S574 = _slang_select(_S573, _S542,1.0f);
    float _S575 = _slang_select(_S573, 1.0f,_S542);
    float _S576 = fresnel(_S572, _S574, _S575);
    float _S577 = eta_i_2 * eta_i_2;
    float _S578 = eta_o_1 * eta_o_1;
    bool _S579 = (_S577 * (1.0f - _S571 * _S571)) >= _S578;
    float3  _S580 = material_8.specular_tint * make_float3 (_S541);
    float3  _S581 = make_float3 (1.0f) - _S580;
    float _S582 = 1.0f - _S541;
    float3  _S583 = _S580 + _S581 * make_float3 (_S576 - _S541) / make_float3 (_S582);
    float3  _S584 = _slang_select(_S579, _S543,_S583);
    bool _S585 = (material_8.transmission) > 0.0f;
    bool _S586;
    if(_S585)
    {
        _S586 = !_S579;
    }
    else
    {
        _S586 = false;
    }
    float3  refracted_4;
    if(_S586)
    {
        float _S587 = eta_i_2 / eta_o_1;
        float3  _S588 = refract_0(in_dir_3, h_1, _S587);
        float3  _S589 = ((((_S588)) * make_float3(rnorm3df(((_S588)).x, ((_S588)).y, ((_S588)).z))));
        refracted_4 = _S589;
    }
    else
    {
        refracted_4 = _S544;
    }
    float _S590 = 1.0f - material_8.metallic;
    float _S591 = (1.0f - material_8.transmission) * _S590;
    bool _S592 = _S591 > 0.0f;
    float G1_l_2;
    if(_S592)
    {
        float _S593 = material_8.roughness;
        float _S594 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S593 * _S593, frame_3);
        G1_l_2 = _S594;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S595 = HalfTerms_x24init_0(_S571, refracted_4, _S584, G1_l_2);
    CoatLayer_0 _S596 = CoatLayer_x24init_0(_S544, _S543, _S543);
    bool _S597 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S597)
    {
        float _S598 = coatFresnel(in_dir_3, v_5, coat_h_2, coat_frame_3, eta_i_2, _S573);
        float _S599 = material_8.coat * _S598;
        float3  _S600 = material_8.coat_tint;
        float3  _S601 = _S600 * _S600;
        float3  _S602 = _slang_select(_S573, _S601,_S543);
        float3  _S603 = make_float3 (_S599) * _S602;
        float _S604 = 1.0f - _S598;
        bool _S605 = !_S573;
        float3  _S606 = _slang_select(_S605, coat_series_0,_S543);
        float3  _S607 = mix_0(_S543, make_float3 (_S604) * _S606, material_8.coat);
        float3  _S608 = mix_0(_S543, make_float3 (_S604) * material_8.coat_tint, material_8.coat);
        CoatLayer_0 _S609 = CoatLayer_x24init_0(_S603, _S607, _S608);
        layer_0 = _S609;
    }
    else
    {
        layer_0 = _S596;
    }
    float3  _S610 = scale_2 * layer_0.coat_0;
    float _S611 = rgb_to_greyscale(_S610);
    float3  F_metal_0;
    if(_S556)
    {
        float _S612 = (F32_min(((F32_abs((_S595.v_dot_h_0)))), (1.0f)));
        float _S613 = 1.0f - _S612;
        float _S614 = _S613 * _S613;
        float3  _S615 = make_float3 (1.0f) - material_8.albedo;
        float3  _S616 = material_8.albedo + _S615 * make_float3 (0.46266436576843262f);
        float3  _S617 = clamp_1(material_8.albedo + _S615 * make_float3 (_S614) * make_float3 (_S614) * make_float3 (_S613) - (make_float3 (1.0f) - material_8.specular_tint) * _S616 * make_float3 (_S612) * make_float3 (_S614) * make_float3 (_S614) * make_float3 (_S614) * make_float3 (17.65138435363769531f), _S544, _S543);
        F_metal_0 = _S617;
    }
    else
    {
        F_metal_0 = _S544;
    }
    float3  _S618 = mix_0(_S595.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
    CoatLayer_0 _S619 = layer_0;
    float3  F_1 = _S618 * scale_2 * layer_0.up_0;
    float _S620 = rgb_to_greyscale(F_1);
    float3  _S621 = make_float3 (_S591) * (make_float3 (1.0f) - _S595.F_dielectric_0 * make_float3 (_S595.G1_l_0)) * scale_2;
    float3  _S622 = _S621 * _S619.up_0;
    float _S623 = material_8.transmission * _S590;
    float3  _S624 = make_float3 (_S623) * (make_float3 (1.0f) - _S595.F_dielectric_0) * scale_2;
    CoatLayer_0 _S625 = layer_0;
    float3  _S626 = _S624 * layer_0.through_0;
    float _S627 = (F32_max((_S620), (0.0f)));
    float _S628 = rgb_to_greyscale(_S622);
    float _S629 = (F32_max((_S628), (0.0f)));
    float _S630 = rgb_to_greyscale(_S626);
    float _S631 = length_0(_S595.refracted_1);
    float _S632 = sign_0(_S631);
    float _S633 = (F32_max((_S630 * _S632), (0.0f)));
    float _S634 = _S627 + _S629 + _S633 + toon_component_0 + _S611;
    float _S635 = (F32_min((sheen_component_0), (1.0f)));
    bool _S636 = sheen_component_0 > 0.0f;
    if(_S636)
    {
        _S586 = !(_S634 > 0.0f);
    }
    else
    {
        _S586 = false;
    }
    float _S637 = _slang_select(_S586, 1.0f,_S635);
    float _S638 = (1.0f - _S637) / (F32_max((_S634), (0.0000152587890625f)));
    float _S639 = _S629 * _S638;
    float _S640 = _S627 * _S638;
    float _S641 = _S633 * _S638;
    Weights _S642 = Weights_x24init_0(_S595.v_dot_h_0, _S595.refracted_1, F_1, 1.0f, _S622, _S626, _S639, _S640, _S641, _S637, toon_component_0 * _S638, sheen_1, toon_1, _S610, _S611 * _S638, 0.0f);
    bool _S643 = any_1(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S643)
    {
        float _S644 = dot_0(ggx_n_0, v_5);
        float _S645 = (F32_abs((_S644)));
        float _S646 = _slang_select(_S573, _S542,1.0f);
        float _S647 = _slang_select(_S573, 1.0f,_S542);
        float _S648 = fresnel(_S645, _S646, _S647);
        bool _S649 = (_S577 * (1.0f - _S644 * _S644)) >= _S578;
        float3  _S650 = _S580 + _S581 * make_float3 (_S648 - _S541) / make_float3 (_S582);
        float3  _S651 = _slang_select(_S649, _S543,_S650);
        if(_S585)
        {
            _S586 = !_S649;
        }
        else
        {
            _S586 = false;
        }
        if(_S586)
        {
            float _S652 = eta_i_2 / eta_o_1;
            float3  _S653 = refract_0(in_dir_3, ggx_n_0, _S652);
            float3  _S654 = ((((_S653)) * make_float3(rnorm3df(((_S653)).x, ((_S653)).y, ((_S653)).z))));
            refracted_4 = _S654;
        }
        else
        {
            refracted_4 = _S544;
        }
        if(_S592)
        {
            float _S655 = material_8.roughness;
            float _S656 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S655 * _S655, frame_3);
            G1_l_2 = _S656;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S657 = HalfTerms_x24init_0(_S644, refracted_4, _S651, G1_l_2);
        float _S658 = rgb_to_greyscale(_S610);
        if(_S556)
        {
            float _S659 = (F32_min(((F32_abs((_S657.v_dot_h_0)))), (1.0f)));
            float _S660 = 1.0f - _S659;
            float _S661 = _S660 * _S660;
            float3  _S662 = make_float3 (1.0f) - material_8.albedo;
            float3  _S663 = material_8.albedo + _S662 * make_float3 (0.46266436576843262f);
            float3  _S664 = clamp_1(material_8.albedo + _S662 * make_float3 (_S661) * make_float3 (_S661) * make_float3 (_S660) - (make_float3 (1.0f) - material_8.specular_tint) * _S663 * make_float3 (_S659) * make_float3 (_S661) * make_float3 (_S661) * make_float3 (_S661) * make_float3 (17.65138435363769531f), _S544, _S543);
            F_metal_0 = _S664;
        }
        else
        {
            F_metal_0 = _S544;
        }
        float3  _S665 = mix_0(_S657.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
        float3  F_2 = _S665 * scale_2 * _S619.up_0;
        float _S666 = rgb_to_greyscale(F_2);
        float3  _S667 = make_float3 (_S591) * (make_float3 (1.0f) - _S657.F_dielectric_0 * make_float3 (_S657.G1_l_0)) * scale_2 * _S619.up_0;
        float3  _S668 = make_float3 (_S623) * (make_float3 (1.0f) - _S657.F_dielectric_0) * scale_2 * _S625.through_0;
        float _S669 = (F32_max((_S666), (0.0f)));
        float _S670 = rgb_to_greyscale(_S667);
        float _S671 = (F32_max((_S670), (0.0f)));
        float _S672 = rgb_to_greyscale(_S668);
        float _S673 = sign_0(length_0(_S657.refracted_1));
        float _S674 = (F32_max((_S672 * _S673), (0.0f)));
        float _S675 = _S669 + _S671 + _S674 + toon_component_0 + _S658;
        if(_S636)
        {
            _S586 = !(_S675 > 0.0f);
        }
        else
        {
            _S586 = false;
        }
        float _S676 = _slang_select(_S586, 1.0f,_S635);
        float _S677 = (1.0f - _S676) / (F32_max((_S675), (0.0000152587890625f)));
        float _S678 = _S671 * _S677;
        float _S679 = _S669 * _S677;
        float _S680 = _S674 * _S677;
        Weights _S681 = Weights_x24init_0(_S657.v_dot_h_0, _S657.refracted_1, F_2, 1.0f, _S667, _S668, _S678, _S679, _S680, _S676, toon_component_0 * _S677, sheen_1, toon_1, _S610, _S658 * _S677, 0.0f);
        leaving_0 = _S681;
    }
    else
    {
        leaving_0 = _S642;
    }
    bool _S682 = any_1(coat_n_0 != coat_h_2);
    if(_S682)
    {
        _S586 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S586 = false;
    }
    Weights coated_0;
    if(_S586)
    {
        bool _S683 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S683)
        {
            float _S684 = coatFresnel(in_dir_3, v_5, coat_n_0, coat_frame_3, eta_i_2, _S573);
            float _S685 = material_8.coat * _S684;
            float3  _S686 = material_8.coat_tint;
            float3  _S687 = _S686 * _S686;
            float3  _S688 = _slang_select(_S573, _S687,_S543);
            float3  _S689 = make_float3 (_S685) * _S688;
            float _S690 = 1.0f - _S684;
            bool _S691 = !_S573;
            float3  _S692 = _slang_select(_S691, coat_series_0,_S543);
            float3  _S693 = mix_0(_S543, make_float3 (_S690) * _S692, material_8.coat);
            float3  _S694 = mix_0(_S543, make_float3 (_S690) * material_8.coat_tint, material_8.coat);
            CoatLayer_0 _S695 = CoatLayer_x24init_0(_S689, _S693, _S694);
            layer_0 = _S695;
        }
        else
        {
            layer_0 = _S596;
        }
        float3  _S696 = scale_2 * layer_0.coat_0;
        float _S697 = rgb_to_greyscale(_S696);
        if(_S556)
        {
            float _S698 = (F32_min(((F32_abs((_S595.v_dot_h_0)))), (1.0f)));
            float _S699 = 1.0f - _S698;
            float _S700 = _S699 * _S699;
            float3  _S701 = make_float3 (1.0f) - material_8.albedo;
            float3  _S702 = material_8.albedo + _S701 * make_float3 (0.46266436576843262f);
            float3  _S703 = clamp_1(material_8.albedo + _S701 * make_float3 (_S700) * make_float3 (_S700) * make_float3 (_S699) - (make_float3 (1.0f) - material_8.specular_tint) * _S702 * make_float3 (_S698) * make_float3 (_S700) * make_float3 (_S700) * make_float3 (_S700) * make_float3 (17.65138435363769531f), _S544, _S543);
            F_metal_0 = _S703;
        }
        else
        {
            F_metal_0 = _S544;
        }
        float3  _S704 = mix_0(_S595.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
        CoatLayer_0 _S705 = layer_0;
        float3  F_3 = _S704 * scale_2 * layer_0.up_0;
        float _S706 = rgb_to_greyscale(F_3);
        float3  _S707 = _S621 * _S705.up_0;
        float3  _S708 = _S624 * layer_0.through_0;
        float _S709 = (F32_max((_S706), (0.0f)));
        float _S710 = rgb_to_greyscale(_S707);
        float _S711 = (F32_max((_S710), (0.0f)));
        float _S712 = rgb_to_greyscale(_S708);
        float _S713 = sign_0(_S631);
        float _S714 = (F32_max((_S712 * _S713), (0.0f)));
        float _S715 = _S709 + _S711 + _S714 + toon_component_0 + _S697;
        if(_S636)
        {
            _S586 = !(_S715 > 0.0f);
        }
        else
        {
            _S586 = false;
        }
        float _S716 = _slang_select(_S586, 1.0f,_S635);
        float _S717 = (1.0f - _S716) / (F32_max((_S715), (0.0000152587890625f)));
        float _S718 = _S711 * _S717;
        float _S719 = _S709 * _S717;
        float _S720 = _S714 * _S717;
        Weights _S721 = Weights_x24init_0(_S595.v_dot_h_0, _S595.refracted_1, F_3, 1.0f, _S707, _S708, _S718, _S719, _S720, _S716, toon_component_0 * _S717, sheen_1, toon_1, _S696, _S697 * _S717, 0.0f);
        coated_0 = _S721;
    }
    else
    {
        coated_0 = _S642;
    }
    float _S722 = translucentShare(material_8);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S642.diffuse_weight, leaving_0.refract_weight, _S642.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S642.p_sheen_velvet, _S642.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S722);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_9, Weights w_2)
{
    float _S723 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S724 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S725 = 1.0f - w_2.translucent_share;
    bool _S726 = n_i_dot_l_0 < 0.0f;
    float _S727 = _slang_select(_S726, w_2.translucent_share,_S725);
    float _S728 = _S724 * _S727;
    bool _S729 = (w_2.translucent_share) > 0.0f;
    float _S730 = _slang_select(_S729, _S728,_S723);
    bool _S731 = n_i_dot_v_0 > 0.0f;
    float _S732 = _slang_select(_S731, _S730,0.0f);
    return _S732;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_10, Weights w_3)
{
    bool _S733 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S734 = _slang_select(_S733, material_10.translucent,material_10.albedo);
    float _S735 = 1.0f - w_3.translucent_share;
    float _S736 = _slang_select(_S733, w_3.translucent_share,_S735);
    float3  _S737 = _S734 / make_float3 (_S736);
    bool _S738 = (w_3.translucent_share) > 0.0f;
    float3  _S739 = _slang_select(_S738, _S737,material_10.albedo);
    return w_3.diffuse_weight * _S739 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S740 = alphas_3.x;
    float _S741 = h_2.x / _S740;
    float _S742 = alphas_3.y;
    float _S743 = h_2.y / _S742;
    float _S744 = h_2.z;
    float _S745 = _S741 * _S741 + _S743 * _S743 + _S744 * _S744;
    return 1.0f / (F32_max((3.14159274101257324f * _S740 * _S742 * _S745 * _S745), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S746 = alpha_5 * alpha_5;
    float _S747 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S746 * n_dot_h_0 * n_dot_h_0;
    return _S746 / (F32_max((3.14159274101257324f * _S747 * _S747), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S748 = dot_0(n_i_6, h_3);
    bool _S749 = (frame_4.alphas.x) > 0.0f;
    bool _S750;
    if(_S749)
    {
        float3  _S751 = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        float _S752 = anisotropicG1(_S751, frame_4.alphas);
        float3  _S753 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S754 = anisotropicD(_S753, frame_4.alphas);
        float _S755 = _S752 * _S754;
        float _S756 = _S755 * v_dot_h_3 / n_i_dot_v_1;
        bool _S757 = v_dot_h_3 > 0.0f;
        if(_S757)
        {
            _S750 = _S748 > 0.0f;
        }
        else
        {
            _S750 = false;
        }
        if(_S750)
        {
            _S750 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S750 = false;
        }
        float _S758 = _slang_select(_S750, _S756,0.0f);
        return _S758;
    }
    float _S759 = smithG1(alpha_6, n_i_dot_v_1);
    float _S760 = _S759 * v_dot_h_3;
    float _S761 = trowbridgeReitz(alpha_6, _S748);
    float _S762 = _S760 * _S761 / n_i_dot_v_1;
    bool _S763 = alpha_6 > 0.0f;
    if(_S763)
    {
        _S750 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S750 = false;
    }
    if(_S750)
    {
        _S750 = _S748 > 0.0f;
    }
    else
    {
        _S750 = false;
    }
    if(_S750)
    {
        _S750 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S750 = false;
    }
    float _S764 = _slang_select(_S750, _S762,0.0f);
    return _S764;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S765 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S766 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S765 * _S765);
    bool _S767 = eta_i_3 != eta_o_2;
    bool _S768;
    if(_S767)
    {
        _S768 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S768 = false;
    }
    float _S769 = _slang_select(_S768, _S766,0.0f);
    return _S769;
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
    bool _S770 = (material_11.ior) == 1.0f;
    float _S771 = _slang_select(_S770, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S771) * sqrt_0(material_11.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S772 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S773 = pdf_h_1 > 0.0f;
    float _S774 = _slang_select(_S773, _S772,0.0f);
    return _S774;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S775 = make_float3 (0.0f);
    float3  _S776 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S777 = (w_7.p_reflect) > 0.0f;
    float3  _S778 = _slang_select(_S777, _S776,_S775);
    return _S778;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S779 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S780 = n_i_dot_l_1 > 0.0f;
    bool _S781;
    if(_S780)
    {
        _S781 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S781 = false;
    }
    float _S782 = _slang_select(_S781, _S779,0.0f);
    return _S782;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  h_4, float3  n_i_7, BSDFMaterial material_12, Weights w_9)
{
    float _S783 = dot_0(n_i_7, h_4);
    float _S784 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S785 = (F32_max((dot_0(n_i_7, v_7)), (0.0f)));
    bool _S786 = (material_12.velvet) > 0.0f;
    float f_1;
    if(_S786)
    {
        float _S787 = (F32_max((material_12.sheen_roughness), (0.00999999977648258f)));
        float _S788 = _S787 * _S787;
        float _S789 = (F32_max((1.0f - _S783 * _S783), (0.0000152587890625f)));
        float _S790 = (F32_exp((- _S783 * _S783 / (_S789 * _S788)))) / (3.14159274101257324f * _S788 * _S789 * _S789) * (F32_min((1.0f), (2.0f * _S783 * (F32_min((_S784), (_S785))) / (F32_max(((F32_abs((dot_0(h_4, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S784 * _S785), (0.0000152587890625f)));
        f_1 = _S790;
    }
    else
    {
        float _S791 = 1.0f / (F32_max((material_12.sheen_roughness), (0.05000000074505806f)));
        float _S792 = (2.0f + _S791) * (F32_pow(((F32_max((1.0f - _S783 * _S783), (0.0f)))), (0.5f * _S791))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S784 + _S785 - _S784 * _S785)), (0.0000152587890625f)));
        f_1 = _S792;
    }
    return w_9.sheen * make_float3 (f_1 * _S784 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S793 = (F32_max((1.0f - (t_5 - a_4) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S794 = t_5 < a_4;
    float _S795 = _slang_select(_S794, 1.0f,_S793);
    return _S795;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_5, float s_1, bool glossy_0)
{
    float _S796 = (F32_min((t_6), (a_5)));
    float _S797 = (F32_sin((_S796)));
    float _S798 = _S797 * _S797 / 2.0f;
    float _S799 = 1.0f - (F32_cos((_S796)));
    float _S800 = _slang_select(glossy_0, _S799,_S798);
    bool _S801 = t_6 > a_5;
    bool _S802;
    if(_S801)
    {
        _S802 = s_1 > 0.0f;
    }
    else
    {
        _S802 = false;
    }
    float integral_0;
    if(_S802)
    {
        if(glossy_0)
        {
            float _S803 = (F32_cos((a_5)));
            float _S804 = (F32_cos((t_6)));
            float integral_1 = _S800 + ((1.0f + a_5 / s_1) * (_S803 - _S804) - ((F32_sin((t_6))) - t_6 * _S804 - ((F32_sin((a_5))) - a_5 * _S803)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S805 = 2.0f * a_5;
            float _S806 = (F32_cos((_S805)));
            float _S807 = 2.0f * t_6;
            float _S808 = (F32_cos((_S807)));
            float integral_2 = _S800 + ((1.0f + a_5 / s_1) * (_S806 - _S808) / 4.0f - ((F32_sin((_S807))) / 8.0f - t_6 * _S808 / 4.0f - ((F32_sin((_S805))) / 8.0f - a_5 * _S806 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S800;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_6, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S809;
    (&_S809)->glossy = glossy_1;
    (&_S809)->a = a_6;
    (&_S809)->s = s_2;
    (&_S809)->b = b_1;
    (&_S809)->norm = norm_0;
    (&_S809)->view = view_0;
    (&_S809)->axis = axis_0;
    return _S809;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_8, BSDFMaterial material_13)
{
    float _S810 = material_13.toon.x;
    bool _S811 = _S810 < 0.0f;
    float _S812 = clamp_0(material_13.toon.y / _S810, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S813 = clamp_0(material_13.toon.z / _S810, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S814 = (F32_min((_S812 + _S813), (1.57079637050628662f)));
    float _S815 = dot_0(n_i_8, v_8);
    float _S816 = toonP((F32_acos(((F32_min((_S815), (1.0f)))))), _S812, _S813);
    float3  axis_1;
    if(_S811)
    {
        float3  _S817 = make_float3 (2.0f * _S815) * n_i_8 - v_8;
        float3  _S818 = ((((_S817)) * make_float3(rnorm3df(((_S817)).x, ((_S817)).y, ((_S817)).z))));
        axis_1 = _S818;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S819 = toonIntegral(_S814, _S812, _S813, _S811);
    return ToonProfile_x24init_0(_S811, _S812, _S813, _S814, 6.28318548202514648f * _S819, _S816, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S820 = dot_0(n_i_9, l_3);
    float _S821 = dot_0(l_3, profile_1.axis);
    float _S822 = _slang_select(profile_1.glossy, _S821,_S820);
    float _S823 = (F32_acos((clamp_0(_S822, -1.0f, 1.0f))));
    float _S824 = toonP(_S823, profile_1.a, profile_1.s);
    float _S825 = w_10.p_toon * _S824;
    float _S826 = _slang_select(profile_1.glossy, 1.0f,_S820);
    float _S827 = _S825 * _S826 / profile_1.norm;
    bool _S828;
    if(profile_1.glossy)
    {
        _S828 = true;
    }
    else
    {
        _S828 = _S820 > 0.0f;
    }
    float _S829 = _slang_select(_S828, _S827,0.0f);
    return _S829;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S830 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S831 = _slang_select(profile_2.glossy, _S830,profile_2.view);
    return w_11.toon * make_float3 (_S831) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_9, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S832 = !((coat_frame_4.alpha) > 0.0f);
    if(_S832)
    {
        return 0.0f;
    }
    float _S833 = dot_0(coat_frame_4.normal, v_9);
    float _S834 = smithG1(coat_frame_4.alpha, _S833);
    float _S835 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S834 * _S835 / (4.0f * _S833));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_8, BSDFMaterial material_14, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S836 = negate_0(in_dir_4);
    float _S837 = dot_0(n_8, _S836);
    float _S838 = sign_0(_S837);
    float3  _S839 = n_8 * make_float3 (_S838);
    float _S840 = dot_0(_S839, out_dir_1);
    float _S841 = material_14.roughness;
    float _S842 = _S841 * _S841;
    AnisotropicFrame _S843 = anisotropicFrame(material_14, _S839);
    SheenProfile _S844 = sheenProfile(_S836, _S839, material_14);
    CoatFrame _S845 = coatFrame(material_14, _S839);
    float3  _S846 = coatSeries(_S845, material_14);
    float _S847 = rgb_to_greyscale(material_14.translucent);
    bool _S848 = _S847 > 0.0f;
    bool _S849 = (dot_0(n_8, out_dir_1) * _S837) < 0.0f;
    bool _S850 = (F32_abs((material_14.toon.x))) > 0.0f;
    float3  _S851 = facets_0.coat_h;
    bool _S852 = (dot_0(_S851, _S851)) > 0.0f;
    bool _S853;
    if(_S848)
    {
        _S853 = _S849;
    }
    else
    {
        _S853 = false;
    }
    bool _S854 = _S853 == refracted_5;
    bool _S855 = !refracted_5;
    if(_S855)
    {
        _S853 = _S850;
    }
    else
    {
        _S853 = false;
    }
    bool _S856;
    if(_S855)
    {
        _S856 = _S852;
    }
    else
    {
        _S856 = false;
    }
    float3  _S857 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S858 = negate_0(make_float3 (eta_i_4) * _S836 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S859 = ((((_S858)) * make_float3(rnorm3df(((_S858)).x, ((_S858)).y, ((_S858)).z))));
        float _S860 = sign_0(dot_0(_S859, _S839));
        float3  _S861 = _S859 * make_float3 (_S860);
        ggx_n_1 = _S861;
    }
    else
    {
        float3  _S862 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S862;
    }
    float3  _S863 = _slang_select(_S856, ggx_n_1,_S857);
    Weights _S864 = lobeWeights(in_dir_4, _S836, _S839, facets_0.h, facets_0.coat_h, ggx_n_1, _S863, _S843, _S844, _S845, _S846, material_14, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S865 = { { _S857, _S857, _S857, _S857, _S857, _S857 } };
    (*throughputs_0)[int(0)] = _S857;
    (*throughputs_0)[int(1)] = _S857;
    (*throughputs_0)[int(2)] = _S857;
    (*throughputs_0)[int(3)] = _S857;
    (*throughputs_0)[int(4)] = _S857;
    (*throughputs_0)[int(5)] = _S857;
    FixedArray<float, 6>  _S866 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S867;
    if(_S854)
    {
        _S867 = (_S864.p_diffuse) > 0.0f;
    }
    else
    {
        _S867 = false;
    }
    if(_S867)
    {
        float _S868 = diffusePDF(_S840, (F32_abs((_S837))), material_14, _S864);
        (*pdfs_0)[int(0)] = _S868;
        float3  _S869 = diffuseBSDF(out_dir_1, _S839, material_14, _S864);
        (*throughputs_0)[int(0)] = _S869;
    }
    float _S870 = _slang_select(refracted_5, _S864.p_refract,_S864.p_reflect);
    bool _S871 = _S870 > 0.0f;
    if(_S871)
    {
        float _S872 = vndfPDF(_S836, ggx_n_1, _S839, (F32_abs((_S837))), _S842, _S843, _S864.v_dot_h);
        if(refracted_5)
        {
            float _S873 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S872, _S864, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S873;
            float _S874 = maskingG1(out_dir_1, _S839, -1.0f, _S842, _S843);
            float3  _S875 = refractBSDF(_S874, material_14, _S864);
            (*throughputs_0)[int(1)] = _S875;
        }
        else
        {
            float _S876 = reflectPDF(_S872, _S864);
            (*pdfs_0)[int(2)] = _S876;
            float _S877 = maskingG1(out_dir_1, _S839, 1.0f, _S842, _S843);
            float3  _S878 = reflectBSDF(_S877, _S864);
            (*throughputs_0)[int(2)] = _S878;
        }
    }
    if(_S855)
    {
        _S867 = (_S864.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S867 = false;
    }
    if(_S867)
    {
        float _S879 = sheenVelvetPDF(_S840, (F32_abs((_S837))), _S864);
        (*pdfs_0)[int(3)] = _S879;
        float3  _S880 = sheenVelvetBSDF(out_dir_1, _S836, ggx_n_1, _S839, material_14, _S864);
        (*throughputs_0)[int(3)] = _S880;
    }
    if(_S853)
    {
        _S853 = (_S864.p_toon) > 0.0f;
    }
    else
    {
        _S853 = false;
    }
    if(_S853)
    {
        ToonProfile _S881 = toonProfile(_S836, _S839, material_14);
        float _S882 = toonPDF(out_dir_1, _S839, _S881, _S864);
        (*pdfs_0)[int(4)] = _S882;
        float3  _S883 = toonBSDF(out_dir_1, _S839, _S881, _S864);
        (*throughputs_0)[int(4)] = _S883;
    }
    if(_S856)
    {
        _S853 = (_S864.p_coat) > 0.0f;
    }
    else
    {
        _S853 = false;
    }
    if(_S853)
    {
        float _S884 = coatPDF(_S836, _S863, _S845, _S864);
        (*pdfs_0)[int(5)] = _S884;
        float3  _S885 = coatBSDF(_S864);
        (*throughputs_0)[int(5)] = _S885;
    }
    return;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S886 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S886;
    uint i_11 = 0U;
    float3  color_1 = _S886;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S887 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S887)
        {
            bool _S888 = (fcptWorldReadsPath());
            bool _S889;
            if(_S888)
            {
                _S889 = true;
            }
            else
            {
                _S889 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S889)
            {
                bool _S890 = i_11 == 5U;
                uint _S891 = _slang_select(_S890, 5U,i_11);
                bool _S892 = i_11 == 4U;
                uint _S893 = _slang_select(_S892, 6U,_S891);
                bool _S894 = i_11 == 3U;
                uint _S895 = _slang_select(_S894, 4U,_S893);
                float3  _S896 = (fcptEnvMapSample((dir_7), (depth_1), (_S895)));
                world_2 = _S896;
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

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_1, uint count_2, float wavelength_3, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, uint depth_2)
{
    float3  _S897;
    uint i_13;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S898 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S899 = make_float3 (0.0f);
        _S897 = _S899;
        FixedArray<float3 , 6>  _S900 = { { _S899, _S899, _S899, _S899, _S899, _S899 } };
        terms_1[int(0)] = _S899;
        terms_1[int(1)] = _S899;
        terms_1[int(2)] = _S899;
        terms_1[int(3)] = _S899;
        terms_1[int(4)] = _S899;
        terms_1[int(5)] = _S899;
        FixedArray<float, 6>  _S901 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_2[int(0)] = 0.0f;
        pdfs_2[int(1)] = 0.0f;
        pdfs_2[int(2)] = 0.0f;
        pdfs_2[int(3)] = 0.0f;
        pdfs_2[int(4)] = 0.0f;
        pdfs_2[int(5)] = 0.0f;
        uint k_3 = 0U;
        float total_0 = 0.0f;
        for(;;)
        {
            if(k_3 < count_2)
            {
            }
            else
            {
                break;
            }
            float _S902 = (fkClosureWeight((offset_1), (k_3)));
            float total_1 = total_0 + _S902;
            uint k_4 = k_3 + 1U;
            k_3 = k_4;
            total_0 = total_1;
        }
        bool _S903 = !(total_0 > 0.0f);
        if(_S903)
        {
            density_0 = 0.0f;
            break;
        }
        k_3 = 0U;
        float density_1 = 0.0f;
        for(;;)
        {
            if(k_3 < count_2)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S904 = (fkClosureMaterial((offset_1), (k_3)));
            BSDFMaterial _S905 = pathMaterial(_S904, wavelength_3);
            Facets _S906 = drawFacets(in_dir_5, smooth_n_2, _S905, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S905, eta_i_5, eta_o_4, _S898, _S906, &throughputs_1, &lp_0);
            float _S907 = (fkClosureWeight((offset_1), (k_3)));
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
                bool _S908 = (lp_0[i_13]) > 0.0f;
                if(_S908)
                {
                    float3  _S909 = terms_1[i_13] + make_float3 (_S907) * throughputs_1[i_13] * make_float3 (lp_0[i_13]);
                    terms_1[i_13] = _S909;
                    float _S910 = _S907 / total_0 * lp_0[i_13];
                    float _S911 = pdfs_2[i_13] + _S910;
                    pdfs_2[i_13] = _S911;
                    float density_2 = density_0 + _S910;
                    density_0 = density_2;
                }
                else
                {
                }
                uint i_14 = i_13 + 1U;
                i_13 = i_14;
            }
            uint k_5 = k_3 + 1U;
            k_3 = k_5;
            density_1 = density_0;
        }
        density_0 = density_1;
        break;
    }
    i_13 = 0U;
    float3  f_2 = _S897;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S912 = (pdfs_2[i_13]) > 0.0f;
        if(_S912)
        {
            float3  _S913 = terms_1[i_13] / make_float3 (density_0 + pdf_1);
            terms_1[i_13] = _S913;
            float3  f_3 = f_2 + terms_1[i_13];
            f_2 = f_3;
        }
        uint i_15 = i_13 + 1U;
        i_13 = i_15;
    }
    bool _S914 = (fcptWorldReadsPath());
    bool _S915;
    if(_S914)
    {
        _S915 = !all_1(f_2 == _S897);
    }
    else
    {
        _S915 = false;
    }
    if(_S915)
    {
        FixedArray<float3 , 6>  _S916 = terms_1;
        FixedArray<float, 6>  _S917 = pdfs_2;
        float3  _S918 = skyColor_0(dir_8, &_S916, &_S917, depth_2);
        return _S918;
    }
    return f_2;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_15, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S919 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_15, eta_1.x, eta_1.y, _S919, *facets_1, terms_2, pdfs_3);
    float3  _S920 = make_float3 (0.0f);
    uint i_16 = 0U;
    float3  f_4 = _S920;
    for(;;)
    {
        if(i_16 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S921 = ((*pdfs_3)[i_16]) > 0.0f;
        if(_S921)
        {
            float3  _S922 = (*terms_2)[i_16] * make_float3 ((*pdfs_3)[i_16]) / make_float3 ((*pdfs_3)[i_16] + pdf_2);
            (*terms_2)[i_16] = _S922;
            float3  f_5 = f_4 + (*terms_2)[i_16];
            f_4 = f_5;
        }
        uint i_17 = i_16 + 1U;
        i_16 = i_17;
    }
    return f_4;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, ShadowContext * context_2)
{
    uint2  _S923 = (fcptEnvironmentCdfSize());
    uint2  _S924 = make_uint2 (1U, 0U);
    uint2  _S925 = _S923 - _S924;
    float2  _S926 = drawPair(init_random_state_0, 6U);
    float2  _S927 = drawPair(init_random_state_0, 7U);
    uint _S928 = _S925.x;
    uint _S929 = searchCDF_0(make_uint2 (_S928, 0U), make_uint2 (0U, 1U), _S925.y, _S926.x);
    uint _S930 = searchCDF_0(make_uint2 (0U, _S929), _S924, _S928, _S926.y);
    float2  _S931 = make_float2 ((float)_S925.x, (float)_S925.y);
    float2  _S932 = (make_float2 (float(_S930), float(_S929)) + _S927) / _S931 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S933 = _S932.y;
    float _S934 = (F32_sin((_S933)));
    float _S935 = _S932.x;
    float3  _S936 = skyFrame_0(make_float3 (_S934 * (F32_cos((_S935))), (F32_cos((_S933))), _S934 * (F32_sin((_S935)))));
    float _S937 = environmentPdf_0(_S936);
    bool _S938 = !(_S937 > 0.0f);
    if(_S938)
    {
        float3  _S939 = make_float3 (0.0f);
        return SkySample_x24init_0(_S936, _S939, _S939, init_random_state_0);
    }
    uint _S940 = surface_2->closure_count;
    bool _S941 = (surface_2->closure_count) >= 2U;
    float3  seen_1;
    if(_S941)
    {
        float3  _S942 = closuresSky_0(ray_0->unit_direction, _S936, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S940, wavelength_4, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S937, context_2->depth + 1U);
        seen_1 = _S942;
    }
    else
    {
        BSDFMaterial _S943 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S944 = _S943;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S945 = skyLobes_0(ray_0->unit_direction, _S936, surface_2, &_S944, eta_2, is_inside_4, facets_2, _S937, &terms_3, &pdfs_4);
        bool _S946 = (fcptWorldReadsPath());
        bool _S947;
        if(_S946)
        {
            _S947 = !all_1(_S945 == make_float3 (0.0f));
        }
        else
        {
            _S947 = false;
        }
        if(_S947)
        {
            uint _S948 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S949 = terms_3;
            FixedArray<float, 6>  _S950 = pdfs_4;
            float3  _S951 = skyColor_0(_S936, &_S949, &_S950, _S948);
            seen_1 = _S951;
        }
        else
        {
            seen_1 = _S945;
        }
    }
    float3  _S952 = make_float3 (0.0f);
    bool _S953 = all_1(seen_1 == _S952);
    if(_S953)
    {
        return SkySample_x24init_0(_S936, _S952, _S952, init_random_state_0);
    }
    float3  _S954 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S936, context_2, init_random_state_0);
    return SkySample_x24init_0(_S936, _S954, seen_1 * _S954, init_random_state_0);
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
    SampleBSDF _S955 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S956 = _S955.throughput * make_float3 (_S955.pdf);
    float _S957 = light_1->density;
    float _S958 = 1.0f + _S955.pdf * _S955.pdf / (light_1->density * light_1->density);
    bool _S959;
    if(competing_0)
    {
        _S959 = _S957 > 0.0f;
    }
    else
    {
        _S959 = false;
    }
    float _S960 = _slang_select(_S959, _S958,1.0f);
    return _S956 / make_float3 (_S960) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S961 = noiseTexel_0(address_2, variable_2);
    bool _S962 = (variable_2 & 2147483648U) != 0U;
    bool _S963 = _S961 == 4294967295U;
    if(_S963)
    {
        uint _S964 = stream(address_2, variable_2 & 2147483647U);
        Random _S965 = pcg(_S964);
        if(_S962)
        {
            Random _S966 = pcg(_S965.state);
            return Random_x24init_0(address_2, _S966.value);
        }
        return Random_x24init_0(address_2, _S965.value);
    }
    uint _S967 = _slang_select(_S962, 16U,0U);
    float _S968 = noiseValue_0(_S961 >> _S967);
    return Random_x24init_0(address_2, _S968);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S969;
    (&_S969)->dir = dir_10;
    (&_S969)->radiance = radiance_1;
    (&_S969)->density = density_3;
    (&_S969)->random_state = random_state_7;
    return _S969;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_15, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S970 = importance(first_2, p_15, normal_4);
    float _S971 = importance(second_1, p_15, normal_4);
    float2  _S972 = make_float2 (_S970, _S971);
    bool _S973 = _S970 == 0.0f;
    bool _S974;
    if(_S973)
    {
        _S974 = _S971 == 0.0f;
    }
    else
    {
        _S974 = false;
    }
    if(_S974)
    {
        return 2U;
    }
    float _S975 = _S970 + _S971;
    bool _S976 = _S971 > 0.0f;
    if(_S976)
    {
        _S974 = (*pick_0 * _S975) >= _S970;
    }
    else
    {
        _S974 = false;
    }
    uint _S977 = uint(_S974);
    float _S978 = (F32_min(((*pick_0 * _S975 - float(_S977) * _S970) / _slang_vector_get_element(_S972, _S977)), (0.99999994039535522f)));
    *pick_0 = _S978;
    float _S979 = *probability_3 * (_slang_vector_get_element(_S972, _S977) / _S975);
    *probability_3 = _S979;
    return _S977;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_16, float u1_0, float u2_0)
{
    float3  _S980 = center_1 - p_16;
    float _S981 = radius_1 * radius_1 / dot_0(_S980, _S980);
    float _S982 = u1_0 * _S981 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S981), (0.0f)))))));
    float _S983 = 2.0f * u1_0;
    bool _S984 = _S981 >= 1.0f;
    float _S985 = _slang_select(_S984, _S983,_S982);
    float _S986 = (F32_sqrt(((F32_max((_S985 * (2.0f - _S985)), (0.0f))))));
    float _S987 = 6.28318548202514648f * u2_0;
    float3  _S988 = make_float3 (_S986 * (F32_cos((_S987))), 1.0f - _S985, _S986 * (F32_sin((_S987))));
    float3  _S989 = ((((_S980)) * make_float3(rnorm3df(((_S980)).x, ((_S980)).y, ((_S980)).z))));
    float3  _S990 = tangentToWorld(_S988, _S989);
    return _S990;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S991 = center_2 - ray_1->origin;
    float3  _S992 = ray_1->unit_direction;
    float _S993 = dot_0(_S991, ray_1->unit_direction);
    float3  _S994 = _S991 - make_float3 (_S993) * _S992;
    float _S995 = dot_0(_S994, _S994);
    float _S996 = radius_3 * radius_3;
    bool _S997 = _S995 > _S996;
    if(_S997)
    {
        return 4.294967296e+09f;
    }
    float _S998 = (F32_sqrt((_S996 - _S995)));
    float _S999 = _S993 - _S998;
    float _S1000 = _S993 + _S998;
    bool _S1001 = _S999 > 0.0000152587890625f;
    bool _S1002;
    if(_S1001)
    {
        _S1002 = _S999 < max_len_0;
    }
    else
    {
        _S1002 = false;
    }
    if(_S1002)
    {
        return _S999;
    }
    bool _S1003 = _S1000 > 0.0000152587890625f;
    if(_S1003)
    {
        _S1002 = _S1000 < max_len_0;
    }
    else
    {
        _S1002 = false;
    }
    if(_S1002)
    {
        return _S1000;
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

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_9)
{
    float _S1004 = sign_0(dot_0(- dir_11, n_9));
    float3  _S1005 = emissive_0 * make_float3 ((F32_max((_S1004), (0.0f))));
    bool _S1006 = ((true));
    float3  _S1007 = _slang_select(_S1006, emissive_0,_S1005);
    return _S1007;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S1008 = draw(init_random_state_1, 4U);
    float3  _S1009 = make_float3 (0.0f);
    TreeSample _S1010 = TreeSample_x24init_0(_S1009, _S1009, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S1010;
    float3  _S1011 = _slang_select(sided_0, _S1009,smooth_n_3);
    float3  _S1012 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S1008.value;
    float probability_4 = 1.0f;
    uint n_10 = 0U;
    for(;;)
    {
        uint4  _S1013 = (fcptLightNode((n_10)));
        if((_S1013.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S1014 = (fcptLightSecond((n_10)));
        uint _S1015 = n_10 + 1U;
        LightNode _S1016 = (fcptLightBounds((_S1015)));
        LightNode _S1017 = (fcptLightBounds((_S1014)));
        uint _S1018 = pickChild(_S1016, _S1017, origin_4, _S1011, &pick_1, &probability_4);
        bool _S1019 = _S1018 > 1U;
        if(_S1019)
        {
            return sample_0;
        }
        bool _S1020 = _S1018 == 1U;
        uint _S1021 = _slang_select(_S1020, _S1014,_S1015);
        n_10 = _S1021;
    }
    bool _S1022 = n_10 == 0U;
    bool _S1023;
    if(_S1022)
    {
        LightNode _S1024 = (fcptLightBounds((0U)));
        float _S1025 = importance(_S1024, origin_4, _S1011);
        _S1023 = !(_S1025 > 0.0f);
    }
    else
    {
        _S1023 = false;
    }
    if(_S1023)
    {
        return sample_0;
    }
    uint4  _S1026 = (fcptLightNode((n_10)));
    bool _S1027 = (fcptLampsUsed());
    if(_S1027)
    {
        _S1023 = (_S1026.x) == 2U;
    }
    else
    {
        _S1023 = false;
    }
    uint _S1028 = _S1026.w;
    bool _S1029 = (fcptLampsUsed());
    uint _S1030 = _slang_select(_S1029, _S1028,0U);
    float2  _S1031 = make_float2 (0.0f);
    FKHit _S1032 = Hit_x24init_0(_S1031, 4294967295U, 0U, 0U, 0.0f);
    bool _S1033;
    if(_S1023)
    {
        _S1033 = _S1030 == 0U;
    }
    else
    {
        _S1033 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S1033)
    {
        uint _S1034 = _S1026.y;
        FKLight _S1035 = (fcptLight((_S1034)));
        if(sided_0)
        {
            float _S1036 = sign_0(dot_0(geometry_n_2, _S1035.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S1036);
            float3  _S1037 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S1037;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S1012;
            lift_n_0 = smooth_n_3;
        }
        bool _S1038 = (_S1035.variance) == 0.0f;
        if(_S1038)
        {
            float3  _S1039 = _S1035.position - start_4;
            float3  _S1040 = ((((_S1039)) * make_float3(rnorm3df(((_S1039)).x, ((_S1039)).y, ((_S1039)).z))));
            (&sample_0)->dir = _S1040;
            float3  _S1041 = _S1035.color * make_float3 (_S1035.intensity) / make_float3 (dot_0(_S1039, _S1039) * probability_4);
            (&sample_0)->radiance = _S1041;
            shadow_1 = _S1039;
            emitter_0 = _S1032;
            emitter_point_0 = _S1009;
        }
        else
        {
            float2  _S1042 = drawPair(init_random_state_1, 5U);
            float3  _S1043 = sampleSphere(_S1035.position, _S1035.variance, start_4, _S1042.x, _S1042.y);
            (&sample_0)->dir = _S1043;
            float _S1044 = sphereDensity(_S1035.position, _S1035.variance, start_4);
            float _S1045 = probability_4 * _S1044;
            (&sample_0)->density = _S1045;
            float3  _S1046 = pointLightRadiance(_S1035.color, _S1035.intensity, _S1035.variance);
            float3  _S1047 = _S1046 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S1047;
            FKRay _S1048 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S1049 = raySphere_0(_S1035.position, _S1035.variance, &_S1048, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S1049);
            FKHit _S1050 = Hit_x24init_0(_S1031, _S1034, 0U, 1U, 0.0f);
            float3  _S1051 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S1050;
            emitter_point_0 = _S1051;
        }
    }
    else
    {
        bool _S1052 = !_S1023;
        uint triangle_index_3;
        if(_S1052)
        {
            uint _S1053 = (fcptTriangleOffset((_S1026.y)));
            uint _S1054 = _S1053 + _S1026.z;
            triangle_index_3 = _S1054;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S1055 = _S1030 == 3U;
        if(_S1055)
        {
            _S1033 = sided_0;
        }
        else
        {
            _S1033 = false;
        }
        if(_S1033)
        {
            FKLight _S1056 = (fcptLight((_S1026.y)));
            float _S1057 = sign_0(dot_0(geometry_n_2, _S1056.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S1057);
            float3  _S1058 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S1058;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_4 = _S1012;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S1059 = lightShape_0(_S1026, triangle_index_3, _S1030, start_4);
        float2  _S1060 = drawPair(init_random_state_1, 5U);
        float _S1061 = (F32_sqrt((_S1060.x)));
        float _S1062 = _S1060.y;
        float2  _S1063 = make_float2 (_S1061 * (1.0f - _S1062), _S1061 * _S1062);
        bool _S1064 = _S1030 == 1U;
        float2  uv_1;
        if(_S1064)
        {
            float2  _S1065 = make_float2 (2.0f) * _S1060 - make_float2 (1.0f);
            uv_1 = _S1065;
        }
        else
        {
            bool _S1066 = _S1030 >= 2U;
            if(_S1066)
            {
                float _S1067 = 6.28318548202514648f * _S1062;
                float2  _S1068 = make_float2 (_S1061) * make_float2 ((F32_cos((_S1067))), (F32_sin((_S1067))));
                uv_1 = _S1068;
            }
            else
            {
                uv_1 = _S1063;
            }
        }
        float _S1069 = 1.0f - uv_1.x - uv_1.y;
        float _S1070 = 1.0f - _S1061;
        bool _S1071 = _S1030 == 0U;
        float _S1072 = _slang_select(_S1071, _S1070,_S1069);
        float3  _S1073 = mul_0(make_float3 (_S1072, uv_1.x, uv_1.y), _S1059);
        float3  _S1074 = cross_0(_S1059.rows[int(1)] - _S1059.rows[int(0)], _S1059.rows[int(2)] - _S1059.rows[int(0)]);
        if(_S1023)
        {
            _S1033 = !((dot_0(_S1074, _S1073 - origin_4)) > 0.0f);
        }
        else
        {
            _S1033 = false;
        }
        if(_S1033)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1075 = sign_0(dot_0(geometry_n_2, _S1073 - origin_4));
            float3  _S1076 = smooth_n_3 * make_float3 (_S1075);
            float3  _S1077 = _slang_select(_S1055, lift_n_0,_S1076);
            float3  _S1078 = origin_4 + make_float3 (geometry_offset_1) * _S1077;
            start_4 = _S1078;
            lift_n_0 = _S1077;
        }
        else
        {
            bool _S1079 = !((dot_0(smooth_n_3, _S1073 - origin_4)) > 0.0f);
            if(_S1079)
            {
                return sample_0;
            }
        }
        FKHit _S1080 = Hit_x24init_0(uv_1, _S1026.y, triangle_index_3, uint(_S1023), 0.0f);
        float3  _S1081 = _S1073 - start_4;
        float3  _S1082 = ((((_S1081)) * make_float3(rnorm3df(((_S1081)).x, ((_S1081)).y, ((_S1081)).z))));
        (&sample_0)->dir = _S1082;
        float _S1083 = probability_4;
        float _S1084 = _slang_select(_S1064, 8.0f,1.0f);
        bool _S1085 = _S1030 >= 2U;
        float _S1086 = _slang_select(_S1085, 6.28318548202514648f,_S1084);
        float _S1087 = solidAngle(_S1083, _S1074 * make_float3 (_S1086), _S1081);
        (&sample_0)->density = _S1087;
        shadow_1 = _S1081;
        emitter_0 = _S1080;
        emitter_point_0 = _S1073;
    }
    FKHit _S1088 = emitter_0;
    float3  _S1089 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1088);
    bool _S1090 = (emitter_0.instance_index) != 4294967295U;
    if(_S1090)
    {
        bool _S1091 = (fcptShadowFirst());
        bool _S1092 = !_S1091;
        if(_S1092)
        {
            _S1023 = true;
        }
        else
        {
            _S1023 = !all_1(_S1089 == _S1009);
        }
    }
    else
    {
        _S1023 = false;
    }
    if(_S1023)
    {
        FKSurface _S1093 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1093.random_state;
        float3  _S1094 = emitted_0(_S1093.material.emissive, (&sample_0)->dir, _S1093.smooth_n);
        float3  _S1095 = _slang_select(_S1093.skip, _S1009,_S1094);
        float3  _S1096 = _S1095 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1096;
    }
    float3  _S1097 = (&sample_0)->radiance * _S1089;
    bool _S1098 = all_1(_S1089 == _S1009);
    float3  _S1099 = _slang_select(_S1098, _S1009,_S1097);
    (&sample_0)->radiance = _S1099;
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
    float _S1100 = 1.0f / (1.0f + b_2 / a_7 * (b_2 / a_7));
    bool _S1101 = b_2 > 0.0f;
    float _S1102 = _slang_select(_S1101, _S1100,1.0f);
    return _S1102;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S1103 = vertex_0->none;
    if(_S1103)
    {
        return 1.0f;
    }
    uint _S1104 = (fcptLightSlot((*hit_1)));
    float _S1105 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1104, light_point_1);
    float _S1106 = powerHeuristic(vertex_0->pdf, _S1105);
    return _S1106;
}

static __device__ bool nextPath_0(Selection * sel_2, float scale_4, float3  seen_2, Reservoir * r_4, Domain * path_1)
{
    Reservoir _S1107 = (Reservoir{});
    *r_4 = _S1107;
    float3  _S1108 = make_float3 (0.0f);
    float2  _S1109 = make_float2 (0.0f);
    FKHit _S1110 = Hit_x24init_0(_S1109, 0U, 0U, 0U, 0.0f);
    Domain _S1111 = Domain_x24init_0(_S1108, _S1108, &_S1110, 0.0f, 0.0f, _S1109);
    *path_1 = _S1111;
    float3  color_4 = seen_2;
    float w_14 = 1.0f;
    for(;;)
    {
        uint _S1112 = (fcptSamples());
        float3  _S1113 = color_4 + sel_2->glow / make_float3 (float(_S1112));
        color_4 = _S1113;
        fcptStorePathColor((sel_2->item), (make_float4 ((color_4 + sel_2->color).x, (color_4 + sel_2->color).y, (color_4 + sel_2->color).z, w_14)));
        sel_2->color = _S1108;
        sel_2->glow = _S1108;
        color_4 = _S1108;
        uint _S1114 = (fcptTakeItem());
        sel_2->item = _S1114;
        bool _S1115 = (sel_2->item) == 4294967295U;
        if(_S1115)
        {
            return false;
        }
        uint2  _S1116 = (fcptRenderSize());
        uint _S1117 = _S1116.x;
        uint _S1118 = _S1117 * _S1116.y;
        uint _S1119 = sel_2->item % _S1118;
        uint _S1120 = _S1119 % _S1117;
        int _S1121 = int(_S1120);
        uint _S1122 = _S1119 / _S1117;
        int2  _S1123 = make_int2 (_S1121, int(_S1122));
        Domain dom_6 = _S1111;
        bool _S1124 = (fcptCurrentDomain((_S1123), (&dom_6)));
        float _S1125 = _slang_select(_S1124, 1.0f,0.0f);
        bool _S1126 = _S1125 > 0.0f;
        bool _S1127;
        if(_S1126)
        {
            uint _S1128 = (fcptFrame());
            uint _S1129 = sel_2->item / _S1118;
            uint _S1130 = _S1128 + _S1129;
            Domain _S1131 = dom_6;
            bool _S1132 = beginPath_0(_S1123, _S1119, _S1130, &_S1131, scale_4, r_4, path_1, &color_4);
            _S1127 = _S1132;
        }
        else
        {
            _S1127 = false;
        }
        if(_S1127)
        {
            return true;
        }
        w_14 = _S1125;
    }
}

static __device__ bool regenerating_0(bool sums_0)
{
    bool _S1133;
    if(sums_0)
    {
        bool _S1134 = (fcptRegenerates());
        _S1133 = _S1134;
    }
    else
    {
        _S1133 = false;
    }
    if(_S1133)
    {
        uint _S1135 = (fcptSamples());
        _S1133 = _S1135 == 1U;
    }
    else
    {
        _S1133 = false;
    }
    return _S1133;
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
    bool _S1136 = wavelength_5 > 0.0f;
    if(_S1136)
    {
        float _S1137 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1137);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_2, uint offset_2, uint count_3)
{
    return (e_2 >> offset_2) & ((1U << count_3) - 1U);
}

__device__ float3  safeDivide(float3  a_8, float3  b_3)
{
    float3  _S1138 = a_8 / b_3;
    float3  _S1139 = make_float3 (0.0f);
    bool3  _S1140 = b_3 == _S1139;
    float3  _S1141 = _slang_select(_S1140, _S1139,_S1138);
    return _S1141;
}

__device__ Reservoir withEnd(Reservoir r_5, uint end_type_0, uint end_0, float3  f_7)
{
    Reservoir candidate_0 = r_5;
    uint _S1142 = insertBits_0(r_5.path, end_0, 0U, 5U);
    uint _S1143 = insertBits_0(_S1142, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1143;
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
    float _S1144 = rgb_to_greyscale(abs_0(f_8));
    return _S1144;
}

__device__ void offer(Selection * sel_3, Reservoir candidate_1, float3  weight_1)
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
    bool _S1149 = sel_3->sums;
    if(_S1149)
    {
        float3  _S1150 = sel_3->color + weight_1;
        sel_3->color = _S1150;
        return;
    }
    float _S1151 = sel_3->w_sum + _S1145;
    sel_3->w_sum = _S1151;
    float3  _S1152 = sel_3->color + weight_1;
    sel_3->color = _S1152;
    Random _S1153 = pcg(sel_3->random_state);
    sel_3->random_state = _S1153.state;
    bool _S1154 = (_S1153.value * sel_3->w_sum) <= _S1145;
    if(_S1154)
    {
        sel_3->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_6, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_5, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, Selection * sel_4)
{
    Shift _S1155 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1156 = !nee_vertex_0->none;
    float _S1157 = _slang_select(_S1156, sky_pdf_0,0.0f);
    float3  _S1158 = ray_2->unit_direction;
    float _S1159 = escapeWeight_0(_S1157, ray_2->unit_direction);
    uint _S1160 = prev_0->lobe;
    bool _S1161 = (fcptFlagsEscapes());
    float3  _S1162 = environment_0(_S1158, b_4, (prev_0->lobe) | _slang_select(_S1161, 8U,0U));
    float3  _S1163 = pathColor(throughput_0 * _S1162, spectral_weight_0, wavelength_6);
    if(replay_1)
    {
        bool _S1164 = b_4 == stop_0;
        bool _S1165;
        if(_S1164)
        {
            _S1165 = rc_0 == 3U;
        }
        else
        {
            _S1165 = false;
        }
        if(_S1165)
        {
            return Shift_x24init_0(_S1163 * make_float3 (_S1159) / make_float3 (r_6->jac), density_4 / r_6->jac);
        }
        bool _S1166 = rc_0 == 0U;
        if(_S1166)
        {
            _S1165 = end_type_1 == 3U;
        }
        else
        {
            _S1165 = false;
        }
        if(_S1165)
        {
            _S1165 = b_4 == end_1;
        }
        else
        {
            _S1165 = false;
        }
        if(_S1165)
        {
            _S1165 = !prev_0->rough;
        }
        else
        {
            _S1165 = false;
        }
        if(_S1165)
        {
            return Shift_x24init_0(_S1163 * make_float3 (_S1159), 1.0f);
        }
        return _S1155;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1167 = chain_0->path;
    uint _S1168 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1169 = _S1168 == 1U;
    if(_S1169)
    {
        uint _S1170 = extractBits_0(_S1167, 5U, 5U);
        bool _S1171 = _S1170 == b_4;
        float _S1172 = _slang_select(_S1171, 1.0f,_S1159);
        float3  _S1173 = safeDivide(_S1163 * make_float3 (_S1172), chain_throughput_0);
        (&candidate_2)->radiance = _S1173;
    }
    else
    {
        bool _S1174 = prev_0->rough;
        if(_S1174)
        {
            uint _S1175 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1176 = insertBits_0(_S1175, 3U, 10U, 2U);
            uint _S1177 = insertBits_0(_S1176, _S1160, 15U, 3U);
            bool _S1178 = prev_0->inside;
            uint _S1179 = _slang_select(_S1178, 1U,0U);
            uint _S1180 = insertBits_0(_S1177, _S1179, 22U, 1U);
            (&candidate_2)->path = _S1180;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1158;
        }
    }
    float3  _S1181 = _S1163 * make_float3 (_S1159);
    Reservoir _S1182 = withEnd(candidate_2, 3U, b_4, _S1181);
    offer(sel_4, _S1182, _S1181 * make_float3 (scale_5) / make_float3 (density_4));
    return _S1155;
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

__device__ void offerShifted(Selection * sel_5, Reservoir r_7, Shift shifted_0, float mis_0)
{
    Reservoir candidate_3 = r_7;
    float3  _S1183 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1183;
    float _S1184 = r_7.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1184;
    offer(sel_5, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_7.w));
    return;
}

__device__ Reservoir finalize(Selection sel_6, float c_2)
{
    Reservoir r_8 = sel_6.r;
    float _S1185 = resamplingTarget((&r_8)->f);
    float _S1186 = sel_6.w_sum / _S1185;
    bool _S1187 = _S1185 > 0.0f;
    float _S1188 = _slang_select(_S1187, _S1186,0.0f);
    (&r_8)->w = _S1188;
    (&r_8)->c = c_2;
    return r_8;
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
    uint2  _S1189 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1190 = make_int2 ((int)_S1189.x, (int)_S1189.y);
    float3  _S1191 = make_float3 (0.0f);
    float2  _S1192 = make_float2 (0.0f);
    FKHit _S1193 = Hit_x24init_0(_S1192, 0U, 0U, 0U, 0.0f);
    Domain _S1194 = Domain_x24init_0(_S1191, _S1191, &_S1193, 0.0f, 0.0f, _S1192);
    Domain dom_7 = _S1194;
    bool _S1195 = (fcptCurrentDomain((_S1190), (&dom_7)));
    bool _S1196 = !_S1195;
    if(_S1196)
    {
        Reservoir _S1197 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1190), (_S1197), ((&dom_7)->hit));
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
    Selection sel_7 = _S1208;
    uint _S1209 = (fcptFrame());
    uint _S1210 = hash(_S1209);
    uint _S1211 = global_invocation_id_0.x;
    uint2  _S1212 = (fcptRenderSize());
    uint _S1213 = stream(_S1210, _S1211 + _S1212.x * global_invocation_id_0.y);
    uint _S1214 = stream(_S1213, 195U);
    (&sel_7)->random_state = _S1214;
    t_7 = 0U;
    float canonical_mis_0 = _S1207;
    for(;;)
    {
        uint _S1215 = (fcptRestirNeighbours());
        if(t_7 < _S1215)
        {
        }
        else
        {
            break;
        }
        int2  _S1216 = partners_0[t_7];
        bool _S1217 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1217)
        {
            float _S1218 = (c_n_0[t_7] + _S1204) / c_sum_0;
            bool _S1219 = _S1205 > 0.0f;
            float canonical_mis_1;
            if(_S1219)
            {
                uint4  _S1220 = (fcptShiftData((_S1190), (t_7)));
                float4  _S1221 = asfloat_0(_S1220);
                float _S1222 = _S1218 * _S1204 * _S1205;
                float _S1223 = _S1204 * _S1205;
                float _S1224 = resamplingTarget(float3 {_S1221.x, _S1221.y, _S1221.z});
                float canonical_mis_2 = canonical_mis_0 + _S1222 / (_S1223 + c_n_0[t_7] * _S1224);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            uint4  _S1225 = (fcptShiftData((_S1216), (t_7)));
            float4  _S1226 = asfloat_0(_S1225);
            float3  _S1227 = float3 {_S1226.x, _S1226.y, _S1226.z};
            bool _S1228 = any_1(_S1227 != _S1191);
            bool _S1229;
            if(_S1228)
            {
                _S1229 = (c_n_0[t_7]) > 0.0f;
            }
            else
            {
                _S1229 = false;
            }
            if(_S1229)
            {
                Reservoir _S1230 = (fcptLoadReservoirTemporal((_S1216)));
                float _S1231 = resamplingTarget(_S1230.f);
                Shift _S1232 = Shift_x24init_0(_S1227, _S1226.w);
                float _S1233 = _S1218 * c_n_0[t_7] * _S1231;
                float _S1234 = c_n_0[t_7] * _S1231;
                float _S1235 = resamplingTarget(_S1227);
                offerShifted(&sel_7, _S1230, _S1232, _S1233 / (_S1234 + _S1204 * _S1235));
            }
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_7, _S1198, Shift_x24init_0(_S1198.f, 1.0f), canonical_mis_0);
    Reservoir _S1236 = finalize(sel_7, c_sum_0);
    fcptStoreReservoirPrevious((_S1190), (_S1236), ((&dom_7)->hit));
    fcptStorePreviousLayer((_S1190), (5U), (make_uint4 (asuint_0((&(&dom_7)->hit)->uv).x, asuint_0((&(&dom_7)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1190), (make_float4 ((&sel_7)->color.x, (&sel_7)->color.y, (&sel_7)->color.z, 0.0f)));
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
    uint _S1237 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1238 = _S1237 != 4294967295U;
    if(_S1238)
    {
        uint2  _S1239 = make_uint2 (_S1237, _S1237 >> 14U) & make_uint2 (16383U);
        int2  _S1240 = make_int2 ((int)_S1239.x, (int)_S1239.y);
        ShiftJob _S1241 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1241;
        Shift _S1242 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1243 = _S1237 >> 28U;
        bool _S1244 = spatialJob_0(_S1240, _S1243, &shift_job_0, true);
        Shift shifted_1;
        if(_S1244)
        {
            Domain _S1245 = (&shift_job_0)->dom;
            Reservoir _S1246 = (&shift_job_0)->r;
            Shift _S1247 = passShift_0(&_S1245, &_S1246);
            shifted_1 = _S1247;
        }
        else
        {
            shifted_1 = _S1242;
        }
        fcptStoreShiftData((_S1240), (_S1243), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1248 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1249 = _S1248 != 4294967295U;
    if(_S1249)
    {
        uint2  _S1250 = make_uint2 (_S1248, _S1248 >> 14U) & make_uint2 (16383U);
        int2  _S1251 = make_int2 ((int)_S1250.x, (int)_S1250.y);
        int2  _S1252 = storedNeighbor_0(_S1251);
        uint _S1253 = _S1248 >> 28U;
        Shift _S1254 = temporalShiftAt_0(_S1251, _S1252, _S1253);
        fcptStoreTemporalShift((_S1251), (_S1253), (make_uint4 (asuint_1(_S1254.f).x, asuint_1(_S1254.f).y, asuint_1(_S1254.f).z, (F32_asuint((_S1254.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_9, float b_5, float t_10)
{
    return a_9 + (b_5 - a_9) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1255 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1256 = make_int2 ((int)_S1255.x, (int)_S1255.y);
    float3  _S1257 = make_float3 (0.0f);
    float2  _S1258 = make_float2 (0.0f);
    FKHit _S1259 = Hit_x24init_0(_S1258, 0U, 0U, 0U, 0.0f);
    Domain _S1260 = Domain_x24init_0(_S1257, _S1257, &_S1259, 0.0f, 0.0f, _S1258);
    Domain dom_8 = _S1260;
    bool _S1261 = (fcptCurrentDomain((_S1256), (&dom_8)));
    bool _S1262 = !_S1261;
    if(_S1262)
    {
        Reservoir _S1263 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1256), (_S1263), ((&dom_8)->hit));
        return;
    }
    Reservoir _S1264 = (fcptLoadReservoirInitial((_S1256)));
    bool _S1265 = (fcptTemporalQueued());
    bool _S1266 = (fcptSceneUnchanged());
    bool _S1267;
    if(_S1266)
    {
        _S1267 = true;
    }
    else
    {
        _S1267 = !_S1265;
    }
    int2  q_3;
    if(_S1267)
    {
        int2  _S1268 = sampleNeighbor_0(_S1256, _S1264.seed);
        q_3 = _S1268;
    }
    else
    {
        int2  _S1269 = storedNeighbor_0(_S1256);
        q_3 = _S1269;
    }
    bool _S1270 = (q_3.x) >= int(0);
    Reservoir r_9;
    if(_S1270)
    {
        Reservoir _S1271 = (fcptLoadReservoirPrevious((q_3)));
        float _S1272 = (F32_min((_S1271.c), (20.0f)));
        uint _S1273 = (fcptRestirDecorrelation());
        bool _S1274 = _S1273 == 1U;
        float c_t_0;
        if(_S1274)
        {
            uint4  _S1275 = (fcptDuplication((q_3)));
            float _S1276 = (U32_asfloat((_S1275.x)));
            float _S1277 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1276), (0.10000000149011612f))));
            float _S1278 = (F32_min((_S1271.c), (_S1277)));
            c_t_0 = _S1278;
        }
        else
        {
            c_t_0 = _S1272;
        }
        bool _S1279 = (fcptSceneUnchanged());
        float4  _S1280 = make_float4 (_S1271.f.x, _S1271.f.y, _S1271.f.z, 1.0f);
        bool _S1281 = !_S1279;
        if(_S1281)
        {
            _S1267 = _S1265;
        }
        else
        {
            _S1267 = false;
        }
        float4  to_current_0;
        if(_S1267)
        {
            uint4  _S1282 = (fcptTemporalShift((_S1256), (0U)));
            float4  _S1283 = asfloat_0(_S1282);
            to_current_0 = _S1283;
        }
        else
        {
            if(_S1281)
            {
                _S1267 = !_S1265;
            }
            else
            {
                _S1267 = false;
            }
            if(_S1267)
            {
                Shift _S1284 = temporalShiftAt_0(_S1256, q_3, 0U);
                float4  _S1285 = make_float4 (_S1284.f.x, _S1284.f.y, _S1284.f.z, _S1284.jac);
                to_current_0 = _S1285;
            }
            else
            {
                to_current_0 = _S1280;
            }
        }
        Domain own_1 = _S1260;
        if(_S1279)
        {
            _S1267 = true;
        }
        else
        {
            bool _S1286 = (fcptPreviousScenes());
            bool _S1287 = !_S1286;
            if(_S1287)
            {
                _S1267 = (_S1264.w) > 0.0f;
            }
            else
            {
                _S1267 = false;
            }
            if(_S1267)
            {
                bool _S1288 = (fcptStoredDomainInitial((_S1256), (_S1264.seed), (&own_1)));
                _S1267 = _S1288;
            }
            else
            {
                _S1267 = false;
            }
            if(_S1267)
            {
                Domain _S1289 = (fcptPreviousDomain((q_3), (_S1264.seed)));
                Domain _S1290 = _S1289;
                Domain _S1291 = own_1;
                bool _S1292 = sameDomain_0(&_S1290, &_S1291);
                _S1267 = _S1292;
            }
            else
            {
                _S1267 = false;
            }
        }
        float4  _S1293 = make_float4 (_S1264.f.x, _S1264.f.y, _S1264.f.z, 1.0f);
        bool _S1294 = !_S1267;
        if(_S1294)
        {
            _S1267 = _S1265;
        }
        else
        {
            _S1267 = false;
        }
        float4  to_previous_0;
        if(_S1267)
        {
            uint4  _S1295 = (fcptTemporalShift((_S1256), (1U)));
            float4  _S1296 = asfloat_0(_S1295);
            to_previous_0 = _S1296;
        }
        else
        {
            if(_S1294)
            {
                _S1267 = !_S1265;
            }
            else
            {
                _S1267 = false;
            }
            if(_S1267)
            {
                Shift _S1297 = temporalShiftAt_0(_S1256, q_3, 1U);
                float4  _S1298 = make_float4 (_S1297.f.x, _S1297.f.y, _S1297.f.z, _S1297.jac);
                to_previous_0 = _S1298;
            }
            else
            {
                to_previous_0 = _S1293;
            }
        }
        float _S1299 = resamplingTarget(_S1264.f);
        float _S1300 = resamplingTarget(_S1271.f);
        Selection _S1301 = (Selection{});
        Selection sel_8 = _S1301;
        uint _S1302 = (fcptFrame());
        uint _S1303 = hash(_S1302);
        uint _S1304 = global_invocation_id_1.x;
        uint2  _S1305 = (fcptRenderSize());
        uint _S1306 = stream(_S1303, _S1304 + _S1305.x * global_invocation_id_1.y);
        uint _S1307 = stream(_S1306, 194U);
        (&sel_8)->random_state = _S1307;
        float _S1308 = _S1264.c * _S1299;
        float4  _S1309 = to_previous_0;
        float _S1310 = resamplingTarget(float3 {_S1309.x, _S1309.y, _S1309.z});
        float _S1311 = _S1308 / (_S1308 + c_t_0 * _S1310);
        float _S1312 = c_t_0 * _S1300;
        float4  _S1313 = to_current_0;
        float3  _S1314 = float3 {_S1313.x, _S1313.y, _S1313.z};
        float _S1315 = resamplingTarget(_S1314);
        float _S1316 = _S1312 / (_S1312 + _S1264.c * _S1315);
        float2  _S1317 = make_float2 (_S1311, _S1316);
        offerShifted(&sel_8, _S1264, Shift_x24init_0(_S1264.f, 1.0f), _S1311);
        offerShifted(&sel_8, _S1271, Shift_x24init_0(_S1314, to_current_0.w), _S1316);
        Reservoir _S1318 = finalize(sel_8, _S1264.c + c_t_0);
        r_9 = _S1318;
    }
    else
    {
        r_9 = _S1264;
    }
    fcptStoreReservoirTemporal((_S1256), (r_9), ((&dom_8)->hit));
    return;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1319 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1320 = make_int2 ((int)_S1319.x, (int)_S1319.y);
    float3  _S1321 = make_float3 (0.0f);
    float2  _S1322 = make_float2 (0.0f);
    FKHit _S1323 = Hit_x24init_0(_S1322, 0U, 0U, 0U, 0.0f);
    Domain _S1324 = Domain_x24init_0(_S1321, _S1321, &_S1323, 0.0f, 0.0f, _S1322);
    Domain dom_9 = _S1324;
    uint _S1325 = global_invocation_id_2.x;
    uint2  _S1326 = (fcptRenderSize());
    uint _S1327 = _S1325 + _S1326.x * global_invocation_id_2.y;
    bool _S1328 = (fcptCurrentDomain((_S1320), (&dom_9)));
    bool _S1329 = !_S1328;
    if(_S1329)
    {
        Reservoir _S1330 = (Reservoir{});
        fcptStoreReservoirInitial((_S1320), (_S1330), ((&dom_9)->hit));
        bool _S1331 = (fcptRestirUsed());
        bool _S1332 = regenerating_0(!_S1331);
        if(_S1332)
        {
            fcptStorePathColor((_S1327), (make_float4 (0.0f)));
        }
        return;
    }
    uint _S1333 = (fcptFrame());
    uint _S1334 = hash(_S1333);
    uint _S1335 = stream(_S1334, _S1327);
    Selection _S1336 = (Selection{});
    Selection initial_0 = _S1336;
    uint _S1337 = stream(_S1335, 193U);
    (&initial_0)->random_state = _S1337;
    bool _S1338 = (fcptRestirUsed());
    bool _S1339 = !_S1338;
    (&initial_0)->sums = _S1339;
    uint _S1340 = stream(_S1335, 0U);
    (&(&initial_0)->r)->seed = _S1340;
    FKHit _S1341 = (&dom_9)->hit;
    uint _S1342 = (fcptSamples());
    float _S1343 = 1.0f / float(_S1342);
    float3  seen_3 = _S1321;
    bool _S1344 = regenerating_0((&initial_0)->sums);
    FKHit hit_2;
    if(_S1344)
    {
        (&initial_0)->item = _S1327;
        uint _S1345 = (fcptFrame());
        Domain _S1346 = dom_9;
        Reservoir r_10;
        Domain path_2;
        bool _S1347 = beginPath_0(_S1320, _S1327, _S1345, &_S1346, _S1343, &r_10, &path_2, &seen_3);
        bool _S1348;
        if(_S1347)
        {
            _S1348 = ((&(&initial_0)->r)->seed) == ((&r_10)->seed);
        }
        else
        {
            _S1348 = false;
        }
        if(_S1348)
        {
            FKHit _S1349 = (&path_2)->hit;
            hit_2 = _S1349;
        }
        else
        {
            hit_2 = _S1341;
        }
        if(_S1347)
        {
            _S1348 = true;
        }
        else
        {
            bool _S1350 = nextPath_0(&initial_0, _S1343, seen_3, &r_10, &path_2);
            _S1348 = _S1350;
        }
        if(_S1348)
        {
            Domain _S1351 = path_2;
            Reservoir _S1352 = r_10;
            Shift _S1353 = passWalk_0(&_S1351, &_S1352, false, _S1343, &initial_0);
        }
        Reservoir _S1354 = finalize(initial_0, 1.0f);
        fcptStoreReservoirInitial((_S1320), (_S1354), (hit_2));
        return;
    }
    hit_2 = _S1341;
    uint i_23 = 0U;
    for(;;)
    {
        uint _S1355 = (fcptSamples());
        if(i_23 < _S1355)
        {
        }
        else
        {
            break;
        }
        uint _S1356 = (fcptFrame());
        uint _S1357 = (fcptSamples());
        uint _S1358 = _S1356 * _S1357 + i_23;
        Domain _S1359 = dom_9;
        Reservoir r_11;
        Domain path_3;
        bool _S1360 = beginPath_0(_S1320, _S1327, _S1358, &_S1359, _S1343, &r_11, &path_3, &seen_3);
        bool _S1361 = !_S1360;
        if(_S1361)
        {
            uint i_24 = i_23 + 1U;
            i_23 = i_24;
            continue;
        }
        Domain _S1362 = path_3;
        Reservoir _S1363 = r_11;
        Shift _S1364 = passWalk_0(&_S1362, &_S1363, false, _S1343, &initial_0);
        bool _S1365 = ((&(&initial_0)->r)->seed) == ((&r_11)->seed);
        FKHit hit_3;
        if(_S1365)
        {
            FKHit _S1366 = (&path_3)->hit;
            hit_3 = _S1366;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_24 = i_23 + 1U;
        i_23 = i_24;
    }
    uint _S1367 = (fcptSamples());
    float3  _S1368 = seen_3 + (&initial_0)->glow / make_float3 (float(_S1367));
    seen_3 = _S1368;
    float3  _S1369 = seen_3;
    float3  _S1370 = seen_3 + (&initial_0)->color;
    bool _S1371 = (&initial_0)->sums;
    float3  _S1372 = _slang_select(_S1371, _S1370,_S1369);
    fcptAddColor((_S1320), (make_float4 (_S1372.x, _S1372.y, _S1372.z, 1.0f)));
    Reservoir _S1373 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1320), (_S1373), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_5)
{
    NEEVertex _S1374;
    (&_S1374)->none = none_0;
    (&_S1374)->pdf = pdf_3;
    (&_S1374)->origin = origin_5;
    (&_S1374)->smooth_n = smooth_n_4;
    (&_S1374)->start = start_5;
    return _S1374;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1375;
    (&_S1375)->rough = rough_0;
    (&_S1375)->lobe = lobe_1;
    (&_S1375)->pdf = pdf_4;
    (&_S1375)->cos = cos_0;
    (&_S1375)->inside = inside_0;
    return _S1375;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1376 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1377 = 64U + bounce_0 * 17U;
    uint _S1378 = (fkBlueNoiseSize());
    uint2  _S1379 = noiseOffset(_S1377, _S1378);
    uint2  _S1380 = (_S1376 + _S1379) & make_uint2 (2047U);
    return ((_S1380.x) | ((_S1380.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1381 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1382 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1383 = _S1382 / make_float3 (_S1381.x + _S1381.y + _S1381.z);
    float3  _S1384 = scatter_0 * _S1382 / make_float3 (dot_0(scatter_0, _S1381));
    float3  _S1385 = _slang_select(scatters_0, _S1384,_S1383);
    return _S1385;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1386 = b_6 > 0U;
    uint _S1387 = _slang_select(_S1386, prev_lobe_0,3U);
    return _S1387;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1388;
    (&_S1388)->extinction_behind = extinction_behind_0;
    (&_S1388)->extinction_front = extinction_front_0;
    (&_S1388)->fillings = fillings_0;
    (&_S1388)->side = side_1;
    (&_S1388)->depth = depth_3;
    (&_S1388)->lobe = lobe_2;
    (&_S1388)->surface = surface_4;
    (&_S1388)->length = length_2;
    (&_S1388)->width = width_1;
    (&_S1388)->own = *own_2;
    (&_S1388)->fiber = fiber_0;
    return _S1388;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1389 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1389)
    {
        return 0.07957746833562851f;
    }
    float _S1390 = g_0 * g_0;
    float _S1391 = 1.0f + _S1390 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1390) * 0.25f * 0.31830987334251404f / (_S1391 * (F32_sqrt((_S1391))));
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1392 = drawPair(random_state_8, 11U);
    float _S1393 = 1.0f - 2.0f * _S1392.x;
    float _S1394 = (F32_sqrt(((F32_max((1.0f - _S1393 * _S1393), (0.0f))))));
    float _S1395 = 6.28318548202514648f * _S1392.y;
    return make_float3 (_S1394 * (F32_cos((_S1395))), _S1394 * (F32_sin((_S1395))), _S1393);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1396 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1396)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1397 = isotropic_0(random_state_9);
        return _S1397;
    }
    float2  _S1398 = drawPair(random_state_9, 11U);
    float _S1399 = g_1 * g_1;
    float _S1400 = 2.0f * g_1;
    float _S1401 = (1.0f - _S1399) / (1.0f - g_1 + _S1400 * _S1398.x);
    float _S1402 = clamp_0((1.0f + _S1399 - _S1401 * _S1401) / _S1400, -1.0f, 1.0f);
    float _S1403 = (F32_sqrt(((F32_max((1.0f - _S1402 * _S1402), (0.0f))))));
    float _S1404 = 6.28318548202514648f * _S1398.y;
    float _S1405 = phaseHG_0(g_1, _S1402);
    *pdf_5 = _S1405;
    float3  _S1406 = tangentToWorld(make_float3 (_S1403 * (F32_cos((_S1404))), _S1402, _S1403 * (F32_sin((_S1404)))), dir_12);
    float3  _S1407 = ((((_S1406)) * make_float3(rnorm3df(((_S1406)).x, ((_S1406)).y, ((_S1406)).z))));
    return _S1407;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1408;
    (&_S1408)->albedo = albedo_1;
    (&_S1408)->emissive = emissive_1;
    (&_S1408)->roughness = roughness_0;
    (&_S1408)->metallic = metallic_0;
    (&_S1408)->transmission = transmission_0;
    (&_S1408)->ior = ior_1;
    (&_S1408)->absorption = absorption_0;
    (&_S1408)->specular_tint = specular_tint_0;
    (&_S1408)->specular_level = specular_level_0;
    (&_S1408)->translucent = translucent_0;
    (&_S1408)->sheen = sheen_2;
    (&_S1408)->sheen_roughness = sheen_roughness_0;
    (&_S1408)->anisotropy = anisotropy_0;
    (&_S1408)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1408)->tangent = tangent_2;
    (&_S1408)->velvet = velvet_0;
    (&_S1408)->toon = toon_2;
    (&_S1408)->dispersion = dispersion_0;
    (&_S1408)->coat = coat_3;
    (&_S1408)->coat_roughness = coat_roughness_0;
    (&_S1408)->coat_ior = coat_ior_0;
    (&_S1408)->coat_tint = coat_tint_0;
    (&_S1408)->coat_normal = coat_normal_0;
    return _S1408;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1409;
    (&_S1409)->scatter = scatter_1;
    (&_S1409)->extinction = extinction_1;
    (&_S1409)->g = g_2;
    return _S1409;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_16, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1410;
    (&_S1410)->smooth_n = smooth_n_5;
    (&_S1410)->geometry_n = geometry_n_3;
    (&_S1410)->geometry_offset = geometry_offset_2;
    (&_S1410)->material = *material_16;
    (&_S1410)->skip = skip_0;
    (&_S1410)->random_state = random_state_10;
    (&_S1410)->coverage = coverage_0;
    (&_S1410)->encloses = encloses_0;
    (&_S1410)->volume = *volume_0;
    (&_S1410)->fills = fills_0;
    (&_S1410)->hair = hair_0;
    (&_S1410)->closure_offset = closure_offset_0;
    (&_S1410)->closure_count = closure_count_0;
    return _S1410;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1411 = surface_5->coverage;
    bool _S1412 = u_1 < _S1411;
    if(_S1412)
    {
        return *surface_5;
    }
    float3  _S1413 = make_float3 (0.0f);
    float3  _S1414 = make_float3 (1.0f);
    BSDFMaterial _S1415 = Material_x24init_0(_S1413, _S1413, 0.0f, 0.0f, 0.0f, 0.0f, _S1413, _S1414, 1.0f, _S1413, _S1413, 0.5f, 0.0f, 0.0f, _S1413, 0.0f, _S1413, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1414, _S1413);
    BSDFMaterial material_17 = _S1415;
    (&material_17)->albedo = _S1414;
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
    bool _S1416 = transmission_1 > 0.0f;
    bool _S1417;
    if(_S1416)
    {
        _S1417 = true;
    }
    else
    {
        _S1417 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1418 = _slang_select(_S1417, 1.0f,-1.0f);
    return _S1418;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_11)
{
    return (dot_0(dir_13, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1419 = surface_6->geometry_n;
    float _S1420 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1421 = surface_6->smooth_n * make_float3 (_S1420);
    (&faced_0)->smooth_n = _S1421;
    float3  _S1422 = _S1419 * make_float3 (_S1420);
    (&faced_0)->geometry_n = _S1422;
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
    float3  _S1423 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1423));
}

__device__ bool dispersive(BSDFMaterial material_18)
{
    bool _S1424 = (material_18.dispersion) > 0.0f;
    bool _S1425;
    if(_S1424)
    {
        _S1425 = (material_18.ior) != 1.0f;
    }
    else
    {
        _S1425 = false;
    }
    return _S1425;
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
        uint _S1426 = (low_1 + high_1 + 1U) / 2U;
        bool _S1427 = (WAVELENGTH_CDF_0[_S1426]) <= u_2;
        if(_S1427)
        {
            low_1 = _S1426;
        }
        else
        {
            uint _S1428 = _S1426 - 1U;
            high_1 = _S1428;
        }
    }
    uint _S1429 = low_1;
    float _S1430 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1429]) / _S1430), _S1430 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1431 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1432 = (U32_min((uint(_S1431)), (79U)));
    uint _S1433 = 3U * _S1432;
    float3  _S1434 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1433], WAVELENGTH_WEIGHTS_0[_S1433 + 1U], WAVELENGTH_WEIGHTS_0[_S1433 + 2U]);
    float3  _S1435 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1433 + 3U], WAVELENGTH_WEIGHTS_0[_S1433 + 4U], WAVELENGTH_WEIGHTS_0[_S1433 + 5U]);
    return _S1434 + (_S1435 - _S1434) * make_float3 (_S1431 - float(_S1432));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_19)
{
    float _S1436 = rgb_to_greyscale(material_19->translucent);
    return _S1436 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1437 = !(dispersion_1 > 0.0f);
    if(_S1437)
    {
        return ior_2;
    }
    float _S1438 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1438 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_20, float n_dot_v_0)
{
    bool _S1439 = n_dot_v_0 < 0.0f;
    float _S1440 = _slang_select(_S1439, material_20.ior,1.0f);
    float _S1441 = _slang_select(_S1439, 1.0f,material_20.ior);
    return make_float2 (_S1440, _S1441);
}

__device__ float2  wavelengthEta(BSDFMaterial material_21, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_21;
    bool _S1442 = wavelength_9 > 0.0f;
    if(_S1442)
    {
        float _S1443 = dispersedIor(material_21.ior, material_21.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1443;
    }
    float2  _S1444 = vertexEta(refractive_0, n_dot_v_1);
    return _S1444;
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1445 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1446 = mix_0(make_float3 (_S1445), material_22.albedo, material_22.metallic);
    float _S1447 = rgb_to_greyscale(_S1446);
    float _S1448 = (F32_max(((1.0f - _S1447) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1449 = _S1448 > 0.03999999910593033f;
    bool _S1450;
    if(_S1449)
    {
        _S1450 = true;
    }
    else
    {
        _S1450 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1450;
}

__device__ bool closuresNEE(uint offset_3, uint count_6, float wavelength_10, float n_dot_v_3, float eta_i_7, float eta_o_6)
{
    bool nee_0 = false;
    uint k_6 = 0U;
    for(;;)
    {
        if(k_6 < count_6)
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
            BSDFMaterial _S1451 = (fkClosureMaterial((offset_3), (k_6)));
            BSDFMaterial _S1452 = pathMaterial(_S1451, wavelength_10);
            bool _S1453 = neeDecision(_S1452, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1453;
        }
        uint k_7 = k_6 + 1U;
        k_6 = k_7;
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
    MediumSides _S1454;
    (&_S1454)->behind = *behind_1;
    (&_S1454)->front = *front_0;
    (&_S1454)->fillings = fillings_1;
    (&_S1454)->face = face_1;
    return _S1454;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1455 = surface_7->geometry_n;
    MediumSides _S1456 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1456;
    bool _S1457 = surface_7->encloses;
    if(_S1457)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1458 = (dot_0(dir_15, _S1455)) > 0.0f;
        if(_S1458)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1459 = surface_8->geometry_n;
    ShadowContext _S1460 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1461 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1461)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1462 = - _S1459;
        float3  _S1463 = _slang_select(turned_0, _S1462,_S1459);
        (&faced_1)->geometry_n = _S1463;
        FKMedium _S1464 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1465 = faced_1;
        FKMedium _S1466 = _S1464;
        MediumSides _S1467 = mediumSides_0(&_S1465, &_S1466, filling_1, dir_16, outside_1);
        ShadowContext _S1468 = ShadowContext_x24init_0(_S1467.behind.extinction, _S1467.front.extinction, _S1467.fillings, _S1459, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1469 = _S1467.fillings;
            ShadowContext _S1470 = ShadowContext_x24init_0(_S1467.front.extinction, _S1467.behind.extinction, uint2 {_S1469.y, _S1469.x}, _S1459, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1470;
        }
        else
        {
            context_4 = _S1468;
        }
    }
    else
    {
        context_4 = _S1460;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_12, uint offset_4, uint count_7, float wavelength_11, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1471;
    uint i_27;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1472 = make_float3 (0.0f);
        _S1471 = _S1472;
        FixedArray<float3 , 6>  _S1473 = { { _S1472, _S1472, _S1472, _S1472, _S1472, _S1472 } };
        terms_4[int(0)] = _S1472;
        terms_4[int(1)] = _S1472;
        terms_4[int(2)] = _S1472;
        terms_4[int(3)] = _S1472;
        terms_4[int(4)] = _S1472;
        terms_4[int(5)] = _S1472;
        FixedArray<float, 6>  _S1474 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_5[int(0)] = 0.0f;
        pdfs_5[int(1)] = 0.0f;
        pdfs_5[int(2)] = 0.0f;
        pdfs_5[int(3)] = 0.0f;
        pdfs_5[int(4)] = 0.0f;
        pdfs_5[int(5)] = 0.0f;
        *density_6 = 0.0f;
        uint k_8 = 0U;
        float total_2 = 0.0f;
        for(;;)
        {
            if(k_8 < count_7)
            {
            }
            else
            {
                break;
            }
            float _S1475 = (fkClosureWeight((offset_4), (k_8)));
            float total_3 = total_2 + _S1475;
            uint k_9 = k_8 + 1U;
            k_8 = k_9;
            total_2 = total_3;
        }
        bool _S1476 = !(total_2 > 0.0f);
        if(_S1476)
        {
            break;
        }
        k_8 = 0U;
        for(;;)
        {
            if(k_8 < count_7)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1477 = (fkClosureMaterial((offset_4), (k_8)));
            BSDFMaterial _S1478 = pathMaterial(_S1477, wavelength_11);
            Facets _S1479 = drawFacets(in_dir_8, n_12, _S1478, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_12, _S1478, eta_i_8, eta_o_7, refracted_6, _S1479, &throughputs_2, &lp_1);
            float _S1480 = (fkClosureWeight((offset_4), (k_8)));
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
                bool _S1481 = (lp_1[i_27]) > 0.0f;
                if(_S1481)
                {
                    float3  _S1482 = terms_4[i_27] + make_float3 (_S1480) * throughputs_2[i_27] * make_float3 (lp_1[i_27]);
                    terms_4[i_27] = _S1482;
                    float _S1483 = _S1480 / total_2 * lp_1[i_27];
                    float _S1484 = pdfs_5[i_27] + _S1483;
                    pdfs_5[i_27] = _S1484;
                    float _S1485 = *density_6 + _S1483;
                    *density_6 = _S1485;
                }
                else
                {
                }
                uint i_28 = i_27 + 1U;
                i_27 = i_28;
            }
            uint k_10 = k_8 + 1U;
            k_8 = k_10;
        }
        break;
    }
    i_27 = 0U;
    float3  f_9 = _S1471;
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

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float2  eta_3, bool competing_1)
{
    float3  _S1486 = light_2->dir;
    bool _S1487 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1488 = closuresBSDF(in_dir_9, _S1486, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, eta_3.x, eta_3.y, _S1487, surface_9->random_state, &density_7);
    bool _S1489;
    if(competing_1)
    {
        _S1489 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1489 = false;
    }
    float3  _S1490 = _S1488 * light_2->radiance;
    float _S1491 = light_2->density * light_2->density;
    float _S1492 = _S1491 / (_S1491 + density_7 * density_7);
    float _S1493 = _slang_select(_S1489, _S1492,1.0f);
    return _S1490 * make_float3 (_S1493);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_23, float eta_i_9, float eta_o_8, bool competing_2, Facets * facets_3)
{
    float3  _S1494 = light_3->dir;
    bool _S1495 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1494, smooth_n_6, *material_23, eta_i_9, eta_o_8, _S1495, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1496;
    if(competing_2)
    {
        _S1496 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1496 = false;
    }
    float3  _S1497 = make_float3 (0.0f);
    uint i_30 = 0U;
    float3  f_11 = _S1497;
    for(;;)
    {
        if(i_30 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1498 = (pdfs_6[i_30]) > 0.0f;
        if(_S1498)
        {
            float3  f_12;
            if(_S1496)
            {
                float _S1499 = light_3->density;
                float _S1500 = pdfs_6[i_30] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_30] * make_float3 (pdfs_6[i_30]) / make_float3 (_S1499 * (1.0f + _S1500 * _S1500));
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
    float3  _S1501 = f_11 * light_3->radiance;
    float3  _S1502 = _S1501 * make_float3 (light_3->density);
    float3  _S1503 = _slang_select(_S1496, _S1502,_S1501);
    return _S1503;
}

__device__ float3  skyBSDF(float3  in_dir_11, float3  dir_17, FKSurface surface_10, BSDFMaterial material_24, float2  eta_4, bool is_inside_5, Facets facets_4, float pdf_6)
{
    FKSurface _S1504 = surface_10;
    BSDFMaterial _S1505 = material_24;
    Facets _S1506 = facets_4;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    float3  _S1507 = skyLobes_0(in_dir_11, dir_17, &_S1504, &_S1505, eta_4, is_inside_5, &_S1506, pdf_6, &terms_5, &pdfs_7);
    return _S1507;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_7)
{
    SampleBSDF _S1508;
    (&_S1508)->unit_direction = unit_direction_1;
    (&_S1508)->throughput = throughput_2;
    (&_S1508)->random_state = random_state_12;
    (&_S1508)->refracted = refracted_7;
    (&_S1508)->lobe = lobe_4;
    (&_S1508)->pdf = pdf_7;
    return _S1508;
}

struct ClosurePick_0
{
    BSDFMaterial material_25;
    Facets facets_5;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_26, Facets * facets_6, float total_5)
{
    ClosurePick_0 _S1509;
    (&_S1509)->material_25 = *material_26;
    (&_S1509)->facets_5 = *facets_6;
    (&_S1509)->total_4 = total_5;
    return _S1509;
}

static __device__ __noinline__ ClosurePick_0 closuresPick_0(float3  in_dir_12, float3  smooth_n_7, uint offset_5, uint count_8, float wavelength_13, uint random_state_13)
{
    uint k_11 = 0U;
    float total_6 = 0.0f;
    for(;;)
    {
        if(k_11 < count_8)
        {
        }
        else
        {
            break;
        }
        float _S1510 = (fkClosureWeight((offset_5), (k_11)));
        float total_7 = total_6 + _S1510;
        uint k_12 = k_11 + 1U;
        k_11 = k_12;
        total_6 = total_7;
    }
    float3  _S1511 = make_float3 (0.0f);
    float3  _S1512 = make_float3 (1.0f);
    Facets _S1513 = Facets_x24init_0(_S1511, _S1511);
    BSDFMaterial _S1514 = Material_x24init_0(_S1511, _S1511, 0.0f, 0.0f, 0.0f, 0.0f, _S1511, _S1512, 1.0f, _S1511, _S1511, 0.5f, 0.0f, 0.0f, _S1511, 0.0f, _S1511, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1512, _S1511);
    Facets _S1515 = _S1513;
    ClosurePick_0 _S1516 = ClosurePick_x24init_0(&_S1514, &_S1515, 0.0f);
    ClosurePick_0 picked_0 = _S1516;
    (&picked_0)->total_4 = total_6;
    bool _S1517 = !(total_6 > 0.0f);
    if(_S1517)
    {
        return picked_0;
    }
    Random _S1518 = draw(random_state_13, 2147483650U);
    float _S1519 = _S1518.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1519;
    for(;;)
    {
        uint _S1520 = pick_2 + 1U;
        if(_S1520 < count_8)
        {
        }
        else
        {
            break;
        }
        float _S1521 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1522 = !(u_3 >= _S1521);
        if(_S1522)
        {
            break;
        }
        float u_4 = u_3 - _S1521;
        pick_2 = _S1520;
        u_3 = u_4;
    }
    BSDFMaterial _S1523 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1524 = pathMaterial(_S1523, wavelength_13);
    (&picked_0)->material_25 = _S1524;
    Facets _S1525 = drawFacets(in_dir_12, smooth_n_7, (&picked_0)->material_25, random_state_13);
    (&picked_0)->facets_5 = _S1525;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_27, Weights w_15, uint random_state_14)
{
    float2  _S1526 = drawPair(random_state_14, 3U);
    float _S1527 = _S1526.x;
    float _S1528 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1527 * _S1527))))));
    float _S1529 = 6.28318548202514648f * _S1526.y;
    float3  _S1530 = tangentToWorld(make_float3 (_S1528 * (F32_cos((_S1529))), _S1527, _S1528 * (F32_sin((_S1529)))), n_i_11);
    float3  _S1531 = _S1530 + v_10;
    float3  _S1532 = ((((_S1531)) * make_float3(rnorm3df(((_S1531)).x, ((_S1531)).y, ((_S1531)).z))));
    float3  _S1533 = sheenVelvetBSDF(_S1530, v_10, _S1532, n_i_11, material_27, w_15);
    float _S1534 = sheenVelvetPDF(_S1527, n_i_dot_v_3, w_15);
    return SampleBSDF_x24init_0(_S1530, _S1533, random_state_14, false, 4U, _S1534);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_13, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_16, uint random_state_15)
{
    float3  _S1535 = reflect_0(in_dir_13, coat_h_4);
    float3  _S1536 = ((((_S1535)) * make_float3(rnorm3df(((_S1535)).x, ((_S1535)).y, ((_S1535)).z))));
    float3  _S1537 = coatBSDF(w_16);
    float _S1538 = coatPDF(v_11, coat_h_4, coat_frame_5, w_16);
    return SampleBSDF_x24init_0(_S1536, _S1537, random_state_15, false, 5U, _S1538);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1539 = (F32_sqrt((random_1_0)));
    float _S1540 = 6.28318548202514648f * random_2_0;
    float _S1541 = _S1539 * (F32_cos((_S1540)));
    float _S1542 = _S1539 * (F32_sin((_S1540)));
    float _S1543 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1541 * _S1541 - _S1542 * _S1542))))));
    return make_float3 (_S1541, _S1543, _S1542);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_28, Weights w_17, uint random_state_16)
{
    float2  _S1544 = drawPair(random_state_16, 3U);
    float3  _S1545 = sampleCosWeightedHemisphere(_S1544.x, _S1544.y);
    bool _S1546 = u_5 < (w_17.p_diffuse * w_17.translucent_share);
    float _S1547 = _S1545.y;
    float _S1548 = - _S1547;
    float _S1549 = _slang_select(_S1546, _S1548,_S1547);
    float3  _S1550 = tangentToWorld(make_float3 (_S1545.x, _S1549, _S1545.z), n_i_12);
    float3  _S1551 = diffuseBSDF(_S1550, n_i_12, material_28, w_17);
    float _S1552 = diffusePDF(_S1549, n_i_dot_v_4, material_28, w_17);
    return SampleBSDF_x24init_0(_S1550, _S1551, random_state_16, _S1546, 0U, _S1552);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_18, uint random_state_17)
{
    float2  _S1553 = drawPair(random_state_17, 3U);
    float _S1554 = _S1553.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1555 = (F32_acos((clamp_0(1.0f - _S1554, -1.0f, 1.0f))));
        core_0 = _S1555;
    }
    else
    {
        float _S1556 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1554)))), (1.0f))))));
        core_0 = _S1556;
    }
    float _S1557 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1558 = core_0 < (profile_3.a);
    float _S1559 = _slang_select(_S1558, core_0,_S1557);
    float t_11 = _S1559;
    int k_13 = int(0);
    for(;;)
    {
        if(k_13 < int(8))
        {
        }
        else
        {
            break;
        }
        float _S1560 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1561 = _S1560 * (F32_sin((t_11)));
        float _S1562 = (F32_cos((t_11)));
        float _S1563 = _slang_select(profile_3.glossy, 1.0f,_S1562);
        float _S1564 = _S1561 * _S1563;
        float _S1565 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1566 = (_S1565 - _S1554) / _S1564;
        bool _S1567 = _S1564 > 0.0f;
        float _S1568 = _slang_select(_S1567, _S1566,0.0f);
        float _S1569 = clamp_0(t_11 - _S1568, 0.0f, profile_3.b);
        int k_14 = k_13 + int(1);
        t_11 = _S1569;
        k_13 = k_14;
    }
    float _S1570 = 6.28318548202514648f * _S1553.y;
    float _S1571 = (F32_sin((t_11)));
    float3  _S1572 = tangentToWorld(make_float3 (_S1571 * (F32_cos((_S1570))), (F32_cos((t_11))), _S1571 * (F32_sin((_S1570)))), profile_3.axis);
    float3  _S1573 = toonBSDF(_S1572, n_i_13, profile_3, w_18);
    bool _S1574 = (dot_0(n_i_13, _S1572)) < 0.0f;
    float _S1575 = toonPDF(_S1572, n_i_13, profile_3, w_18);
    return SampleBSDF_x24init_0(_S1572, _S1573, random_state_17, _S1574, 6U, _S1575);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_29, Weights w_19, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1576 = maskingG1(w_19.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1577 = refractBSDF(_S1576, material_29, w_19);
    float _S1578 = refractPDF(dot_0(w_19.refracted, ggx_n_2), pdf_h_2, w_19, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_19.refracted, _S1577, random_state_18, true, 1U, _S1578);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_14, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_20, float pdf_h_3, uint random_state_19)
{
    float3  _S1579 = reflect_0(in_dir_14, ggx_n_3);
    float3  _S1580 = ((((_S1579)) * make_float3(rnorm3df(((_S1579)).x, ((_S1579)).y, ((_S1579)).z))));
    float _S1581 = maskingG1(_S1580, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1582 = reflectBSDF(_S1581, w_20);
    float _S1583 = reflectPDF(pdf_h_3, w_20);
    return SampleBSDF_x24init_0(_S1580, _S1582, random_state_19, false, 2U, _S1583);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_15, float3  n_13, BSDFMaterial material_30, float eta_i_11, float eta_o_10, Facets facets_7, uint random_init_0, float2  screen_space_0)
{
    float3  _S1584 = negate_0(in_dir_15);
    float _S1585 = dot_0(n_13, _S1584);
    float _S1586 = sign_0(_S1585);
    float3  n_i_16 = n_13 * make_float3 (_S1586);
    float _S1587 = (F32_abs((_S1585)));
    float _S1588 = material_30.roughness;
    float _S1589 = _S1588 * _S1588;
    AnisotropicFrame _S1590 = anisotropicFrame(material_30, n_i_16);
    SheenProfile _S1591 = sheenProfile(_S1584, n_i_16, material_30);
    CoatFrame _S1592 = coatFrame(material_30, n_i_16);
    float3  _S1593 = coatSeries(_S1592, material_30);
    Weights _S1594 = lobeWeights(in_dir_15, _S1584, n_i_16, facets_7.h, facets_7.coat_h, facets_7.h, facets_7.coat_h, _S1590, _S1591, _S1592, _S1593, material_30, eta_i_11, eta_o_10);
    Random _S1595 = draw(random_init_0, 2U);
    bool _S1596 = (_S1595.value) < (_S1594.p_sheen_velvet);
    if(_S1596)
    {
        SampleBSDF _S1597 = sheenVelvetSample(_S1584, n_i_16, _S1587, material_30, _S1594, _S1595.state);
        return _S1597;
    }
    float _S1598 = _S1595.value - _S1594.p_sheen_velvet;
    bool _S1599 = _S1598 < (_S1594.p_coat);
    if(_S1599)
    {
        SampleBSDF _S1600 = coatSample(in_dir_15, _S1584, facets_7.coat_h, _S1592, _S1594, _S1595.state);
        return _S1600;
    }
    float _S1601 = _S1598 - _S1594.p_coat;
    bool _S1602 = _S1601 < (_S1594.p_diffuse);
    if(_S1602)
    {
        SampleBSDF _S1603 = diffuseSample(_S1601, n_i_16, _S1587, material_30, _S1594, _S1595.state);
        return _S1603;
    }
    bool _S1604 = _S1601 < (_S1594.p_diffuse + _S1594.p_toon);
    if(_S1604)
    {
        ToonProfile _S1605 = toonProfile(_S1584, n_i_16, material_30);
        SampleBSDF _S1606 = toonSample(n_i_16, _S1605, _S1594, _S1595.state);
        return _S1606;
    }
    float _S1607 = vndfPDF(_S1584, facets_7.h, n_i_16, _S1587, _S1589, _S1590, _S1594.v_dot_h);
    bool _S1608 = (_S1601 - _S1594.p_toon) < (_S1594.p_diffuse + _S1594.p_refract);
    if(_S1608)
    {
        SampleBSDF _S1609 = refractSample(facets_7.h, n_i_16, _S1589, _S1590, material_30, _S1594, _S1607, eta_i_11, eta_o_10, _S1595.state);
        return _S1609;
    }
    SampleBSDF _S1610 = reflectSample(in_dir_15, facets_7.h, n_i_16, _S1589, _S1590, _S1594, _S1607, _S1595.state);
    return _S1610;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_16, float3  out_dir_3, float3  n_14, float eta_i_12, float eta_o_11)
{
    float3  _S1611 = negate_0(in_dir_16);
    float3  _S1612 = negate_0(make_float3 (eta_i_12) * _S1611 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1613 = ((((_S1612)) * make_float3(rnorm3df(((_S1612)).x, ((_S1612)).y, ((_S1612)).z))));
    float _S1614 = sign_0(dot_0(n_14, _S1611));
    float _S1615 = sign_0(dot_0(_S1612, n_14 * make_float3 (_S1614)));
    return _S1613 * make_float3 (_S1615);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_17, float3  out_dir_4, float3  n_15, uint offset_6, uint count_9, float wavelength_14, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_6;
    FixedArray<float, 6>  pdfs_8;
    for(;;)
    {
        float3  _S1616 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1617 = { { _S1616, _S1616, _S1616, _S1616, _S1616, _S1616 } };
        terms_6[int(0)] = _S1616;
        terms_6[int(1)] = _S1616;
        terms_6[int(2)] = _S1616;
        terms_6[int(3)] = _S1616;
        terms_6[int(4)] = _S1616;
        terms_6[int(5)] = _S1616;
        FixedArray<float, 6>  _S1618 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_8[int(0)] = 0.0f;
        pdfs_8[int(1)] = 0.0f;
        pdfs_8[int(2)] = 0.0f;
        pdfs_8[int(3)] = 0.0f;
        pdfs_8[int(4)] = 0.0f;
        pdfs_8[int(5)] = 0.0f;
        uint k_15 = 0U;
        float total_8 = 0.0f;
        for(;;)
        {
            if(k_15 < count_9)
            {
            }
            else
            {
                break;
            }
            float _S1619 = (fkClosureWeight((offset_6), (k_15)));
            float total_9 = total_8 + _S1619;
            uint k_16 = k_15 + 1U;
            k_15 = k_16;
            total_8 = total_9;
        }
        bool _S1620 = !(total_8 > 0.0f);
        if(_S1620)
        {
            density_8 = 0.0f;
            break;
        }
        k_15 = 0U;
        float density_9 = 0.0f;
        for(;;)
        {
            if(k_15 < count_9)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1621 = (fkClosureMaterial((offset_6), (k_15)));
            BSDFMaterial _S1622 = pathMaterial(_S1621, wavelength_14);
            Facets _S1623 = drawFacets(in_dir_17, n_15, _S1622, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_17, out_dir_4, n_15, _S1622, eta_i_13, eta_o_12, refracted_8, _S1623, &throughputs_4, &lp_2);
            float _S1624 = (fkClosureWeight((offset_6), (k_15)));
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
                bool _S1625 = (lp_2[i_32]) > 0.0f;
                if(_S1625)
                {
                    float3  _S1626 = terms_6[i_32] + make_float3 (_S1624) * throughputs_4[i_32] * make_float3 (lp_2[i_32]);
                    terms_6[i_32] = _S1626;
                    float _S1627 = _S1624 / total_8 * lp_2[i_32];
                    float _S1628 = pdfs_8[i_32] + _S1627;
                    pdfs_8[i_32] = _S1628;
                    float density_10 = density_8 + _S1627;
                    density_8 = density_10;
                }
                else
                {
                }
                uint i_33 = i_32 + 1U;
                i_32 = i_33;
            }
            uint k_17 = k_15 + 1U;
            k_15 = k_17;
            density_9 = density_8;
        }
        density_8 = density_9;
        break;
    }
    return density_8;
}

static __device__ bool boundsVolume_0(FKSurface * surface_11)
{
    return surface_11->encloses;
}

static __device__ Shift walk_0(Domain * first_3, Reservoir * first_r_0, bool replay_2, float scale_6, Selection * sel_9)
{
    bool collides_0;
    bool path_done_0;
    bool viewed_0;
    bool passed_0;
    bool turned_1;
    bool is_inside_6;
    bool passes_0;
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
    int _S1629;
    Shift ended_0;
    float density_12;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_8;
    float spread_3;
    float width_5;
    Domain dom_10 = *first_3;
    Reservoir r_12 = *first_r_0;
    float3  _S1630 = make_float3 (0.0f);
    Shift _S1631 = Shift_x24init_0(_S1630, 0.0f);
    uint _S1632 = extractBits_0((&r_12)->path, 0U, 5U);
    uint _S1633 = extractBits_0((&r_12)->path, 5U, 5U);
    uint _S1634 = extractBits_0((&r_12)->path, 10U, 2U);
    uint _S1635 = extractBits_0((&r_12)->path, 12U, 3U);
    bool _S1636;
    if(replay_2)
    {
        bool _S1637 = _S1635 == 4U;
        uint _S1638 = _slang_select(_S1637, 1U,0U);
        uint _S1639 = _S1632 + _S1638;
        uint _S1640 = (fcptMaxBounces());
        bool _S1641 = _S1635 == 1U;
        if(_S1641)
        {
            _S1636 = true;
        }
        else
        {
            _S1636 = _S1635 == 2U;
        }
        uint _S1642 = _slang_select(_S1636, 1U,0U);
        _S1636 = _S1639 > (_S1640 + _S1642);
    }
    else
    {
        _S1636 = false;
    }
    if(_S1636)
    {
        return _S1631;
    }
    uint _S1643 = _S1633 - 1U;
    bool _S1644 = _S1635 == 3U;
    uint _S1645 = _slang_select(_S1644, 1U,0U);
    uint _S1646 = _S1632 + _S1645;
    bool _S1647 = _S1634 == 0U;
    uint _S1648 = _slang_select(_S1647, _S1646,_S1643);
    FKHit _S1649 = (fcptReservoirHit((r_12)));
    FKRay ray_3;
    FKHit hit_4;
    float3  scatter_in_0;
    float3  weight_2;
    float3  glowed_0;
    float3  extinction_in_0;
    float g_in_0;
    uint filling_2;
    NEEVertex nee_vertex_1;
    Vertex prev_1;
    Reservoir chain_1;
    Domain _S1650 = dom_10;
    Reservoir _S1651 = r_12;
    float3  _S1652 = _S1650.x1 - _S1650.x0;
    float3  _S1653 = ((((_S1652)) * make_float3(rnorm3df(((_S1652)).x, ((_S1652)).y, ((_S1652)).z))));
    FKRay _S1654 = Ray_x24init_0(_S1650.x1, _S1653);
    ray_3 = _S1654;
    hit_4 = _S1650.hit;
    scatter_in_0 = _S1630;
    float3  _S1655 = make_float3 (1.0f);
    weight_2 = _S1655;
    glowed_0 = _S1630;
    extinction_in_0 = _S1630;
    g_in_0 = 0.0f;
    filling_2 = 4294967295U;
    float width_6 = _S1650.width + _S1650.spread * length_0(_S1652);
    NEEVertex _S1656 = NEEVertex_x24init_0(true, 0.0f, _S1630, _S1630, _S1630);
    nee_vertex_1 = _S1656;
    Vertex _S1657 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    prev_1 = _S1657;
    Reservoir _S1658 = (Reservoir{});
    chain_1 = _S1658;
    (&chain_1)->seed = _S1651.seed;
    uint _S1659 = extractBits_0(_S1651.path, 24U, 8U);
    uint strata_1 = insertBits_0(0U, _S1659, 24U, 8U);
    (&chain_1)->path = strata_1;
    (&ray_3)->origin = (&dom_10)->x0;
    float _S1660 = length_0((&dom_10)->x1 - (&dom_10)->x0);
    (&hit_4)->distance = _S1660;
    FKMedium _S1661 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1662 = filling_2;
    bool _S1663 = (fcptVaryingUsed());
    uint _S1664 = _slang_select(_S1663, _S1662,4294967295U);
    filling_2 = _S1664;
    scatter_in_0 = _S1661.scatter;
    extinction_in_0 = _S1661.extinction;
    g_in_0 = _S1661.g;
    Domain _S1665 = dom_10;
    Reservoir _S1666 = r_12;
    Reservoir _S1667 = chain_1;
    uint _S1668 = filling_2;
    for(;;)
    {
        bool _S1669 = (fcptVaryingUsed());
        if(_S1669)
        {
            _S1636 = _S1668 != 4294967295U;
        }
        else
        {
            _S1636 = false;
        }
        if(_S1636)
        {
            float _S1670 = (fcptMajorant((_S1668)));
            bool _S1671 = _S1670 > 0.0f;
            collides_0 = _S1671;
        }
        else
        {
            bool _S1672 = any_1(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1672;
        }
        if(replay_2)
        {
            path_done_0 = 4294967295U == _S1648;
        }
        else
        {
            path_done_0 = false;
        }
        if(path_done_0)
        {
            path_done_0 = _S1634 == 1U;
        }
        else
        {
            path_done_0 = false;
        }
        if(path_done_0)
        {
            path_done_0 = collides_0;
        }
        else
        {
            path_done_0 = false;
        }
        if(path_done_0)
        {
            ended_0 = _S1631;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1650.spread;
            width_3 = _S1665.width;
            density_11 = 1.0f;
            throughput_3 = _S1655;
            b_7 = 4294967295U;
            _S1636 = true;
            break;
        }
        bool _S1673 = (&prev_1)->rough;
        if(_S1673)
        {
            path_done_0 = !collides_0;
        }
        else
        {
            path_done_0 = false;
        }
        (&prev_1)->rough = path_done_0;
        uint _S1674 = stream(_S1666.seed, 384U);
        uint tracking_0 = _S1674;
        weight_2 = _S1655;
        glowed_0 = _S1630;
        b_7 = 4294967295U;
        spectral_weight_1 = _S1655;
        density_11 = 1.0f;
        spread_1 = _S1650.spread;
        width_3 = _S1665.width;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1629 = int(1);
                break;
            }
            float _S1675 = (&hit_4)->distance;
            if(_S1636)
            {
                float3  _S1676 = (&ray_3)->origin;
                float3  _S1677 = (&ray_3)->unit_direction;
                float _S1678 = (&hit_4)->distance;
                bool _S1679 = b_7 == 4294967295U;
                uint _S1680 = _slang_select(_S1679, 0U,b_7);
                uint _S1681 = (&prev_1)->lobe;
                uint _S1682 = _slang_select(_S1679, 3U,_S1681);
                float _S1683 = (fcptTrackMedium((_S1668), (_S1676), (_S1677), (_S1678), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1680), (_S1682), (_S1679)));
                wavelength_15 = _S1683;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1684 = noiseAddress(_S1666.seed, b_7);
                    Random _S1685 = draw(_S1684, 10U);
                    float _S1686 = 3.0f * _S1685.value;
                    uint _S1687 = (U32_min((uint(_S1686)), (2U)));
                    float _S1688 = - (F32_log((1.0f - (_S1686 - float(_S1687))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1687);
                    wavelength_15 = _S1688;
                }
                else
                {
                    wavelength_15 = _S1675;
                }
            }
            bool _S1689 = !(wavelength_15 < ((&hit_4)->distance));
            if(_S1689)
            {
                _S1629 = int(1);
                break;
            }
            fcptScattered((scatter_in_0), (extinction_in_0));
            if(_S1636)
            {
                path_done_0 = !replay_2;
            }
            else
            {
                path_done_0 = false;
            }
            if(path_done_0)
            {
                uint _S1690 = b_7 + 1U;
                uint _S1691 = (fcptMaxBounces());
                viewed_0 = _S1690 <= _S1691;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                float3  _S1692 = pathColor(spectral_weight_1 * glowed_0, _S1655, 0.0f);
                float3  _S1693 = _S1692 / make_float3 (density_11);
                float3  _S1694 = sel_9->glow + _S1693;
                sel_9->glow = _S1694;
            }
            else
            {
            }
            glowed_0 = _S1630;
            uint b_9 = b_7 + 1U;
            uint _S1695 = (fcptMaxBounces());
            bool _S1696 = b_9 > _S1695;
            if(_S1696)
            {
                _S1629 = int(0);
                ended_0 = _S1631;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1697 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1697;
            bool _S1698 = !_S1636;
            if(_S1698)
            {
                float3  _S1699 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1700 = spectral_weight_1 * _S1699;
                throughput_3 = _S1700;
            }
            else
            {
                float3  _S1701 = spectral_weight_1 * weight_2;
                throughput_3 = _S1701;
            }
            uint _S1702 = stream(_S1666.seed, b_9 + 320U);
            tracking_0 = _S1702;
            weight_2 = _S1655;
            float width_7 = width_3 + spread_1 * wavelength_15;
            float _S1703 = spread_1 + 3.14159274101257324f;
            bool _S1704 = !replay_2;
            if(_S1704)
            {
                passed_0 = true;
            }
            else
            {
                bool _S1705 = b_9 == _S1648;
                if(_S1705)
                {
                    passed_0 = _S1698;
                }
                else
                {
                    passed_0 = false;
                }
            }
            if(passed_0)
            {
                float3  _S1706 = (&ray_3)->origin;
                float3  _S1707 = (&ray_3)->unit_direction;
                float3  _S1708 = (&ray_3)->unit_direction;
                uint _S1709 = noiseAddress(_S1666.seed, b_9);
                float3  _S1710 = extinction_in_0;
                float3  _S1711 = extinction_in_0;
                uint2  _S1712 = make_uint2 (_S1668);
                float3  _S1713 = (&ray_3)->unit_direction;
                uint _S1714 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1715 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1716 = _S1715;
                ShadowContext _S1717 = ShadowContext_x24init_0(_S1710, _S1711, _S1712, _S1713, b_9, _S1714, false, wavelength_15, width_7, &_S1716, false);
                ShadowContext _S1718 = _S1717;
                TreeSample _S1719 = sampleLightTree_0(_S1706, _S1707, _S1708, 0.0f, true, _S1709, &_S1718);
                float _S1720 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1719.dir));
                uint _S1721 = (fcptMaxBounces());
                bool _S1722 = b_9 < _S1721;
                if(_S1722)
                {
                    turned_1 = (_S1719.density) > 0.0f;
                }
                else
                {
                    turned_1 = false;
                }
                float _S1723 = _slang_select(turned_1, _S1720,0.0f);
                float3  _S1724 = throughput_3 * _S1719.radiance;
                float _S1725 = powerHeuristic(_S1719.density, _S1723);
                float3  _S1726 = pathColor(_S1724 * make_float3 (_S1720 * _S1725), _S1655, 0.0f);
                chain_throughput_1 = _S1726;
            }
            else
            {
                chain_throughput_1 = _S1630;
            }
            if(replay_2)
            {
                turned_1 = b_9 == _S1648;
            }
            else
            {
                turned_1 = false;
            }
            if(turned_1)
            {
                bool _S1727 = _S1634 == 2U;
                if(_S1727)
                {
                    float _S1728 = resamplingTarget(chain_throughput_1);
                    _S1636 = _S1728 > 0.0f;
                }
                else
                {
                    _S1636 = false;
                }
                if(_S1636)
                {
                    Shift _S1729 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1629 = int(0);
                    ended_0 = _S1729;
                    wavelength_15 = _S1703;
                    threshold_0 = width_7;
                    layer_1 = b_9;
                    break;
                }
                _S1629 = int(0);
                ended_0 = _S1631;
                wavelength_15 = _S1703;
                threshold_0 = width_7;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                uint _S1730 = (fcptMaxBounces());
                is_inside_6 = b_9 >= _S1730;
            }
            else
            {
                is_inside_6 = false;
            }
            if(is_inside_6)
            {
                _S1629 = int(0);
                ended_0 = _S1631;
                wavelength_15 = _S1703;
                threshold_0 = width_7;
                layer_1 = b_9;
                break;
            }
            if(_S1704)
            {
                Reservoir candidate_4 = _S1667;
                uint _S1731 = extractBits_0(_S1667.path, 24U, 8U);
                uint _S1732 = insertBits_0(0U, _S1731, 24U, 8U);
                uint _S1733 = extractBits_0(_S1667.path, 10U, 2U);
                bool _S1734 = _S1733 == 1U;
                if(_S1734)
                {
                    float3  _S1735 = safeDivide(chain_throughput_1, _S1630);
                    (&candidate_4)->radiance = _S1735;
                }
                else
                {
                    uint _S1736 = insertBits_0(_S1732, b_9 + 1U, 5U, 5U);
                    uint _S1737 = insertBits_0(_S1736, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1737;
                }
                Reservoir _S1738 = withEnd(candidate_4, 0U, b_9, chain_throughput_1);
                offer(sel_9, _S1738, chain_throughput_1 * make_float3 (scale_6) / make_float3 (density_11));
                float _S1739 = survivalProbability(abs_0(throughput_3), density_11);
                uint _S1740 = (fcptMaxBounces());
                bool _S1741 = b_9 >= _S1740;
                if(_S1741)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S1742 = _S1739 < 1.0f;
                    if(_S1742)
                    {
                        uint _S1743 = noiseAddress(_S1666.seed, b_9);
                        Random _S1744 = draw(_S1743, 8U);
                        passes_0 = _S1739 < (_S1744.value);
                    }
                    else
                    {
                        passes_0 = false;
                    }
                }
                if(passes_0)
                {
                    _S1629 = int(0);
                    ended_0 = _S1631;
                    wavelength_15 = _S1703;
                    threshold_0 = width_7;
                    layer_1 = b_9;
                    break;
                }
                float _S1745 = density_11 * _S1739;
                density_11 = _S1745;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1746 = noiseAddress(_S1666.seed, b_9);
            float3  _S1747 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1746, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1747;
            NEEVertex _S1748 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1630, (&ray_3)->origin);
            nee_vertex_1 = _S1748;
            Vertex _S1749 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1749;
            float _S1750 = (&prev_1)->pdf;
            FKRay _S1751 = ray_3;
            FKHit _S1752 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1753 = (fcptTraverseInstanceBVH((_S1751), (true), (4.294967296e+09f), (false), (_S1752), (false)));
            hit_4 = _S1753;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1703;
            width_3 = width_7;
            sky_pdf_1 = _S1750;
        }
        if(_S1629 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_7 = layer_1;
            _S1636 = true;
            break;
        }
        ended_0 = _S1631;
        throughput_3 = spectral_weight_1;
        _S1636 = false;
        break;
    }
    if(_S1636)
    {
        return ended_0;
    }
    bool _S1754 = b_7 == 4294967295U;
    bool _S1755 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1755)
    {
        Reservoir _S1756 = r_12;
        Reservoir _S1757 = chain_1;
        FKRay _S1758 = ray_3;
        Vertex _S1759 = prev_1;
        NEEVertex _S1760 = nee_vertex_1;
        Shift _S1761 = escape_0(&_S1756, replay_2, _S1648, _S1634, _S1632, _S1635, scale_6, strata_1, &_S1757, _S1630, b_7, &_S1758, throughput_3, density_11, &_S1759, &_S1760, sky_pdf_1, _S1655, 0.0f, sel_9);
        return _S1761;
    }
    FKHit _S1762 = hit_4;
    uint _S1763 = filling_2;
    float3  _S1764 = scatter_in_0;
    float3  _S1765 = extinction_in_0;
    float3  _S1766 = weight_2;
    float3  _S1767 = glowed_0;
    float3  _S1768 = (&ray_3)->origin + make_float3 (_S1762.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1768;
    bool _S1769 = (fcptVaryingUsed());
    if(_S1769)
    {
        _S1636 = _S1763 != 4294967295U;
    }
    else
    {
        _S1636 = false;
    }
    if(_S1636)
    {
        bool _S1770 = !replay_2;
        if(_S1770)
        {
            float3  _S1771 = pathColor(throughput_3 * _S1767, _S1655, 0.0f);
            float3  _S1772 = _S1771 / make_float3 (density_11);
            float3  _S1773 = sel_9->glow + _S1772;
            sel_9->glow = _S1773;
        }
        else
        {
        }
        float3  _S1774 = throughput_3 * _S1766;
        throughput_3 = _S1774;
    }
    else
    {
        bool _S1775 = any_1(_S1765 > _S1630);
        if(_S1775)
        {
            float3  _S1776 = flightWeight_0(_S1764, _S1765, _S1762.distance, false);
            float3  _S1777 = throughput_3 * _S1776;
            throughput_3 = _S1777;
        }
        else
        {
        }
    }
    float width_8 = width_3 + spread_1 * _S1762.distance;
    float2  _S1778 = (&dom_10)->raster;
    bool _S1779 = !replay_2;
    if(_S1779)
    {
        bool _S1780 = regenerating_0(sel_9->sums);
        _S1636 = _S1780;
    }
    else
    {
        _S1636 = false;
    }
    uint _S1781 = b_7 + 1U;
    path_done_0 = false;
    float2  raster_1 = _S1778;
    viewed_0 = _S1754;
    b_7 = _S1781;
    width_3 = width_8;
    layer_1 = 0U;
    passed_0 = false;
    wavelength_15 = 0.0f;
    threshold_0 = 0.0f;
    spectral_weight_1 = _S1655;
    uint strata_2 = strata_1;
    turned_1 = false;
    is_inside_6 = false;
    chain_throughput_1 = _S1630;
    float3  reconnection_0 = _S1630;
    passes_0 = false;
    for(;;)
    {
        bool passed_1;
        bool turned_2;
        bool is_inside_7;
        bool viewed_1;
        bool passes_1;
        bool path_done_1;
        uint b_10;
        uint layer_2;
        float3  throughput_4;
        float3  spectral_weight_2;
        float3  chain_throughput_2;
        float3  reconnection_1;
        float width_9;
        float wavelength_16;
        float threshold_1;
        float density_13;
        float sky_pdf_3;
        float spread_4;
        float2  raster_2;
        if(path_done_0)
        {
            bool _S1782 = !_S1636;
            if(_S1782)
            {
                collides_0 = true;
            }
            else
            {
                bool _S1783 = nextPath_0(sel_9, scale_6, _S1630, &r_12, &dom_10);
                collides_0 = !_S1783;
            }
            if(collides_0)
            {
                break;
            }
            Domain _S1784 = dom_10;
            Reservoir _S1785 = r_12;
            float3  _S1786 = _S1784.x1 - _S1784.x0;
            float3  _S1787 = ((((_S1786)) * make_float3(rnorm3df(((_S1786)).x, ((_S1786)).y, ((_S1786)).z))));
            FKRay _S1788 = Ray_x24init_0(_S1784.x1, _S1787);
            ray_3 = _S1788;
            hit_4 = _S1784.hit;
            scatter_in_0 = _S1630;
            weight_2 = _S1655;
            glowed_0 = _S1630;
            extinction_in_0 = _S1630;
            g_in_0 = 0.0f;
            filling_2 = 4294967295U;
            float width_10 = _S1784.width + _S1784.spread * length_0(_S1786);
            nee_vertex_1 = _S1656;
            prev_1 = _S1657;
            Reservoir _S1789 = (Reservoir{});
            chain_1 = _S1789;
            (&chain_1)->seed = _S1785.seed;
            uint _S1790 = extractBits_0(_S1785.path, 24U, 8U);
            uint strata_3 = insertBits_0(0U, _S1790, 24U, 8U);
            (&chain_1)->path = strata_3;
            (&ray_3)->origin = (&dom_10)->x0;
            float _S1791 = length_0((&dom_10)->x1 - (&dom_10)->x0);
            (&hit_4)->distance = _S1791;
            Domain _S1792 = dom_10;
            FKHit _S1793 = hit_4;
            uint _S1794 = filling_2;
            float3  _S1795 = scatter_in_0;
            float3  _S1796 = extinction_in_0;
            float3  _S1797 = weight_2;
            float3  _S1798 = glowed_0;
            float3  _S1799 = (&ray_3)->origin + make_float3 (_S1793.distance) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1799;
            bool _S1800 = (fcptVaryingUsed());
            if(_S1800)
            {
                passed_1 = _S1794 != 4294967295U;
            }
            else
            {
                passed_1 = false;
            }
            if(passed_1)
            {
                if(_S1779)
                {
                    float3  _S1801 = pathColor(_S1798, _S1655, 0.0f);
                    float3  _S1802 = sel_9->glow + _S1801;
                    sel_9->glow = _S1802;
                }
                else
                {
                }
                throughput_4 = _S1797;
            }
            else
            {
                bool _S1803 = any_1(_S1796 > _S1630);
                if(_S1803)
                {
                    float3  _S1804 = flightWeight_0(_S1795, _S1796, _S1793.distance, false);
                    throughput_4 = _S1804;
                }
                else
                {
                    throughput_4 = _S1655;
                }
            }
            float width_11 = _S1792.width + _S1784.spread * _S1793.distance;
            float2  _S1805 = (&dom_10)->raster;
            raster_2 = _S1805;
            b_10 = 0U;
            width_9 = width_11;
            layer_2 = 0U;
            passed_1 = false;
            wavelength_16 = 0.0f;
            threshold_1 = 0.0f;
            turned_2 = false;
            is_inside_7 = false;
            spectral_weight_2 = _S1655;
            density_13 = 1.0f;
            strata_2 = strata_3;
            chain_throughput_2 = _S1630;
            reconnection_1 = _S1630;
            viewed_1 = true;
            sky_pdf_3 = 0.0f;
            spread_4 = _S1784.spread;
            passes_1 = false;
            path_done_1 = false;
        }
        else
        {
            raster_2 = raster_1;
            b_10 = b_7;
            width_9 = width_3;
            layer_2 = layer_1;
            passed_1 = passed_0;
            wavelength_16 = wavelength_15;
            throughput_4 = throughput_3;
            threshold_1 = threshold_0;
            turned_2 = turned_1;
            is_inside_7 = is_inside_6;
            spectral_weight_2 = spectral_weight_1;
            density_13 = density_11;
            chain_throughput_2 = chain_throughput_1;
            reconnection_1 = reconnection_0;
            viewed_1 = viewed_0;
            sky_pdf_3 = sky_pdf_1;
            spread_4 = spread_1;
            passes_1 = passes_0;
            path_done_1 = path_done_0;
        }
        float2  _S1806 = make_float2 (-1.0f);
        bool _S1807 = (fcptLampsUsed());
        if(_S1807)
        {
            collides_0 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        bool _S1808;
        if(replay_2)
        {
            _S1808 = _S1634 == 1U;
        }
        else
        {
            _S1808 = false;
        }
        bool _S1809;
        if(_S1808)
        {
            _S1809 = b_10 == _S1633;
        }
        else
        {
            _S1809 = false;
        }
        bool _S1810;
        if(_S1809)
        {
            bool _S1811 = ((&hit_4)->instance_index) != (_S1649.instance_index);
            if(_S1811)
            {
                _S1810 = true;
            }
            else
            {
                _S1810 = ((&hit_4)->triangle_index) != (_S1649.triangle_index);
            }
        }
        else
        {
            _S1810 = false;
        }
        if(_S1810)
        {
            return _S1631;
        }
        FKMedium _S1812 = Medium_x24init_0(_S1630, _S1630, 0.0f);
        BSDFMaterial _S1813 = Material_x24init_0(_S1630, _S1630, 0.0f, 0.0f, 0.0f, 0.0f, _S1630, _S1655, 1.0f, _S1630, _S1630, 0.5f, 0.0f, 0.0f, _S1630, 0.0f, _S1630, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1655, _S1630);
        FKMedium _S1814 = _S1812;
        FKSurface _S1815 = Surface_x24init_0(_S1630, _S1630, 0.0f, &_S1813, false, 0U, 1.0f, false, &_S1814, 4294967295U, _S1630, 0U, 0U);
        FKSurface surface_12 = _S1815;
        bool _S1816 = !collides_0;
        bool scatter_2;
        bool is_inside_8;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1816)
        {
            uint _S1817 = noiseAddress((&r_12)->seed, b_10);
            uint _S1818 = arrivalLobe_0(b_10, (&prev_1)->lobe);
            FKSurface _S1819 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1817), (width_9), (layer_2), (b_10), (_S1818), ((&ray_3)->unit_direction), (raster_2)));
            surface_12 = _S1819;
            float3  _S1820 = (&(&surface_12)->material)->emissive;
            float3  _S1821 = _slang_select(passed_1, _S1630,_S1820);
            (&(&surface_12)->material)->emissive = _S1821;
            uint _S1822 = noiseAddress((&r_12)->seed, b_10);
            Random _S1823 = draw(_S1822, 9U);
            FKSurface _S1824 = surface_12;
            FKSurface _S1825 = uncovered_0(&_S1824, _S1823.value);
            surface_12 = _S1825;
            float3  _S1826 = (&surface_12)->smooth_n;
            float _S1827 = facingSign((&(&surface_12)->material)->transmission, (&surface_12)->geometry_n, (&ray_3)->unit_direction);
            bool _S1828 = _S1827 < 0.0f;
            bool _S1829 = ((&(&surface_12)->material)->transmission) > 0.0f;
            if(_S1829)
            {
                bool _S1830 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_12)->geometry_n);
                scatter_2 = _S1830;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1831 = surface_12;
            FKSurface _S1832 = facingRay_0(&_S1831, (&ray_3)->unit_direction);
            surface_12 = _S1832;
            if(passed_1)
            {
                bool _S1833 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_12)->geometry_n);
                is_inside_8 = _S1833;
            }
            else
            {
                is_inside_8 = scatter_2;
            }
            if(is_inside_8)
            {
                float _S1834 = (&hit_4)->distance;
                float3  _S1835 = (&(&surface_12)->material)->absorption;
                float _S1836 = upsample((&(&surface_12)->material)->absorption, wavelength_16);
                float3  _S1837 = make_float3 (_S1836);
                bool _S1838 = wavelength_16 > 0.0f;
                float3  _S1839 = _slang_select(_S1838, _S1837,_S1835);
                float3  _S1840 = beerLambert(_S1834, _S1839);
                float3  _S1841 = throughput_4 * _S1840;
                throughput_5 = _S1841;
            }
            else
            {
                throughput_5 = throughput_4;
            }
            bool _S1842 = !(&surface_12)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_12)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1843 = b_10 == _S1781;
            if(_S1843)
            {
                float _S1844 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1844;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1845 = geometry_density_0;
            scatter_2 = _S1842;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1845;
            front_n_0 = _S1826;
            turned_1 = _S1828;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            threshold_0 = threshold_1;
            throughput_5 = throughput_4;
            front_n_0 = _S1630;
            turned_1 = turned_2;
            is_inside_8 = is_inside_7;
        }
        bool _S1846;
        if(scatter_2)
        {
            _S1846 = (&prev_1)->rough;
        }
        else
        {
            _S1846 = false;
        }
        bool _S1847;
        if(_S1846)
        {
            _S1847 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1847 = false;
        }
        float _S1848 = dot_0((&surface_12)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1849 = (fcptDispersionUsed());
        bool _S1850;
        if(_S1849)
        {
            _S1850 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1850 = false;
        }
        bool _S1851;
        if(_S1850)
        {
            _S1851 = scatter_2;
        }
        else
        {
            _S1851 = false;
        }
        bool _S1852;
        if(_S1851)
        {
            bool _S1853 = dispersive((&surface_12)->material);
            _S1852 = _S1853;
        }
        else
        {
            _S1852 = false;
        }
        float3  throughput_6;
        if(_S1852)
        {
            uint _S1854 = stream((&r_12)->seed, 512U);
            Random _S1855 = pcg(_S1854);
            uint _S1856 = extractBits_0((&r_12)->path, 25U, 7U);
            float _S1857 = (float(_S1856) + _S1855.value) / 128.0f;
            uint _S1858 = extractBits_0((&r_12)->path, 24U, 1U);
            bool _S1859 = _S1858 == 1U;
            float _S1860 = _slang_select(_S1859, _S1857,_S1855.value);
            float2  _S1861 = sampleWavelength(_S1860);
            float wavelength_17 = _S1861.x;
            float3  _S1862 = wavelengthWeights(wavelength_17);
            float3  _S1863 = _S1862 / make_float3 (_S1861.y);
            float _S1864 = upsample(throughput_5, wavelength_17);
            float3  _S1865 = make_float3 (_S1864);
            float _S1866 = upsample(scatter_in_0, wavelength_17);
            float3  _S1867 = make_float3 (_S1866);
            scatter_in_0 = _S1867;
            float _S1868 = upsample(extinction_in_0, wavelength_17);
            float3  _S1869 = make_float3 (_S1868);
            extinction_in_0 = _S1869;
            wavelength_15 = wavelength_17;
            throughput_6 = _S1865;
            spectral_weight_1 = _S1863;
        }
        else
        {
            wavelength_15 = wavelength_16;
            throughput_6 = throughput_5;
            spectral_weight_1 = spectral_weight_2;
        }
        BSDFMaterial material_31 = pathMaterial((&surface_12)->material, wavelength_15);
        bool _S1870 = (fcptHairUsed());
        bool _S1871;
        if(_S1870)
        {
            _S1871 = (dot_0((&surface_12)->hair, (&surface_12)->hair)) > 0.0f;
        }
        else
        {
            _S1871 = false;
        }
        bool _S1872;
        if(_S1871)
        {
            _S1872 = true;
        }
        else
        {
            BSDFMaterial _S1873 = material_31;
            bool _S1874 = isTranslucent_0(&_S1873);
            _S1872 = _S1874;
        }
        bool _S1875;
        if(_S1872)
        {
            _S1875 = true;
        }
        else
        {
            bool _S1876 = (material_31.transmission) > 0.0f;
            if(_S1876)
            {
                uint _S1877 = (fcptLayers((hit_4)));
                _S1875 = _S1877 == 1U;
            }
            else
            {
                _S1875 = false;
            }
        }
        float2  _S1878 = wavelengthEta(material_31, _S1848, wavelength_15);
        Facets facets_8;
        if(_S1871)
        {
            Facets _S1879 = Facets_x24init_0(_S1630, _S1630);
            facets_8 = _S1879;
        }
        else
        {
            Facets _S1880 = drawFacets((&ray_3)->unit_direction, (&surface_12)->smooth_n, material_31, (&surface_12)->random_state);
            facets_8 = _S1880;
        }
        bool _S1881 = ((&surface_12)->closure_count) >= 2U;
        bool nee_1;
        if(scatter_2)
        {
            uint _S1882 = (fcptMaxBounces());
            nee_1 = b_10 <= _S1882;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1883;
        if(nee_1)
        {
            _S1883 = _S1881;
        }
        else
        {
            _S1883 = false;
        }
        bool nee_2;
        if(_S1883)
        {
            bool _S1884 = closuresNEE((&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_15, _S1848, _S1878.x, _S1878.y);
            nee_2 = _S1884;
        }
        else
        {
            if(nee_1)
            {
                bool _S1885 = neeDecision(material_31, _S1848, _S1878.x, _S1878.y);
                nee_2 = _S1885;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1886;
        if(passed_1)
        {
            _S1886 = true;
        }
        else
        {
            _S1886 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1886)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1887 = emitted_0(material_31.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1888 = arrivalLobe_0(b_10, (&prev_1)->lobe);
            float3  _S1889 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_10), (_S1888), ((&hit_4)->distance)));
            emission_0 = _S1889;
        }
        else
        {
            emission_0 = _S1887;
        }
        bool _S1890;
        if(_S1779)
        {
            _S1890 = true;
        }
        else
        {
            _S1890 = b_10 >= _S1648;
        }
        bool _S1891;
        if(_S1890)
        {
            float _S1892 = rgb_to_greyscale(emission_0);
            _S1891 = _S1892 > 0.0f;
        }
        else
        {
            _S1891 = false;
        }
        float3  emission_1;
        if(_S1891)
        {
            NEEVertex _S1893 = nee_vertex_1;
            FKHit _S1894 = hit_4;
            float _S1895 = emissionWeight_0(&_S1893, &_S1894, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1895);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1896;
        if(replay_2)
        {
            _S1896 = _S1634 == 1U;
        }
        else
        {
            _S1896 = false;
        }
        bool _S1897;
        if(_S1896)
        {
            _S1897 = b_10 > _S1633;
        }
        else
        {
            _S1897 = false;
        }
        bool _S1898;
        if(_S1897)
        {
            _S1898 = b_10 == _S1632;
        }
        else
        {
            _S1898 = false;
        }
        bool _S1899;
        if(_S1898)
        {
            bool _S1900 = _S1635 == 1U;
            if(_S1900)
            {
                _S1899 = true;
            }
            else
            {
                _S1899 = _S1635 == 2U;
            }
        }
        else
        {
            _S1899 = false;
        }
        if(_S1899)
        {
            bool _S1901 = collides_0 != (_S1635 == 2U);
            if(_S1901)
            {
                return _S1631;
            }
            float3  _S1902 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1902 / make_float3 ((&r_12)->jac), density_13 / (&r_12)->jac);
        }
        uint _S1903 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1904 = _S1903 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1905 = insertBits_0(strata_2, b_10, 5U, 5U);
        uint _S1906 = insertBits_0(_S1905, 1U, 10U, 2U);
        uint _S1907 = insertBits_0(_S1906, (&prev_1)->lobe, 15U, 3U);
        bool _S1908 = (&prev_1)->inside;
        uint _S1909 = _slang_select(_S1908, 1U,0U);
        uint _S1910 = insertBits_0(_S1907, _S1909, 22U, 1U);
        (&here_0)->path = _S1910;
        uint _S1911 = (&here_0)->path;
        bool _S1912 = wavelength_15 > 0.0f;
        uint _S1913 = _slang_select(_S1912, 1U,0U);
        uint _S1914 = insertBits_0(_S1911, _S1913, 23U, 1U);
        (&here_0)->path = _S1914;
        float _S1915 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1915;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1916;
        if(replay_2)
        {
            _S1916 = _S1634 == 1U;
        }
        else
        {
            _S1916 = false;
        }
        bool _S1917;
        if(_S1916)
        {
            _S1917 = b_10 == _S1633;
        }
        else
        {
            _S1917 = false;
        }
        bool _S1918 = b_10 == _S1648;
        bool _S1919;
        if(_S1918)
        {
            bool _S1920 = !scatter_2;
            if(_S1920)
            {
                _S1919 = true;
            }
            else
            {
                bool _S1921 = _S1634 != 1U;
                if(_S1921)
                {
                    _S1919 = _S1634 != 3U;
                }
                else
                {
                    _S1919 = false;
                }
            }
        }
        else
        {
            _S1919 = false;
        }
        bool _S1922;
        if(_S1919)
        {
            _S1922 = _S1634 == 2U;
        }
        else
        {
            _S1922 = false;
        }
        bool _S1923;
        if(_S1922)
        {
            _S1923 = !_S1847;
        }
        else
        {
            _S1923 = false;
        }
        bool _S1924;
        if(_S1923)
        {
            _S1924 = _S1635 != 4U;
        }
        else
        {
            _S1924 = false;
        }
        bool _S1925 = _S1633 == _S1632;
        bool _S1926;
        if(_S1925)
        {
            _S1926 = _S1635 == 0U;
        }
        else
        {
            _S1926 = false;
        }
        bool _S1927;
        if(_S1926)
        {
            _S1927 = ((&hit_4)->instance_index) == (_S1649.instance_index);
        }
        else
        {
            _S1927 = false;
        }
        bool _S1928;
        if(_S1927)
        {
            _S1928 = ((&hit_4)->triangle_index) == (_S1649.triangle_index);
        }
        else
        {
            _S1928 = false;
        }
        bool _S1929;
        if(_S1928)
        {
            _S1929 = _S1847;
        }
        else
        {
            _S1929 = false;
        }
        bool _S1930 = _slang_select(_S1917, _S1929,_S1924);
        bool _S1931;
        if(nee_3)
        {
            _S1931 = _slang_select(replay_2, _S1930,scatter_2);
        }
        else
        {
            _S1931 = false;
        }
        TreeSample _S1932 = TreeSample_x24init_0(_S1630, _S1630, 0.0f, 0U);
        uint2  _S1933 = make_uint2 (0U);
        float2  _S1934 = make_float2 (0.0f);
        FKHit _S1935 = Hit_x24init_0(_S1934, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1936 = _S1935;
        ShadowContext _S1937 = ShadowContext_x24init_0(_S1630, _S1630, _S1933, _S1630, 0U, 0U, false, 0.0f, 0.0f, &_S1936, false);
        bool _S1938;
        if(nee_3)
        {
            _S1938 = _S1890;
        }
        else
        {
            _S1938 = false;
        }
        ShadowContext context_5;
        if(_S1938)
        {
            uint _S1939 = arrivalLobe_0(b_10, (&prev_1)->lobe);
            FKMedium _S1940 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1941 = surface_12;
            FKHit _S1942 = hit_4;
            FKMedium _S1943 = _S1940;
            ShadowContext _S1944 = shadowContext_0(&_S1941, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_10, _S1939, (&hit_4)->distance, width_9, &_S1942, _S1871, &_S1943);
            context_5 = _S1944;
        }
        else
        {
            context_5 = _S1937;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1931)
        {
            float3  light_n_0 = (&surface_12)->smooth_n;
            float3  _S1945 = _slang_select(_S1871, _S1630,light_n_0);
            uint _S1946 = noiseAddress((&r_12)->seed, b_10);
            ShadowContext _S1947 = context_5;
            TreeSample _S1948 = sampleLightTree_0((&ray_3)->origin, _S1945, (&surface_12)->geometry_n, (&surface_12)->geometry_offset, _S1875, _S1946, &_S1947);
            bool _S1949 = any_1((_S1948.radiance) != _S1630);
            if(_S1949)
            {
                uint _S1950 = (fcptMaxBounces());
                bool _S1951 = b_10 < _S1950;
                if(_S1871)
                {
                    FKSurface _S1952 = surface_12;
                    TreeSample _S1953 = _S1948;
                    float3  _S1954 = hairLight_0(&_S1952, (&ray_3)->unit_direction, &_S1953, _S1951);
                    lit_0 = _S1954;
                }
                else
                {
                    if(_S1881)
                    {
                        TreeSample _S1955 = _S1948;
                        FKSurface _S1956 = surface_12;
                        float3  _S1957 = closuresLight_0((&ray_3)->unit_direction, &_S1955, &_S1956, wavelength_15, _S1878, _S1951);
                        lit_0 = _S1957;
                    }
                    else
                    {
                        float _S1958 = _S1878.x;
                        float _S1959 = _S1878.y;
                        TreeSample _S1960 = _S1948;
                        BSDFMaterial _S1961 = material_31;
                        Facets _S1962 = facets_8;
                        float3  _S1963 = lightBSDF_0((&ray_3)->unit_direction, &_S1960, (&surface_12)->smooth_n, (&surface_12)->geometry_n, &_S1961, _S1958, _S1959, _S1951, &_S1962);
                        lit_0 = _S1963;
                    }
                }
            }
            else
            {
                lit_0 = _S1630;
            }
            light_4 = _S1948;
        }
        else
        {
            light_4 = _S1932;
            lit_0 = _S1630;
        }
        bool _S1964;
        bool viewed_2;
        bool _S1965;
        bool refracted_9;
        bool _S1966;
        bool _S1967;
        float3  throughput_7;
        float density_14;
        if(_S1917)
        {
            bool _S1968 = !_S1847;
            if(_S1968)
            {
                return _S1631;
            }
            uint _S1969 = extractBits_0((&r_12)->path, 23U, 1U);
            bool _S1970 = _S1912 != (_S1969 == 1U);
            if(_S1970)
            {
                return _S1631;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1925)
            {
                _S1964 = _S1635 == 1U;
            }
            else
            {
                _S1964 = false;
            }
            if(_S1964)
            {
                float3  _S1971 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1971 / make_float3 ((&r_12)->jac), density_15 / (&r_12)->jac);
            }
            if(_S1925)
            {
                viewed_2 = _S1635 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1972 = !nee_3;
                if(_S1972)
                {
                    _S1636 = true;
                }
                else
                {
                    float _S1973 = rgb_to_greyscale(light_4.radiance);
                    _S1636 = !(_S1973 > 0.0f);
                }
                if(_S1636)
                {
                    return _S1631;
                }
                float3  _S1974 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1974 / make_float3 ((&r_12)->jac), density_15 / (&r_12)->jac);
            }
            if(_S1925)
            {
                _S1965 = _S1635 == 4U;
            }
            else
            {
                _S1965 = false;
            }
            if(_S1965)
            {
                bool _S1975 = !nee_3;
                if(_S1975)
                {
                    return _S1631;
                }
                if(_S1871)
                {
                    Facets _S1976 = drawFacets((&ray_3)->unit_direction, (&surface_12)->smooth_n, material_31, (&surface_12)->random_state);
                    facets_8 = _S1976;
                }
                if(_S1881)
                {
                    float _S1977 = _S1878.x;
                    float _S1978 = _S1878.y;
                    float _S1979 = environmentPdf_0((&r_12)->dir);
                    float3  _S1980 = closuresSky_0((&ray_3)->unit_direction, (&r_12)->dir, (&surface_12)->smooth_n, (&surface_12)->geometry_n, (&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_15, _S1977, _S1978, is_inside_8, (&surface_12)->random_state, _S1979, b_10 + 1U);
                    float3  _S1981 = pathColor(throughput_8 * (_S1980 * (&r_12)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1981 / make_float3 ((&r_12)->jac), density_15 / (&r_12)->jac);
                }
                bool _S1982 = (fcptWorldReadsPath());
                if(_S1982)
                {
                    float _S1983 = environmentPdf_0((&r_12)->dir);
                    FKSurface _S1984 = surface_12;
                    BSDFMaterial _S1985 = material_31;
                    Facets _S1986 = facets_8;
                    FixedArray<float3 , 6>  terms_7;
                    FixedArray<float, 6>  pdfs_9;
                    float3  _S1987 = skyLobes_0((&ray_3)->unit_direction, (&r_12)->dir, &_S1984, &_S1985, _S1878, is_inside_8, &_S1986, _S1983, &terms_7, &pdfs_9);
                    uint _S1988 = b_10 + 1U;
                    FixedArray<float3 , 6>  _S1989 = terms_7;
                    FixedArray<float, 6>  _S1990 = pdfs_9;
                    float3  _S1991 = skyColor_0((&r_12)->dir, &_S1989, &_S1990, _S1988);
                    float3  _S1992 = pathColor(throughput_8 * (_S1991 * (&r_12)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1992 / make_float3 ((&r_12)->jac), density_15 / (&r_12)->jac);
                }
                float _S1993 = environmentPdf_0((&r_12)->dir);
                float3  _S1994 = skyBSDF((&ray_3)->unit_direction, (&r_12)->dir, surface_12, material_31, _S1878, is_inside_8, facets_8, _S1993);
                float3  _S1995 = pathColor(throughput_8 * _S1994 * (&r_12)->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1995 / make_float3 ((&r_12)->jac), density_15 / (&r_12)->jac);
            }
            uint _S1996 = extractBits_0((&r_12)->path, 21U, 1U);
            bool _S1997 = nee_3 != (_S1996 == 1U);
            if(_S1997)
            {
                return _S1631;
            }
            throughput_7 = throughput_8;
            density_14 = density_15;
        }
        else
        {
            if(replay_2)
            {
                _S1964 = _S1918;
            }
            else
            {
                _S1964 = false;
            }
            if(_S1964)
            {
                bool _S1998 = !scatter_2;
                if(_S1998)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S1999 = _S1634 != 1U;
                    if(_S1999)
                    {
                        viewed_2 = _S1634 != 3U;
                    }
                    else
                    {
                        viewed_2 = false;
                    }
                }
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S2000 = _S1634 == 2U;
                if(_S2000)
                {
                    _S1636 = nee_3;
                }
                else
                {
                    _S1636 = false;
                }
                if(_S1636)
                {
                    _S1636 = !_S1847;
                }
                else
                {
                    _S1636 = false;
                }
                if(_S1636)
                {
                    _S1636 = _S1635 == 4U;
                }
                else
                {
                    _S1636 = false;
                }
                if(_S1636)
                {
                    if(_S1871)
                    {
                        return _S1631;
                    }
                    uint _S2001 = noiseAddress((&r_12)->seed, b_10);
                    FKRay _S2002 = ray_3;
                    FKSurface _S2003 = surface_12;
                    Facets _S2004 = facets_8;
                    ShadowContext _S2005 = context_5;
                    SkySample _S2006 = sampleSky_0(&_S2002, &_S2003, wavelength_15, _S1878, is_inside_8, _S2001, &_S2004, &_S2005);
                    float3  _S2007 = pathColor(throughput_6 * _S2006.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2007, 1.0f);
                }
                if(_S2000)
                {
                    _S1636 = nee_3;
                }
                else
                {
                    _S1636 = false;
                }
                if(_S1636)
                {
                    _S1636 = !_S1847;
                }
                else
                {
                    _S1636 = false;
                }
                if(_S1636)
                {
                    float _S2008 = rgb_to_greyscale(light_4.radiance);
                    bool _S2009 = !(_S2008 > 0.0f);
                    if(_S2009)
                    {
                        return _S1631;
                    }
                    float3  _S2010 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2010, 1.0f);
                }
                if(_S1647)
                {
                    _S1636 = _S1635 == 2U;
                }
                else
                {
                    _S1636 = false;
                }
                if(_S1636)
                {
                    _S1636 = collides_0;
                }
                else
                {
                    _S1636 = false;
                }
                if(_S1636)
                {
                    float3  _S2011 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2011, 1.0f);
                }
                if(_S1647)
                {
                    _S1636 = _S1635 == 1U;
                }
                else
                {
                    _S1636 = false;
                }
                if(_S1636)
                {
                    _S1636 = scatter_2;
                }
                else
                {
                    _S1636 = false;
                }
                if(_S1636)
                {
                    _S1636 = !_S1847;
                }
                else
                {
                    _S1636 = false;
                }
                if(_S1636)
                {
                    float3  _S2012 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2012, 1.0f);
                }
                return _S1631;
            }
            else
            {
                if(_S1779)
                {
                    _S1965 = scatter_2;
                }
                else
                {
                    _S1965 = false;
                }
                if(_S1965)
                {
                    bool _S2013 = b_10 > 0U;
                    if(_S2013)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1904)
                        {
                            float3  _S2014 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_5)->radiance = _S2014;
                        }
                        else
                        {
                            if(_S1847)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S2015 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S2016 = withEnd(candidate_5, 1U, b_10, _S2015);
                        offer(sel_9, _S2016, _S2015 * make_float3 (scale_6) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S2017 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S2018 = sel_9->glow + _S2017;
                        sel_9->glow = _S2018;
                    }
                    if(nee_3)
                    {
                        float3  _S2019 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1904)
                        {
                            float3  _S2020 = safeDivide(_S2019, chain_throughput_2);
                            (&candidate_6)->radiance = _S2020;
                        }
                        else
                        {
                            if(_S1847)
                            {
                                candidate_6 = here_0;
                                uint _S2021 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S2021;
                                (&candidate_6)->dir = light_4.dir;
                                (&candidate_6)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S2022 = insertBits_0(strata_2, b_10 + 1U, 5U, 5U);
                                uint _S2023 = insertBits_0(_S2022, 2U, 10U, 2U);
                                (&candidate_6)->path = _S2023;
                            }
                        }
                        Reservoir _S2024 = withEnd(candidate_6, 0U, b_10, _S2019);
                        offer(sel_9, _S2024, _S2019 * make_float3 (scale_6) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1871;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S2025 = environmentMapped_0();
                        _S1966 = _S2025;
                    }
                    else
                    {
                        _S1966 = false;
                    }
                    if(_S1966)
                    {
                        uint _S2026 = (fcptMaxBounces());
                        _S1967 = b_10 < _S2026;
                    }
                    else
                    {
                        _S1967 = false;
                    }
                    if(_S1967)
                    {
                        uint _S2027 = noiseAddress((&r_12)->seed, b_10);
                        FKRay _S2028 = ray_3;
                        FKSurface _S2029 = surface_12;
                        Facets _S2030 = facets_8;
                        ShadowContext _S2031 = context_5;
                        SkySample _S2032 = sampleSky_0(&_S2028, &_S2029, wavelength_15, _S1878, is_inside_8, _S2027, &_S2030, &_S2031);
                        float3  _S2033 = pathColor(throughput_6 * _S2032.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_7 = chain_1;
                        if(_S1904)
                        {
                            float3  _S2034 = safeDivide(_S2033, chain_throughput_2);
                            (&candidate_7)->radiance = _S2034;
                        }
                        else
                        {
                            if(_S1847)
                            {
                                candidate_7 = here_0;
                                uint _S2035 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S2035;
                                (&candidate_7)->dir = _S2032.dir;
                                (&candidate_7)->radiance = _S2032.radiance;
                            }
                            else
                            {
                                uint _S2036 = insertBits_0(strata_2, b_10 + 1U, 5U, 5U);
                                uint _S2037 = insertBits_0(_S2036, 2U, 10U, 2U);
                                (&candidate_7)->path = _S2037;
                            }
                        }
                        Reservoir _S2038 = withEnd(candidate_7, 4U, b_10, _S2033);
                        offer(sel_9, _S2038, _S2033 * make_float3 (scale_6) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            uint _S2039 = (fcptMaxBounces());
            _S1964 = b_10 <= _S2039;
        }
        else
        {
            _S1964 = false;
        }
        bool wrong_side_0;
        bool _S2040;
        bool _S2041;
        bool _S2042;
        bool _S2043;
        bool straight_0;
        bool _S2044;
        bool _S2045;
        bool _S2046;
        bool _S2047;
        bool _S2048;
        bool collides_1;
        bool _S2049;
        bool _S2050;
        bool _S2051;
        bool _S2052;
        bool _S2053;
        bool _S2054;
        bool _S2055;
        bool _S2056;
        bool _S2057;
        bool _S2058;
        bool passes_2;
        bool is_inside_9;
        uint b_11;
        float3  reconnection_2;
        float3  throughput_9;
        float3  throughput_10;
        float3  throughput_11;
        float3  chain_throughput_3;
        float sky_pdf_4;
        float spread_5;
        float density_16;
        float density_17;
        if(_S1964)
        {
            if(replay_2)
            {
                viewed_2 = _S1918;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S2059 = extractBits_0((&r_12)->path, 15U, 3U);
            uint _S2060 = extractBits_0((&r_12)->path, 18U, 3U);
            uint _S2061 = _slang_select(_S1917, _S2060,_S2059);
            float3  _S2062 = (&r_12)->dir;
            bool refracted_10 = _S2061 == 1U;
            SampleBSDF _S2063 = SampleBSDF_x24init_0(_S1630, _S1630, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S2063;
            if(_S1881)
            {
                _S1965 = !_S1871;
            }
            else
            {
                _S1965 = false;
            }
            Facets facets_9;
            BSDFMaterial material_32;
            if(_S1965)
            {
                ClosurePick_0 _S2064 = closuresPick_0((&ray_3)->unit_direction, (&surface_12)->smooth_n, (&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_15, (&surface_12)->random_state);
                bool _S2065 = (_S2064.total_4) > 0.0f;
                if(_S2065)
                {
                    material_32 = _S2064.material_25;
                    facets_9 = _S2064.facets_5;
                }
                else
                {
                    material_32 = material_31;
                    facets_9 = facets_8;
                }
                sky_pdf_4 = _S2064.total_4;
            }
            else
            {
                material_32 = material_31;
                sky_pdf_4 = 1.0f;
                facets_9 = facets_8;
            }
            if(viewed_2)
            {
                uint _S2066 = extractBits_0((&r_12)->path, 22U, 1U);
                bool _S2067 = is_inside_8 != (_S2066 == 1U);
                if(_S2067)
                {
                    return _S1631;
                }
                bool _S2068 = _S1634 == 1U;
                if(_S2068)
                {
                    float3  _S2069 = (fcptHitPosition((_S1649)));
                    reconnection_2 = _S2069;
                }
                else
                {
                    reconnection_2 = reconnection_1;
                }
                if(refracted_10)
                {
                    refracted_9 = true;
                }
                else
                {
                    BSDFMaterial _S2070 = material_32;
                    bool _S2071 = isTranslucent_0(&_S2070);
                    if(_S2071)
                    {
                        refracted_9 = _S2061 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S2072 = (&surface_12)->smooth_n;
                        float3  _S2073 = (&r_12)->dir;
                        float3  _S2074 = reconnection_2 - (&ray_3)->origin;
                        float3  _S2075 = _slang_select(_S2068, _S2074,_S2073);
                        _S1966 = (dot_0(_S2072, _S2075) * _S1848) < 0.0f;
                    }
                    else
                    {
                        _S1966 = false;
                    }
                    refracted_9 = _S1966;
                }
                if(_S2068)
                {
                    float3  _S2076 = (&ray_3)->origin;
                    float _S2077 = (&surface_12)->geometry_offset;
                    float3  _S2078 = (&surface_12)->smooth_n;
                    float3  _S2079 = - (&surface_12)->smooth_n;
                    bool _S2080 = is_inside_8 != refracted_9;
                    float3  _S2081 = _slang_select(_S2080, _S2079,_S2078);
                    float3  _S2082 = reconnection_2 - (_S2076 + make_float3 (_S2077) * _S2081);
                    float3  _S2083 = ((((_S2082)) * make_float3(rnorm3df(((_S2082)).x, ((_S2082)).y, ((_S2082)).z))));
                    throughput_9 = _S2083;
                }
                else
                {
                    throughput_9 = _S2062;
                }
                bool _S2084 = !_S1871;
                if(_S2084)
                {
                    bool _S2085 = wrongSide_0(is_inside_8, refracted_9, throughput_9, (&surface_12)->geometry_n);
                    _S1966 = _S2085;
                }
                else
                {
                    _S1966 = false;
                }
                if(_S1966)
                {
                    return _S1631;
                }
                float3  _S2086 = reconnection_2;
                reconnection_2 = throughput_9;
                b_11 = _S2061;
                wrong_side_0 = false;
                throughput_9 = _S2086;
            }
            else
            {
                bool _S2087 = !_S1917;
                if(_S2087)
                {
                    if(_S1881)
                    {
                        refracted_9 = !_S1871;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1966 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S1966 = false;
                    }
                    if(_S1966)
                    {
                        if(replay_2)
                        {
                            return _S1631;
                        }
                        b_11 = b_10;
                        path_done_0 = true;
                        viewed_0 = viewed_1;
                        width_3 = width_9;
                        layer_1 = layer_2;
                        passed_0 = passed_1;
                        throughput_3 = throughput_7;
                        density_11 = density_14;
                        is_inside_9 = is_inside_8;
                        chain_throughput_3 = chain_throughput_2;
                        reconnection_2 = reconnection_1;
                        sky_pdf_1 = sky_pdf_3;
                        spread_1 = spread_4;
                        passes_2 = passes_1;
                        uint _S2088 = b_11 + 1U;
                        raster_1 = _S1806;
                        b_7 = _S2088;
                        is_inside_6 = is_inside_9;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1871)
                    {
                        SampleBSDF _S2089 = (fcptSampleHair(((&surface_12)->hair), (material_32.albedo), (material_32.specular_tint), ((&ray_3)->unit_direction), ((&surface_12)->random_state)));
                        bsdf_sampled_0 = _S2089;
                    }
                    else
                    {
                        SampleBSDF _S2090 = sampleBSDF((&ray_3)->unit_direction, (&surface_12)->smooth_n, material_32, _S1878.x, _S1878.y, facets_9, (&surface_12)->random_state, _S1934);
                        bsdf_sampled_0 = _S2090;
                    }
                    if(_S1871)
                    {
                        _S1967 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1967 = false;
                    }
                    if(_S1967)
                    {
                        if(replay_2)
                        {
                            return _S1631;
                        }
                        b_11 = b_10;
                        path_done_0 = true;
                        viewed_0 = viewed_1;
                        width_3 = width_9;
                        layer_1 = layer_2;
                        passed_0 = passed_1;
                        throughput_3 = throughput_7;
                        density_11 = density_14;
                        is_inside_9 = is_inside_8;
                        chain_throughput_3 = chain_throughput_2;
                        reconnection_2 = reconnection_1;
                        sky_pdf_1 = sky_pdf_3;
                        spread_1 = spread_4;
                        passes_2 = passes_1;
                        uint _S2088 = b_11 + 1U;
                        raster_1 = _S1806;
                        b_7 = _S2088;
                        is_inside_6 = is_inside_9;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    bool _S2091 = !_S1871;
                    if(_S2091)
                    {
                        bool _S2092 = wrongSide_0(is_inside_8, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n);
                        wrong_side_0 = _S2092;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S2040 = (material_32.transmission) > 0.0f;
                    }
                    else
                    {
                        _S2040 = false;
                    }
                    if(_S2040)
                    {
                        _S2041 = (material_32.roughness) > 0.0f;
                    }
                    else
                    {
                        _S2041 = false;
                    }
                    if(_S2041)
                    {
                        float _S2093 = _S1878.x;
                        float _S2094 = _S1878.y;
                        Facets _S2095 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n, material_32, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2096 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n, material_32, _S2093, _S2094, _S2095, (&bsdf_sampled_0)->random_state, _S1934);
                        (&bsdf_sampled_0)->unit_direction = _S2096.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2096.refracted;
                        (&bsdf_sampled_0)->throughput = _S2096.throughput;
                        (&bsdf_sampled_0)->lobe = _S2096.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2097 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n)) * (&surface_12)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2097;
                        }
                    }
                    if(_S1881)
                    {
                        _S2042 = _S2091;
                    }
                    else
                    {
                        _S2042 = false;
                    }
                    if(_S2042)
                    {
                        float3  _S2098 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S2098;
                    }
                    uint _S2099 = (&bsdf_sampled_0)->lobe;
                    float3  _S2100 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2101 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S2102 = (&bsdf_sampled_0)->pdf;
                    float _S2103 = _slang_select(wrong_side_0, 0.0f,_S2102);
                    (&lobe_5)->pdf = _S2103;
                    reconnection_2 = _S2100;
                    b_11 = _S2099;
                    refracted_9 = _S2101;
                }
                else
                {
                    reconnection_2 = _S2062;
                    b_11 = _S2061;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                throughput_9 = reconnection_1;
            }
            if(viewed_2)
            {
                _S1966 = true;
            }
            else
            {
                _S1966 = _S1917;
            }
            if(_S1966)
            {
                if(_S1871)
                {
                    SampleBSDF _S2104 = (fcptConnectHair(((&surface_12)->hair), (material_32.albedo), (material_32.specular_tint), ((&ray_3)->unit_direction), (reconnection_2)));
                    lobe_5 = _S2104;
                }
                else
                {
                    bool _S2105 = !_S1881;
                    if(_S2105)
                    {
                        _S1967 = true;
                    }
                    else
                    {
                        _S1967 = sky_pdf_4 > 0.0f;
                    }
                    if(_S1967)
                    {
                        float3  _S2106 = (&ray_3)->unit_direction;
                        float3  _S2107 = negate_0(_S2106);
                        float _S2108 = sign_0(_S1848);
                        float3  _S2109 = (&surface_12)->smooth_n * make_float3 (_S2108);
                        float _S2110 = dot_0(_S2109, reconnection_2);
                        float _S2111 = material_32.roughness;
                        float _S2112 = _S2111 * _S2111;
                        AnisotropicFrame _S2113 = anisotropicFrame(material_32, _S2109);
                        SheenProfile _S2114 = sheenProfile(_S2107, _S2109, material_32);
                        CoatFrame _S2115 = coatFrame(material_32, _S2109);
                        float3  _S2116 = coatSeries(_S2115, material_32);
                        float3  _S2117 = reflectedHalf(_S2106, reconnection_2);
                        bool _S2118 = b_11 == 1U;
                        if(_S2118)
                        {
                            float3  _S2119 = refractedHalf(_S2106, reconnection_2, (&surface_12)->smooth_n, _S1878.x, _S1878.y);
                            throughput_10 = _S2119;
                        }
                        else
                        {
                            throughput_10 = _S2117;
                        }
                        Facets _S2120 = facets_9;
                        float3  _S2121 = facets_9.coat_h;
                        bool _S2122 = (dot_0(_S2121, _S2121)) > 0.0f;
                        float3  _S2123 = _slang_select(_S2122, _S2117,_S1630);
                        float _S2124 = _S1878.x;
                        float _S2125 = _S1878.y;
                        Weights _S2126 = lobeWeights(_S2106, _S2107, _S2109, facets_9.h, _S2120.coat_h, throughput_10, _S2123, _S2113, _S2114, _S2115, _S2116, material_32, _S2124, _S2125);
                        switch(b_11)
                        {
                        case 0U:
                            {
                                float _S2127 = diffusePDF(_S2110, (F32_abs((_S1848))), material_32, _S2126);
                                float3  _S2128 = diffuseBSDF(reconnection_2, _S2109, material_32, _S2126);
                                spread_5 = _S2127;
                                throughput_11 = _S2128;
                                break;
                            }
                        case 1U:
                            {
                                float _S2129 = dot_0(reconnection_2, throughput_10);
                                float _S2130 = vndfPDF(_S2107, throughput_10, _S2109, (F32_abs((_S1848))), _S2112, _S2113, _S2126.v_dot_h);
                                float _S2131 = refractPDF(_S2129, _S2130, _S2126, _S2124, _S2125);
                                float _S2132 = maskingG1(reconnection_2, _S2109, -1.0f, _S2112, _S2113);
                                float3  _S2133 = refractBSDF(_S2132, material_32, _S2126);
                                spread_5 = _S2131;
                                throughput_11 = _S2133;
                                break;
                            }
                        case 4U:
                            {
                                float _S2134 = sheenVelvetPDF(_S2110, (F32_abs((_S1848))), _S2126);
                                float3  _S2135 = sheenVelvetBSDF(reconnection_2, _S2107, _S2117, _S2109, material_32, _S2126);
                                spread_5 = _S2134;
                                throughput_11 = _S2135;
                                break;
                            }
                        case 5U:
                            {
                                float _S2136 = coatPDF(_S2107, _S2123, _S2115, _S2126);
                                float3  _S2137 = coatBSDF(_S2126);
                                spread_5 = _S2136;
                                throughput_11 = _S2137;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2138 = toonProfile(_S2107, _S2109, material_32);
                                float _S2139 = toonPDF(reconnection_2, _S2109, _S2138, _S2126);
                                float3  _S2140 = toonBSDF(reconnection_2, _S2109, _S2138, _S2126);
                                spread_5 = _S2139;
                                throughput_11 = _S2140;
                                break;
                            }
                        default:
                            {
                                float _S2141 = vndfPDF(_S2107, throughput_10, _S2109, (F32_abs((_S1848))), _S2112, _S2113, _S2126.v_dot_h);
                                float _S2142 = reflectPDF(_S2141, _S2126);
                                float _S2143 = maskingG1(reconnection_2, _S2109, 1.0f, _S2112, _S2113);
                                float3  _S2144 = reflectBSDF(_S2143, _S2126);
                                spread_5 = _S2142;
                                throughput_11 = _S2144;
                                break;
                            }
                        }
                        bool _S2145 = spread_5 > 0.0f;
                        if(_S2145)
                        {
                            if(_S1881)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S2146 = SampleBSDF_x24init_0(reconnection_2, chain_throughput_3, (&surface_12)->random_state, _S2118, b_11, spread_5);
                            lobe_5 = _S2146;
                        }
                    }
                }
            }
            bool _S2147 = b_11 == 0U;
            if(_S2147)
            {
                _S1967 = true;
            }
            else
            {
                _S1967 = b_11 == 4U;
            }
            if(_S1967)
            {
                _S2040 = true;
            }
            else
            {
                _S2040 = b_11 == 6U;
            }
            BSDFMaterial _S2148 = material_32;
            BSDFMaterial _S2149 = material_32;
            bool _S2150 = b_11 == 5U;
            float _S2151 = _slang_select(_S2150, _S2149.coat_roughness,_S2148.roughness);
            bool _S2152 = !_S1871;
            if(_S2152)
            {
                _S2041 = !_S2040;
            }
            else
            {
                _S2041 = false;
            }
            if(_S2041)
            {
                bool _S2153 = _S2151 == 0.0f;
                if(_S2153)
                {
                    _S2042 = true;
                }
                else
                {
                    bool _S2154 = b_11 == 1U;
                    if(_S2154)
                    {
                        _S2042 = (_S1878.x) == (_S1878.y);
                    }
                    else
                    {
                        _S2042 = false;
                    }
                }
            }
            else
            {
                _S2042 = false;
            }
            if(_S2152)
            {
                _S2043 = b_11 == 1U;
            }
            else
            {
                _S2043 = false;
            }
            if(_S2043)
            {
                straight_0 = (material_32.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S2044 = _S2152;
            }
            else
            {
                _S2044 = false;
            }
            if(_S2044)
            {
                _S2045 = b_11 == 1U;
            }
            else
            {
                _S2045 = false;
            }
            if(_S2045)
            {
                _S2046 = (_S1878.x) == (_S1878.y);
            }
            else
            {
                _S2046 = false;
            }
            BSDFMaterial _S2155 = material_32;
            bool _S2156 = isTranslucent_0(&_S2155);
            if(_S2156)
            {
                _S2047 = _S2147;
            }
            else
            {
                _S2047 = false;
            }
            if(_S2047)
            {
                _S2048 = (dot_0(reconnection_2, (&surface_12)->geometry_n)) < 0.0f;
            }
            else
            {
                _S2048 = false;
            }
            bool _S2157 = ((&lobe_5)->pdf) > 0.0f;
            if(_S2157)
            {
                if(_S2040)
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
            bool _S2158 = ((&lobe_5)->pdf) > 0.0f;
            if(_S2158)
            {
                if(_S2040)
                {
                    _S2049 = true;
                }
                else
                {
                    _S2049 = _S2151 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S2049 = false;
            }
            bool _S2159 = _S1635 == 1U;
            if(_S2159)
            {
                _S2050 = true;
            }
            else
            {
                _S2050 = _S1635 == 2U;
            }
            bool _S2160 = environmentMapped_0();
            if(nee_3)
            {
                _S2051 = !_S2042;
            }
            else
            {
                _S2051 = false;
            }
            if(_S2051)
            {
                _S2052 = !wrong_side_0;
            }
            else
            {
                _S2052 = false;
            }
            if(_S2052)
            {
                _S2053 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S2053 = false;
            }
            if(_S2053)
            {
                if(_S1917)
                {
                    _S2054 = collides_1;
                }
                else
                {
                    _S2054 = false;
                }
                if(_S2054)
                {
                    if(_S2050)
                    {
                        _S2055 = true;
                    }
                    else
                    {
                        if(_S1925)
                        {
                            _S2055 = _S1644;
                        }
                        else
                        {
                            _S2055 = false;
                        }
                        if(_S2055)
                        {
                            _S2056 = _S2160;
                        }
                        else
                        {
                            _S2056 = false;
                        }
                        _S2055 = _S2056;
                    }
                }
                else
                {
                    _S2055 = false;
                }
                if(_S2055)
                {
                    _S2056 = true;
                }
                else
                {
                    bool _S2161 = !_S1917;
                    if(_S2161)
                    {
                        uint _S2162 = (fcptMaxBounces());
                        _S2056 = b_10 < _S2162;
                    }
                    else
                    {
                        _S2056 = false;
                    }
                    if(_S2056)
                    {
                        bool _S2163 = !viewed_2;
                        if(_S2163)
                        {
                            _S2057 = true;
                        }
                        else
                        {
                            if(_S2049)
                            {
                                if(_S2050)
                                {
                                    _S2057 = true;
                                }
                                else
                                {
                                    bool _S2164 = _S1634 == 3U;
                                    if(_S2164)
                                    {
                                        _S2057 = _S2160;
                                    }
                                    else
                                    {
                                        _S2057 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S2057 = false;
                            }
                        }
                    }
                    else
                    {
                        _S2057 = false;
                    }
                    _S2056 = _S2057;
                }
                _S2054 = _S2056;
            }
            else
            {
                _S2054 = false;
            }
            float _S2165 = (&lobe_5)->pdf;
            if(_S1881)
            {
                _S2055 = _S2152;
            }
            else
            {
                _S2055 = false;
            }
            if(_S2055)
            {
                _S2056 = _S2054;
            }
            else
            {
                _S2056 = false;
            }
            if(_S2056)
            {
                if(refracted_9)
                {
                    _S2057 = true;
                }
                else
                {
                    BSDFMaterial _S2166 = material_32;
                    bool _S2167 = isTranslucent_0(&_S2166);
                    if(_S2167)
                    {
                        _S2057 = _S2147;
                    }
                    else
                    {
                        _S2057 = false;
                    }
                    if(_S2057)
                    {
                        _S2058 = (dot_0((&surface_12)->smooth_n, reconnection_2) * _S1848) < 0.0f;
                    }
                    else
                    {
                        _S2058 = false;
                    }
                    _S2057 = _S2058;
                }
                float _S2168 = closuresDensity_0((&ray_3)->unit_direction, reconnection_2, (&surface_12)->smooth_n, (&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_15, _S1878.x, _S1878.y, _S2057, (&surface_12)->random_state);
                spread_5 = _S2168;
            }
            else
            {
                spread_5 = _S2165;
            }
            if(nee_3)
            {
                _S2057 = !_S2042;
            }
            else
            {
                _S2057 = false;
            }
            if(_S2057)
            {
                _S2058 = !wrong_side_0;
            }
            else
            {
                _S2058 = false;
            }
            bool _S2169;
            if(_S2058)
            {
                float3  _S2170 = (&surface_12)->smooth_n;
                float3  _S2171 = - (&surface_12)->smooth_n;
                float3  _S2172 = _slang_select(_S2048, _S2171,_S2170);
                float3  _S2173 = (&ray_3)->origin;
                float3  _S2174 = (&surface_12)->smooth_n;
                float3  _S2175 = _slang_select(_S1875, _S1630,_S2174);
                NEEVertex _S2176 = NEEVertex_x24init_0(false, spread_5, _S2173, _S2175, (&ray_3)->origin + make_float3 ((&surface_12)->geometry_offset) * _S2172);
                nee_vertex_1 = _S2176;
            }
            else
            {
                if(_S1871)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = b_11 != 1U;
                }
                if(passes_2)
                {
                    _S2169 = true;
                }
                else
                {
                    _S2169 = (_S1878.x) != (_S1878.y);
                }
                if(_S2169)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1917)
            {
                bool _S2177 = !collides_1;
                if(_S2177)
                {
                    return _S1631;
                }
                bool _S2178 = _S1635 != 1U;
                if(_S2178)
                {
                    passes_2 = _S1635 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1925)
                    {
                        _S1636 = _S1644;
                    }
                    else
                    {
                        _S1636 = false;
                    }
                    if(_S1636)
                    {
                        float _S2179 = _slang_select(nee_3, spread_5,0.0f);
                        float _S2180 = escapeWeight_0(_S2179, (&r_12)->dir);
                        density_16 = _S2180;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * (&r_12)->radiance * make_float3 (density_16) / make_float3 ((&r_12)->jac), density_14 * (&lobe_5)->pdf / (&r_12)->jac);
                }
                float3  _S2181 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S2182 = density_14 * (&lobe_5)->pdf;
                throughput_10 = _S2181;
                density_16 = _S2182;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S2183 = (fcptLayers((hit_4)));
            bool _S2184 = _S2183 > 1U;
            if(_S2184)
            {
                passes_2 = (b_11 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S2169 = passes_2;
            }
            else
            {
                _S2169 = false;
            }
            if(_S2169)
            {
                return _S1631;
            }
            bool _S2185;
            if(replay_2)
            {
                _S2185 = b_10 <= _S1648;
            }
            else
            {
                _S2185 = false;
            }
            bool _S2186;
            if(_S2185)
            {
                _S2186 = _S1847;
            }
            else
            {
                _S2186 = false;
            }
            bool _S2187;
            if(_S2186)
            {
                _S2187 = collides_1;
            }
            else
            {
                _S2187 = false;
            }
            bool _S2188;
            if(_S2187)
            {
                _S2188 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S2188 = !_S2049;
                }
                else
                {
                    _S2188 = false;
                }
            }
            if(_S2188)
            {
                return _S1631;
            }
            if(viewed_2)
            {
                float3  _S2189 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S2190 = (&lobe_5)->pdf;
                throughput_11 = _S2189;
                density_17 = _S2190;
            }
            else
            {
                float3  _S2191 = throughput_10 * max_0((&lobe_5)->throughput, _S1630);
                throughput_11 = _S2191;
                density_17 = density_16;
            }
            bool _S2192;
            if(_S1779)
            {
                _S2192 = !_S1904;
            }
            else
            {
                _S2192 = false;
            }
            bool _S2193;
            if(_S2192)
            {
                _S2193 = _S1847;
            }
            else
            {
                _S2193 = false;
            }
            bool _S2194;
            if(_S2193)
            {
                _S2194 = collides_1;
            }
            else
            {
                _S2194 = false;
            }
            if(_S2194)
            {
                chain_1 = here_0;
                uint _S2195 = insertBits_0((&chain_1)->path, b_11, 18U, 3U);
                uint _S2196 = _slang_select(nee_3, 1U,0U);
                uint _S2197 = insertBits_0(_S2195, _S2196, 21U, 1U);
                (&chain_1)->path = _S2197;
                float _S2198 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S2198;
                (&chain_1)->dir = reconnection_2;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S2199 = Vertex_x24init_0(_S2049, b_11, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_12)->geometry_n, reconnection_2)))), is_inside_8);
            prev_1 = _S2199;
            bool _S2200 = b_11 == 1U;
            bool _S2201;
            if(_S2200)
            {
                _S2201 = (_S1878.x) == (_S1878.y);
            }
            else
            {
                _S2201 = false;
            }
            float sky_pdf_5 = _slang_select(_S2201, sky_pdf_3,spread_5);
            float _S2202 = _slang_select(_S1871, 0.0f,sky_pdf_5);
            float _S2203 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S2204 = !_S2042;
            float _S2205 = _slang_select(_S2204, _S2203,0.0f);
            float _S2206 = spread_4 + _S2205;
            bool _S2207;
            if(refracted_9)
            {
                _S2207 = !_S2048;
            }
            else
            {
                _S2207 = false;
            }
            if(_S2207)
            {
                bool _S2208 = !is_inside_8;
                is_inside_9 = _S2208;
            }
            else
            {
                is_inside_9 = is_inside_8;
            }
            FKSurface _S2209 = surface_12;
            bool _S2210 = boundsVolume_0(&_S2209);
            bool _S2211;
            if(_S2210)
            {
                _S2211 = !passes_2;
            }
            else
            {
                _S2211 = false;
            }
            if(_S2211)
            {
                FKSurface faced_2 = surface_12;
                float3  _S2212 = (&surface_12)->geometry_n;
                float3  _S2213 = - (&surface_12)->geometry_n;
                float3  _S2214 = _slang_select(turned_1, _S2213,_S2212);
                (&faced_2)->geometry_n = _S2214;
                FKMedium _S2215 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2216 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2217 = faced_2;
                FKMedium _S2218 = _S2215;
                FKMedium _S2219 = _S2216;
                MediumSides _S2220 = mediumSides_0(&_S2217, &_S2218, filling_2, (&ray_3)->unit_direction, &_S2219);
                bool _S2221 = ((dot_0(reconnection_2, (&surface_12)->geometry_n)) > 0.0f) == ((dot_0((&surface_12)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2222 = _slang_select(_S2221, _S2220.front.scatter,_S2220.behind.scatter);
                scatter_in_0 = _S2222;
                float3  _S2223 = scatter_in_0;
                float _S2224 = upsample(scatter_in_0, wavelength_15);
                float3  _S2225 = make_float3 (_S2224);
                float3  _S2226 = _slang_select(_S1912, _S2225,_S2223);
                scatter_in_0 = _S2226;
                float3  _S2227 = _slang_select(_S2221, _S2220.front.extinction,_S2220.behind.extinction);
                extinction_in_0 = _S2227;
                float3  _S2228 = extinction_in_0;
                float _S2229 = upsample(extinction_in_0, wavelength_15);
                float3  _S2230 = make_float3 (_S2229);
                float3  _S2231 = _slang_select(_S1912, _S2230,_S2228);
                extinction_in_0 = _S2231;
                float _S2232 = _slang_select(_S2221, _S2220.front.g,_S2220.behind.g);
                g_in_0 = _S2232;
                uint _S2233 = _S2220.fillings.x;
                uint _S2234 = _S2220.fillings.y;
                uint _S2235 = _slang_select(_S2221, _S2234,_S2233);
                bool _S2236 = (fcptVaryingUsed());
                uint _S2237 = _slang_select(_S2236, _S2235,4294967295U);
                filling_2 = _S2237;
            }
            (&ray_3)->unit_direction = reconnection_2;
            bool _S2238 = !passes_2;
            if(_S2238)
            {
                float _S2239 = (&surface_12)->geometry_offset;
                float _S2240 = _slang_select(straight_0, 0.0f,_S2239);
                float3  _S2241 = (&surface_12)->smooth_n;
                float3  _S2242 = - (&surface_12)->smooth_n;
                bool _S2243 = is_inside_9 != _S2048;
                float3  _S2244 = _slang_select(_S2243, _S2242,_S2241);
                float3  _S2245 = (&ray_3)->origin + make_float3 (_S2240) * _S2244;
                (&ray_3)->origin = _S2245;
            }
            throughput_10 = throughput_11;
            density_16 = density_17;
            viewed_2 = _S2046;
            reconnection_2 = throughput_9;
            sky_pdf_4 = _S2202;
            spread_5 = _S2206;
        }
        else
        {
            (&prev_1)->rough = false;
            (&prev_1)->pdf = 0.0f;
            throughput_10 = throughput_7;
            chain_throughput_3 = chain_throughput_2;
            density_16 = density_14;
            viewed_2 = viewed_1;
            passes_2 = passes_1;
            reconnection_2 = reconnection_1;
            is_inside_9 = is_inside_8;
            sky_pdf_4 = 0.0f;
            spread_5 = spread_4;
            straight_0 = false;
        }
        uint _S2246 = (fcptMaxBounces());
        bool _S2247 = b_10 >= _S2246;
        if(_S2247)
        {
            if(nee_3)
            {
                _S1965 = true;
            }
            else
            {
                _S1965 = !scatter_2;
            }
            if(_S1965)
            {
                refracted_9 = true;
            }
            else
            {
                uint _S2248 = (fcptMaxBounces());
                refracted_9 = b_10 > _S2248;
            }
            _S1965 = refracted_9;
        }
        else
        {
            _S1965 = false;
        }
        if(replay_2)
        {
            refracted_9 = _S1965;
        }
        else
        {
            refracted_9 = false;
        }
        if(refracted_9)
        {
            return _S1631;
        }
        if(_S1779)
        {
            if(collides_0)
            {
                float3  _S2249 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_8 = chain_1;
                uint _S2250 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2251 = _S2250 == 1U;
                if(_S2251)
                {
                    float3  _S2252 = safeDivide(_S2249, chain_throughput_3);
                    (&candidate_8)->radiance = _S2252;
                }
                Reservoir _S2253 = withEnd(candidate_8, 2U, b_10, _S2249);
                offer(sel_9, _S2253, _S2249 * make_float3 (scale_6) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S1966 = true;
            }
            else
            {
                _S1966 = scatter_2;
            }
            if(_S1966)
            {
                float _S2254 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S2254;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(_S1965)
            {
                _S1967 = true;
            }
            else
            {
                bool _S2255 = density_17 < 1.0f;
                if(_S2255)
                {
                    uint _S2256 = noiseAddress((&r_12)->seed, b_10);
                    Random _S2257 = draw(_S2256, 8U);
                    _S1967 = density_17 < (_S2257.value);
                }
                else
                {
                    _S1967 = false;
                }
            }
            if(_S1967)
            {
                b_11 = b_10;
                path_done_0 = true;
                viewed_0 = viewed_2;
                width_3 = width_9;
                layer_1 = layer_2;
                passed_0 = passed_1;
                throughput_3 = throughput_10;
                density_11 = density_16;
                sky_pdf_1 = sky_pdf_4;
                spread_1 = spread_5;
                uint _S2088 = b_11 + 1U;
                raster_1 = _S1806;
                b_7 = _S2088;
                is_inside_6 = is_inside_9;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            float _S2258 = density_16 * density_17;
            density_17 = _S2258;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S2259 = layer_2 ^ 1U;
        uint _S2260 = _slang_select(passes_2, _S2259,0U);
        if(passes_2)
        {
            (&prev_1)->rough = false;
            (&hit_4)->distance = 0.0f;
            b_11 = b_10;
            path_done_0 = path_done_1;
            viewed_0 = viewed_2;
            width_3 = width_9;
            layer_1 = _S2260;
            passed_0 = passes_2;
            throughput_3 = throughput_10;
            density_11 = density_17;
            sky_pdf_1 = sky_pdf_4;
            spread_1 = spread_5;
            passes_2 = false;
            uint _S2088 = b_11 + 1U;
            raster_1 = _S1806;
            b_7 = _S2088;
            is_inside_6 = is_inside_9;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(straight_0)
        {
            _S1966 = true;
        }
        else
        {
            _S1966 = _S1871;
        }
        if(_S1966)
        {
            _S1967 = true;
        }
        else
        {
            _S1967 = collides_0;
        }
        bool _S2261 = !_S1967;
        if(_S2261)
        {
            hit_4 = _S1935;
        }
        FKRay _S2262 = ray_3;
        float _S2263 = distance_1(reconnection_2, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            wrong_side_0 = _S1918;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            _S2040 = _S1634 == 1U;
        }
        else
        {
            _S2040 = false;
        }
        float _S2264 = _slang_select(_S2040, _S2263,4.294967296e+09f);
        FKHit _S2265 = (fcptTraverseInstanceBVH((_S2262), (_S1816), (_S2264), (!_S1871), (hit_4), (viewed_2)));
        hit_4 = _S2265;
        if(replay_2)
        {
            _S2041 = _S1918;
        }
        else
        {
            _S2041 = false;
        }
        if(_S2041)
        {
            _S2042 = _S1634 == 1U;
        }
        else
        {
            _S2042 = false;
        }
        if(_S2042)
        {
            _S2043 = ((&hit_4)->instance_index) == (_S1649.instance_index);
        }
        else
        {
            _S2043 = false;
        }
        if(_S2043)
        {
            _S2044 = ((&hit_4)->triangle_index) == (_S1649.triangle_index);
        }
        else
        {
            _S2044 = false;
        }
        if(_S2044)
        {
            (&hit_4)->uv = _S1649.uv;
            float _S2266 = distance_1(reconnection_2, (&ray_3)->origin);
            (&hit_4)->distance = _S2266;
        }
        if(replay_2)
        {
            _S2045 = _S1918;
        }
        else
        {
            _S2045 = false;
        }
        if(_S2045)
        {
            _S2046 = _S1634 == 3U;
        }
        else
        {
            _S2046 = false;
        }
        if(_S2046)
        {
            _S2047 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S2047 = false;
        }
        if(_S2047)
        {
            return _S1631;
        }
        Reservoir _S2267 = r_12;
        Reservoir _S2268 = chain_1;
        uint _S2269 = filling_2;
        for(;;)
        {
            bool _S2270 = (fcptVaryingUsed());
            if(_S2270)
            {
                _S2048 = _S2269 != 4294967295U;
            }
            else
            {
                _S2048 = false;
            }
            if(_S2048)
            {
                float _S2271 = (fcptMajorant((_S2269)));
                bool _S2272 = _S2271 > 0.0f;
                collides_1 = _S2272;
            }
            else
            {
                bool _S2273 = any_1(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2273;
            }
            if(replay_2)
            {
                _S2049 = _S1918;
            }
            else
            {
                _S2049 = false;
            }
            if(_S2049)
            {
                _S2050 = _S1634 == 1U;
            }
            else
            {
                _S2050 = false;
            }
            if(_S2050)
            {
                _S2051 = collides_1;
            }
            else
            {
                _S2051 = false;
            }
            if(_S2051)
            {
                ended_0 = _S1631;
                sky_pdf_2 = sky_pdf_4;
                spread_2 = spread_5;
                width_4 = width_9;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_11 = b_10;
                _S2052 = true;
                break;
            }
            bool _S2274 = (&prev_1)->rough;
            if(_S2274)
            {
                _S2052 = !collides_1;
            }
            else
            {
                _S2052 = false;
            }
            (&prev_1)->rough = _S2052;
            uint _S2275 = b_10 + 320U;
            bool _S2276 = b_10 == 4294967295U;
            uint _S2277 = _slang_select(_S2276, 384U,_S2275);
            uint _S2278 = stream(_S2267.seed, _S2277);
            uint tracking_1 = _S2278;
            weight_2 = _S1655;
            glowed_0 = _S1630;
            b_11 = b_10;
            throughput_11 = throughput_10;
            density_12 = density_17;
            spread_2 = spread_5;
            width_4 = width_9;
            sky_pdf_2 = sky_pdf_4;
            for(;;)
            {
                if(((&hit_4)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1629 = int(2);
                    break;
                }
                float _S2279 = (&hit_4)->distance;
                if(_S2048)
                {
                    float3  _S2280 = (&ray_3)->origin;
                    float3  _S2281 = (&ray_3)->unit_direction;
                    float _S2282 = (&hit_4)->distance;
                    bool _S2283 = b_11 == 4294967295U;
                    uint _S2284 = _slang_select(_S2283, 0U,b_11);
                    uint _S2285 = (&prev_1)->lobe;
                    uint _S2286 = _slang_select(_S2283, 3U,_S2285);
                    float _S2287 = (fcptTrackMedium((_S2269), (_S2280), (_S2281), (_S2282), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2284), (_S2286), (_S2283)));
                    spread_3 = _S2287;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2288 = noiseAddress(_S2267.seed, b_11);
                        Random _S2289 = draw(_S2288, 10U);
                        float _S2290 = 3.0f * _S2289.value;
                        uint _S2291 = (U32_min((uint(_S2290)), (2U)));
                        float _S2292 = - (F32_log((1.0f - (_S2290 - float(_S2291))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2291);
                        spread_3 = _S2292;
                    }
                    else
                    {
                        spread_3 = _S2279;
                    }
                }
                bool _S2293 = !(spread_3 < ((&hit_4)->distance));
                if(_S2293)
                {
                    _S1629 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S2048)
                {
                    _S2053 = _S1779;
                }
                else
                {
                    _S2053 = false;
                }
                if(_S2053)
                {
                    uint _S2294 = b_11 + 1U;
                    uint _S2295 = (fcptMaxBounces());
                    _S2054 = _S2294 <= _S2295;
                }
                else
                {
                    _S2054 = false;
                }
                if(_S2054)
                {
                    float3  _S2296 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2297 = _S2296 / make_float3 (density_12);
                    float3  _S2298 = sel_9->glow + _S2297;
                    sel_9->glow = _S2298;
                }
                else
                {
                }
                glowed_0 = _S1630;
                uint b_12 = b_11 + 1U;
                uint _S2299 = (fcptMaxBounces());
                bool _S2300 = b_12 > _S2299;
                if(_S2300)
                {
                    _S1629 = int(1);
                    ended_0 = _S1631;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_12;
                    break;
                }
                float3  _S2301 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2301;
                bool _S2302 = !_S2048;
                if(_S2302)
                {
                    float3  _S2303 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2304 = throughput_11 * _S2303;
                    throughput_9 = _S2304;
                }
                else
                {
                    if(_S1912)
                    {
                        float _S2305 = upsample(weight_2, wavelength_15);
                        float3  _S2306 = throughput_11 * make_float3 (_S2305);
                        throughput_9 = _S2306;
                    }
                    else
                    {
                        float3  _S2307 = throughput_11 * weight_2;
                        throughput_9 = _S2307;
                    }
                }
                uint _S2308 = stream(_S2267.seed, b_12 + 320U);
                tracking_1 = _S2308;
                weight_2 = _S1655;
                float width_12 = width_4 + spread_2 * spread_3;
                float _S2309 = spread_2 + 3.14159274101257324f;
                if(_S1779)
                {
                    _S2055 = true;
                }
                else
                {
                    bool _S2310 = b_12 == _S1648;
                    if(_S2310)
                    {
                        _S2055 = _S2302;
                    }
                    else
                    {
                        _S2055 = false;
                    }
                }
                float3  f_15;
                if(_S2055)
                {
                    float3  _S2311 = (&ray_3)->origin;
                    float3  _S2312 = (&ray_3)->unit_direction;
                    float3  _S2313 = (&ray_3)->unit_direction;
                    uint _S2314 = noiseAddress(_S2267.seed, b_12);
                    float3  _S2315 = extinction_in_0;
                    float3  _S2316 = extinction_in_0;
                    uint2  _S2317 = make_uint2 (_S2269);
                    float3  _S2318 = (&ray_3)->unit_direction;
                    uint _S2319 = arrivalLobe_0(b_12, (&prev_1)->lobe);
                    FKHit _S2320 = _S1935;
                    ShadowContext _S2321 = ShadowContext_x24init_0(_S2315, _S2316, _S2317, _S2318, b_12, _S2319, false, spread_3, width_12, &_S2320, false);
                    ShadowContext _S2322 = _S2321;
                    TreeSample _S2323 = sampleLightTree_0(_S2311, _S2312, _S2313, 0.0f, true, _S2314, &_S2322);
                    float _S2324 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2323.dir));
                    uint _S2325 = (fcptMaxBounces());
                    bool _S2326 = b_12 < _S2325;
                    if(_S2326)
                    {
                        _S2056 = (_S2323.density) > 0.0f;
                    }
                    else
                    {
                        _S2056 = false;
                    }
                    float _S2327 = _slang_select(_S2056, _S2324,0.0f);
                    float3  _S2328 = throughput_9 * _S2323.radiance;
                    float _S2329 = powerHeuristic(_S2323.density, _S2327);
                    float3  _S2330 = pathColor(_S2328 * make_float3 (_S2324 * _S2329), spectral_weight_1, wavelength_15);
                    f_15 = _S2330;
                }
                else
                {
                    f_15 = _S1630;
                }
                if(replay_2)
                {
                    _S2056 = b_12 == _S1648;
                }
                else
                {
                    _S2056 = false;
                }
                if(_S2056)
                {
                    bool _S2331 = _S1634 == 2U;
                    if(_S2331)
                    {
                        float _S2332 = resamplingTarget(f_15);
                        _S2057 = _S2332 > 0.0f;
                    }
                    else
                    {
                        _S2057 = false;
                    }
                    if(_S2057)
                    {
                        Shift _S2333 = Shift_x24init_0(f_15, 1.0f);
                        _S1629 = int(1);
                        ended_0 = _S2333;
                        spread_3 = _S2309;
                        width_5 = width_12;
                        b_8 = b_12;
                        break;
                    }
                    _S1629 = int(1);
                    ended_0 = _S1631;
                    spread_3 = _S2309;
                    width_5 = width_12;
                    b_8 = b_12;
                    break;
                }
                if(replay_2)
                {
                    uint _S2334 = (fcptMaxBounces());
                    _S2057 = b_12 >= _S2334;
                }
                else
                {
                    _S2057 = false;
                }
                if(_S2057)
                {
                    _S1629 = int(1);
                    ended_0 = _S1631;
                    spread_3 = _S2309;
                    width_5 = width_12;
                    b_8 = b_12;
                    break;
                }
                if(_S1779)
                {
                    Reservoir candidate_9 = _S2268;
                    uint _S2335 = extractBits_0(_S2268.path, 24U, 8U);
                    uint _S2336 = insertBits_0(0U, _S2335, 24U, 8U);
                    uint _S2337 = extractBits_0(_S2268.path, 10U, 2U);
                    bool _S2338 = _S2337 == 1U;
                    if(_S2338)
                    {
                        float3  _S2339 = safeDivide(f_15, chain_throughput_3);
                        (&candidate_9)->radiance = _S2339;
                    }
                    else
                    {
                        uint _S2340 = insertBits_0(_S2336, b_12 + 1U, 5U, 5U);
                        uint _S2341 = insertBits_0(_S2340, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2341;
                    }
                    Reservoir _S2342 = withEnd(candidate_9, 0U, b_12, f_15);
                    offer(sel_9, _S2342, f_15 * make_float3 (scale_6) / make_float3 (density_12));
                    float _S2343 = survivalProbability(abs_0(throughput_9), density_12);
                    uint _S2344 = (fcptMaxBounces());
                    bool _S2345 = b_12 >= _S2344;
                    if(_S2345)
                    {
                        _S2058 = true;
                    }
                    else
                    {
                        bool _S2346 = _S2343 < 1.0f;
                        if(_S2346)
                        {
                            uint _S2347 = noiseAddress(_S2267.seed, b_12);
                            Random _S2348 = draw(_S2347, 8U);
                            _S2058 = _S2343 < (_S2348.value);
                        }
                        else
                        {
                            _S2058 = false;
                        }
                    }
                    if(_S2058)
                    {
                        _S1629 = int(1);
                        ended_0 = _S1631;
                        spread_3 = _S2309;
                        width_5 = width_12;
                        b_8 = b_12;
                        break;
                    }
                    float _S2349 = density_12 * _S2343;
                    density_12 = _S2349;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2350 = noiseAddress(_S2267.seed, b_12);
                float3  _S2351 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2350, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2351;
                NEEVertex _S2352 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1630, (&ray_3)->origin);
                nee_vertex_1 = _S2352;
                Vertex _S2353 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_9);
                prev_1 = _S2353;
                float _S2354 = (&prev_1)->pdf;
                FKRay _S2355 = ray_3;
                FKHit _S2356 = (fcptTraverseInstanceBVH((_S2355), (true), (4.294967296e+09f), (false), (_S1935), (false)));
                hit_4 = _S2356;
                b_11 = b_12;
                throughput_11 = throughput_9;
                spread_2 = _S2309;
                width_4 = width_12;
                sky_pdf_2 = _S2354;
            }
            if(_S1629 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_11 = b_8;
                _S2052 = true;
                break;
            }
            ended_0 = _S1631;
            throughput_9 = throughput_11;
            _S2052 = false;
            break;
        }
        if(_S2052)
        {
            if(replay_2)
            {
                return ended_0;
            }
            path_done_0 = true;
            viewed_0 = viewed_2;
            width_3 = width_4;
            layer_1 = _S2260;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S2088 = b_11 + 1U;
            raster_1 = _S1806;
            b_7 = _S2088;
            is_inside_6 = is_inside_9;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(viewed_2)
        {
            _S2053 = b_11 == b_10;
        }
        else
        {
            _S2053 = false;
        }
        bool _S2357 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2357)
        {
            if(replay_2)
            {
                uint _S2358 = (fcptMaxBounces());
                _S2054 = b_11 >= _S2358;
            }
            else
            {
                _S2054 = false;
            }
            if(_S2054)
            {
                _S2055 = !straight_0;
            }
            else
            {
                _S2055 = false;
            }
            if(_S2055)
            {
                return _S1631;
            }
            if(replay_2)
            {
                Reservoir _S2359 = r_12;
                Reservoir _S2360 = chain_1;
                FKRay _S2361 = ray_3;
                Vertex _S2362 = prev_1;
                NEEVertex _S2363 = nee_vertex_1;
                Shift _S2364 = escape_0(&_S2359, replay_2, _S1648, _S1634, _S1632, _S1635, scale_6, strata_2, &_S2360, chain_throughput_3, b_11, &_S2361, throughput_9, density_12, &_S2362, &_S2363, sky_pdf_2, spectral_weight_1, wavelength_15, sel_9);
                return _S2364;
            }
            uint _S2365 = (fcptMaxBounces());
            bool _S2366 = b_11 < _S2365;
            if(_S2366)
            {
                _S2056 = true;
            }
            else
            {
                _S2056 = straight_0;
            }
            if(_S2056)
            {
                Reservoir _S2367 = r_12;
                Reservoir _S2368 = chain_1;
                FKRay _S2369 = ray_3;
                Vertex _S2370 = prev_1;
                NEEVertex _S2371 = nee_vertex_1;
                Shift _S2372 = escape_0(&_S2367, replay_2, _S1648, _S1634, _S1632, _S1635, scale_6, strata_2, &_S2368, chain_throughput_3, b_11, &_S2369, throughput_9, density_12, &_S2370, &_S2371, sky_pdf_2, spectral_weight_1, wavelength_15, sel_9);
            }
            path_done_0 = true;
            viewed_0 = _S2053;
            width_3 = width_4;
            layer_1 = _S2260;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S2088 = b_11 + 1U;
            raster_1 = _S1806;
            b_7 = _S2088;
            is_inside_6 = is_inside_9;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        FKHit _S2373 = hit_4;
        uint _S2374 = filling_2;
        float3  _S2375 = scatter_in_0;
        float3  _S2376 = extinction_in_0;
        float3  _S2377 = weight_2;
        float3  _S2378 = glowed_0;
        uint _S2379 = (fcptMaxBounces());
        bool _S2380 = b_11 >= _S2379;
        float3  _S2381 = _slang_select(_S2380, _S1630,_S2378);
        float3  _S2382 = (&ray_3)->origin + make_float3 (_S2373.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2382;
        bool _S2383 = (fcptVaryingUsed());
        if(_S2383)
        {
            _S2054 = _S2374 != 4294967295U;
        }
        else
        {
            _S2054 = false;
        }
        if(_S2054)
        {
            if(_S1779)
            {
                float3  _S2384 = pathColor(throughput_9 * _S2381, spectral_weight_1, wavelength_15);
                float3  _S2385 = _S2384 / make_float3 (density_12);
                float3  _S2386 = sel_9->glow + _S2385;
                sel_9->glow = _S2386;
            }
            else
            {
            }
            float3  _S2387 = throughput_9 * _S2377;
            throughput_11 = _S2387;
        }
        else
        {
            bool _S2388 = any_1(_S2376 > _S1630);
            if(_S2388)
            {
                float3  _S2389 = flightWeight_0(_S2375, _S2376, _S2373.distance, false);
                float3  _S2390 = throughput_9 * _S2389;
                throughput_11 = _S2390;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_13 = width_4 + spread_2 * _S2373.distance;
        path_done_0 = path_done_1;
        viewed_0 = _S2053;
        width_3 = width_13;
        layer_1 = _S2260;
        passed_0 = passes_2;
        throughput_3 = throughput_11;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        passes_2 = false;
        uint _S2088 = b_11 + 1U;
        raster_1 = _S1806;
        b_7 = _S2088;
        is_inside_6 = is_inside_9;
        chain_throughput_1 = chain_throughput_3;
        reconnection_0 = reconnection_2;
        passes_0 = passes_2;
    }
    return _S1631;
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
    Random _S2391 = pcg(state_4);
    Random _S2392 = pcg(_S2391.state);
    float _S2393 = 6.28318548202514648f * _S2391.value;
    float _S2394 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2392.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2392.state, _S2394 * (F32_cos((_S2393))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2395;
    (&_S2395)->state = state_5;
    (&_S2395)->value = value_2;
    return _S2395;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2396 = normal_distribution(state_6);
    Random _S2397 = normal_distribution(_S2396.state);
    Random _S2398 = normal_distribution(_S2397.state);
    float3  _S2399 = make_float3 (_S2396.value, _S2397.value, _S2398.value);
    float3  _S2400 = ((((_S2399)) * make_float3(rnorm3df(((_S2399)).x, ((_S2399)).y, ((_S2399)).z))));
    return RandomSphere_x24init_0(_S2398.state, _S2400);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_16)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2401 = (F32_abs((dot_0(n_16, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2401)
    {
        float3  _S2402 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2402;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2403 = cross_0(n_16, a_11);
    float3  _S2404 = ((((_S2403)) * make_float3(rnorm3df(((_S2403)).x, ((_S2403)).y, ((_S2403)).z))));
    float3  _S2405 = cross_0(n_16, _S2404);
    return make_float3 (dot_0(v_12, _S2404), dot_0(v_12, n_16), dot_0(v_12, _S2405));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_12;
    float3  _S2406 = p1_0 - p0_0;
    float3  _S2407 = p2_0 - p0_0;
    float2  _S2408 = uv1_0 - uv0_0;
    float2  _S2409 = uv2_0 - uv0_0;
    float _S2410 = _S2408.x;
    float _S2411 = _S2409.y;
    float _S2412 = _S2408.y;
    float _S2413 = _S2409.x;
    float _S2414 = _S2410 * _S2411 - _S2412 * _S2413;
    float _S2415 = 1.0f / _S2414;
    float3  t_13 = (_S2406 * make_float3 (_S2411) - _S2407 * make_float3 (_S2412)) * make_float3 (_S2415);
    float3  _S2416 = (_S2407 * make_float3 (_S2410) - _S2406 * make_float3 (_S2413)) * make_float3 (_S2415);
    for(;;)
    {
        float3  _S2417 = t_13 - n_17 * make_float3 (dot_0(n_17, t_13));
        bool _S2418 = (dot_0(_S2417, _S2417)) > 0.0f;
        if(_S2418)
        {
            float3  _S2419 = ((((_S2417)) * make_float3(rnorm3df(((_S2417)).x, ((_S2417)).y, ((_S2417)).z))));
            t_12 = _S2419;
            break;
        }
        float3  _S2420 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2421 = ((((_S2420)) * make_float3(rnorm3df(((_S2420)).x, ((_S2420)).y, ((_S2420)).z))));
        t_12 = _S2421;
        break;
    }
    bool _S2422 = (dot_0(cross_0(n_17, t_12), _S2416)) > 0.0f;
    if(_S2422)
    {
        float3  _S2423 = negate_0(t_12);
        t_12 = _S2423;
    }
    float3  _S2424 = cross_0(n_17, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2424, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_1)
{
    float3  _S2425 = t1_0 - t0_0;
    float3  _S2426 = t2_2 - t0_0;
    float3  _S2427 = t2_2 - t1_0;
    float _S2428 = (F32_min((length_0(_S2425)), ((F32_min((length_0(_S2426)), (length_0(_S2427)))))));
    float3  _S2429 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2430 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2431 = dot_0(geometry_n_5, _S2430);
    float3  _S2432 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2433 = dot_0(geometry_n_5, _S2432);
    float3  _S2434 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2435 = acos_0(min_1(abs_0(make_float3 (_S2431, _S2433, dot_0(geometry_n_5, _S2434))), make_float3 (1.0f)));
    float3  _S2436 = clamp_1(tan_0(_S2435), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2429 * _S2436, uvw_0), 0.0f, _S2428 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2437 = transmission_2 > 0.0f;
    bool _S2438;
    if(_S2437)
    {
        _S2438 = true;
    }
    else
    {
        float _S2439 = rgb_to_greyscale(translucent_1);
        _S2438 = _S2439 > 0.0f;
    }
    return _S2438;
}

__device__ Weights normalWeights(float3  in_dir_18, float3  n_18, BSDFMaterial material_33, float eta_i_14, float eta_o_13)
{
    float3  _S2440 = negate_0(in_dir_18);
    float _S2441 = sign_0(dot_0(n_18, _S2440));
    float3  _S2442 = n_18 * make_float3 (_S2441);
    CoatFrame _S2443 = coatFrame(material_33, _S2442);
    float3  _S2444 = make_float3 (0.0f);
    bool _S2445 = (material_33.coat) > 0.0f;
    float3  _S2446 = _slang_select(_S2445, _S2443.normal,_S2444);
    AnisotropicFrame _S2447 = anisotropicFrame(material_33, _S2442);
    SheenProfile _S2448 = sheenProfile(_S2440, _S2442, material_33);
    float3  _S2449 = coatSeries(_S2443, material_33);
    Weights _S2450 = lobeWeights(in_dir_18, _S2440, _S2442, _S2442, _S2446, _S2442, _S2446, _S2447, _S2448, _S2443, _S2449, material_33, eta_i_14, eta_o_13);
    return _S2450;
}

__device__ float stratifiedWavelengthU(uint pixel_2, uint n_19, float u_6)
{
    uint _S2451 = wavelengthStratum(pixel_2, n_19);
    return (float(_S2451) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_34)
{
    return make_float3 (material_34.transmission * (1.0f - material_34.metallic)) * sqrt_0(material_34.albedo);
}

__device__ float hairRow(float3  in_dir_19, float3  t_14, float3  out_dir_5, uint p_17, float w_21, float alpha_9, uint nt_0)
{
    uint _S2452 = p_17 % 4U;
    float _S2453 = w_21 * HAIR_WIDTHS_0[_S2452];
    float _S2454 = (F32_asin((clamp_0(dot_0(out_dir_5, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_19, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2452] * alpha_9;
    return ((F32_asinh((_S2454 / _S2453))) / (F32_asinh((3.14159274101257324f / _S2453))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_20, float3  t_15, float3  out_dir_6, uint np_0)
{
    float3  _S2455 = worldToTangent(out_dir_6, t_15);
    float3  _S2456 = worldToTangent(in_dir_20, t_15);
    return (F32_frac((((F32_atan2((_S2455.z), (_S2455.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2456.z), (1.17549435082228751e-38f - _S2456.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_21, float3  t_16, uint p_18, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2457 = worldToTangent(in_dir_21, t_16);
    uint _S2458 = p_18 % 4U;
    float _S2459 = w_22 * HAIR_WIDTHS_0[_S2458];
    float _S2460 = (F32_asin((clamp_0(dot_0(in_dir_21, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2458] * alpha_10 + _S2459 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2459))))));
    float _S2461 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2457.z), (1.17549435082228751e-38f - _S2457.x)));
    float _S2462 = (F32_cos((_S2460)));
    float3  _S2463 = tangentToWorld(make_float3 (_S2462 * (F32_cos((_S2461))), (F32_sin((_S2460))), _S2462 * (F32_sin((_S2461)))), t_16);
    return _S2463;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_35, float coverage_1)
{
    float3  _S2464 = make_float3 (0.0f);
    bool _S2465 = (material_35.ior) == 1.0f;
    float3  through_3;
    if(_S2465)
    {
        float3  _S2466 = straightThrough(material_35);
        through_3 = _S2466;
    }
    else
    {
        through_3 = _S2464;
    }
    CoatFrame _S2467 = coatFrame(material_35, n_20);
    bool _S2468 = (_S2467.ior) > 0.0f;
    if(_S2468)
    {
        float _S2469 = fresnel((F32_abs((dot_0(_S2467.normal, toward_1)))), 1.0f, _S2467.ior);
        float3  _S2470 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2469) * material_35.coat_tint, material_35.coat);
        float3  through_4 = through_3 * _S2470;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_22, float3  n_21, uint offset_7, uint count_10, float wavelength_18, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2471 = closuresPick_0(in_dir_22, n_21, offset_7, count_10, wavelength_18, random_init_1);
    float3  _S2472 = make_float3 (0.0f);
    SampleBSDF _S2473 = SampleBSDF_x24init_0(_S2472, _S2472, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2473;
    bool _S2474 = !((_S2471.total_4) > 0.0f);
    if(_S2474)
    {
        return sample_1;
    }
    SampleBSDF _S2475 = sampleBSDF(in_dir_22, n_21, _S2471.material_25, eta_i_15, eta_o_14, _S2471.facets_5, random_init_1, make_float2 (0.0f));
    sample_1 = _S2475;
    float3  _S2476 = (&sample_1)->throughput * make_float3 (_S2471.total_4);
    (&sample_1)->throughput = _S2476;
    bool _S2477 = count_10 > 1U;
    bool _S2478;
    if(_S2477)
    {
        _S2478 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2478 = false;
    }
    if(_S2478)
    {
        float density_18;
        float3  _S2479 = closuresBSDF(in_dir_22, (&sample_1)->unit_direction, n_21, offset_7, count_10, wavelength_18, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_18);
        (&sample_1)->pdf = density_18;
    }
    return sample_1;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_12 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2480 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2481 = !((dot_0(a_12, a_12)) > 0.0f);
    bool _S2482;
    if(_S2481)
    {
        _S2482 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2482 = false;
    }
    float3  a_13;
    float3  b_13;
    if(_S2482)
    {
        Matrix<float, 3, 3>  _S2483 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2484 = _S2483.rows[int(1)] - _S2483.rows[int(0)];
        float3  _S2485 = _S2483.rows[int(2)] - _S2483.rows[int(0)];
        a_13 = _S2484;
        b_13 = _S2485;
    }
    else
    {
        a_13 = a_12;
        b_13 = _S2480;
    }
    float _S2486 = dot_0(a_13, a_13);
    bool _S2487 = !(_S2486 > 0.0f);
    if(_S2487)
    {
        FKRay _S2488 = ray_4;
        float _S2489 = raySphere_0(light_5.position, light_5.variance, &_S2488, max_len_1);
        return _S2489;
    }
    float3  _S2490 = cross_0(a_13, b_13);
    float _S2491 = dot_0(ray_4.unit_direction, _S2490);
    bool _S2492 = !(_S2491 > 0.0f);
    if(_S2492)
    {
        return 4.294967296e+09f;
    }
    float _S2493 = dot_0(light_5.position - ray_4.origin, _S2490) / _S2491;
    bool _S2494 = _S2493 > 0.0000152587890625f;
    if(_S2494)
    {
        _S2482 = _S2493 < max_len_1;
    }
    else
    {
        _S2482 = false;
    }
    bool _S2495 = !_S2482;
    if(_S2495)
    {
        return 4.294967296e+09f;
    }
    float3  _S2496 = ray_4.origin + make_float3 (_S2493) * ray_4.unit_direction - light_5.position;
    float _S2497 = dot_0(_S2496, a_13) / _S2486;
    float _S2498 = dot_0(_S2496, b_13) / dot_0(b_13, b_13);
    float2  _S2499 = make_float2 (_S2497, _S2498);
    float _S2500 = (F32_max((_S2497 * _S2497), (_S2498 * _S2498)));
    float _S2501 = dot_1(_S2499, _S2499);
    bool _S2502 = (a_row_0.w) > 0.0f;
    float _S2503 = _slang_select(_S2502, _S2501,_S2500);
    bool _S2504 = _S2503 <= 1.0f;
    float _S2505 = _slang_select(_S2504, _S2493,4.294967296e+09f);
    return _S2505;
}

__device__ Shift walk_hook(Domain dom_11, Reservoir r_13, bool replay_3, float scale_7, Selection * sel_10)
{
    Domain _S2506 = dom_11;
    Reservoir _S2507 = r_13;
    Shift _S2508 = walk_0(&_S2506, &_S2507, replay_3, scale_7, sel_10);
    return _S2508;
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
        uint _S2509 = size_1 - 1U;
        uint _S2510 = (x_27 + size_1 / 2U) & _S2509;
        bool _S2511 = i_36 < 2U;
        uint _S2512 = _slang_select(_S2511, x_27,_S2510);
        uint l_5 = _S2512;
        uint r_14 = y_6;
        uint k_18 = 0U;
        for(;;)
        {
            if(k_18 < 4U)
            {
            }
            else
            {
                break;
            }
            uint _S2513 = hash(((r_14 ^ (t_17 << 16U)) ^ (k_18 << 28U)) ^ ((i_36 & 1U) << 31U));
            uint _S2514 = l_5 ^ (_S2513 & _S2509);
            uint k_19 = k_18 + 1U;
            l_5 = r_14;
            r_14 = _S2514;
            k_18 = k_19;
        }
        uint _S2515 = l_5 + r_14 * size_1;
        uint _S2516 = size_1 * size_1;
        bool _S2517 = _S2516 >= 65536U;
        if(_S2517)
        {
            uint _S2518 = _S2515 / (_S2516 / 65536U);
            ranks_0[i_36] = _S2518;
        }
        else
        {
            uint _S2519 = 65536U / _S2516;
            uint _S2520 = _S2515 * _S2519;
            ranks_0[i_36] = _S2520;
        }
        uint i_37 = i_36 + 1U;
        i_36 = i_37;
    }
    bool _S2521 = (ranks_0[int(0)]) == 65535U;
    bool _S2522;
    if(_S2521)
    {
        _S2522 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2522 = false;
    }
    bool _S2523 = (ranks_0[int(2)]) == 65535U;
    bool _S2524;
    if(_S2523)
    {
        _S2524 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2524 = false;
    }
    if(_S2522)
    {
        _S2522 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2522 = false;
    }
    if(_S2522)
    {
        _S2522 = true;
    }
    else
    {
        if(_S2524)
        {
            _S2522 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2522 = false;
        }
    }
    uint _S2525 = ranks_0[int(0)];
    uint _S2526 = ranks_0[int(1)];
    uint _S2527 = ranks_0[int(3)];
    uint _S2528 = _slang_select(_S2522, _S2527,_S2526);
    return _S2525 | (_S2528 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2529 = hash(sweep_0 * 7919U + 1U);
    uint _S2530 = size_2 / 16U;
    uint _S2531 = block_0 % _S2530;
    uint _S2532 = block_0 / _S2530;
    uint _S2533 = _S2532 % _S2530;
    uint _S2534 = block_0 / (_S2530 * _S2530);
    uint3  _S2535 = make_uint3 (_S2531, _S2533, _S2534);
    uint3  _S2536 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2535 * make_uint3 (16U) + _S2536 * make_uint3 (8U) + make_uint3 (_S2529 & 7U, (_S2529 >> 3U) & 7U, (_S2529 >> 6U) & 7U);
}

#undef Matrix
