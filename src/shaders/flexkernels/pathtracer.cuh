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

__device__ float sine(float c_0)
{
    return (F32_sqrt(((F32_max((1.0f - c_0 * c_0), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S138 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S139 = cos_a_0 > cos_b_0;
    float _S140 = _slang_select(_S139, 1.0f,_S138);
    return _S140;
}

__device__ float importance(LightNode node_0, float3  p_7, float3  normal_0)
{
    float3  _S141 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S142 = node_0.high - node_0.low;
    float3  _S143 = p_7 - _S141;
    float3  _S144 = ((((_S143)) * make_float3(rnorm3df(((_S143)).x, ((_S143)).y, ((_S143)).z))));
    float _S145 = dot_0(_S143, _S143);
    float _S146 = dot_0(_S142, _S142) / 4.0f;
    float _S147 = (F32_abs((dot_0(node_0.w, _S144))));
    float _S148 = sine(node_0.cos_theta_o);
    float _S149 = (F32_sqrt(((F32_max((1.0f - _S146 / _S145), (0.0f))))));
    bool _S150 = _S145 < _S146;
    float _S151 = _slang_select(_S150, -1.0f,_S149);
    float _S152 = sine(_S151);
    float _S153 = sine(_S147);
    float _S154 = cosSubClamped(_S153, _S147, _S148, node_0.cos_theta_o);
    float _S155 = sine(_S147);
    float _S156 = _S155 * node_0.cos_theta_o - _S147 * _S148;
    bool _S157 = _S147 > (node_0.cos_theta_o);
    float _S158 = _slang_select(_S157, 0.0f,_S156);
    float _S159 = cosSubClamped(_S158, _S154, _S152, _S151);
    bool _S160 = _S159 <= 0.0f;
    if(_S160)
    {
        return 0.0f;
    }
    float _S161 = - dot_0(_S144, normal_0);
    float _S162 = node_0.phi * _S159 / (F32_max((_S145), (_S146)));
    float _S163 = sine(_S161);
    float _S164 = cosSubClamped(_S163, _S161, _S152, _S151);
    bool _S165 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S166 = _slang_select(_S165, 1.0f,_S164);
    return (F32_max((_S162 * _S166), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_8, float3  normal_1, uint child_0)
{
    float _S167 = importance(first_0, p_8, normal_1);
    float _S168 = importance(second_0, p_8, normal_1);
    float2  _S169 = make_float2 (_S167, _S168);
    float _S170 = _slang_vector_get_element(_S169, child_0) / (_S167 + _S168);
    bool _S171 = _slang_vector_get_element(_S169, child_0) > 0.0f;
    float _S172 = _slang_select(_S171, _S170,0.0f);
    return _S172;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_9)
{
    float3  _S173 = center_0 - p_9;
    float _S174 = radius_0 * radius_0 / dot_0(_S173, _S173);
    bool _S175 = _S174 >= 1.0f;
    if(_S175)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S174)))) / (6.28318548202514648f * _S174);
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S176 = left_0.y;
    float _S177 = right_0.z;
    float _S178 = left_0.z;
    float _S179 = right_0.y;
    float _S180 = right_0.x;
    float _S181 = left_0.x;
    return make_float3 (_S176 * _S177 - _S178 * _S179, _S178 * _S180 - _S181 * _S177, _S181 * _S179 - _S176 * _S180);
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_0)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S182 = (F32_abs((dot_0(n_0, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S182)
    {
        float3  _S183 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S183;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S184 = cross_0(n_0, a_2);
    float3  _S185 = ((((_S184)) * make_float3(rnorm3df(((_S184)).x, ((_S184)).y, ((_S184)).z))));
    float3  _S186 = cross_0(n_0, _S185);
    return make_float3 (v_0.x) * _S185 + make_float3 (v_0.y) * n_0 + make_float3 (v_0.z) * _S186;
}

__device__ Matrix<float, 3, 3>  softDisk(float3  c_1, float r_2, float3  p_10)
{
    float3  _S187 = c_1 - p_10;
    float3  _S188 = ((((_S187)) * make_float3(rnorm3df(((_S187)).x, ((_S187)).y, ((_S187)).z))));
    float3  _S189 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), _S188);
    float3  _S190 = c_1 + make_float3 (r_2) * _S189;
    float3  _S191 = tangentToWorld(make_float3 (0.0f, 0.0f, 1.0f), _S188);
    return makeMatrix<float, 3, 3> (c_1, _S190, c_1 + make_float3 (r_2) * _S191);
}

static __device__ Matrix<float, 3, 3>  lightShape_0(uint4  leaf_0, uint triangle_index_1, uint shape_0, float3  p_11)
{
    bool _S192 = shape_0 == 3U;
    if(_S192)
    {
        FKLight _S193 = (fcptLight((leaf_0.y)));
        Matrix<float, 3, 3>  _S194 = softDisk(_S193.position, _S193.variance, p_11);
        return _S194;
    }
    Matrix<float, 3, 3>  _S195 = (fcptWorldTriangle((leaf_0.y), (triangle_index_1)));
    return _S195;
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S196 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S196 * (F32_sqrt((_S196))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_0, float3  smooth_n_0, float3  start_2, uint j_0, float3  light_point_0)
{
    bool _S197 = j_0 == 4294967295U;
    if(_S197)
    {
        return 0.0f;
    }
    uint4  _S198 = (fcptLightTrail((j_0)));
    uint2  _S199 = uint2 {_S198.x, _S198.y};
    uint n_1 = 0U;
    uint2  trail_0 = _S199;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S200 = (fcptLightNode((n_1)));
        if((_S200.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S201 = (fcptLightSecond((n_1)));
        uint _S202 = n_1 + 1U;
        LightNode _S203 = (fcptLightBounds((_S202)));
        LightNode _S204 = (fcptLightBounds((_S201)));
        uint _S205 = trail_0.x;
        uint _S206 = _S205 & 1U;
        float _S207 = childShare(_S203, _S204, origin_0, smooth_n_0, _S206);
        float probability_2 = probability_1 * _S207;
        bool _S208 = _S206 == 1U;
        uint _S209 = _slang_select(_S208, _S201,_S202);
        uint _S210 = trail_0.y;
        uint2  _S211 = make_uint2 ((_S205 >> 1U) | (_S210 << 31U), _S210 >> 1U);
        n_1 = _S209;
        trail_0 = _S211;
        probability_1 = probability_2;
    }
    bool _S212 = (fcptSlotLeaf((n_1), (j_0)));
    bool _S213 = !_S212;
    bool _S214;
    if(_S213)
    {
        _S214 = true;
    }
    else
    {
        LightNode _S215 = (fcptLightBounds((n_1)));
        float _S216 = importance(_S215, origin_0, smooth_n_0);
        _S214 = !(_S216 > 0.0f);
    }
    if(_S214)
    {
        _S214 = true;
    }
    else
    {
        bool _S217 = (dot_0(smooth_n_0, smooth_n_0)) > 0.0f;
        if(_S217)
        {
            _S214 = !((dot_0(smooth_n_0, light_point_0 - origin_0)) > 0.0f);
        }
        else
        {
            _S214 = false;
        }
    }
    if(_S214)
    {
        return 0.0f;
    }
    uint4  _S218 = (fcptLightNode((n_1)));
    bool _S219 = (fcptLampsUsed());
    if(_S219)
    {
        _S214 = (_S218.x) == 2U;
    }
    else
    {
        _S214 = false;
    }
    uint _S220 = _S218.w;
    bool _S221 = (fcptLampsUsed());
    uint _S222 = _slang_select(_S221, _S220,0U);
    bool _S223;
    if(_S214)
    {
        _S223 = _S222 == 0U;
    }
    else
    {
        _S223 = false;
    }
    if(_S223)
    {
        FKLight _S224 = (fcptLight((_S218.y)));
        float _S225 = sphereDensity(_S224.position, _S224.variance, start_2);
        return probability_1 * _S225;
    }
    bool _S226 = !_S214;
    uint triangle_index_2;
    if(_S226)
    {
        uint _S227 = (fcptTriangleOffset((_S218.y)));
        uint _S228 = _S227 + _S218.z;
        triangle_index_2 = _S228;
    }
    else
    {
        triangle_index_2 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S229 = lightShape_0(_S218, triangle_index_2, _S222, start_2);
    float3  _S230 = cross_0(_S229.rows[int(1)] - _S229.rows[int(0)], _S229.rows[int(2)] - _S229.rows[int(0)]);
    bool _S231 = _S222 == 1U;
    float _S232 = _slang_select(_S231, 8.0f,1.0f);
    bool _S233 = _S222 >= 2U;
    float _S234 = _slang_select(_S233, 6.28318548202514648f,_S232);
    float _S235 = solidAngle(probability_1, _S230 * make_float3 (_S234), light_point_0 - start_2);
    return _S235;
}

static __device__ bool seedDomain_0(int2  p_12, uint seed_2, Domain * dom_4)
{
    bool _S236 = (fcptStoredDomainInitial((p_12), (seed_2), (dom_4)));
    return _S236;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

__device__ uint noiseOrigin(uint2  p_13, uint k_1)
{
    uint _S237 = ((p_13.x) >> 11U) | (((p_13.y) >> 11U) << 4U);
    uint _S238 = 8192U + (k_1 >> 10U) + (_S237 << 20U);
    uint _S239 = (fkBlueNoiseSize());
    uint2  _S240 = noiseOffset(_S238, _S239);
    uint2  _S241 = (p_13 + _S240) & make_uint2 (2047U);
    return ((_S241.x) | ((_S241.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

static __device__ uint insertBits_0(uint e_0, uint newbits_0, uint offset_0, uint count_0)
{
    uint _S242 = (1U << count_0) - 1U;
    return (e_0 & (~(_S242 << offset_0))) | ((newbits_0 & _S242) << offset_0);
}

__device__ uint stream(uint seed_3, uint index_0)
{
    uint _S243 = hash(index_0);
    uint _S244 = hash(seed_3 ^ _S243);
    return _S244;
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_2)
{
    uint _S245 = stream(pixel_0, 512U);
    return (_S245 + n_2 * 2654435769U) >> 25U;
}

static __device__ bool beginPath_0(int2  p_14, uint pixel_1, uint k_2, Domain * dom_5, float scale_1, Reservoir * r_3, Domain * path_0, float3  * seen_0)
{
    Reservoir _S246 = (Reservoir{});
    *r_3 = _S246;
    uint2  _S247 = make_uint2 ((uint)p_14.x, (uint)p_14.y);
    uint _S248 = noiseOrigin(_S247, k_2);
    r_3->seed = _S248;
    uint _S249 = insertBits_0(0U, 1U, 24U, 1U);
    uint _S250 = wavelengthStratum(pixel_1, k_2);
    uint _S251 = insertBits_0(_S249, _S250, 25U, 7U);
    r_3->path = _S251;
    *path_0 = *dom_5;
    bool _S252 = seedDomain_0(p_14, r_3->seed, path_0);
    if(_S252)
    {
        return true;
    }
    float3  _S253 = (fcptMissed((p_14), (*path_0), (scale_1)));
    float3  _S254 = *seen_0 + _S253;
    *seen_0 = _S254;
    return false;
}

struct NEEVertex
{
    bool none;
    float pdf;
    float3  origin;
    float3  smooth_n;
    float3  start;
};

__device__ float powerHeuristic(float a_3, float b_1)
{
    float _S255 = 1.0f / (1.0f + b_1 / a_3 * (b_1 / a_3));
    bool _S256 = b_1 > 0.0f;
    float _S257 = _slang_select(_S256, _S255,1.0f);
    return _S257;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S258 = vertex_0->none;
    if(_S258)
    {
        return 1.0f;
    }
    uint _S259 = (fcptLightSlot((*hit_1)));
    float _S260 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S259, light_point_1);
    float _S261 = powerHeuristic(vertex_0->pdf, _S260);
    return _S261;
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

static __device__ FKRay Ray_x24init_0(float3  origin_1, float3  unit_direction_0)
{
    FKRay _S262;
    (&_S262)->origin = origin_1;
    (&_S262)->unit_direction = unit_direction_0;
    return _S262;
}

static __device__ float3  skyRadiance_0(float3  origin_2, FKSurface * surface_0, bool is_inside_1, float3  dir_1, ShadowContext * context_0, uint random_state_0)
{
    bool _S263 = wrongSide_0(is_inside_1, false, dir_1, surface_0->geometry_n);
    bool _S264 = is_inside_1 != _S263;
    float _S265 = surface_0->geometry_offset;
    float3  _S266 = surface_0->smooth_n;
    float3  _S267 = - surface_0->smooth_n;
    float3  _S268 = _slang_select(_S264, _S267,_S266);
    FKRay _S269 = Ray_x24init_0(origin_2 + make_float3 (_S265) * _S268, dir_1);
    bool _S270 = (dot_0(context_0->side, dir_1)) > 0.0f;
    bool _S271 = (fcptWorldReadsPath());
    float3  world_0;
    if(_S271)
    {
        float3  _S272 = make_float3 (1.0f);
        world_0 = _S272;
    }
    else
    {
        float3  _S273 = (fcptEnvMapSample((dir_1), (0U), (3U)));
        world_0 = _S273;
    }
    float3  _S274 = context_0->extinction_behind;
    float3  _S275 = context_0->extinction_front;
    float3  _S276 = _slang_select(_S270, _S275,_S274);
    uint _S277 = context_0->fillings.x;
    uint _S278 = context_0->fillings.y;
    uint _S279 = _slang_select(_S270, _S278,_S277);
    uint _S280 = context_0->depth;
    uint _S281 = context_0->lobe;
    bool _S282 = context_0->surface;
    bool _S283;
    if(_S282)
    {
        _S283 = !context_0->fiber;
    }
    else
    {
        _S283 = false;
    }
    float _S284 = context_0->length;
    float _S285 = context_0->width;
    FKHit _S286 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S287 = (fcptShadowTransmittanceIn((_S269), (4.294967296e+09f), (_S276), (_S279), (random_state_0), (_S280), (_S281), (_S283), (_S284), (_S285), (_S286), (_S286)));
    return world_0 * _S287;
}

static __device__ uint searchCDF_0(uint2  start_3, uint2  step_0, uint count_1, float u_0)
{
    uint _S288 = count_1 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S288;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S289 = (low_0 + high_0) / 2U;
        float4  _S290 = (fcptEnvironmentCdf((start_3 + step_0 * make_uint2 (_S289))));
        bool _S291 = (_S290.x) > u_0;
        if(_S291)
        {
            high_0 = _S289;
        }
        else
        {
            uint _S292 = _S289 + 1U;
            low_0 = _S292;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S293 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S294 = ((true));
    float3  _S295 = _slang_select(_S294, _S293,dir_2);
    return _S295;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_3, float3  smooth_n_1, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S296 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S297 = (dot_0(smooth_n_1, _S296)) < 0.0f;
    if(_S297)
    {
        return make_float3 (0.0f);
    }
    float3  _S298 = make_float3 (geometry_offset_0) * smooth_n_1;
    float3  _S299 = origin_3 + _S298;
    FKRay _S300 = Ray_x24init_0(_S299, _S296);
    bool _S301 = (dot_0(context_1->side, light_dir_0 + _S298)) > 0.0f;
    bool _S302 = context_1->fiber;
    FKHit left_1;
    if(_S302)
    {
        FKHit _S303 = context_1->own;
        left_1 = _S303;
    }
    else
    {
        FKHit _S304 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
        left_1 = _S304;
    }
    float _S305 = shadowLength(light_dir_0);
    float3  _S306 = context_1->extinction_behind;
    float3  _S307 = context_1->extinction_front;
    float3  _S308 = _slang_select(_S301, _S307,_S306);
    uint _S309 = context_1->fillings.x;
    uint _S310 = context_1->fillings.y;
    uint _S311 = _slang_select(_S301, _S310,_S309);
    uint _S312 = context_1->depth;
    uint _S313 = context_1->lobe;
    bool _S314 = context_1->surface;
    bool _S315;
    if(_S314)
    {
        _S315 = !_S302;
    }
    else
    {
        _S315 = false;
    }
    float3  _S316 = (fcptShadowTransmittanceIn((_S300), (_S305), (_S308), (_S311), (random_state_1), (_S312), (_S313), (_S315), (context_1->length), (context_1->width), (left_1), (*light_0)));
    return _S316;
}

static __device__ float lightPdf_1(float3  origin_4, float3  smooth_n_2, float3  start_4, uint j_1, float3  light_point_2)
{
    bool _S317 = j_1 == 4294967295U;
    if(_S317)
    {
        return 0.0f;
    }
    uint4  _S318 = (fcptLightTrail((j_1)));
    uint2  _S319 = uint2 {_S318.x, _S318.y};
    uint n_3 = 0U;
    uint2  trail_1 = _S319;
    float probability_3 = 1.0f;
    for(;;)
    {
        uint4  _S320 = (fcptLightNode((n_3)));
        if((_S320.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S321 = (fcptLightSecond((n_3)));
        uint _S322 = n_3 + 1U;
        LightNode _S323 = (fcptLightBounds((_S322)));
        LightNode _S324 = (fcptLightBounds((_S321)));
        uint _S325 = trail_1.x;
        uint _S326 = _S325 & 1U;
        float _S327 = childShare(_S323, _S324, origin_4, smooth_n_2, _S326);
        float probability_4 = probability_3 * _S327;
        bool _S328 = _S326 == 1U;
        uint _S329 = _slang_select(_S328, _S321,_S322);
        uint _S330 = trail_1.y;
        uint2  _S331 = make_uint2 ((_S325 >> 1U) | (_S330 << 31U), _S330 >> 1U);
        n_3 = _S329;
        trail_1 = _S331;
        probability_3 = probability_4;
    }
    bool _S332 = (fcptSlotLeaf((n_3), (j_1)));
    bool _S333 = !_S332;
    bool _S334;
    if(_S333)
    {
        _S334 = true;
    }
    else
    {
        LightNode _S335 = (fcptLightBounds((n_3)));
        float _S336 = importance(_S335, origin_4, smooth_n_2);
        _S334 = !(_S336 > 0.0f);
    }
    if(_S334)
    {
        _S334 = true;
    }
    else
    {
        bool _S337 = (dot_0(smooth_n_2, smooth_n_2)) > 0.0f;
        if(_S337)
        {
            _S334 = !((dot_0(smooth_n_2, light_point_2 - origin_4)) > 0.0f);
        }
        else
        {
            _S334 = false;
        }
    }
    if(_S334)
    {
        return 0.0f;
    }
    uint4  _S338 = (fcptLightNode((n_3)));
    bool _S339 = (fcptLampsUsed());
    if(_S339)
    {
        _S334 = (_S338.x) == 2U;
    }
    else
    {
        _S334 = false;
    }
    uint _S340 = _S338.w;
    bool _S341 = (fcptLampsUsed());
    uint _S342 = _slang_select(_S341, _S340,0U);
    bool _S343;
    if(_S334)
    {
        _S343 = _S342 == 0U;
    }
    else
    {
        _S343 = false;
    }
    if(_S343)
    {
        FKLight _S344 = (fcptLight((_S338.y)));
        float _S345 = sphereDensity(_S344.position, _S344.variance, start_4);
        return probability_3 * _S345;
    }
    bool _S346 = !_S334;
    uint triangle_index_3;
    if(_S346)
    {
        uint _S347 = (fcptTriangleOffset((_S338.y)));
        uint _S348 = _S347 + _S338.z;
        triangle_index_3 = _S348;
    }
    else
    {
        triangle_index_3 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S349 = lightShape_0(_S338, triangle_index_3, _S342, start_4);
    float3  _S350 = cross_0(_S349.rows[int(1)] - _S349.rows[int(0)], _S349.rows[int(2)] - _S349.rows[int(0)]);
    bool _S351 = _S342 == 1U;
    float _S352 = _slang_select(_S351, 8.0f,1.0f);
    bool _S353 = _S342 >= 2U;
    float _S354 = _slang_select(_S353, 6.28318548202514648f,_S352);
    float _S355 = solidAngle(probability_3, _S350 * make_float3 (_S354), light_point_2 - start_4);
    return _S355;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S356 = (fcptEnvironmentMapSize());
    bool _S357 = all_0(_S356 > make_uint2 (1U));
    if(_S357)
    {
        float3  _S358 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S358;
    }
    float3  _S359 = (fcptAmbient());
    return _S359;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S360 = (fcptEnvironmentCdfSize());
    bool _S361 = !all_0(_S360 > make_uint2 (1U));
    if(_S361)
    {
        return false;
    }
    uint2  _S362 = (fcptEnvironmentMapSize());
    return all_0(_S362 > make_uint2 (1U));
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
    uint2  _S363 = (fcptEnvironmentCdfSize());
    uint2  _S364 = _S363 - make_uint2 (1U, 0U);
    float3  _S365 = skyFrame_0(dir_4);
    float2  _S366 = make_float2 ((F32_atan2((- _S365.z), (- _S365.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S365.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S367 = make_float2 ((float)_S364.x, (float)_S364.y);
    float2  _S368 = _S366 * _S367;
    uint2  _S369 = make_uint2 ((uint)_S368.x, (uint)_S368.y);
    uint2  _S370 = min_0(_S369, _S364 - make_uint2 (1U));
    float4  _S371 = (fcptEnvironmentCdf((_S370)));
    float _S372 = _S371.y;
    uint _S373 = _S364.x;
    float4  _S374 = (fcptEnvironmentCdf((make_uint2 (_S373, _S370.y))));
    float _S375 = _S372 * _S374.y;
    return _S375 * float(_S373 * _S364.y) / (19.73921012878417969f * length_1(float2 {_S365.x, _S365.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S376 = pdf_0 <= 0.0f;
    bool _S377;
    if(_S376)
    {
        _S377 = true;
    }
    else
    {
        bool _S378 = environmentMapped_0();
        _S377 = !_S378;
    }
    if(_S377)
    {
        return 1.0f;
    }
    float _S379 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S379);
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
    uint _S380 = address_0 >> 22U;
    uint _S381 = _S380 / 32U;
    uint _S382 = (fkBlueNoiseSize());
    uint _S383 = variable_0 & 2147483647U;
    uint _S384 = stream(_S381, _S383);
    uint2  _S385 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S386 = noiseOffset(_S383, _S382);
    uint2  _S387 = _S385 + _S386;
    uint2  _S388 = noiseOffset(4096U + _S381, _S382);
    uint2  _S389 = (_S387 + _S388 + make_uint2 (_S384, _S384 >> 16U)) & make_uint2 (_S382 - 1U);
    uint _S390 = (fkBlueNoise((_S389.x), (_S389.y), ((_S380 + ((_S381 * 2654435769U) >> 27U)) % 32U)));
    return _S390;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S391;
    (&_S391)->state = state_0;
    (&_S391)->value = value_0;
    return _S391;
}

__device__ Random pcg(uint state_1)
{
    uint _S392 = hash(state_1);
    float value_1 = float(_S392 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S392, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S393 = noiseTexel_0(address_1, variable_1);
    bool _S394 = _S393 == 4294967295U;
    if(_S394)
    {
        uint _S395 = stream(address_1, variable_1);
        Random _S396 = pcg(_S395);
        Random _S397 = pcg(_S396.state);
        return make_float2 (_S396.value, _S397.value);
    }
    float _S398 = noiseValue_0(_S393);
    float _S399 = noiseValue_0(_S393 >> 16U);
    return make_float2 (_S398, _S399);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S400;
    (&_S400)->dir = dir_6;
    (&_S400)->radiance = radiance_0;
    (&_S400)->color = color_0;
    (&_S400)->random_state = random_state_2;
    return _S400;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S401 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S402 = (U32_min((uint(_S401)), (79U)));
    uint _S403 = 3U * _S402;
    float3  _S404 = make_float3 (SPECTRAL_PRIMARIES_0[_S403], SPECTRAL_PRIMARIES_0[_S403 + 1U], SPECTRAL_PRIMARIES_0[_S403 + 2U]);
    float3  _S405 = make_float3 (SPECTRAL_PRIMARIES_0[_S403 + 3U], SPECTRAL_PRIMARIES_0[_S403 + 4U], SPECTRAL_PRIMARIES_0[_S403 + 5U]);
    return dot_0(rgb_0, _S404 + (_S405 - _S404) * make_float3 (_S401 - float(_S402)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S406 = upsample(material_0.albedo, wavelength_1);
    float3  _S407 = make_float3 (_S406);
    (&at_0)->albedo = _S407;
    float _S408 = upsample(material_0.emissive, wavelength_1);
    float3  _S409 = make_float3 (_S408);
    (&at_0)->emissive = _S409;
    float _S410 = upsample(material_0.absorption, wavelength_1);
    float3  _S411 = make_float3 (_S410);
    (&at_0)->absorption = _S411;
    float _S412 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S413 = make_float3 (_S412);
    (&at_0)->specular_tint = _S413;
    float _S414 = upsample(material_0.translucent, wavelength_1);
    float3  _S415 = make_float3 (_S414);
    (&at_0)->translucent = _S415;
    float _S416 = upsample(material_0.sheen, wavelength_1);
    float3  _S417 = make_float3 (_S416);
    (&at_0)->sheen = _S417;
    float _S418 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S419 = make_float3 (_S418);
    (&at_0)->coat_tint = _S419;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S420 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S420)
    {
        BSDFMaterial _S421 = atWavelength(material_1, wavelength_2);
        at_1 = _S421;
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
    bool _S422 = e_1 < 0.0f;
    float _S423 = _slang_select(_S422, -1.0f,0.0f);
    bool _S424 = e_1 > 0.0f;
    float _S425 = _slang_select(_S424, 1.0f,_S423);
    return _S425;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S426;
    (&_S426)->tangent = tangent_0;
    (&_S426)->alphas = alphas_0;
    return _S426;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float3  _S427;
    float _S428 = material_2.roughness;
    float _S429 = _S428 * _S428;
    bool _S430 = (material_2.anisotropy) == 0.0f;
    bool _S431;
    if(_S430)
    {
        _S431 = true;
    }
    else
    {
        _S431 = !(_S429 > 0.0f);
    }
    if(_S431)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S432 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
        bool _S433 = (dot_0(_S432, _S432)) > 0.0f;
        if(_S433)
        {
            float3  _S434 = ((((_S432)) * make_float3(rnorm3df(((_S432)).x, ((_S432)).y, ((_S432)).z))));
            _S427 = _S434;
            break;
        }
        float3  _S435 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S436 = ((((_S435)) * make_float3(rnorm3df(((_S435)).x, ((_S435)).y, ((_S435)).z))));
        _S427 = _S436;
        break;
    }
    float _S437 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S438 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S439 = 1.0f / _S438;
    bool _S440 = (material_2.anisotropy) < 0.0f;
    float _S441 = _slang_select(_S440, _S439,_S438);
    return AnisotropicFrame_x24init_0(_S427 * make_float3 ((F32_cos((_S437)))) + cross_0(n_i_0, _S427) * make_float3 ((F32_sin((_S437)))), make_float2 (_S429 / _S441, _S429 * _S441));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_4, float3  n_4)
{
    return make_float3 (dot_0(w_0, t_4), dot_0(w_0, cross_0(n_4, t_4)), dot_0(w_0, n_4));
}

static __device__ float unshared_0(float x_13)
{
    return x_13;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S442 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S443 = ((((_S442)) * make_float3(rnorm3df(((_S442)).x, ((_S442)).y, ((_S442)).z))));
    float _S444 = _S443.x;
    float _S445 = _S443.y;
    float _S446 = _S444 * _S444 + _S445 * _S445;
    float3  _S447 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S448 = make_float3 (- _S445, _S444, 0.0f);
    float _S449 = (rsqrtf((_S446)));
    float3  _S450 = _S448 * make_float3 (_S449);
    bool _S451 = _S446 > 0.0f;
    float3  _S452 = _slang_select(_S451, _S450,_S447);
    float3  _S453 = cross_0(_S443, _S452);
    float _S454 = (F32_sqrt((U1_0)));
    float _S455 = 6.28318548202514648f * U2_0;
    float _S456 = _S454 * (F32_cos((_S455)));
    float t2_0 = _S454 * (F32_sin((_S455)));
    float _S457 = 0.5f * (1.0f + _S443.z);
    float t2_1 = (1.0f - _S457) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S456 * _S456)))))) + _S457 * t2_0;
    float3  _S458 = make_float3 (_S456) * _S452 + make_float3 (t2_1) * _S453;
    float _S459 = unshared_0(_S456);
    float _S460 = unshared_0(_S456);
    float3  _S461 = _S458 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S459 * _S460 - t2_1 * t2_1))))))) * _S443;
    float3  _S462 = make_float3 (alpha_0 * _S461.x, alpha_0 * _S461.y, (F32_max((0.0f), (_S461.z))));
    float3  _S463 = ((((_S462)) * make_float3(rnorm3df(((_S462)).x, ((_S462)).y, ((_S462)).z))));
    return _S463;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_1, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S464 = drawPair(*random_state_3, first_1);
    bool _S465 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S465)
    {
        float3  a_4 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S466 = (F32_abs((dot_0(n_i_1, a_4)))) > 0.9999847412109375f;
        if(_S466)
        {
            float3  _S467 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S467;
        }
        else
        {
            tangent_1 = a_4;
        }
        float3  _S468 = cross_0(n_i_1, tangent_1);
        float3  _S469 = ((((_S468)) * make_float3(rnorm3df(((_S468)).x, ((_S468)).y, ((_S468)).z))));
        float2  _S470 = make_float2 (alpha_1);
        tangent_1 = _S469;
        alphas_1 = _S470;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S471 = anisotropicLocal(v_1, tangent_1, n_i_1);
    float _S472 = alphas_1.x;
    float _S473 = alphas_1.y;
    float3  _S474 = sampleGGXVNDF(make_float3 (_S472 * _S471.x, _S473 * _S471.y, _S471.z), 1.0f, _S464.x, _S464.y);
    float3  _S475 = make_float3 (_S472 * _S474.x, _S473 * _S474.y, _S474.z);
    float3  _S476 = ((((_S475)) * make_float3(rnorm3df(((_S475)).x, ((_S475)).y, ((_S475)).z))));
    return make_float3 (_S476.x) * tangent_1 + make_float3 (_S476.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S476.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S477;
    (&_S477)->normal = normal_3;
    (&_S477)->alpha = alpha_2;
    (&_S477)->ior = ior_0;
    return _S477;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_3, float3  n_5)
{
    CoatFrame _S478 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S479 = (material_3.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S479)
    {
        float3  _S480 = material_3.coat_normal;
        bool _S481 = (dot_0(_S480, _S480)) > 0.0f;
        float3  n_c_0;
        if(_S481)
        {
            float3  _S482 = material_3.coat_normal;
            float3  _S483 = ((((_S482)) * make_float3(rnorm3df(((_S482)).x, ((_S482)).y, ((_S482)).z))));
            n_c_0 = _S483;
        }
        else
        {
            n_c_0 = n_5;
        }
        float _S484 = sign_0(dot_0(n_c_0, n_5));
        float _S485 = material_3.coat_roughness;
        CoatFrame _S486 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S484), _S485 * _S485, (F32_max((material_3.coat_ior), (1.00999999046325684f))));
        frame_1 = _S486;
    }
    else
    {
        frame_1 = _S478;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_2, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S487 = !((dot_0(coat_frame_0.normal, v_2)) > 0.0f);
    if(_S487)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S488 = sampleHalfVector(v_2, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S488;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S489;
    (&_S489)->h = h_0;
    (&_S489)->coat_h = coat_h_0;
    return _S489;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_6, BSDFMaterial material_4, uint random_state_5)
{
    float3  _S490 = negate_0(in_dir_0);
    float _S491 = sign_0(dot_0(n_6, _S490));
    float3  _S492 = n_6 * make_float3 (_S491);
    uint state_3 = random_state_5;
    float _S493 = material_4.roughness;
    float _S494 = _S493 * _S493;
    AnisotropicFrame _S495 = anisotropicFrame(material_4, _S492);
    float3  _S496 = sampleHalfVector(_S490, _S492, _S494, _S495, &state_3, 0U);
    CoatFrame _S497 = coatFrame(material_4, _S492);
    float3  _S498 = coatHalf(_S490, _S497, random_state_5);
    return Facets_x24init_0(_S496, _S498);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S499;
    (&_S499)->on = on_0;
    (&_S499)->albedo = albedo_0;
    return _S499;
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
    SheenProfile _S500 = SheenProfile_x24init_0(false, 0.0f);
    float _S501 = rgb_to_greyscale(material_5.sheen);
    bool _S502 = _S501 > 0.0f;
    SheenProfile profile_0;
    if(_S502)
    {
        float _S503 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_3)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S504 = (U32_min((uint(_S503)), (22U)));
        float _S505 = (F32_sqrt((0.05000000074505806f)));
        float _S506 = (F32_sqrt((0.00999999977648258f)));
        bool _S507 = (material_5.velvet) > 0.0f;
        float _S508 = _slang_select(_S507, _S506,_S505);
        float _S509 = (clamp_0((F32_sqrt(((F32_max((material_5.sheen_roughness), (0.0f)))))), _S508, 1.0f) - _S508) / (1.0f - _S508) * 23.0f;
        uint _S510 = (U32_min((uint(_S509)), (22U)));
        uint _S511 = _S504 * 24U + _S510;
        float _S512 = _S503 - float(_S504);
        float _S513 = _S509 - float(_S510);
        if(_S507)
        {
            uint _S514 = _S511 + 24U;
            float _S515 = VELVET_ALBEDO_0[_S511] + (VELVET_ALBEDO_0[_S514] - VELVET_ALBEDO_0[_S511]) * _S512;
            uint _S516 = _S511 + 1U;
            float _S517 = VELVET_ALBEDO_0[_S516] + (VELVET_ALBEDO_0[_S514 + 1U] - VELVET_ALBEDO_0[_S516]) * _S512;
            SheenProfile _S518 = SheenProfile_x24init_0(true, _S515 + (_S517 - _S515) * _S513);
            profile_0 = _S518;
        }
        else
        {
            uint _S519 = _S511 + 24U;
            float _S520 = SHEEN_ALBEDO_0[_S511] + (SHEEN_ALBEDO_0[_S519] - SHEEN_ALBEDO_0[_S511]) * _S512;
            uint _S521 = _S511 + 1U;
            float _S522 = SHEEN_ALBEDO_0[_S521] + (SHEEN_ALBEDO_0[_S519 + 1U] - SHEEN_ALBEDO_0[_S521]) * _S512;
            SheenProfile _S523 = SheenProfile_x24init_0(true, (F32_exp((_S520 + (_S522 - _S520) * _S513))));
            profile_0 = _S523;
        }
    }
    else
    {
        profile_0 = _S500;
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
    float3  _S524 = make_float3 (0.0f);
    bool _S525 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S525)
    {
        float _S526 = coat_frame_1.ior * coat_frame_1.ior;
        float _S527 = _S526 * _S526;
        float _S528 = coat_frame_1.ior - 1.0f;
        float _S529 = coat_frame_1.ior + 1.0f;
        float _S530 = _S526 - 1.0f;
        float _S531 = _S526 + 1.0f;
        float _S532 = _S527 - 1.0f;
        float _S533 = _S531 * _S532;
        float _S534 = 0.5f + _S528 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S529 * _S529) + _S526 * _S530 * _S530 / (_S531 * _S531 * _S531) * (F32_log((_S528 / _S529))) - 2.0f * _S526 * coat_frame_1.ior * (_S526 + 2.0f * coat_frame_1.ior - 1.0f) / _S533 + 8.0f * _S527 * (_S527 + 1.0f) / (_S533 * _S532) * (F32_log((coat_frame_1.ior)));
        float _S535 = 1.0f - (1.0f - _S534) / _S526;
        float3  _S536 = make_float3 (1.0f) - material_6.albedo;
        float3  _S537 = clamp_1(material_6.albedo + _S536 / make_float3 (21.0f) - (make_float3 (1.0f) - material_6.specular_tint) * (material_6.albedo + _S536 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S524, make_float3 (1.0f));
        float3  _S538 = mix_0(material_6.albedo, _S537, material_6.metallic);
        float3  _S539 = material_6.coat_tint;
        float3  _S540 = _S539 * _S539 * make_float3 (1.0f - _S535) / (make_float3 (1.0f) - _S538 * make_float3 (_S535));
        series_0 = _S540;
    }
    else
    {
        series_0 = _S524;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S541 = negate_0(in_dir_1);
    float3  _S542 = _S541 + out_dir_0;
    float3  _S543 = ((((_S542)) * make_float3(rnorm3df(((_S542)).x, ((_S542)).y, ((_S542)).z))));
    return _S543;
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
    float _S544 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S545 = eta_i_0 / eta_o_0 * _S544;
    bool _S546 = _S545 < 1.0f;
    float kr_0;
    if(_S546)
    {
        float _S547 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S545 * _S545))))));
        bool _S548 = eta_i_0 == eta_o_0;
        float _S549 = _slang_select(_S548, cos_theta_0,_S547);
        float _S550 = eta_o_0 * cos_theta_0;
        float _S551 = eta_i_0 * _S549;
        float _S552 = (_S550 - _S551) / (_S550 + _S551);
        float _S553 = eta_i_0 * cos_theta_0;
        float _S554 = eta_o_0 * _S549;
        float _S555 = (_S553 - _S554) / (_S553 + _S554);
        float _S556 = (_S552 * _S552 + _S555 * _S555) / 2.0f;
        kr_0 = _S556;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_7, float3  n_7, float eta_0)
{
    float _S557 = dot_0(n_7, i_7);
    float _S558 = 1.0f - eta_0 * eta_0 * (1.0f - _S557 * _S557);
    if(_S558 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S557 + (F32_sqrt((_S558)))) * n_7;
}

static __device__ float3  reflect_0(float3  i_8, float3  n_8)
{
    return i_8 - make_float3 (2.0f * dot_0(n_8, i_8)) * n_8;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S559 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S559 / (_S559 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S559)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S560 = !(alpha_3 > 0.0f);
    if(_S560)
    {
        return 1.0f;
    }
    float _S561 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S561 + (1.0f - _S561) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S562 = (frame_2.alphas.x) > 0.0f;
    if(_S562)
    {
        float3  _S563 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S564 = anisotropicG1(_S563, frame_2.alphas);
        return _S564;
    }
    float _S565 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S565;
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
    HalfTerms_0 _S566;
    (&_S566)->v_dot_h_0 = v_dot_h_1;
    (&_S566)->refracted_1 = refracted_2;
    (&_S566)->F_dielectric_0 = F_dielectric_1;
    (&_S566)->G1_l_0 = G1_l_1;
    return _S566;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S567;
    (&_S567)->coat_0 = coat_1;
    (&_S567)->up_0 = up_1;
    (&_S567)->through_0 = through_1;
    return _S567;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_4, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S568 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S569 = (F32_abs((dot_0(v_4, coat_h_1))));
    float _S570 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S569 * _S569), (0.0f))))));
    float _S571 = (F32_sqrt(((F32_max((1.0f - _S570 * _S570), (0.0f))))));
    float _S572 = _slang_select(behind_0, _S571,_S569);
    float _S573 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S574 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S575 = fresnel(_S572, _S573, _S574);
    float _S576 = smithG1(coat_frame_2.alpha, _S568);
    float _S577 = _S575 * _S576;
    bool _S578 = _S568 > 0.0f;
    float _S579 = _slang_select(_S578, _S577,0.0f);
    return _S579;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S580;
    (&_S580)->v_dot_h = v_dot_h_2;
    (&_S580)->refracted = refracted_3;
    (&_S580)->F = F_0;
    (&_S580)->reflect_weight = reflect_weight_0;
    (&_S580)->diffuse_weight = diffuse_weight_0;
    (&_S580)->refract_weight = refract_weight_0;
    (&_S580)->p_diffuse = p_diffuse_0;
    (&_S580)->p_reflect = p_reflect_0;
    (&_S580)->p_refract = p_refract_0;
    (&_S580)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S580)->p_toon = p_toon_0;
    (&_S580)->sheen = sheen_0;
    (&_S580)->toon = toon_0;
    (&_S580)->coat = coat_2;
    (&_S580)->p_coat = p_coat_0;
    (&_S580)->translucent_share = translucent_share_0;
    return _S580;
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
    float _S581 = rgb_to_greyscale(material_7.translucent);
    float _S582 = rgb_to_greyscale(material_7.albedo);
    float _S583 = _S581 / (_S582 + _S581);
    bool _S584 = _S581 > 0.0f;
    float _S585 = _slang_select(_S584, _S583,0.0f);
    return _S585;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_5, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_8, float eta_i_2, float eta_o_1)
{
    float _S586 = (F32_min(((F32_sqrt((material_8.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S587 = _S586 * _S586;
    float _S588 = (1.0f + _S586) / (1.0f - _S586);
    float3  _S589 = make_float3 (1.0f);
    float3  _S590 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_2;
    if(sheen_profile_0.on)
    {
        float _S591 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S592 = make_float3 (1.0f) - material_8.sheen * make_float3 (_S591);
        float _S593 = rgb_to_greyscale(material_8.sheen);
        float _S594 = _S593 * _S591;
        float3  _S595 = material_8.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S594;
        sheen_1 = _S595;
        scale_2 = _S592;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S590;
        scale_2 = _S589;
    }
    float _S596 = (F32_abs((material_8.toon.x)));
    bool _S597 = _S596 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S597)
    {
        float _S598 = (F32_min((_S596), (1.0f)));
        float3  scale_3 = scale_2 * make_float3 (1.0f - _S598);
        float _S599 = rgb_to_greyscale(material_8.albedo);
        float _S600 = _S598 * _S599;
        float3  _S601 = make_float3 (_S598) * material_8.albedo;
        toon_component_0 = _S600;
        toon_1 = _S601;
        scale_2 = scale_3;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S590;
    }
    bool _S602 = (material_8.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S602)
    {
        float _S603 = frame_3.alphas.x;
        float _S604 = (F32_sqrt(((F32_min((_S603), (frame_3.alphas.y))))));
        bool _S605 = _S603 > 0.0f;
        float _S606 = _slang_select(_S605, _S604,material_8.roughness);
        float _S607 = _S606 * _S606;
        float _S608 = (F32_pow((_S607), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S607) / (1.0f + 1.28094995021820068f * _S607);
        bool _S609 = _S607 > 0.0f;
        float _S610 = _slang_select(_S609, _S608,0.0f);
        float _S611 = clamp_0(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S612 = _S607 * _S606;
        float _S613 = (F32_min((1.00064504146575928f - _S606 * (0.00375499995425344f + _S611 * (-0.04133399948477745f + _S611 * (-0.90938502550125122f + _S611 * 0.35275399684906006f))) - _S607 * (0.27602800726890564f + _S611 * (1.27023398876190186f + _S611 * 0.04740000143647194f)) - _S612 * (0.31452900171279907f - _S611 * 0.34830701351165771f) + _S612 * _S606 * 0.27229699492454529f), (1.0f)));
        float3  _S614 = make_float3 (1.0f) - material_8.albedo;
        float3  _S615 = clamp_1(material_8.albedo + _S614 / make_float3 (21.0f) - (make_float3 (1.0f) - material_8.specular_tint) * (material_8.albedo + _S614 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S590, _S589);
        float3  _S616 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S615 * make_float3 (_S610)), make_float3 (1.0f / (F32_max((_S613), (0.0000152587890625f)))));
        rebounce_0 = _S616;
    }
    else
    {
        rebounce_0 = _S589;
    }
    float _S617 = dot_0(h_1, v_5);
    float _S618 = (F32_abs((_S617)));
    bool _S619 = eta_i_2 > eta_o_1;
    float _S620 = _slang_select(_S619, _S588,1.0f);
    float _S621 = _slang_select(_S619, 1.0f,_S588);
    float _S622 = fresnel(_S618, _S620, _S621);
    float _S623 = eta_i_2 * eta_i_2;
    float _S624 = eta_o_1 * eta_o_1;
    bool _S625 = (_S623 * (1.0f - _S617 * _S617)) >= _S624;
    float3  _S626 = material_8.specular_tint * make_float3 (_S587);
    float3  _S627 = make_float3 (1.0f) - _S626;
    float _S628 = 1.0f - _S587;
    float3  _S629 = _S626 + _S627 * make_float3 (_S622 - _S587) / make_float3 (_S628);
    float3  _S630 = _slang_select(_S625, _S589,_S629);
    bool _S631 = (material_8.transmission) > 0.0f;
    bool _S632;
    if(_S631)
    {
        _S632 = !_S625;
    }
    else
    {
        _S632 = false;
    }
    float3  refracted_4;
    if(_S632)
    {
        float _S633 = eta_i_2 / eta_o_1;
        float3  _S634 = refract_0(in_dir_3, h_1, _S633);
        float3  _S635 = ((((_S634)) * make_float3(rnorm3df(((_S634)).x, ((_S634)).y, ((_S634)).z))));
        refracted_4 = _S635;
    }
    else
    {
        refracted_4 = _S590;
    }
    float _S636 = 1.0f - material_8.metallic;
    float _S637 = (1.0f - material_8.transmission) * _S636;
    bool _S638 = _S637 > 0.0f;
    float G1_l_2;
    if(_S638)
    {
        float _S639 = material_8.roughness;
        float _S640 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S639 * _S639, frame_3);
        G1_l_2 = _S640;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S641 = HalfTerms_x24init_0(_S617, refracted_4, _S630, G1_l_2);
    CoatLayer_0 _S642 = CoatLayer_x24init_0(_S590, _S589, _S589);
    bool _S643 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S643)
    {
        float _S644 = coatFresnel(in_dir_3, v_5, coat_h_2, coat_frame_3, eta_i_2, _S619);
        float _S645 = material_8.coat * _S644;
        float3  _S646 = material_8.coat_tint;
        float3  _S647 = _S646 * _S646;
        float3  _S648 = _slang_select(_S619, _S647,_S589);
        float3  _S649 = make_float3 (_S645) * _S648;
        float _S650 = 1.0f - _S644;
        bool _S651 = !_S619;
        float3  _S652 = _slang_select(_S651, coat_series_0,_S589);
        float3  _S653 = mix_0(_S589, make_float3 (_S650) * _S652, material_8.coat);
        float3  _S654 = mix_0(_S589, make_float3 (_S650) * material_8.coat_tint, material_8.coat);
        CoatLayer_0 _S655 = CoatLayer_x24init_0(_S649, _S653, _S654);
        layer_0 = _S655;
    }
    else
    {
        layer_0 = _S642;
    }
    float3  _S656 = scale_2 * layer_0.coat_0;
    float _S657 = rgb_to_greyscale(_S656);
    float3  F_metal_0;
    if(_S602)
    {
        float _S658 = (F32_min(((F32_abs((_S641.v_dot_h_0)))), (1.0f)));
        float _S659 = 1.0f - _S658;
        float _S660 = _S659 * _S659;
        float3  _S661 = make_float3 (1.0f) - material_8.albedo;
        float3  _S662 = material_8.albedo + _S661 * make_float3 (0.46266436576843262f);
        float3  _S663 = clamp_1(material_8.albedo + _S661 * make_float3 (_S660) * make_float3 (_S660) * make_float3 (_S659) - (make_float3 (1.0f) - material_8.specular_tint) * _S662 * make_float3 (_S658) * make_float3 (_S660) * make_float3 (_S660) * make_float3 (_S660) * make_float3 (17.65138435363769531f), _S590, _S589);
        F_metal_0 = _S663;
    }
    else
    {
        F_metal_0 = _S590;
    }
    float3  _S664 = mix_0(_S641.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
    CoatLayer_0 _S665 = layer_0;
    float3  F_1 = _S664 * scale_2 * layer_0.up_0;
    float _S666 = rgb_to_greyscale(F_1);
    float3  _S667 = make_float3 (_S637) * (make_float3 (1.0f) - _S641.F_dielectric_0 * make_float3 (_S641.G1_l_0)) * scale_2;
    float3  _S668 = _S667 * _S665.up_0;
    float _S669 = material_8.transmission * _S636;
    float3  _S670 = make_float3 (_S669) * (make_float3 (1.0f) - _S641.F_dielectric_0) * scale_2;
    CoatLayer_0 _S671 = layer_0;
    float3  _S672 = _S670 * layer_0.through_0;
    float _S673 = (F32_max((_S666), (0.0f)));
    float _S674 = rgb_to_greyscale(_S668);
    float _S675 = (F32_max((_S674), (0.0f)));
    float _S676 = rgb_to_greyscale(_S672);
    float _S677 = length_0(_S641.refracted_1);
    float _S678 = sign_0(_S677);
    float _S679 = (F32_max((_S676 * _S678), (0.0f)));
    float _S680 = _S673 + _S675 + _S679 + toon_component_0 + _S657;
    float _S681 = (F32_min((sheen_component_0), (1.0f)));
    bool _S682 = sheen_component_0 > 0.0f;
    if(_S682)
    {
        _S632 = !(_S680 > 0.0f);
    }
    else
    {
        _S632 = false;
    }
    float _S683 = _slang_select(_S632, 1.0f,_S681);
    float _S684 = (1.0f - _S683) / (F32_max((_S680), (0.0000152587890625f)));
    float _S685 = _S675 * _S684;
    float _S686 = _S673 * _S684;
    float _S687 = _S679 * _S684;
    Weights _S688 = Weights_x24init_0(_S641.v_dot_h_0, _S641.refracted_1, F_1, 1.0f, _S668, _S672, _S685, _S686, _S687, _S683, toon_component_0 * _S684, sheen_1, toon_1, _S656, _S657 * _S684, 0.0f);
    bool _S689 = any_1(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S689)
    {
        float _S690 = dot_0(ggx_n_0, v_5);
        float _S691 = (F32_abs((_S690)));
        float _S692 = _slang_select(_S619, _S588,1.0f);
        float _S693 = _slang_select(_S619, 1.0f,_S588);
        float _S694 = fresnel(_S691, _S692, _S693);
        bool _S695 = (_S623 * (1.0f - _S690 * _S690)) >= _S624;
        float3  _S696 = _S626 + _S627 * make_float3 (_S694 - _S587) / make_float3 (_S628);
        float3  _S697 = _slang_select(_S695, _S589,_S696);
        if(_S631)
        {
            _S632 = !_S695;
        }
        else
        {
            _S632 = false;
        }
        if(_S632)
        {
            float _S698 = eta_i_2 / eta_o_1;
            float3  _S699 = refract_0(in_dir_3, ggx_n_0, _S698);
            float3  _S700 = ((((_S699)) * make_float3(rnorm3df(((_S699)).x, ((_S699)).y, ((_S699)).z))));
            refracted_4 = _S700;
        }
        else
        {
            refracted_4 = _S590;
        }
        if(_S638)
        {
            float _S701 = material_8.roughness;
            float _S702 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S701 * _S701, frame_3);
            G1_l_2 = _S702;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S703 = HalfTerms_x24init_0(_S690, refracted_4, _S697, G1_l_2);
        float _S704 = rgb_to_greyscale(_S656);
        if(_S602)
        {
            float _S705 = (F32_min(((F32_abs((_S703.v_dot_h_0)))), (1.0f)));
            float _S706 = 1.0f - _S705;
            float _S707 = _S706 * _S706;
            float3  _S708 = make_float3 (1.0f) - material_8.albedo;
            float3  _S709 = material_8.albedo + _S708 * make_float3 (0.46266436576843262f);
            float3  _S710 = clamp_1(material_8.albedo + _S708 * make_float3 (_S707) * make_float3 (_S707) * make_float3 (_S706) - (make_float3 (1.0f) - material_8.specular_tint) * _S709 * make_float3 (_S705) * make_float3 (_S707) * make_float3 (_S707) * make_float3 (_S707) * make_float3 (17.65138435363769531f), _S590, _S589);
            F_metal_0 = _S710;
        }
        else
        {
            F_metal_0 = _S590;
        }
        float3  _S711 = mix_0(_S703.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
        float3  F_2 = _S711 * scale_2 * _S665.up_0;
        float _S712 = rgb_to_greyscale(F_2);
        float3  _S713 = make_float3 (_S637) * (make_float3 (1.0f) - _S703.F_dielectric_0 * make_float3 (_S703.G1_l_0)) * scale_2 * _S665.up_0;
        float3  _S714 = make_float3 (_S669) * (make_float3 (1.0f) - _S703.F_dielectric_0) * scale_2 * _S671.through_0;
        float _S715 = (F32_max((_S712), (0.0f)));
        float _S716 = rgb_to_greyscale(_S713);
        float _S717 = (F32_max((_S716), (0.0f)));
        float _S718 = rgb_to_greyscale(_S714);
        float _S719 = sign_0(length_0(_S703.refracted_1));
        float _S720 = (F32_max((_S718 * _S719), (0.0f)));
        float _S721 = _S715 + _S717 + _S720 + toon_component_0 + _S704;
        if(_S682)
        {
            _S632 = !(_S721 > 0.0f);
        }
        else
        {
            _S632 = false;
        }
        float _S722 = _slang_select(_S632, 1.0f,_S681);
        float _S723 = (1.0f - _S722) / (F32_max((_S721), (0.0000152587890625f)));
        float _S724 = _S717 * _S723;
        float _S725 = _S715 * _S723;
        float _S726 = _S720 * _S723;
        Weights _S727 = Weights_x24init_0(_S703.v_dot_h_0, _S703.refracted_1, F_2, 1.0f, _S713, _S714, _S724, _S725, _S726, _S722, toon_component_0 * _S723, sheen_1, toon_1, _S656, _S704 * _S723, 0.0f);
        leaving_0 = _S727;
    }
    else
    {
        leaving_0 = _S688;
    }
    bool _S728 = any_1(coat_n_0 != coat_h_2);
    if(_S728)
    {
        _S632 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S632 = false;
    }
    Weights coated_0;
    if(_S632)
    {
        bool _S729 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S729)
        {
            float _S730 = coatFresnel(in_dir_3, v_5, coat_n_0, coat_frame_3, eta_i_2, _S619);
            float _S731 = material_8.coat * _S730;
            float3  _S732 = material_8.coat_tint;
            float3  _S733 = _S732 * _S732;
            float3  _S734 = _slang_select(_S619, _S733,_S589);
            float3  _S735 = make_float3 (_S731) * _S734;
            float _S736 = 1.0f - _S730;
            bool _S737 = !_S619;
            float3  _S738 = _slang_select(_S737, coat_series_0,_S589);
            float3  _S739 = mix_0(_S589, make_float3 (_S736) * _S738, material_8.coat);
            float3  _S740 = mix_0(_S589, make_float3 (_S736) * material_8.coat_tint, material_8.coat);
            CoatLayer_0 _S741 = CoatLayer_x24init_0(_S735, _S739, _S740);
            layer_0 = _S741;
        }
        else
        {
            layer_0 = _S642;
        }
        float3  _S742 = scale_2 * layer_0.coat_0;
        float _S743 = rgb_to_greyscale(_S742);
        if(_S602)
        {
            float _S744 = (F32_min(((F32_abs((_S641.v_dot_h_0)))), (1.0f)));
            float _S745 = 1.0f - _S744;
            float _S746 = _S745 * _S745;
            float3  _S747 = make_float3 (1.0f) - material_8.albedo;
            float3  _S748 = material_8.albedo + _S747 * make_float3 (0.46266436576843262f);
            float3  _S749 = clamp_1(material_8.albedo + _S747 * make_float3 (_S746) * make_float3 (_S746) * make_float3 (_S745) - (make_float3 (1.0f) - material_8.specular_tint) * _S748 * make_float3 (_S744) * make_float3 (_S746) * make_float3 (_S746) * make_float3 (_S746) * make_float3 (17.65138435363769531f), _S590, _S589);
            F_metal_0 = _S749;
        }
        else
        {
            F_metal_0 = _S590;
        }
        float3  _S750 = mix_0(_S641.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
        CoatLayer_0 _S751 = layer_0;
        float3  F_3 = _S750 * scale_2 * layer_0.up_0;
        float _S752 = rgb_to_greyscale(F_3);
        float3  _S753 = _S667 * _S751.up_0;
        float3  _S754 = _S670 * layer_0.through_0;
        float _S755 = (F32_max((_S752), (0.0f)));
        float _S756 = rgb_to_greyscale(_S753);
        float _S757 = (F32_max((_S756), (0.0f)));
        float _S758 = rgb_to_greyscale(_S754);
        float _S759 = sign_0(_S677);
        float _S760 = (F32_max((_S758 * _S759), (0.0f)));
        float _S761 = _S755 + _S757 + _S760 + toon_component_0 + _S743;
        if(_S682)
        {
            _S632 = !(_S761 > 0.0f);
        }
        else
        {
            _S632 = false;
        }
        float _S762 = _slang_select(_S632, 1.0f,_S681);
        float _S763 = (1.0f - _S762) / (F32_max((_S761), (0.0000152587890625f)));
        float _S764 = _S757 * _S763;
        float _S765 = _S755 * _S763;
        float _S766 = _S760 * _S763;
        Weights _S767 = Weights_x24init_0(_S641.v_dot_h_0, _S641.refracted_1, F_3, 1.0f, _S753, _S754, _S764, _S765, _S766, _S762, toon_component_0 * _S763, sheen_1, toon_1, _S742, _S743 * _S763, 0.0f);
        coated_0 = _S767;
    }
    else
    {
        coated_0 = _S688;
    }
    float _S768 = translucentShare(material_8);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S688.diffuse_weight, leaving_0.refract_weight, _S688.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S688.p_sheen_velvet, _S688.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S768);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_9, Weights w_2)
{
    float _S769 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S770 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S771 = 1.0f - w_2.translucent_share;
    bool _S772 = n_i_dot_l_0 < 0.0f;
    float _S773 = _slang_select(_S772, w_2.translucent_share,_S771);
    float _S774 = _S770 * _S773;
    bool _S775 = (w_2.translucent_share) > 0.0f;
    float _S776 = _slang_select(_S775, _S774,_S769);
    bool _S777 = n_i_dot_v_0 > 0.0f;
    float _S778 = _slang_select(_S777, _S776,0.0f);
    return _S778;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_10, Weights w_3)
{
    bool _S779 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S780 = _slang_select(_S779, material_10.translucent,material_10.albedo);
    float _S781 = 1.0f - w_3.translucent_share;
    float _S782 = _slang_select(_S779, w_3.translucent_share,_S781);
    float3  _S783 = _S780 / make_float3 (_S782);
    bool _S784 = (w_3.translucent_share) > 0.0f;
    float3  _S785 = _slang_select(_S784, _S783,material_10.albedo);
    return w_3.diffuse_weight * _S785 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S786 = alphas_3.x;
    float _S787 = h_2.x / _S786;
    float _S788 = alphas_3.y;
    float _S789 = h_2.y / _S788;
    float _S790 = h_2.z;
    float _S791 = _S787 * _S787 + _S789 * _S789 + _S790 * _S790;
    return 1.0f / (F32_max((3.14159274101257324f * _S786 * _S788 * _S791 * _S791), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S792 = alpha_5 * alpha_5;
    float _S793 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S792 * n_dot_h_0 * n_dot_h_0;
    return _S792 / (F32_max((3.14159274101257324f * _S793 * _S793), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S794 = dot_0(n_i_6, h_3);
    bool _S795 = (frame_4.alphas.x) > 0.0f;
    bool _S796;
    if(_S795)
    {
        float3  _S797 = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        float _S798 = anisotropicG1(_S797, frame_4.alphas);
        float3  _S799 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S800 = anisotropicD(_S799, frame_4.alphas);
        float _S801 = _S798 * _S800;
        float _S802 = _S801 * v_dot_h_3 / n_i_dot_v_1;
        bool _S803 = v_dot_h_3 > 0.0f;
        if(_S803)
        {
            _S796 = _S794 > 0.0f;
        }
        else
        {
            _S796 = false;
        }
        if(_S796)
        {
            _S796 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S796 = false;
        }
        float _S804 = _slang_select(_S796, _S802,0.0f);
        return _S804;
    }
    float _S805 = smithG1(alpha_6, n_i_dot_v_1);
    float _S806 = _S805 * v_dot_h_3;
    float _S807 = trowbridgeReitz(alpha_6, _S794);
    float _S808 = _S806 * _S807 / n_i_dot_v_1;
    bool _S809 = alpha_6 > 0.0f;
    if(_S809)
    {
        _S796 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S796 = false;
    }
    if(_S796)
    {
        _S796 = _S794 > 0.0f;
    }
    else
    {
        _S796 = false;
    }
    if(_S796)
    {
        _S796 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S796 = false;
    }
    float _S810 = _slang_select(_S796, _S808,0.0f);
    return _S810;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S811 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S812 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S811 * _S811);
    bool _S813 = eta_i_3 != eta_o_2;
    bool _S814;
    if(_S813)
    {
        _S814 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S814 = false;
    }
    float _S815 = _slang_select(_S814, _S812,0.0f);
    return _S815;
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
    bool _S816 = (material_11.ior) == 1.0f;
    float _S817 = _slang_select(_S816, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S817) * sqrt_0(material_11.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S818 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S819 = pdf_h_1 > 0.0f;
    float _S820 = _slang_select(_S819, _S818,0.0f);
    return _S820;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S821 = make_float3 (0.0f);
    float3  _S822 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S823 = (w_7.p_reflect) > 0.0f;
    float3  _S824 = _slang_select(_S823, _S822,_S821);
    return _S824;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S825 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S826 = n_i_dot_l_1 > 0.0f;
    bool _S827;
    if(_S826)
    {
        _S827 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S827 = false;
    }
    float _S828 = _slang_select(_S827, _S825,0.0f);
    return _S828;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  h_4, float3  n_i_7, BSDFMaterial material_12, Weights w_9)
{
    float _S829 = dot_0(n_i_7, h_4);
    float _S830 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S831 = (F32_max((dot_0(n_i_7, v_7)), (0.0f)));
    bool _S832 = (material_12.velvet) > 0.0f;
    float f_1;
    if(_S832)
    {
        float _S833 = (F32_max((material_12.sheen_roughness), (0.00999999977648258f)));
        float _S834 = _S833 * _S833;
        float _S835 = (F32_max((1.0f - _S829 * _S829), (0.0000152587890625f)));
        float _S836 = (F32_exp((- _S829 * _S829 / (_S835 * _S834)))) / (3.14159274101257324f * _S834 * _S835 * _S835) * (F32_min((1.0f), (2.0f * _S829 * (F32_min((_S830), (_S831))) / (F32_max(((F32_abs((dot_0(h_4, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S830 * _S831), (0.0000152587890625f)));
        f_1 = _S836;
    }
    else
    {
        float _S837 = 1.0f / (F32_max((material_12.sheen_roughness), (0.05000000074505806f)));
        float _S838 = (2.0f + _S837) * (F32_pow(((F32_max((1.0f - _S829 * _S829), (0.0f)))), (0.5f * _S837))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S830 + _S831 - _S830 * _S831)), (0.0000152587890625f)));
        f_1 = _S838;
    }
    return w_9.sheen * make_float3 (f_1 * _S830 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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

__device__ __forceinline__ float toonP(float t_5, float a_5, float s_0)
{
    float _S839 = (F32_max((1.0f - (t_5 - a_5) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S840 = t_5 < a_5;
    float _S841 = _slang_select(_S840, 1.0f,_S839);
    return _S841;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_6, float s_1, bool glossy_0)
{
    float _S842 = (F32_min((t_6), (a_6)));
    float _S843 = (F32_sin((_S842)));
    float _S844 = _S843 * _S843 / 2.0f;
    float _S845 = 1.0f - (F32_cos((_S842)));
    float _S846 = _slang_select(glossy_0, _S845,_S844);
    bool _S847 = t_6 > a_6;
    bool _S848;
    if(_S847)
    {
        _S848 = s_1 > 0.0f;
    }
    else
    {
        _S848 = false;
    }
    float integral_0;
    if(_S848)
    {
        if(glossy_0)
        {
            float _S849 = (F32_cos((a_6)));
            float _S850 = (F32_cos((t_6)));
            float integral_1 = _S846 + ((1.0f + a_6 / s_1) * (_S849 - _S850) - ((F32_sin((t_6))) - t_6 * _S850 - ((F32_sin((a_6))) - a_6 * _S849)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S851 = 2.0f * a_6;
            float _S852 = (F32_cos((_S851)));
            float _S853 = 2.0f * t_6;
            float _S854 = (F32_cos((_S853)));
            float integral_2 = _S846 + ((1.0f + a_6 / s_1) * (_S852 - _S854) / 4.0f - ((F32_sin((_S853))) / 8.0f - t_6 * _S854 / 4.0f - ((F32_sin((_S851))) / 8.0f - a_6 * _S852 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S846;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_7, float s_2, float b_2, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S855;
    (&_S855)->glossy = glossy_1;
    (&_S855)->a = a_7;
    (&_S855)->s = s_2;
    (&_S855)->b = b_2;
    (&_S855)->norm = norm_0;
    (&_S855)->view = view_0;
    (&_S855)->axis = axis_0;
    return _S855;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_8, BSDFMaterial material_13)
{
    float _S856 = material_13.toon.x;
    bool _S857 = _S856 < 0.0f;
    float _S858 = clamp_0(material_13.toon.y / _S856, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S859 = clamp_0(material_13.toon.z / _S856, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S860 = (F32_min((_S858 + _S859), (1.57079637050628662f)));
    float _S861 = dot_0(n_i_8, v_8);
    float _S862 = toonP((F32_acos(((F32_min((_S861), (1.0f)))))), _S858, _S859);
    float3  axis_1;
    if(_S857)
    {
        float3  _S863 = make_float3 (2.0f * _S861) * n_i_8 - v_8;
        float3  _S864 = ((((_S863)) * make_float3(rnorm3df(((_S863)).x, ((_S863)).y, ((_S863)).z))));
        axis_1 = _S864;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S865 = toonIntegral(_S860, _S858, _S859, _S857);
    return ToonProfile_x24init_0(_S857, _S858, _S859, _S860, 6.28318548202514648f * _S865, _S862, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S866 = dot_0(n_i_9, l_3);
    float _S867 = dot_0(l_3, profile_1.axis);
    float _S868 = _slang_select(profile_1.glossy, _S867,_S866);
    float _S869 = (F32_acos((clamp_0(_S868, -1.0f, 1.0f))));
    float _S870 = toonP(_S869, profile_1.a, profile_1.s);
    float _S871 = w_10.p_toon * _S870;
    float _S872 = _slang_select(profile_1.glossy, 1.0f,_S866);
    float _S873 = _S871 * _S872 / profile_1.norm;
    bool _S874;
    if(profile_1.glossy)
    {
        _S874 = true;
    }
    else
    {
        _S874 = _S866 > 0.0f;
    }
    float _S875 = _slang_select(_S874, _S873,0.0f);
    return _S875;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S876 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S877 = _slang_select(profile_2.glossy, _S876,profile_2.view);
    return w_11.toon * make_float3 (_S877) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_9, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S878 = !((coat_frame_4.alpha) > 0.0f);
    if(_S878)
    {
        return 0.0f;
    }
    float _S879 = dot_0(coat_frame_4.normal, v_9);
    float _S880 = smithG1(coat_frame_4.alpha, _S879);
    float _S881 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S880 * _S881 / (4.0f * _S879));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_9, BSDFMaterial material_14, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S882 = negate_0(in_dir_4);
    float _S883 = dot_0(n_9, _S882);
    float _S884 = sign_0(_S883);
    float3  _S885 = n_9 * make_float3 (_S884);
    float _S886 = dot_0(_S885, out_dir_1);
    float _S887 = material_14.roughness;
    float _S888 = _S887 * _S887;
    AnisotropicFrame _S889 = anisotropicFrame(material_14, _S885);
    SheenProfile _S890 = sheenProfile(_S882, _S885, material_14);
    CoatFrame _S891 = coatFrame(material_14, _S885);
    float3  _S892 = coatSeries(_S891, material_14);
    float _S893 = rgb_to_greyscale(material_14.translucent);
    bool _S894 = _S893 > 0.0f;
    bool _S895 = (dot_0(n_9, out_dir_1) * _S883) < 0.0f;
    bool _S896 = (F32_abs((material_14.toon.x))) > 0.0f;
    float3  _S897 = facets_0.coat_h;
    bool _S898 = (dot_0(_S897, _S897)) > 0.0f;
    bool _S899;
    if(_S894)
    {
        _S899 = _S895;
    }
    else
    {
        _S899 = false;
    }
    bool _S900 = _S899 == refracted_5;
    bool _S901 = !refracted_5;
    if(_S901)
    {
        _S899 = _S896;
    }
    else
    {
        _S899 = false;
    }
    bool _S902;
    if(_S901)
    {
        _S902 = _S898;
    }
    else
    {
        _S902 = false;
    }
    float3  _S903 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S904 = negate_0(make_float3 (eta_i_4) * _S882 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S905 = ((((_S904)) * make_float3(rnorm3df(((_S904)).x, ((_S904)).y, ((_S904)).z))));
        float _S906 = sign_0(dot_0(_S905, _S885));
        float3  _S907 = _S905 * make_float3 (_S906);
        ggx_n_1 = _S907;
    }
    else
    {
        float3  _S908 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S908;
    }
    float3  _S909 = _slang_select(_S902, ggx_n_1,_S903);
    Weights _S910 = lobeWeights(in_dir_4, _S882, _S885, facets_0.h, facets_0.coat_h, ggx_n_1, _S909, _S889, _S890, _S891, _S892, material_14, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S911 = { { _S903, _S903, _S903, _S903, _S903, _S903 } };
    (*throughputs_0)[int(0)] = _S903;
    (*throughputs_0)[int(1)] = _S903;
    (*throughputs_0)[int(2)] = _S903;
    (*throughputs_0)[int(3)] = _S903;
    (*throughputs_0)[int(4)] = _S903;
    (*throughputs_0)[int(5)] = _S903;
    FixedArray<float, 6>  _S912 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S913;
    if(_S900)
    {
        _S913 = (_S910.p_diffuse) > 0.0f;
    }
    else
    {
        _S913 = false;
    }
    if(_S913)
    {
        float _S914 = diffusePDF(_S886, (F32_abs((_S883))), material_14, _S910);
        (*pdfs_0)[int(0)] = _S914;
        float3  _S915 = diffuseBSDF(out_dir_1, _S885, material_14, _S910);
        (*throughputs_0)[int(0)] = _S915;
    }
    float _S916 = _slang_select(refracted_5, _S910.p_refract,_S910.p_reflect);
    bool _S917 = _S916 > 0.0f;
    if(_S917)
    {
        float _S918 = vndfPDF(_S882, ggx_n_1, _S885, (F32_abs((_S883))), _S888, _S889, _S910.v_dot_h);
        if(refracted_5)
        {
            float _S919 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S918, _S910, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S919;
            float _S920 = maskingG1(out_dir_1, _S885, -1.0f, _S888, _S889);
            float3  _S921 = refractBSDF(_S920, material_14, _S910);
            (*throughputs_0)[int(1)] = _S921;
        }
        else
        {
            float _S922 = reflectPDF(_S918, _S910);
            (*pdfs_0)[int(2)] = _S922;
            float _S923 = maskingG1(out_dir_1, _S885, 1.0f, _S888, _S889);
            float3  _S924 = reflectBSDF(_S923, _S910);
            (*throughputs_0)[int(2)] = _S924;
        }
    }
    if(_S901)
    {
        _S913 = (_S910.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S913 = false;
    }
    if(_S913)
    {
        float _S925 = sheenVelvetPDF(_S886, (F32_abs((_S883))), _S910);
        (*pdfs_0)[int(3)] = _S925;
        float3  _S926 = sheenVelvetBSDF(out_dir_1, _S882, ggx_n_1, _S885, material_14, _S910);
        (*throughputs_0)[int(3)] = _S926;
    }
    if(_S899)
    {
        _S899 = (_S910.p_toon) > 0.0f;
    }
    else
    {
        _S899 = false;
    }
    if(_S899)
    {
        ToonProfile _S927 = toonProfile(_S882, _S885, material_14);
        float _S928 = toonPDF(out_dir_1, _S885, _S927, _S910);
        (*pdfs_0)[int(4)] = _S928;
        float3  _S929 = toonBSDF(out_dir_1, _S885, _S927, _S910);
        (*throughputs_0)[int(4)] = _S929;
    }
    if(_S902)
    {
        _S899 = (_S910.p_coat) > 0.0f;
    }
    else
    {
        _S899 = false;
    }
    if(_S899)
    {
        float _S930 = coatPDF(_S882, _S909, _S891, _S910);
        (*pdfs_0)[int(5)] = _S930;
        float3  _S931 = coatBSDF(_S910);
        (*throughputs_0)[int(5)] = _S931;
    }
    return;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S932 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S932;
    uint i_11 = 0U;
    float3  color_1 = _S932;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S933 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S933)
        {
            bool _S934 = (fcptWorldReadsPath());
            bool _S935;
            if(_S934)
            {
                _S935 = true;
            }
            else
            {
                _S935 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S935)
            {
                bool _S936 = i_11 == 5U;
                uint _S937 = _slang_select(_S936, 5U,i_11);
                bool _S938 = i_11 == 4U;
                uint _S939 = _slang_select(_S938, 6U,_S937);
                bool _S940 = i_11 == 3U;
                uint _S941 = _slang_select(_S940, 4U,_S939);
                float3  _S942 = (fcptEnvMapSample((dir_7), (depth_1), (_S941)));
                world_2 = _S942;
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

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_3, float3  geometry_n_1, uint offset_1, uint count_2, float wavelength_3, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, uint depth_2)
{
    float3  _S943;
    uint i_13;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S944 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S945 = make_float3 (0.0f);
        _S943 = _S945;
        FixedArray<float3 , 6>  _S946 = { { _S945, _S945, _S945, _S945, _S945, _S945 } };
        terms_1[int(0)] = _S945;
        terms_1[int(1)] = _S945;
        terms_1[int(2)] = _S945;
        terms_1[int(3)] = _S945;
        terms_1[int(4)] = _S945;
        terms_1[int(5)] = _S945;
        FixedArray<float, 6>  _S947 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S948 = (fkClosureWeight((offset_1), (k_3)));
            float total_1 = total_0 + _S948;
            uint k_4 = k_3 + 1U;
            k_3 = k_4;
            total_0 = total_1;
        }
        bool _S949 = !(total_0 > 0.0f);
        if(_S949)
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
            BSDFMaterial _S950 = (fkClosureMaterial((offset_1), (k_3)));
            BSDFMaterial _S951 = pathMaterial(_S950, wavelength_3);
            Facets _S952 = drawFacets(in_dir_5, smooth_n_3, _S951, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_3, _S951, eta_i_5, eta_o_4, _S944, _S952, &throughputs_1, &lp_0);
            float _S953 = (fkClosureWeight((offset_1), (k_3)));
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
                bool _S954 = (lp_0[i_13]) > 0.0f;
                if(_S954)
                {
                    float3  _S955 = terms_1[i_13] + make_float3 (_S953) * throughputs_1[i_13] * make_float3 (lp_0[i_13]);
                    terms_1[i_13] = _S955;
                    float _S956 = _S953 / total_0 * lp_0[i_13];
                    float _S957 = pdfs_2[i_13] + _S956;
                    pdfs_2[i_13] = _S957;
                    float density_2 = density_0 + _S956;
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
    float3  f_2 = _S943;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S958 = (pdfs_2[i_13]) > 0.0f;
        if(_S958)
        {
            float3  _S959 = terms_1[i_13] / make_float3 (density_0 + pdf_1);
            terms_1[i_13] = _S959;
            float3  f_3 = f_2 + terms_1[i_13];
            f_2 = f_3;
        }
        uint i_15 = i_13 + 1U;
        i_13 = i_15;
    }
    bool _S960 = (fcptWorldReadsPath());
    bool _S961;
    if(_S960)
    {
        _S961 = !all_1(f_2 == _S943);
    }
    else
    {
        _S961 = false;
    }
    if(_S961)
    {
        FixedArray<float3 , 6>  _S962 = terms_1;
        FixedArray<float, 6>  _S963 = pdfs_2;
        float3  _S964 = skyColor_0(dir_8, &_S962, &_S963, depth_2);
        return _S964;
    }
    return f_2;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_15, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S965 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_15, eta_1.x, eta_1.y, _S965, *facets_1, terms_2, pdfs_3);
    float3  _S966 = make_float3 (0.0f);
    uint i_16 = 0U;
    float3  f_4 = _S966;
    for(;;)
    {
        if(i_16 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S967 = ((*pdfs_3)[i_16]) > 0.0f;
        if(_S967)
        {
            float3  _S968 = (*terms_2)[i_16] * make_float3 ((*pdfs_3)[i_16]) / make_float3 ((*pdfs_3)[i_16] + pdf_2);
            (*terms_2)[i_16] = _S968;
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
    uint2  _S969 = (fcptEnvironmentCdfSize());
    uint2  _S970 = make_uint2 (1U, 0U);
    uint2  _S971 = _S969 - _S970;
    float2  _S972 = drawPair(init_random_state_0, 6U);
    float2  _S973 = drawPair(init_random_state_0, 7U);
    uint _S974 = _S971.x;
    uint _S975 = searchCDF_0(make_uint2 (_S974, 0U), make_uint2 (0U, 1U), _S971.y, _S972.x);
    uint _S976 = searchCDF_0(make_uint2 (0U, _S975), _S970, _S974, _S972.y);
    float2  _S977 = make_float2 ((float)_S971.x, (float)_S971.y);
    float2  _S978 = (make_float2 (float(_S976), float(_S975)) + _S973) / _S977 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S979 = _S978.y;
    float _S980 = (F32_sin((_S979)));
    float _S981 = _S978.x;
    float3  _S982 = skyFrame_0(make_float3 (_S980 * (F32_cos((_S981))), (F32_cos((_S979))), _S980 * (F32_sin((_S981)))));
    float _S983 = environmentPdf_0(_S982);
    bool _S984 = !(_S983 > 0.0f);
    if(_S984)
    {
        float3  _S985 = make_float3 (0.0f);
        return SkySample_x24init_0(_S982, _S985, _S985, init_random_state_0);
    }
    uint _S986 = surface_2->closure_count;
    bool _S987 = (surface_2->closure_count) >= 2U;
    float3  seen_1;
    if(_S987)
    {
        float3  _S988 = closuresSky_0(ray_0->unit_direction, _S982, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S986, wavelength_4, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S983, context_2->depth + 1U);
        seen_1 = _S988;
    }
    else
    {
        BSDFMaterial _S989 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S990 = _S989;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S991 = skyLobes_0(ray_0->unit_direction, _S982, surface_2, &_S990, eta_2, is_inside_4, facets_2, _S983, &terms_3, &pdfs_4);
        bool _S992 = (fcptWorldReadsPath());
        bool _S993;
        if(_S992)
        {
            _S993 = !all_1(_S991 == make_float3 (0.0f));
        }
        else
        {
            _S993 = false;
        }
        if(_S993)
        {
            uint _S994 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S995 = terms_3;
            FixedArray<float, 6>  _S996 = pdfs_4;
            float3  _S997 = skyColor_0(_S982, &_S995, &_S996, _S994);
            seen_1 = _S997;
        }
        else
        {
            seen_1 = _S991;
        }
    }
    float3  _S998 = make_float3 (0.0f);
    bool _S999 = all_1(seen_1 == _S998);
    if(_S999)
    {
        return SkySample_x24init_0(_S982, _S998, _S998, init_random_state_0);
    }
    float3  _S1000 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S982, context_2, init_random_state_0);
    return SkySample_x24init_0(_S982, _S1000, seen_1 * _S1000, init_random_state_0);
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
    SampleBSDF _S1001 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S1002 = _S1001.throughput * make_float3 (_S1001.pdf);
    float _S1003 = light_1->density;
    float _S1004 = 1.0f + _S1001.pdf * _S1001.pdf / (light_1->density * light_1->density);
    bool _S1005;
    if(competing_0)
    {
        _S1005 = _S1003 > 0.0f;
    }
    else
    {
        _S1005 = false;
    }
    float _S1006 = _slang_select(_S1005, _S1004,1.0f);
    return _S1002 / make_float3 (_S1006) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S1007 = noiseTexel_0(address_2, variable_2);
    bool _S1008 = (variable_2 & 2147483648U) != 0U;
    bool _S1009 = _S1007 == 4294967295U;
    if(_S1009)
    {
        uint _S1010 = stream(address_2, variable_2 & 2147483647U);
        Random _S1011 = pcg(_S1010);
        if(_S1008)
        {
            Random _S1012 = pcg(_S1011.state);
            return Random_x24init_0(address_2, _S1012.value);
        }
        return Random_x24init_0(address_2, _S1011.value);
    }
    uint _S1013 = _slang_select(_S1008, 16U,0U);
    float _S1014 = noiseValue_0(_S1007 >> _S1013);
    return Random_x24init_0(address_2, _S1014);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S1015;
    (&_S1015)->dir = dir_10;
    (&_S1015)->radiance = radiance_1;
    (&_S1015)->density = density_3;
    (&_S1015)->random_state = random_state_7;
    return _S1015;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_15, float3  normal_4, float * pick_0, float * probability_5)
{
    float _S1016 = importance(first_2, p_15, normal_4);
    float _S1017 = importance(second_1, p_15, normal_4);
    float2  _S1018 = make_float2 (_S1016, _S1017);
    bool _S1019 = _S1016 == 0.0f;
    bool _S1020;
    if(_S1019)
    {
        _S1020 = _S1017 == 0.0f;
    }
    else
    {
        _S1020 = false;
    }
    if(_S1020)
    {
        return 2U;
    }
    float _S1021 = _S1016 + _S1017;
    bool _S1022 = _S1017 > 0.0f;
    if(_S1022)
    {
        _S1020 = (*pick_0 * _S1021) >= _S1016;
    }
    else
    {
        _S1020 = false;
    }
    uint _S1023 = uint(_S1020);
    float _S1024 = (F32_min(((*pick_0 * _S1021 - float(_S1023) * _S1016) / _slang_vector_get_element(_S1018, _S1023)), (0.99999994039535522f)));
    *pick_0 = _S1024;
    float _S1025 = *probability_5 * (_slang_vector_get_element(_S1018, _S1023) / _S1021);
    *probability_5 = _S1025;
    return _S1023;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_16, float u1_0, float u2_0)
{
    float3  _S1026 = center_1 - p_16;
    float _S1027 = radius_1 * radius_1 / dot_0(_S1026, _S1026);
    float _S1028 = u1_0 * _S1027 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S1027), (0.0f)))))));
    float _S1029 = 2.0f * u1_0;
    bool _S1030 = _S1027 >= 1.0f;
    float _S1031 = _slang_select(_S1030, _S1029,_S1028);
    float _S1032 = (F32_sqrt(((F32_max((_S1031 * (2.0f - _S1031)), (0.0f))))));
    float _S1033 = 6.28318548202514648f * u2_0;
    float3  _S1034 = make_float3 (_S1032 * (F32_cos((_S1033))), 1.0f - _S1031, _S1032 * (F32_sin((_S1033))));
    float3  _S1035 = ((((_S1026)) * make_float3(rnorm3df(((_S1026)).x, ((_S1026)).y, ((_S1026)).z))));
    float3  _S1036 = tangentToWorld(_S1034, _S1035);
    return _S1036;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S1037 = center_2 - ray_1->origin;
    float3  _S1038 = ray_1->unit_direction;
    float _S1039 = dot_0(_S1037, ray_1->unit_direction);
    float3  _S1040 = _S1037 - make_float3 (_S1039) * _S1038;
    float _S1041 = dot_0(_S1040, _S1040);
    float _S1042 = radius_3 * radius_3;
    bool _S1043 = _S1041 > _S1042;
    if(_S1043)
    {
        return 4.294967296e+09f;
    }
    float _S1044 = (F32_sqrt((_S1042 - _S1041)));
    float _S1045 = _S1039 - _S1044;
    float _S1046 = _S1039 + _S1044;
    bool _S1047 = _S1045 > 0.0000152587890625f;
    bool _S1048;
    if(_S1047)
    {
        _S1048 = _S1045 < max_len_0;
    }
    else
    {
        _S1048 = false;
    }
    if(_S1048)
    {
        return _S1045;
    }
    bool _S1049 = _S1046 > 0.0000152587890625f;
    if(_S1049)
    {
        _S1048 = _S1046 < max_len_0;
    }
    else
    {
        _S1048 = false;
    }
    if(_S1048)
    {
        return _S1046;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_2, Matrix<float, 3, 3>  right_1)
{
    float3  result_9;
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
            float sum_1 = sum_0 + _slang_vector_get_element(left_2, i_18) * _slang_vector_get_element(right_1.rows[i_18], j_2);
            i_18 = i_18 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_9, j_2) = sum_0;
        j_2 = j_2 + int(1);
    }
    return result_9;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_10)
{
    float _S1050 = sign_0(dot_0(- dir_11, n_10));
    float3  _S1051 = emissive_0 * make_float3 ((F32_max((_S1050), (0.0f))));
    bool _S1052 = ((true));
    float3  _S1053 = _slang_select(_S1052, emissive_0,_S1051);
    return _S1053;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_5, float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S1054 = draw(init_random_state_1, 4U);
    float3  _S1055 = make_float3 (0.0f);
    TreeSample _S1056 = TreeSample_x24init_0(_S1055, _S1055, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S1056;
    float3  _S1057 = _slang_select(sided_0, _S1055,smooth_n_4);
    float3  _S1058 = origin_5 + make_float3 (geometry_offset_1) * smooth_n_4;
    float pick_1 = _S1054.value;
    float probability_6 = 1.0f;
    uint n_11 = 0U;
    for(;;)
    {
        uint4  _S1059 = (fcptLightNode((n_11)));
        if((_S1059.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S1060 = (fcptLightSecond((n_11)));
        uint _S1061 = n_11 + 1U;
        LightNode _S1062 = (fcptLightBounds((_S1061)));
        LightNode _S1063 = (fcptLightBounds((_S1060)));
        uint _S1064 = pickChild(_S1062, _S1063, origin_5, _S1057, &pick_1, &probability_6);
        bool _S1065 = _S1064 > 1U;
        if(_S1065)
        {
            return sample_0;
        }
        bool _S1066 = _S1064 == 1U;
        uint _S1067 = _slang_select(_S1066, _S1060,_S1061);
        n_11 = _S1067;
    }
    bool _S1068 = n_11 == 0U;
    bool _S1069;
    if(_S1068)
    {
        LightNode _S1070 = (fcptLightBounds((0U)));
        float _S1071 = importance(_S1070, origin_5, _S1057);
        _S1069 = !(_S1071 > 0.0f);
    }
    else
    {
        _S1069 = false;
    }
    if(_S1069)
    {
        return sample_0;
    }
    uint4  _S1072 = (fcptLightNode((n_11)));
    bool _S1073 = (fcptLampsUsed());
    if(_S1073)
    {
        _S1069 = (_S1072.x) == 2U;
    }
    else
    {
        _S1069 = false;
    }
    uint _S1074 = _S1072.w;
    bool _S1075 = (fcptLampsUsed());
    uint _S1076 = _slang_select(_S1075, _S1074,0U);
    float2  _S1077 = make_float2 (0.0f);
    FKHit _S1078 = Hit_x24init_0(_S1077, 4294967295U, 0U, 0U, 0.0f);
    bool _S1079;
    if(_S1069)
    {
        _S1079 = _S1076 == 0U;
    }
    else
    {
        _S1079 = false;
    }
    float3  start_5;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S1079)
    {
        uint _S1080 = _S1072.y;
        FKLight _S1081 = (fcptLight((_S1080)));
        if(sided_0)
        {
            float _S1082 = sign_0(dot_0(geometry_n_2, _S1081.position - origin_5));
            float3  lift_n_1 = smooth_n_4 * make_float3 (_S1082);
            float3  _S1083 = origin_5 + make_float3 (geometry_offset_1) * lift_n_1;
            start_5 = _S1083;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_5 = _S1058;
            lift_n_0 = smooth_n_4;
        }
        bool _S1084 = (_S1081.variance) == 0.0f;
        if(_S1084)
        {
            float3  _S1085 = _S1081.position - start_5;
            float3  _S1086 = ((((_S1085)) * make_float3(rnorm3df(((_S1085)).x, ((_S1085)).y, ((_S1085)).z))));
            (&sample_0)->dir = _S1086;
            float3  _S1087 = _S1081.color * make_float3 (_S1081.intensity) / make_float3 (dot_0(_S1085, _S1085) * probability_6);
            (&sample_0)->radiance = _S1087;
            shadow_1 = _S1085;
            emitter_0 = _S1078;
            emitter_point_0 = _S1055;
        }
        else
        {
            float2  _S1088 = drawPair(init_random_state_1, 5U);
            float3  _S1089 = sampleSphere(_S1081.position, _S1081.variance, start_5, _S1088.x, _S1088.y);
            (&sample_0)->dir = _S1089;
            float _S1090 = sphereDensity(_S1081.position, _S1081.variance, start_5);
            float _S1091 = probability_6 * _S1090;
            (&sample_0)->density = _S1091;
            float3  _S1092 = pointLightRadiance(_S1081.color, _S1081.intensity, _S1081.variance);
            float3  _S1093 = _S1092 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S1093;
            FKRay _S1094 = Ray_x24init_0(start_5, (&sample_0)->dir);
            float _S1095 = raySphere_0(_S1081.position, _S1081.variance, &_S1094, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S1095);
            FKHit _S1096 = Hit_x24init_0(_S1077, _S1080, 0U, 1U, 0.0f);
            float3  _S1097 = start_5 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S1096;
            emitter_point_0 = _S1097;
        }
    }
    else
    {
        bool _S1098 = !_S1069;
        uint triangle_index_4;
        if(_S1098)
        {
            uint _S1099 = (fcptTriangleOffset((_S1072.y)));
            uint _S1100 = _S1099 + _S1072.z;
            triangle_index_4 = _S1100;
        }
        else
        {
            triangle_index_4 = 4294967295U;
        }
        bool _S1101 = _S1076 == 3U;
        if(_S1101)
        {
            _S1079 = sided_0;
        }
        else
        {
            _S1079 = false;
        }
        if(_S1079)
        {
            FKLight _S1102 = (fcptLight((_S1072.y)));
            float _S1103 = sign_0(dot_0(geometry_n_2, _S1102.position - origin_5));
            float3  lift_n_2 = smooth_n_4 * make_float3 (_S1103);
            float3  _S1104 = origin_5 + make_float3 (geometry_offset_1) * lift_n_2;
            start_5 = _S1104;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_5 = _S1058;
            lift_n_0 = smooth_n_4;
        }
        Matrix<float, 3, 3>  _S1105 = lightShape_0(_S1072, triangle_index_4, _S1076, start_5);
        float2  _S1106 = drawPair(init_random_state_1, 5U);
        float _S1107 = (F32_sqrt((_S1106.x)));
        float _S1108 = _S1106.y;
        float2  _S1109 = make_float2 (_S1107 * (1.0f - _S1108), _S1107 * _S1108);
        bool _S1110 = _S1076 == 1U;
        float2  uv_1;
        if(_S1110)
        {
            float2  _S1111 = make_float2 (2.0f) * _S1106 - make_float2 (1.0f);
            uv_1 = _S1111;
        }
        else
        {
            bool _S1112 = _S1076 >= 2U;
            if(_S1112)
            {
                float _S1113 = 6.28318548202514648f * _S1108;
                float2  _S1114 = make_float2 (_S1107) * make_float2 ((F32_cos((_S1113))), (F32_sin((_S1113))));
                uv_1 = _S1114;
            }
            else
            {
                uv_1 = _S1109;
            }
        }
        float _S1115 = 1.0f - uv_1.x - uv_1.y;
        float _S1116 = 1.0f - _S1107;
        bool _S1117 = _S1076 == 0U;
        float _S1118 = _slang_select(_S1117, _S1116,_S1115);
        float3  _S1119 = mul_0(make_float3 (_S1118, uv_1.x, uv_1.y), _S1105);
        float3  _S1120 = cross_0(_S1105.rows[int(1)] - _S1105.rows[int(0)], _S1105.rows[int(2)] - _S1105.rows[int(0)]);
        if(_S1069)
        {
            _S1079 = !((dot_0(_S1120, _S1119 - origin_5)) > 0.0f);
        }
        else
        {
            _S1079 = false;
        }
        if(_S1079)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1121 = sign_0(dot_0(geometry_n_2, _S1119 - origin_5));
            float3  _S1122 = smooth_n_4 * make_float3 (_S1121);
            float3  _S1123 = _slang_select(_S1101, lift_n_0,_S1122);
            float3  _S1124 = origin_5 + make_float3 (geometry_offset_1) * _S1123;
            start_5 = _S1124;
            lift_n_0 = _S1123;
        }
        else
        {
            bool _S1125 = !((dot_0(smooth_n_4, _S1119 - origin_5)) > 0.0f);
            if(_S1125)
            {
                return sample_0;
            }
        }
        FKHit _S1126 = Hit_x24init_0(uv_1, _S1072.y, triangle_index_4, uint(_S1069), 0.0f);
        float3  _S1127 = _S1119 - start_5;
        float3  _S1128 = ((((_S1127)) * make_float3(rnorm3df(((_S1127)).x, ((_S1127)).y, ((_S1127)).z))));
        (&sample_0)->dir = _S1128;
        float _S1129 = probability_6;
        float _S1130 = _slang_select(_S1110, 8.0f,1.0f);
        bool _S1131 = _S1076 >= 2U;
        float _S1132 = _slang_select(_S1131, 6.28318548202514648f,_S1130);
        float _S1133 = solidAngle(_S1129, _S1120 * make_float3 (_S1132), _S1127);
        (&sample_0)->density = _S1133;
        shadow_1 = _S1127;
        emitter_0 = _S1126;
        emitter_point_0 = _S1119;
    }
    FKHit _S1134 = emitter_0;
    float3  _S1135 = lightTransmittance_0(origin_5, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1134);
    bool _S1136 = (emitter_0.instance_index) != 4294967295U;
    if(_S1136)
    {
        bool _S1137 = (fcptShadowFirst());
        bool _S1138 = !_S1137;
        if(_S1138)
        {
            _S1069 = true;
        }
        else
        {
            _S1069 = !all_1(_S1135 == _S1055);
        }
    }
    else
    {
        _S1069 = false;
    }
    if(_S1069)
    {
        FKSurface _S1139 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_5))));
        (&sample_0)->random_state = _S1139.random_state;
        float3  _S1140 = emitted_0(_S1139.material.emissive, (&sample_0)->dir, _S1139.smooth_n);
        float3  _S1141 = _slang_select(_S1139.skip, _S1055,_S1140);
        float3  _S1142 = _S1141 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1142;
    }
    float3  _S1143 = (&sample_0)->radiance * _S1135;
    bool _S1144 = all_1(_S1135 == _S1055);
    float3  _S1145 = _slang_select(_S1144, _S1055,_S1143);
    (&sample_0)->radiance = _S1145;
    return sample_0;
}

static __device__ float emissionWeight_1(NEEVertex * vertex_1, FKHit * hit_2, float3  light_point_3)
{
    bool _S1146 = vertex_1->none;
    if(_S1146)
    {
        return 1.0f;
    }
    uint _S1147 = (fcptLightSlot((*hit_2)));
    float _S1148 = lightPdf_1(vertex_1->origin, vertex_1->smooth_n, vertex_1->start, _S1147, light_point_3);
    float _S1149 = powerHeuristic(vertex_1->pdf, _S1148);
    return _S1149;
}

static __device__ bool nextPath_0(Selection * sel_2, float scale_4, float3  seen_2, Reservoir * r_4, Domain * path_1)
{
    Reservoir _S1150 = (Reservoir{});
    *r_4 = _S1150;
    float3  _S1151 = make_float3 (0.0f);
    float2  _S1152 = make_float2 (0.0f);
    FKHit _S1153 = Hit_x24init_0(_S1152, 0U, 0U, 0U, 0.0f);
    Domain _S1154 = Domain_x24init_0(_S1151, _S1151, &_S1153, 0.0f, 0.0f, _S1152);
    *path_1 = _S1154;
    float3  color_4 = seen_2;
    float w_14 = 1.0f;
    for(;;)
    {
        uint _S1155 = (fcptSamples());
        float3  _S1156 = color_4 + sel_2->glow / make_float3 (float(_S1155));
        color_4 = _S1156;
        fcptStorePathColor((sel_2->random_state), (make_float4 ((color_4 + sel_2->color).x, (color_4 + sel_2->color).y, (color_4 + sel_2->color).z, w_14)));
        sel_2->color = _S1151;
        sel_2->glow = _S1151;
        color_4 = _S1151;
        uint _S1157 = (fcptTakeItem());
        sel_2->random_state = _S1157;
        bool _S1158 = (sel_2->random_state) == 4294967295U;
        if(_S1158)
        {
            return false;
        }
        uint2  _S1159 = (fcptRenderSize());
        uint _S1160 = _S1159.x;
        uint _S1161 = _S1160 * _S1159.y;
        uint _S1162 = sel_2->random_state % _S1161;
        uint _S1163 = _S1162 % _S1160;
        int _S1164 = int(_S1163);
        uint _S1165 = _S1162 / _S1160;
        int2  _S1166 = make_int2 (_S1164, int(_S1165));
        Domain dom_6 = _S1154;
        bool _S1167 = (fcptCurrentDomain((_S1166), (&dom_6)));
        float _S1168 = _slang_select(_S1167, 1.0f,0.0f);
        uint _S1169 = (fcptFrame());
        uint _S1170 = sel_2->random_state / _S1161;
        uint _S1171 = _S1169 + _S1170;
        bool _S1172 = _S1168 > 0.0f;
        bool _S1173;
        if(_S1172)
        {
            Domain _S1174 = dom_6;
            bool _S1175 = beginPath_0(_S1166, _S1162, _S1171, &_S1174, scale_4, r_4, path_1, &color_4);
            _S1173 = _S1175;
        }
        else
        {
            _S1173 = false;
        }
        if(_S1173)
        {
            return true;
        }
        w_14 = _S1168;
    }
}

static __device__ bool regenerating_0(bool sums_0)
{
    bool _S1176;
    if(sums_0)
    {
        bool _S1177 = (fcptRegenerates());
        _S1176 = _S1177;
    }
    else
    {
        _S1176 = false;
    }
    if(_S1176)
    {
        uint _S1178 = (fcptSamples());
        _S1176 = _S1178 == 1U;
    }
    else
    {
        _S1176 = false;
    }
    return _S1176;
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
    bool _S1179 = wavelength_5 > 0.0f;
    if(_S1179)
    {
        float _S1180 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1180);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_2, uint offset_2, uint count_3)
{
    return (e_2 >> offset_2) & ((1U << count_3) - 1U);
}

__device__ float3  safeDivide(float3  a_8, float3  b_3)
{
    float3  _S1181 = a_8 / b_3;
    float3  _S1182 = make_float3 (0.0f);
    bool3  _S1183 = b_3 == _S1182;
    float3  _S1184 = _slang_select(_S1183, _S1182,_S1181);
    return _S1184;
}

__device__ Reservoir withEnd(Reservoir r_5, uint end_type_0, uint end_0, float3  f_7)
{
    Reservoir candidate_0 = r_5;
    uint _S1185 = insertBits_0(r_5.path, end_0, 0U, 5U);
    uint _S1186 = insertBits_0(_S1185, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1186;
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
    float _S1187 = rgb_to_greyscale(abs_0(f_8));
    return _S1187;
}

__device__ void offer(Selection * sel_3, Reservoir candidate_1, float3  weight_1)
{
    float _S1188 = resamplingTarget(weight_1);
    bool _S1189 = _S1188 > 0.0f;
    bool _S1190;
    if(_S1189)
    {
        _S1190 = _S1188 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1190 = false;
    }
    bool _S1191 = !_S1190;
    if(_S1191)
    {
        return;
    }
    bool _S1192 = sel_3->sums;
    if(_S1192)
    {
        float3  _S1193 = sel_3->color + weight_1;
        sel_3->color = _S1193;
        return;
    }
    float _S1194 = sel_3->w_sum + _S1188;
    sel_3->w_sum = _S1194;
    float3  _S1195 = sel_3->color + weight_1;
    sel_3->color = _S1195;
    Random _S1196 = pcg(sel_3->random_state);
    sel_3->random_state = _S1196.state;
    bool _S1197 = (_S1196.value * sel_3->w_sum) <= _S1188;
    if(_S1197)
    {
        sel_3->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_6, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_5, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, Selection * sel_4)
{
    Shift _S1198 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1199 = !nee_vertex_0->none;
    float _S1200 = _slang_select(_S1199, sky_pdf_0,0.0f);
    float3  _S1201 = ray_2->unit_direction;
    float _S1202 = escapeWeight_0(_S1200, ray_2->unit_direction);
    uint _S1203 = prev_0->lobe;
    bool _S1204 = (fcptFlagsEscapes());
    float3  _S1205 = environment_0(_S1201, b_4, (prev_0->lobe) | _slang_select(_S1204, 8U,0U));
    float3  _S1206 = pathColor(throughput_0 * _S1205, spectral_weight_0, wavelength_6);
    if(replay_1)
    {
        bool _S1207 = b_4 == stop_0;
        bool _S1208;
        if(_S1207)
        {
            _S1208 = rc_0 == 3U;
        }
        else
        {
            _S1208 = false;
        }
        if(_S1208)
        {
            return Shift_x24init_0(_S1206 * make_float3 (_S1202) / make_float3 (r_6->jac), density_4 / r_6->jac);
        }
        bool _S1209 = rc_0 == 0U;
        if(_S1209)
        {
            _S1208 = end_type_1 == 3U;
        }
        else
        {
            _S1208 = false;
        }
        if(_S1208)
        {
            _S1208 = b_4 == end_1;
        }
        else
        {
            _S1208 = false;
        }
        if(_S1208)
        {
            _S1208 = !prev_0->rough;
        }
        else
        {
            _S1208 = false;
        }
        if(_S1208)
        {
            return Shift_x24init_0(_S1206 * make_float3 (_S1202), 1.0f);
        }
        return _S1198;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1210 = chain_0->path;
    uint _S1211 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1212 = _S1211 == 1U;
    if(_S1212)
    {
        uint _S1213 = extractBits_0(_S1210, 5U, 5U);
        bool _S1214 = _S1213 == b_4;
        float _S1215 = _slang_select(_S1214, 1.0f,_S1202);
        float3  _S1216 = safeDivide(_S1206 * make_float3 (_S1215), chain_throughput_0);
        (&candidate_2)->radiance = _S1216;
    }
    else
    {
        bool _S1217 = prev_0->rough;
        if(_S1217)
        {
            uint _S1218 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1219 = insertBits_0(_S1218, 3U, 10U, 2U);
            uint _S1220 = insertBits_0(_S1219, _S1203, 15U, 3U);
            bool _S1221 = prev_0->inside;
            uint _S1222 = _slang_select(_S1221, 1U,0U);
            uint _S1223 = insertBits_0(_S1220, _S1222, 22U, 1U);
            (&candidate_2)->path = _S1223;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1201;
        }
    }
    float3  _S1224 = _S1206 * make_float3 (_S1202);
    Reservoir _S1225 = withEnd(candidate_2, 3U, b_4, _S1224);
    offer(sel_4, _S1225, _S1224 * make_float3 (scale_5) / make_float3 (density_4));
    return _S1198;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_6, float3  smooth_n_5, float3  start_6)
{
    NEEVertex _S1226;
    (&_S1226)->none = none_0;
    (&_S1226)->pdf = pdf_3;
    (&_S1226)->origin = origin_6;
    (&_S1226)->smooth_n = smooth_n_5;
    (&_S1226)->start = start_6;
    return _S1226;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1227;
    (&_S1227)->rough = rough_0;
    (&_S1227)->lobe = lobe_1;
    (&_S1227)->pdf = pdf_4;
    (&_S1227)->cos = cos_0;
    (&_S1227)->inside = inside_0;
    return _S1227;
}

__device__ uint noiseAddress(uint origin_7, uint bounce_0)
{
    uint2  _S1228 = make_uint2 (origin_7 & 2047U, (origin_7 >> 11U) & 2047U);
    uint _S1229 = 64U + bounce_0 * 17U;
    uint _S1230 = (fkBlueNoiseSize());
    uint2  _S1231 = noiseOffset(_S1229, _S1230);
    uint2  _S1232 = (_S1228 + _S1231) & make_uint2 (2047U);
    return ((_S1232.x) | ((_S1232.y) << 11U)) | ((origin_7 >> 22U) << 22U);
}

static __device__ float3  exp_0(float3  x_20)
{
    float3  result_11;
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
        *_slang_vector_get_element_ptr(&result_11, i_20) = (F32_exp((_slang_vector_get_element(x_20, i_20))));
        i_20 = i_20 + int(1);
    }
    return result_11;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_2, bool scatters_0)
{
    float3  _S1233 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1234 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1235 = _S1234 / make_float3 (_S1233.x + _S1233.y + _S1233.z);
    float3  _S1236 = scatter_0 * _S1234 / make_float3 (dot_0(scatter_0, _S1233));
    float3  _S1237 = _slang_select(scatters_0, _S1236,_S1235);
    return _S1237;
}

static __device__ uint arrivalLobe_0(uint b_5, uint prev_lobe_0)
{
    bool _S1238 = b_5 > 0U;
    uint _S1239 = _slang_select(_S1238, prev_lobe_0,3U);
    return _S1239;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_1, bool fiber_0)
{
    ShadowContext _S1240;
    (&_S1240)->extinction_behind = extinction_behind_0;
    (&_S1240)->extinction_front = extinction_front_0;
    (&_S1240)->fillings = fillings_0;
    (&_S1240)->side = side_1;
    (&_S1240)->depth = depth_3;
    (&_S1240)->lobe = lobe_2;
    (&_S1240)->surface = surface_4;
    (&_S1240)->length = length_2;
    (&_S1240)->width = width_1;
    (&_S1240)->own = *own_1;
    (&_S1240)->fiber = fiber_0;
    return _S1240;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1241 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1241)
    {
        return 0.07957746833562851f;
    }
    float _S1242 = g_0 * g_0;
    float _S1243 = 1.0f + _S1242 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1242) * 0.25f * 0.31830987334251404f / (_S1243 * (F32_sqrt((_S1243))));
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1244 = drawPair(random_state_8, 11U);
    float _S1245 = 1.0f - 2.0f * _S1244.x;
    float _S1246 = (F32_sqrt(((F32_max((1.0f - _S1245 * _S1245), (0.0f))))));
    float _S1247 = 6.28318548202514648f * _S1244.y;
    return make_float3 (_S1246 * (F32_cos((_S1247))), _S1246 * (F32_sin((_S1247))), _S1245);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1248 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1248)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1249 = isotropic_0(random_state_9);
        return _S1249;
    }
    float2  _S1250 = drawPair(random_state_9, 11U);
    float _S1251 = g_1 * g_1;
    float _S1252 = 2.0f * g_1;
    float _S1253 = (1.0f - _S1251) / (1.0f - g_1 + _S1252 * _S1250.x);
    float _S1254 = clamp_0((1.0f + _S1251 - _S1253 * _S1253) / _S1252, -1.0f, 1.0f);
    float _S1255 = (F32_sqrt(((F32_max((1.0f - _S1254 * _S1254), (0.0f))))));
    float _S1256 = 6.28318548202514648f * _S1250.y;
    float _S1257 = phaseHG_0(g_1, _S1254);
    *pdf_5 = _S1257;
    float3  _S1258 = tangentToWorld(make_float3 (_S1255 * (F32_cos((_S1256))), _S1254, _S1255 * (F32_sin((_S1256)))), dir_12);
    float3  _S1259 = ((((_S1258)) * make_float3(rnorm3df(((_S1258)).x, ((_S1258)).y, ((_S1258)).z))));
    return _S1259;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1260;
    (&_S1260)->albedo = albedo_1;
    (&_S1260)->emissive = emissive_1;
    (&_S1260)->roughness = roughness_0;
    (&_S1260)->metallic = metallic_0;
    (&_S1260)->transmission = transmission_0;
    (&_S1260)->ior = ior_1;
    (&_S1260)->absorption = absorption_0;
    (&_S1260)->specular_tint = specular_tint_0;
    (&_S1260)->specular_level = specular_level_0;
    (&_S1260)->translucent = translucent_0;
    (&_S1260)->sheen = sheen_2;
    (&_S1260)->sheen_roughness = sheen_roughness_0;
    (&_S1260)->anisotropy = anisotropy_0;
    (&_S1260)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1260)->tangent = tangent_2;
    (&_S1260)->velvet = velvet_0;
    (&_S1260)->toon = toon_2;
    (&_S1260)->dispersion = dispersion_0;
    (&_S1260)->coat = coat_3;
    (&_S1260)->coat_roughness = coat_roughness_0;
    (&_S1260)->coat_ior = coat_ior_0;
    (&_S1260)->coat_tint = coat_tint_0;
    (&_S1260)->coat_normal = coat_normal_0;
    return _S1260;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1261;
    (&_S1261)->scatter = scatter_1;
    (&_S1261)->extinction = extinction_1;
    (&_S1261)->g = g_2;
    return _S1261;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_6, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_16, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1262;
    (&_S1262)->smooth_n = smooth_n_6;
    (&_S1262)->geometry_n = geometry_n_3;
    (&_S1262)->geometry_offset = geometry_offset_2;
    (&_S1262)->material = *material_16;
    (&_S1262)->skip = skip_0;
    (&_S1262)->random_state = random_state_10;
    (&_S1262)->coverage = coverage_0;
    (&_S1262)->encloses = encloses_0;
    (&_S1262)->volume = *volume_0;
    (&_S1262)->fills = fills_0;
    (&_S1262)->hair = hair_0;
    (&_S1262)->closure_offset = closure_offset_0;
    (&_S1262)->closure_count = closure_count_0;
    return _S1262;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1263 = surface_5->coverage;
    bool _S1264 = u_1 < _S1263;
    if(_S1264)
    {
        return *surface_5;
    }
    float3  _S1265 = make_float3 (0.0f);
    float3  _S1266 = make_float3 (1.0f);
    BSDFMaterial _S1267 = Material_x24init_0(_S1265, _S1265, 0.0f, 0.0f, 0.0f, 0.0f, _S1265, _S1266, 1.0f, _S1265, _S1265, 0.5f, 0.0f, 0.0f, _S1265, 0.0f, _S1265, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1266, _S1265);
    BSDFMaterial material_17 = _S1267;
    (&material_17)->albedo = _S1266;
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
    bool _S1268 = transmission_1 > 0.0f;
    bool _S1269;
    if(_S1268)
    {
        _S1269 = true;
    }
    else
    {
        _S1269 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1270 = _slang_select(_S1269, 1.0f,-1.0f);
    return _S1270;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_12)
{
    return (dot_0(dir_13, n_12)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1271 = surface_6->geometry_n;
    float _S1272 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1273 = surface_6->smooth_n * make_float3 (_S1272);
    (&faced_0)->smooth_n = _S1273;
    float3  _S1274 = _S1271 * make_float3 (_S1272);
    (&faced_0)->geometry_n = _S1274;
    return faced_0;
}

static __device__ float3  log_0(float3  x_21)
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
        *_slang_vector_get_element_ptr(&result_12, i_21) = (F32_log((_slang_vector_get_element(x_21, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_12;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1275 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1275));
}

__device__ bool dispersive(BSDFMaterial material_18)
{
    bool _S1276 = (material_18.dispersion) > 0.0f;
    bool _S1277;
    if(_S1276)
    {
        _S1277 = (material_18.ior) != 1.0f;
    }
    else
    {
        _S1277 = false;
    }
    return _S1277;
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
        uint _S1278 = (low_1 + high_1 + 1U) / 2U;
        bool _S1279 = (WAVELENGTH_CDF_0[_S1278]) <= u_2;
        if(_S1279)
        {
            low_1 = _S1278;
        }
        else
        {
            uint _S1280 = _S1278 - 1U;
            high_1 = _S1280;
        }
    }
    uint _S1281 = low_1;
    float _S1282 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1281]) / _S1282), _S1282 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1283 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1284 = (U32_min((uint(_S1283)), (79U)));
    uint _S1285 = 3U * _S1284;
    float3  _S1286 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1285], WAVELENGTH_WEIGHTS_0[_S1285 + 1U], WAVELENGTH_WEIGHTS_0[_S1285 + 2U]);
    float3  _S1287 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1285 + 3U], WAVELENGTH_WEIGHTS_0[_S1285 + 4U], WAVELENGTH_WEIGHTS_0[_S1285 + 5U]);
    return _S1286 + (_S1287 - _S1286) * make_float3 (_S1283 - float(_S1284));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_19)
{
    float _S1288 = rgb_to_greyscale(material_19->translucent);
    return _S1288 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1289 = !(dispersion_1 > 0.0f);
    if(_S1289)
    {
        return ior_2;
    }
    float _S1290 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1290 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_20, float n_dot_v_0)
{
    bool _S1291 = n_dot_v_0 < 0.0f;
    float _S1292 = _slang_select(_S1291, material_20.ior,1.0f);
    float _S1293 = _slang_select(_S1291, 1.0f,material_20.ior);
    return make_float2 (_S1292, _S1293);
}

__device__ float2  wavelengthEta(BSDFMaterial material_21, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_21;
    bool _S1294 = wavelength_9 > 0.0f;
    if(_S1294)
    {
        float _S1295 = dispersedIor(material_21.ior, material_21.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1295;
    }
    float2  _S1296 = vertexEta(refractive_0, n_dot_v_1);
    return _S1296;
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1297 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1298 = mix_0(make_float3 (_S1297), material_22.albedo, material_22.metallic);
    float _S1299 = rgb_to_greyscale(_S1298);
    float _S1300 = (F32_max(((1.0f - _S1299) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1301 = _S1300 > 0.03999999910593033f;
    bool _S1302;
    if(_S1301)
    {
        _S1302 = true;
    }
    else
    {
        _S1302 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1302;
}

__device__ bool closuresNEE(uint offset_3, uint count_4, float wavelength_10, float n_dot_v_3, float eta_i_7, float eta_o_6)
{
    bool nee_0 = false;
    uint k_6 = 0U;
    for(;;)
    {
        if(k_6 < count_4)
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
            BSDFMaterial _S1303 = (fkClosureMaterial((offset_3), (k_6)));
            BSDFMaterial _S1304 = pathMaterial(_S1303, wavelength_10);
            bool _S1305 = neeDecision(_S1304, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1305;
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
    MediumSides _S1306;
    (&_S1306)->behind = *behind_1;
    (&_S1306)->front = *front_0;
    (&_S1306)->fillings = fillings_1;
    (&_S1306)->face = face_1;
    return _S1306;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1307 = surface_7->geometry_n;
    MediumSides _S1308 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1308;
    bool _S1309 = surface_7->encloses;
    if(_S1309)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1310 = (dot_0(dir_15, _S1307)) > 0.0f;
        if(_S1310)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_2, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1311 = surface_8->geometry_n;
    ShadowContext _S1312 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_2, fiber_1);
    bool _S1313 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1313)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1314 = - _S1311;
        float3  _S1315 = _slang_select(turned_0, _S1314,_S1311);
        (&faced_1)->geometry_n = _S1315;
        FKMedium _S1316 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1317 = faced_1;
        FKMedium _S1318 = _S1316;
        MediumSides _S1319 = mediumSides_0(&_S1317, &_S1318, filling_1, dir_16, outside_1);
        ShadowContext _S1320 = ShadowContext_x24init_0(_S1319.behind.extinction, _S1319.front.extinction, _S1319.fillings, _S1311, depth_4, lobe_3, true, length_3, width_2, own_2, fiber_1);
        if(turned_0)
        {
            uint2  _S1321 = _S1319.fillings;
            ShadowContext _S1322 = ShadowContext_x24init_0(_S1319.front.extinction, _S1319.behind.extinction, uint2 {_S1321.y, _S1321.x}, _S1311, depth_4, lobe_3, true, length_3, width_2, own_2, fiber_1);
            context_4 = _S1322;
        }
        else
        {
            context_4 = _S1320;
        }
    }
    else
    {
        context_4 = _S1312;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_13, uint offset_4, uint count_5, float wavelength_11, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1323;
    uint i_22;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1324 = make_float3 (0.0f);
        _S1323 = _S1324;
        FixedArray<float3 , 6>  _S1325 = { { _S1324, _S1324, _S1324, _S1324, _S1324, _S1324 } };
        terms_4[int(0)] = _S1324;
        terms_4[int(1)] = _S1324;
        terms_4[int(2)] = _S1324;
        terms_4[int(3)] = _S1324;
        terms_4[int(4)] = _S1324;
        terms_4[int(5)] = _S1324;
        FixedArray<float, 6>  _S1326 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            if(k_8 < count_5)
            {
            }
            else
            {
                break;
            }
            float _S1327 = (fkClosureWeight((offset_4), (k_8)));
            float total_3 = total_2 + _S1327;
            uint k_9 = k_8 + 1U;
            k_8 = k_9;
            total_2 = total_3;
        }
        bool _S1328 = !(total_2 > 0.0f);
        if(_S1328)
        {
            break;
        }
        k_8 = 0U;
        for(;;)
        {
            if(k_8 < count_5)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1329 = (fkClosureMaterial((offset_4), (k_8)));
            BSDFMaterial _S1330 = pathMaterial(_S1329, wavelength_11);
            Facets _S1331 = drawFacets(in_dir_8, n_13, _S1330, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_13, _S1330, eta_i_8, eta_o_7, refracted_6, _S1331, &throughputs_2, &lp_1);
            float _S1332 = (fkClosureWeight((offset_4), (k_8)));
            i_22 = 0U;
            for(;;)
            {
                if(i_22 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1333 = (lp_1[i_22]) > 0.0f;
                if(_S1333)
                {
                    float3  _S1334 = terms_4[i_22] + make_float3 (_S1332) * throughputs_2[i_22] * make_float3 (lp_1[i_22]);
                    terms_4[i_22] = _S1334;
                    float _S1335 = _S1332 / total_2 * lp_1[i_22];
                    float _S1336 = pdfs_5[i_22] + _S1335;
                    pdfs_5[i_22] = _S1336;
                    float _S1337 = *density_6 + _S1335;
                    *density_6 = _S1337;
                }
                else
                {
                }
                uint i_23 = i_22 + 1U;
                i_22 = i_23;
            }
            uint k_10 = k_8 + 1U;
            k_8 = k_10;
        }
        break;
    }
    i_22 = 0U;
    float3  f_9 = _S1323;
    for(;;)
    {
        if(i_22 < 6U)
        {
        }
        else
        {
            break;
        }
        float3  f_10 = f_9 + terms_4[i_22];
        uint i_24 = i_22 + 1U;
        i_22 = i_24;
        f_9 = f_10;
    }
    return f_9;
}

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float2  eta_3, bool competing_1)
{
    float3  _S1338 = light_2->dir;
    bool _S1339 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1340 = closuresBSDF(in_dir_9, _S1338, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, eta_3.x, eta_3.y, _S1339, surface_9->random_state, &density_7);
    bool _S1341;
    if(competing_1)
    {
        _S1341 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1341 = false;
    }
    float3  _S1342 = _S1340 * light_2->radiance;
    float _S1343 = light_2->density * light_2->density;
    float _S1344 = _S1343 / (_S1343 + density_7 * density_7);
    float _S1345 = _slang_select(_S1341, _S1344,1.0f);
    return _S1342 * make_float3 (_S1345);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_7, float3  geometry_n_4, BSDFMaterial * material_23, float eta_i_9, float eta_o_8, bool competing_2, Facets * facets_3)
{
    float3  _S1346 = light_3->dir;
    bool _S1347 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1346, smooth_n_7, *material_23, eta_i_9, eta_o_8, _S1347, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1348;
    if(competing_2)
    {
        _S1348 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1348 = false;
    }
    float3  _S1349 = make_float3 (0.0f);
    uint i_25 = 0U;
    float3  f_11 = _S1349;
    for(;;)
    {
        if(i_25 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1350 = (pdfs_6[i_25]) > 0.0f;
        if(_S1350)
        {
            float3  f_12;
            if(_S1348)
            {
                float _S1351 = light_3->density;
                float _S1352 = pdfs_6[i_25] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_25] * make_float3 (pdfs_6[i_25]) / make_float3 (_S1351 * (1.0f + _S1352 * _S1352));
                f_12 = f_13;
            }
            else
            {
                float3  f_14 = f_11 + throughputs_3[i_25] * make_float3 (pdfs_6[i_25]);
                f_12 = f_14;
            }
            f_11 = f_12;
        }
        uint i_26 = i_25 + 1U;
        i_25 = i_26;
    }
    float3  _S1353 = f_11 * light_3->radiance;
    float3  _S1354 = _S1353 * make_float3 (light_3->density);
    float3  _S1355 = _slang_select(_S1348, _S1354,_S1353);
    return _S1355;
}

__device__ float3  skyBSDF(float3  in_dir_11, float3  dir_17, FKSurface surface_10, BSDFMaterial material_24, float2  eta_4, bool is_inside_5, Facets facets_4, float pdf_6)
{
    FKSurface _S1356 = surface_10;
    BSDFMaterial _S1357 = material_24;
    Facets _S1358 = facets_4;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    float3  _S1359 = skyLobes_0(in_dir_11, dir_17, &_S1356, &_S1357, eta_4, is_inside_5, &_S1358, pdf_6, &terms_5, &pdfs_7);
    return _S1359;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_7)
{
    SampleBSDF _S1360;
    (&_S1360)->unit_direction = unit_direction_1;
    (&_S1360)->throughput = throughput_2;
    (&_S1360)->random_state = random_state_12;
    (&_S1360)->refracted = refracted_7;
    (&_S1360)->lobe = lobe_4;
    (&_S1360)->pdf = pdf_7;
    return _S1360;
}

struct ClosurePick_0
{
    BSDFMaterial material_25;
    Facets facets_5;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_26, Facets * facets_6, float total_5)
{
    ClosurePick_0 _S1361;
    (&_S1361)->material_25 = *material_26;
    (&_S1361)->facets_5 = *facets_6;
    (&_S1361)->total_4 = total_5;
    return _S1361;
}

static __device__ __noinline__ ClosurePick_0 closuresPick_0(float3  in_dir_12, float3  smooth_n_8, uint offset_5, uint count_6, float wavelength_13, uint random_state_13)
{
    uint k_11 = 0U;
    float total_6 = 0.0f;
    for(;;)
    {
        if(k_11 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1362 = (fkClosureWeight((offset_5), (k_11)));
        float total_7 = total_6 + _S1362;
        uint k_12 = k_11 + 1U;
        k_11 = k_12;
        total_6 = total_7;
    }
    float3  _S1363 = make_float3 (0.0f);
    float3  _S1364 = make_float3 (1.0f);
    Facets _S1365 = Facets_x24init_0(_S1363, _S1363);
    BSDFMaterial _S1366 = Material_x24init_0(_S1363, _S1363, 0.0f, 0.0f, 0.0f, 0.0f, _S1363, _S1364, 1.0f, _S1363, _S1363, 0.5f, 0.0f, 0.0f, _S1363, 0.0f, _S1363, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1364, _S1363);
    Facets _S1367 = _S1365;
    ClosurePick_0 _S1368 = ClosurePick_x24init_0(&_S1366, &_S1367, 0.0f);
    ClosurePick_0 picked_0 = _S1368;
    (&picked_0)->total_4 = total_6;
    bool _S1369 = !(total_6 > 0.0f);
    if(_S1369)
    {
        return picked_0;
    }
    Random _S1370 = draw(random_state_13, 2147483650U);
    float _S1371 = _S1370.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1371;
    for(;;)
    {
        uint _S1372 = pick_2 + 1U;
        if(_S1372 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1373 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1374 = !(u_3 >= _S1373);
        if(_S1374)
        {
            break;
        }
        float u_4 = u_3 - _S1373;
        pick_2 = _S1372;
        u_3 = u_4;
    }
    BSDFMaterial _S1375 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1376 = pathMaterial(_S1375, wavelength_13);
    (&picked_0)->material_25 = _S1376;
    Facets _S1377 = drawFacets(in_dir_12, smooth_n_8, (&picked_0)->material_25, random_state_13);
    (&picked_0)->facets_5 = _S1377;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_27, Weights w_15, uint random_state_14)
{
    float2  _S1378 = drawPair(random_state_14, 3U);
    float _S1379 = _S1378.x;
    float _S1380 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1379 * _S1379))))));
    float _S1381 = 6.28318548202514648f * _S1378.y;
    float3  _S1382 = tangentToWorld(make_float3 (_S1380 * (F32_cos((_S1381))), _S1379, _S1380 * (F32_sin((_S1381)))), n_i_11);
    float3  _S1383 = _S1382 + v_10;
    float3  _S1384 = ((((_S1383)) * make_float3(rnorm3df(((_S1383)).x, ((_S1383)).y, ((_S1383)).z))));
    float3  _S1385 = sheenVelvetBSDF(_S1382, v_10, _S1384, n_i_11, material_27, w_15);
    float _S1386 = sheenVelvetPDF(_S1379, n_i_dot_v_3, w_15);
    return SampleBSDF_x24init_0(_S1382, _S1385, random_state_14, false, 4U, _S1386);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_13, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_16, uint random_state_15)
{
    float3  _S1387 = reflect_0(in_dir_13, coat_h_4);
    float3  _S1388 = ((((_S1387)) * make_float3(rnorm3df(((_S1387)).x, ((_S1387)).y, ((_S1387)).z))));
    float3  _S1389 = coatBSDF(w_16);
    float _S1390 = coatPDF(v_11, coat_h_4, coat_frame_5, w_16);
    return SampleBSDF_x24init_0(_S1388, _S1389, random_state_15, false, 5U, _S1390);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1391 = (F32_sqrt((random_1_0)));
    float _S1392 = 6.28318548202514648f * random_2_0;
    float _S1393 = _S1391 * (F32_cos((_S1392)));
    float _S1394 = _S1391 * (F32_sin((_S1392)));
    float _S1395 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1393 * _S1393 - _S1394 * _S1394))))));
    return make_float3 (_S1393, _S1395, _S1394);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_28, Weights w_17, uint random_state_16)
{
    float2  _S1396 = drawPair(random_state_16, 3U);
    float3  _S1397 = sampleCosWeightedHemisphere(_S1396.x, _S1396.y);
    bool _S1398 = u_5 < (w_17.p_diffuse * w_17.translucent_share);
    float _S1399 = _S1397.y;
    float _S1400 = - _S1399;
    float _S1401 = _slang_select(_S1398, _S1400,_S1399);
    float3  _S1402 = tangentToWorld(make_float3 (_S1397.x, _S1401, _S1397.z), n_i_12);
    float3  _S1403 = diffuseBSDF(_S1402, n_i_12, material_28, w_17);
    float _S1404 = diffusePDF(_S1401, n_i_dot_v_4, material_28, w_17);
    return SampleBSDF_x24init_0(_S1402, _S1403, random_state_16, _S1398, 0U, _S1404);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_18, uint random_state_17)
{
    float2  _S1405 = drawPair(random_state_17, 3U);
    float _S1406 = _S1405.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1407 = (F32_acos((clamp_0(1.0f - _S1406, -1.0f, 1.0f))));
        core_0 = _S1407;
    }
    else
    {
        float _S1408 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1406)))), (1.0f))))));
        core_0 = _S1408;
    }
    float _S1409 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1410 = core_0 < (profile_3.a);
    float _S1411 = _slang_select(_S1410, core_0,_S1409);
    float t_7 = _S1411;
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
        float _S1412 = toonP(t_7, profile_3.a, profile_3.s);
        float _S1413 = _S1412 * (F32_sin((t_7)));
        float _S1414 = (F32_cos((t_7)));
        float _S1415 = _slang_select(profile_3.glossy, 1.0f,_S1414);
        float _S1416 = _S1413 * _S1415;
        float _S1417 = toonIntegral(t_7, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1418 = (_S1417 - _S1406) / _S1416;
        bool _S1419 = _S1416 > 0.0f;
        float _S1420 = _slang_select(_S1419, _S1418,0.0f);
        float _S1421 = clamp_0(t_7 - _S1420, 0.0f, profile_3.b);
        int k_14 = k_13 + int(1);
        t_7 = _S1421;
        k_13 = k_14;
    }
    float _S1422 = 6.28318548202514648f * _S1405.y;
    float _S1423 = (F32_sin((t_7)));
    float3  _S1424 = tangentToWorld(make_float3 (_S1423 * (F32_cos((_S1422))), (F32_cos((t_7))), _S1423 * (F32_sin((_S1422)))), profile_3.axis);
    float3  _S1425 = toonBSDF(_S1424, n_i_13, profile_3, w_18);
    bool _S1426 = (dot_0(n_i_13, _S1424)) < 0.0f;
    float _S1427 = toonPDF(_S1424, n_i_13, profile_3, w_18);
    return SampleBSDF_x24init_0(_S1424, _S1425, random_state_17, _S1426, 6U, _S1427);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_29, Weights w_19, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1428 = maskingG1(w_19.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1429 = refractBSDF(_S1428, material_29, w_19);
    float _S1430 = refractPDF(dot_0(w_19.refracted, ggx_n_2), pdf_h_2, w_19, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_19.refracted, _S1429, random_state_18, true, 1U, _S1430);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_14, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_20, float pdf_h_3, uint random_state_19)
{
    float3  _S1431 = reflect_0(in_dir_14, ggx_n_3);
    float3  _S1432 = ((((_S1431)) * make_float3(rnorm3df(((_S1431)).x, ((_S1431)).y, ((_S1431)).z))));
    float _S1433 = maskingG1(_S1432, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1434 = reflectBSDF(_S1433, w_20);
    float _S1435 = reflectPDF(pdf_h_3, w_20);
    return SampleBSDF_x24init_0(_S1432, _S1434, random_state_19, false, 2U, _S1435);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_15, float3  n_14, BSDFMaterial material_30, float eta_i_11, float eta_o_10, Facets facets_7, uint random_init_0, float2  screen_space_0)
{
    float3  _S1436 = negate_0(in_dir_15);
    float _S1437 = dot_0(n_14, _S1436);
    float _S1438 = sign_0(_S1437);
    float3  n_i_16 = n_14 * make_float3 (_S1438);
    float _S1439 = (F32_abs((_S1437)));
    float _S1440 = material_30.roughness;
    float _S1441 = _S1440 * _S1440;
    AnisotropicFrame _S1442 = anisotropicFrame(material_30, n_i_16);
    SheenProfile _S1443 = sheenProfile(_S1436, n_i_16, material_30);
    CoatFrame _S1444 = coatFrame(material_30, n_i_16);
    float3  _S1445 = coatSeries(_S1444, material_30);
    Weights _S1446 = lobeWeights(in_dir_15, _S1436, n_i_16, facets_7.h, facets_7.coat_h, facets_7.h, facets_7.coat_h, _S1442, _S1443, _S1444, _S1445, material_30, eta_i_11, eta_o_10);
    Random _S1447 = draw(random_init_0, 2U);
    bool _S1448 = (_S1447.value) < (_S1446.p_sheen_velvet);
    if(_S1448)
    {
        SampleBSDF _S1449 = sheenVelvetSample(_S1436, n_i_16, _S1439, material_30, _S1446, _S1447.state);
        return _S1449;
    }
    float _S1450 = _S1447.value - _S1446.p_sheen_velvet;
    bool _S1451 = _S1450 < (_S1446.p_coat);
    if(_S1451)
    {
        SampleBSDF _S1452 = coatSample(in_dir_15, _S1436, facets_7.coat_h, _S1444, _S1446, _S1447.state);
        return _S1452;
    }
    float _S1453 = _S1450 - _S1446.p_coat;
    bool _S1454 = _S1453 < (_S1446.p_diffuse);
    if(_S1454)
    {
        SampleBSDF _S1455 = diffuseSample(_S1453, n_i_16, _S1439, material_30, _S1446, _S1447.state);
        return _S1455;
    }
    bool _S1456 = _S1453 < (_S1446.p_diffuse + _S1446.p_toon);
    if(_S1456)
    {
        ToonProfile _S1457 = toonProfile(_S1436, n_i_16, material_30);
        SampleBSDF _S1458 = toonSample(n_i_16, _S1457, _S1446, _S1447.state);
        return _S1458;
    }
    float _S1459 = vndfPDF(_S1436, facets_7.h, n_i_16, _S1439, _S1441, _S1442, _S1446.v_dot_h);
    bool _S1460 = (_S1453 - _S1446.p_toon) < (_S1446.p_diffuse + _S1446.p_refract);
    if(_S1460)
    {
        SampleBSDF _S1461 = refractSample(facets_7.h, n_i_16, _S1441, _S1442, material_30, _S1446, _S1459, eta_i_11, eta_o_10, _S1447.state);
        return _S1461;
    }
    SampleBSDF _S1462 = reflectSample(in_dir_15, facets_7.h, n_i_16, _S1441, _S1442, _S1446, _S1459, _S1447.state);
    return _S1462;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_16, float3  out_dir_3, float3  n_15, float eta_i_12, float eta_o_11)
{
    float3  _S1463 = negate_0(in_dir_16);
    float3  _S1464 = negate_0(make_float3 (eta_i_12) * _S1463 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1465 = ((((_S1464)) * make_float3(rnorm3df(((_S1464)).x, ((_S1464)).y, ((_S1464)).z))));
    float _S1466 = sign_0(dot_0(n_15, _S1463));
    float _S1467 = sign_0(dot_0(_S1464, n_15 * make_float3 (_S1466)));
    return _S1465 * make_float3 (_S1467);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_17, float3  out_dir_4, float3  n_16, uint offset_6, uint count_7, float wavelength_14, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_6;
    FixedArray<float, 6>  pdfs_8;
    for(;;)
    {
        float3  _S1468 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1469 = { { _S1468, _S1468, _S1468, _S1468, _S1468, _S1468 } };
        terms_6[int(0)] = _S1468;
        terms_6[int(1)] = _S1468;
        terms_6[int(2)] = _S1468;
        terms_6[int(3)] = _S1468;
        terms_6[int(4)] = _S1468;
        terms_6[int(5)] = _S1468;
        FixedArray<float, 6>  _S1470 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            if(k_15 < count_7)
            {
            }
            else
            {
                break;
            }
            float _S1471 = (fkClosureWeight((offset_6), (k_15)));
            float total_9 = total_8 + _S1471;
            uint k_16 = k_15 + 1U;
            k_15 = k_16;
            total_8 = total_9;
        }
        bool _S1472 = !(total_8 > 0.0f);
        if(_S1472)
        {
            density_8 = 0.0f;
            break;
        }
        k_15 = 0U;
        float density_9 = 0.0f;
        for(;;)
        {
            if(k_15 < count_7)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1473 = (fkClosureMaterial((offset_6), (k_15)));
            BSDFMaterial _S1474 = pathMaterial(_S1473, wavelength_14);
            Facets _S1475 = drawFacets(in_dir_17, n_16, _S1474, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_17, out_dir_4, n_16, _S1474, eta_i_13, eta_o_12, refracted_8, _S1475, &throughputs_4, &lp_2);
            float _S1476 = (fkClosureWeight((offset_6), (k_15)));
            uint i_27 = 0U;
            density_8 = density_9;
            for(;;)
            {
                if(i_27 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1477 = (lp_2[i_27]) > 0.0f;
                if(_S1477)
                {
                    float3  _S1478 = terms_6[i_27] + make_float3 (_S1476) * throughputs_4[i_27] * make_float3 (lp_2[i_27]);
                    terms_6[i_27] = _S1478;
                    float _S1479 = _S1476 / total_8 * lp_2[i_27];
                    float _S1480 = pdfs_8[i_27] + _S1479;
                    pdfs_8[i_27] = _S1480;
                    float density_10 = density_8 + _S1479;
                    density_8 = density_10;
                }
                else
                {
                }
                uint i_28 = i_27 + 1U;
                i_27 = i_28;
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

static __device__ Shift walkPaths_0(Domain * first_3, Reservoir * first_r_0, bool replay_2, float scale_6, Selection * sel_5)
{
    bool collides_0;
    bool turned_1;
    bool is_inside_6;
    bool viewed_0;
    bool _S1481;
    bool _S1482;
    bool _S1483;
    uint b_6;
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
    int _S1484;
    Shift ended_0;
    float density_12;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_7;
    float spread_3;
    float width_5;
    float3  _S1485 = make_float3 (0.0f);
    Shift _S1486 = Shift_x24init_0(_S1485, 0.0f);
    uint _S1487 = first_r_0->path;
    uint _S1488 = extractBits_0(first_r_0->path, 0U, 5U);
    uint _S1489 = extractBits_0(_S1487, 5U, 5U);
    uint _S1490 = extractBits_0(_S1487, 10U, 2U);
    uint _S1491 = extractBits_0(_S1487, 12U, 3U);
    bool passed_0;
    if(replay_2)
    {
        bool _S1492 = _S1491 == 4U;
        uint _S1493 = _slang_select(_S1492, 1U,0U);
        uint _S1494 = _S1488 + _S1493;
        uint _S1495 = (fcptMaxBounces());
        bool _S1496 = _S1491 == 1U;
        if(_S1496)
        {
            passed_0 = true;
        }
        else
        {
            passed_0 = _S1491 == 2U;
        }
        uint _S1497 = _slang_select(passed_0, 1U,0U);
        passed_0 = _S1494 > (_S1495 + _S1497);
    }
    else
    {
        passed_0 = false;
    }
    if(passed_0)
    {
        return _S1486;
    }
    uint _S1498 = _S1489 - 1U;
    bool _S1499 = _S1491 == 3U;
    uint _S1500 = _slang_select(_S1499, 1U,0U);
    uint _S1501 = _S1488 + _S1500;
    bool _S1502 = _S1490 == 0U;
    uint _S1503 = _slang_select(_S1502, _S1501,_S1498);
    FKHit _S1504 = (fcptReservoirHit((*first_r_0)));
    FKRay ray_3;
    FKHit hit_3;
    float3  scatter_in_0;
    float3  weight_2;
    float3  glowed_0;
    float3  extinction_in_0;
    float g_in_0;
    uint filling_2;
    NEEVertex nee_vertex_1;
    Vertex prev_1;
    Reservoir chain_1;
    float3  _S1505 = first_3->x0;
    float3  _S1506 = first_3->x1 - first_3->x0;
    float3  _S1507 = ((((_S1506)) * make_float3(rnorm3df(((_S1506)).x, ((_S1506)).y, ((_S1506)).z))));
    FKRay _S1508 = Ray_x24init_0(first_3->x1, _S1507);
    ray_3 = _S1508;
    hit_3 = first_3->hit;
    scatter_in_0 = _S1485;
    float3  _S1509 = make_float3 (1.0f);
    weight_2 = _S1509;
    glowed_0 = _S1485;
    extinction_in_0 = _S1485;
    g_in_0 = 0.0f;
    filling_2 = 4294967295U;
    float _S1510 = first_3->spread;
    float _S1511 = first_3->width;
    float _S1512 = length_0(_S1506);
    float width_6 = _S1511 + _S1510 * _S1512;
    NEEVertex _S1513 = NEEVertex_x24init_0(true, 0.0f, _S1485, _S1485, _S1485);
    nee_vertex_1 = _S1513;
    Vertex _S1514 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    prev_1 = _S1514;
    Reservoir _S1515 = (Reservoir{});
    chain_1 = _S1515;
    uint _S1516 = first_r_0->seed;
    (&chain_1)->seed = first_r_0->seed;
    uint _S1517 = extractBits_0(_S1487, 24U, 8U);
    uint strata_1 = insertBits_0(0U, _S1517, 24U, 8U);
    (&chain_1)->path = strata_1;
    (&ray_3)->origin = _S1505;
    (&hit_3)->distance = _S1512;
    FKMedium _S1518 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_3)->distance), (&filling_2)));
    uint _S1519 = filling_2;
    bool _S1520 = (fcptVaryingUsed());
    uint _S1521 = _slang_select(_S1520, _S1519,4294967295U);
    filling_2 = _S1521;
    scatter_in_0 = _S1518.scatter;
    extinction_in_0 = _S1518.extinction;
    g_in_0 = _S1518.g;
    Reservoir _S1522 = chain_1;
    uint _S1523 = filling_2;
    for(;;)
    {
        bool _S1524 = (fcptVaryingUsed());
        if(_S1524)
        {
            passed_0 = _S1523 != 4294967295U;
        }
        else
        {
            passed_0 = false;
        }
        if(passed_0)
        {
            float _S1525 = (fcptMajorant((_S1523)));
            bool _S1526 = _S1525 > 0.0f;
            collides_0 = _S1526;
        }
        else
        {
            bool _S1527 = any_1(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1527;
        }
        if(replay_2)
        {
            turned_1 = 4294967295U == _S1503;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1490 == 1U;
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
            ended_0 = _S1486;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1510;
            width_3 = _S1511;
            density_11 = 1.0f;
            throughput_3 = _S1509;
            b_6 = 4294967295U;
            passed_0 = true;
            break;
        }
        bool _S1528 = (&prev_1)->rough;
        if(_S1528)
        {
            turned_1 = !collides_0;
        }
        else
        {
            turned_1 = false;
        }
        (&prev_1)->rough = turned_1;
        uint _S1529 = stream(_S1516, 384U);
        uint tracking_0 = _S1529;
        weight_2 = _S1509;
        glowed_0 = _S1485;
        b_6 = 4294967295U;
        spectral_weight_1 = _S1509;
        density_11 = 1.0f;
        spread_1 = _S1510;
        width_3 = _S1511;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_3)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1484 = int(1);
                break;
            }
            float _S1530 = (&hit_3)->distance;
            if(passed_0)
            {
                float3  _S1531 = (&ray_3)->origin;
                float3  _S1532 = (&ray_3)->unit_direction;
                float _S1533 = (&hit_3)->distance;
                bool _S1534 = b_6 == 4294967295U;
                uint _S1535 = _slang_select(_S1534, 0U,b_6);
                uint _S1536 = (&prev_1)->lobe;
                uint _S1537 = _slang_select(_S1534, 3U,_S1536);
                float _S1538 = (fcptTrackMedium((_S1523), (_S1531), (_S1532), (_S1533), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1535), (_S1537), (_S1534)));
                wavelength_15 = _S1538;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1539 = noiseAddress(_S1516, b_6);
                    Random _S1540 = draw(_S1539, 10U);
                    float _S1541 = 3.0f * _S1540.value;
                    uint _S1542 = (U32_min((uint(_S1541)), (2U)));
                    float _S1543 = - (F32_log((1.0f - (_S1541 - float(_S1542))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1542);
                    wavelength_15 = _S1543;
                }
                else
                {
                    wavelength_15 = _S1530;
                }
            }
            bool _S1544 = !(wavelength_15 < ((&hit_3)->distance));
            if(_S1544)
            {
                _S1484 = int(1);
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
                uint _S1545 = b_6 + 1U;
                uint _S1546 = (fcptMaxBounces());
                is_inside_6 = _S1545 <= _S1546;
            }
            else
            {
                is_inside_6 = false;
            }
            if(is_inside_6)
            {
                float3  _S1547 = pathColor(spectral_weight_1 * glowed_0, _S1509, 0.0f);
                float3  _S1548 = _S1547 / make_float3 (density_11);
                float3  _S1549 = sel_5->glow + _S1548;
                sel_5->glow = _S1549;
            }
            else
            {
            }
            glowed_0 = _S1485;
            uint b_8 = b_6 + 1U;
            uint _S1550 = (fcptMaxBounces());
            bool _S1551 = b_8 > _S1550;
            if(_S1551)
            {
                _S1484 = int(0);
                ended_0 = _S1486;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_8;
                break;
            }
            float3  _S1552 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1552;
            bool _S1553 = !passed_0;
            if(_S1553)
            {
                float3  _S1554 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1555 = spectral_weight_1 * _S1554;
                throughput_3 = _S1555;
            }
            else
            {
                float3  _S1556 = spectral_weight_1 * weight_2;
                throughput_3 = _S1556;
            }
            uint _S1557 = stream(_S1516, b_8 + 320U);
            tracking_0 = _S1557;
            weight_2 = _S1509;
            float width_7 = width_3 + spread_1 * wavelength_15;
            float _S1558 = spread_1 + 3.14159274101257324f;
            bool _S1559 = !replay_2;
            if(_S1559)
            {
                viewed_0 = true;
            }
            else
            {
                bool _S1560 = b_8 == _S1503;
                if(_S1560)
                {
                    viewed_0 = _S1553;
                }
                else
                {
                    viewed_0 = false;
                }
            }
            if(viewed_0)
            {
                float3  _S1561 = (&ray_3)->origin;
                float3  _S1562 = (&ray_3)->unit_direction;
                float3  _S1563 = (&ray_3)->unit_direction;
                uint _S1564 = noiseAddress(_S1516, b_8);
                float3  _S1565 = extinction_in_0;
                float3  _S1566 = extinction_in_0;
                uint2  _S1567 = make_uint2 (_S1523);
                float3  _S1568 = (&ray_3)->unit_direction;
                uint _S1569 = arrivalLobe_0(b_8, (&prev_1)->lobe);
                FKHit _S1570 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1571 = _S1570;
                ShadowContext _S1572 = ShadowContext_x24init_0(_S1565, _S1566, _S1567, _S1568, b_8, _S1569, false, wavelength_15, width_7, &_S1571, false);
                ShadowContext _S1573 = _S1572;
                TreeSample _S1574 = sampleLightTree_0(_S1561, _S1562, _S1563, 0.0f, true, _S1564, &_S1573);
                float _S1575 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1574.dir));
                uint _S1576 = (fcptMaxBounces());
                bool _S1577 = b_8 < _S1576;
                if(_S1577)
                {
                    _S1481 = (_S1574.density) > 0.0f;
                }
                else
                {
                    _S1481 = false;
                }
                float _S1578 = _slang_select(_S1481, _S1575,0.0f);
                float3  _S1579 = throughput_3 * _S1574.radiance;
                float _S1580 = powerHeuristic(_S1574.density, _S1578);
                float3  _S1581 = pathColor(_S1579 * make_float3 (_S1575 * _S1580), _S1509, 0.0f);
                chain_throughput_1 = _S1581;
            }
            else
            {
                chain_throughput_1 = _S1485;
            }
            if(replay_2)
            {
                _S1481 = b_8 == _S1503;
            }
            else
            {
                _S1481 = false;
            }
            if(_S1481)
            {
                bool _S1582 = _S1490 == 2U;
                if(_S1582)
                {
                    float _S1583 = resamplingTarget(chain_throughput_1);
                    passed_0 = _S1583 > 0.0f;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    Shift _S1584 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1484 = int(0);
                    ended_0 = _S1584;
                    wavelength_15 = _S1558;
                    threshold_0 = width_7;
                    layer_1 = b_8;
                    break;
                }
                _S1484 = int(0);
                ended_0 = _S1486;
                wavelength_15 = _S1558;
                threshold_0 = width_7;
                layer_1 = b_8;
                break;
            }
            if(replay_2)
            {
                uint _S1585 = (fcptMaxBounces());
                _S1482 = b_8 >= _S1585;
            }
            else
            {
                _S1482 = false;
            }
            if(_S1482)
            {
                _S1484 = int(0);
                ended_0 = _S1486;
                wavelength_15 = _S1558;
                threshold_0 = width_7;
                layer_1 = b_8;
                break;
            }
            if(_S1559)
            {
                Reservoir candidate_3 = _S1522;
                uint _S1586 = extractBits_0(_S1522.path, 24U, 8U);
                uint _S1587 = insertBits_0(0U, _S1586, 24U, 8U);
                uint _S1588 = extractBits_0(_S1522.path, 10U, 2U);
                bool _S1589 = _S1588 == 1U;
                if(_S1589)
                {
                    float3  _S1590 = safeDivide(chain_throughput_1, _S1485);
                    (&candidate_3)->radiance = _S1590;
                }
                else
                {
                    uint _S1591 = insertBits_0(_S1587, b_8 + 1U, 5U, 5U);
                    uint _S1592 = insertBits_0(_S1591, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1592;
                }
                Reservoir _S1593 = withEnd(candidate_3, 0U, b_8, chain_throughput_1);
                offer(sel_5, _S1593, chain_throughput_1 * make_float3 (scale_6) / make_float3 (density_11));
                float _S1594 = survivalProbability(abs_0(throughput_3), density_11);
                uint _S1595 = (fcptMaxBounces());
                bool _S1596 = b_8 >= _S1595;
                if(_S1596)
                {
                    _S1483 = true;
                }
                else
                {
                    bool _S1597 = _S1594 < 1.0f;
                    if(_S1597)
                    {
                        uint _S1598 = noiseAddress(_S1516, b_8);
                        Random _S1599 = draw(_S1598, 8U);
                        _S1483 = _S1594 < (_S1599.value);
                    }
                    else
                    {
                        _S1483 = false;
                    }
                }
                if(_S1483)
                {
                    _S1484 = int(0);
                    ended_0 = _S1486;
                    wavelength_15 = _S1558;
                    threshold_0 = width_7;
                    layer_1 = b_8;
                    break;
                }
                float _S1600 = density_11 * _S1594;
                density_11 = _S1600;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1601 = noiseAddress(_S1516, b_8);
            float3  _S1602 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1601, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1602;
            NEEVertex _S1603 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1485, (&ray_3)->origin);
            nee_vertex_1 = _S1603;
            Vertex _S1604 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1604;
            float _S1605 = (&prev_1)->pdf;
            FKRay _S1606 = ray_3;
            FKHit _S1607 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1608 = (fcptTraverseInstanceBVH((_S1606), (true), (4.294967296e+09f), (false), (_S1607), (false)));
            hit_3 = _S1608;
            b_6 = b_8;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1558;
            width_3 = width_7;
            sky_pdf_1 = _S1605;
        }
        if(_S1484 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_6 = layer_1;
            passed_0 = true;
            break;
        }
        ended_0 = _S1486;
        throughput_3 = spectral_weight_1;
        passed_0 = false;
        break;
    }
    if(passed_0)
    {
        return ended_0;
    }
    bool _S1609 = b_6 == 4294967295U;
    bool _S1610 = ((&hit_3)->instance_index) == 4294967295U;
    if(_S1610)
    {
        Reservoir _S1611 = chain_1;
        FKRay _S1612 = ray_3;
        Vertex _S1613 = prev_1;
        NEEVertex _S1614 = nee_vertex_1;
        Shift _S1615 = escape_0(first_r_0, replay_2, _S1503, _S1490, _S1488, _S1491, scale_6, strata_1, &_S1611, _S1485, b_6, &_S1612, throughput_3, density_11, &_S1613, &_S1614, sky_pdf_1, _S1509, 0.0f, sel_5);
        return _S1615;
    }
    FKHit _S1616 = hit_3;
    uint _S1617 = filling_2;
    float3  _S1618 = scatter_in_0;
    float3  _S1619 = extinction_in_0;
    float3  _S1620 = weight_2;
    float3  _S1621 = glowed_0;
    float3  _S1622 = (&ray_3)->origin + make_float3 (_S1616.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1622;
    bool _S1623 = (fcptVaryingUsed());
    if(_S1623)
    {
        passed_0 = _S1617 != 4294967295U;
    }
    else
    {
        passed_0 = false;
    }
    if(passed_0)
    {
        bool _S1624 = !replay_2;
        if(_S1624)
        {
            float3  _S1625 = pathColor(throughput_3 * _S1621, _S1509, 0.0f);
            float3  _S1626 = _S1625 / make_float3 (density_11);
            float3  _S1627 = sel_5->glow + _S1626;
            sel_5->glow = _S1627;
        }
        else
        {
        }
        float3  _S1628 = throughput_3 * _S1620;
        throughput_3 = _S1628;
    }
    else
    {
        bool _S1629 = any_1(_S1619 > _S1485);
        if(_S1629)
        {
            float3  _S1630 = flightWeight_0(_S1618, _S1619, _S1616.distance, false);
            float3  _S1631 = throughput_3 * _S1630;
            throughput_3 = _S1631;
        }
        else
        {
        }
    }
    float width_8 = width_3 + spread_1 * _S1616.distance;
    float2  _S1632 = first_3->raster;
    uint _S1633 = b_6 + 1U;
    float2  raster_1 = _S1632;
    b_6 = _S1633;
    width_3 = width_8;
    layer_1 = 0U;
    passed_0 = false;
    wavelength_15 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_6 = false;
    spectral_weight_1 = _S1509;
    chain_throughput_1 = _S1485;
    float3  reconnection_0 = _S1485;
    viewed_0 = _S1609;
    for(;;)
    {
        float2  _S1634 = make_float2 (-1.0f);
        bool _S1635 = (fcptLampsUsed());
        if(_S1635)
        {
            collides_0 = ((&hit_3)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_2)
        {
            _S1481 = _S1490 == 1U;
        }
        else
        {
            _S1481 = false;
        }
        if(_S1481)
        {
            _S1482 = b_6 == _S1489;
        }
        else
        {
            _S1482 = false;
        }
        if(_S1482)
        {
            bool _S1636 = ((&hit_3)->instance_index) != (_S1504.instance_index);
            if(_S1636)
            {
                _S1483 = true;
            }
            else
            {
                _S1483 = ((&hit_3)->triangle_index) != (_S1504.triangle_index);
            }
        }
        else
        {
            _S1483 = false;
        }
        if(_S1483)
        {
            return _S1486;
        }
        FKMedium _S1637 = Medium_x24init_0(_S1485, _S1485, 0.0f);
        BSDFMaterial _S1638 = Material_x24init_0(_S1485, _S1485, 0.0f, 0.0f, 0.0f, 0.0f, _S1485, _S1509, 1.0f, _S1485, _S1485, 0.5f, 0.0f, 0.0f, _S1485, 0.0f, _S1485, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1509, _S1485);
        FKMedium _S1639 = _S1637;
        FKSurface _S1640 = Surface_x24init_0(_S1485, _S1485, 0.0f, &_S1638, false, 0U, 1.0f, false, &_S1639, 4294967295U, _S1485, 0U, 0U);
        FKSurface surface_12 = _S1640;
        bool _S1641 = !collides_0;
        bool scatter_2;
        bool is_inside_7;
        float3  throughput_4;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1641)
        {
            uint _S1642 = noiseAddress(_S1516, b_6);
            uint _S1643 = arrivalLobe_0(b_6, (&prev_1)->lobe);
            FKSurface _S1644 = (fcptSurfaceAtPath((hit_3), ((&ray_3)->origin), (_S1642), (width_3), (layer_1), (b_6), (_S1643), ((&ray_3)->unit_direction), (raster_1)));
            surface_12 = _S1644;
            float3  _S1645 = (&(&surface_12)->material)->emissive;
            float3  _S1646 = _slang_select(passed_0, _S1485,_S1645);
            (&(&surface_12)->material)->emissive = _S1646;
            uint _S1647 = noiseAddress(_S1516, b_6);
            Random _S1648 = draw(_S1647, 9U);
            FKSurface _S1649 = surface_12;
            FKSurface _S1650 = uncovered_0(&_S1649, _S1648.value);
            surface_12 = _S1650;
            float3  _S1651 = (&surface_12)->smooth_n;
            float _S1652 = facingSign((&(&surface_12)->material)->transmission, (&surface_12)->geometry_n, (&ray_3)->unit_direction);
            bool _S1653 = _S1652 < 0.0f;
            bool _S1654 = ((&(&surface_12)->material)->transmission) > 0.0f;
            if(_S1654)
            {
                bool _S1655 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_12)->geometry_n);
                scatter_2 = _S1655;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1656 = surface_12;
            FKSurface _S1657 = facingRay_0(&_S1656, (&ray_3)->unit_direction);
            surface_12 = _S1657;
            if(passed_0)
            {
                bool _S1658 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_12)->geometry_n);
                is_inside_7 = _S1658;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1659 = (&hit_3)->distance;
                float3  _S1660 = (&(&surface_12)->material)->absorption;
                float _S1661 = upsample((&(&surface_12)->material)->absorption, wavelength_15);
                float3  _S1662 = make_float3 (_S1661);
                bool _S1663 = wavelength_15 > 0.0f;
                float3  _S1664 = _slang_select(_S1663, _S1662,_S1660);
                float3  _S1665 = beerLambert(_S1659, _S1664);
                float3  _S1666 = throughput_3 * _S1665;
                throughput_4 = _S1666;
            }
            else
            {
                throughput_4 = throughput_3;
            }
            bool _S1667 = !(&surface_12)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_12)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_3)->distance * (&hit_3)->distance);
            bool _S1668 = b_6 == _S1633;
            if(_S1668)
            {
                float _S1669 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1669;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1670 = geometry_density_0;
            scatter_2 = _S1667;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1670;
            front_n_0 = _S1651;
            turned_1 = _S1653;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_4 = throughput_3;
            front_n_0 = _S1485;
            is_inside_7 = is_inside_6;
        }
        bool _S1671;
        if(scatter_2)
        {
            _S1671 = (&prev_1)->rough;
        }
        else
        {
            _S1671 = false;
        }
        bool _S1672;
        if(_S1671)
        {
            _S1672 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1672 = false;
        }
        float _S1673 = dot_0((&surface_12)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1674 = (fcptDispersionUsed());
        bool _S1675;
        if(_S1674)
        {
            _S1675 = wavelength_15 == 0.0f;
        }
        else
        {
            _S1675 = false;
        }
        bool _S1676;
        if(_S1675)
        {
            _S1676 = scatter_2;
        }
        else
        {
            _S1676 = false;
        }
        bool _S1677;
        if(_S1676)
        {
            bool _S1678 = dispersive((&surface_12)->material);
            _S1677 = _S1678;
        }
        else
        {
            _S1677 = false;
        }
        float3  throughput_5;
        if(_S1677)
        {
            uint _S1679 = stream(_S1516, 512U);
            Random _S1680 = pcg(_S1679);
            uint _S1681 = extractBits_0(_S1487, 25U, 7U);
            float _S1682 = (float(_S1681) + _S1680.value) / 128.0f;
            uint _S1683 = extractBits_0(_S1487, 24U, 1U);
            bool _S1684 = _S1683 == 1U;
            float _S1685 = _slang_select(_S1684, _S1682,_S1680.value);
            float2  _S1686 = sampleWavelength(_S1685);
            float wavelength_16 = _S1686.x;
            float3  _S1687 = wavelengthWeights(wavelength_16);
            float3  _S1688 = _S1687 / make_float3 (_S1686.y);
            float _S1689 = upsample(throughput_4, wavelength_16);
            float3  _S1690 = make_float3 (_S1689);
            float _S1691 = upsample(scatter_in_0, wavelength_16);
            float3  _S1692 = make_float3 (_S1691);
            scatter_in_0 = _S1692;
            float _S1693 = upsample(extinction_in_0, wavelength_16);
            float3  _S1694 = make_float3 (_S1693);
            extinction_in_0 = _S1694;
            wavelength_15 = wavelength_16;
            throughput_5 = _S1690;
            spectral_weight_1 = _S1688;
        }
        else
        {
            throughput_5 = throughput_4;
        }
        BSDFMaterial material_31 = pathMaterial((&surface_12)->material, wavelength_15);
        bool _S1695 = (fcptHairUsed());
        bool _S1696;
        if(_S1695)
        {
            _S1696 = (dot_0((&surface_12)->hair, (&surface_12)->hair)) > 0.0f;
        }
        else
        {
            _S1696 = false;
        }
        bool _S1697;
        if(_S1696)
        {
            _S1697 = true;
        }
        else
        {
            BSDFMaterial _S1698 = material_31;
            bool _S1699 = isTranslucent_0(&_S1698);
            _S1697 = _S1699;
        }
        bool _S1700;
        if(_S1697)
        {
            _S1700 = true;
        }
        else
        {
            bool _S1701 = (material_31.transmission) > 0.0f;
            if(_S1701)
            {
                uint _S1702 = (fcptLayers((hit_3)));
                _S1700 = _S1702 == 1U;
            }
            else
            {
                _S1700 = false;
            }
        }
        float2  _S1703 = wavelengthEta(material_31, _S1673, wavelength_15);
        Facets facets_8;
        if(_S1696)
        {
            Facets _S1704 = Facets_x24init_0(_S1485, _S1485);
            facets_8 = _S1704;
        }
        else
        {
            Facets _S1705 = drawFacets((&ray_3)->unit_direction, (&surface_12)->smooth_n, material_31, (&surface_12)->random_state);
            facets_8 = _S1705;
        }
        bool _S1706 = ((&surface_12)->closure_count) >= 2U;
        bool nee_1;
        if(scatter_2)
        {
            uint _S1707 = (fcptMaxBounces());
            nee_1 = b_6 <= _S1707;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1708;
        if(nee_1)
        {
            _S1708 = _S1706;
        }
        else
        {
            _S1708 = false;
        }
        bool nee_2;
        if(_S1708)
        {
            bool _S1709 = closuresNEE((&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_15, _S1673, _S1703.x, _S1703.y);
            nee_2 = _S1709;
        }
        else
        {
            if(nee_1)
            {
                bool _S1710 = neeDecision(material_31, _S1673, _S1703.x, _S1703.y);
                nee_2 = _S1710;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1711;
        if(passed_0)
        {
            _S1711 = true;
        }
        else
        {
            _S1711 = layer_1 != 0U;
        }
        bool nee_3;
        if(_S1711)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1712 = emitted_0(material_31.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1713 = arrivalLobe_0(b_6, (&prev_1)->lobe);
            float3  _S1714 = (fcptCalculatePointLightContrib(((&hit_3)->instance_index), ((&ray_3)->unit_direction), (b_6), (_S1713), ((&hit_3)->distance)));
            emission_0 = _S1714;
        }
        else
        {
            emission_0 = _S1712;
        }
        bool _S1715 = !replay_2;
        bool _S1716;
        if(_S1715)
        {
            _S1716 = true;
        }
        else
        {
            _S1716 = b_6 >= _S1503;
        }
        bool _S1717;
        if(_S1716)
        {
            float _S1718 = rgb_to_greyscale(emission_0);
            _S1717 = _S1718 > 0.0f;
        }
        else
        {
            _S1717 = false;
        }
        float3  emission_1;
        if(_S1717)
        {
            NEEVertex _S1719 = nee_vertex_1;
            FKHit _S1720 = hit_3;
            float _S1721 = emissionWeight_1(&_S1719, &_S1720, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1721);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1722;
        if(replay_2)
        {
            _S1722 = _S1490 == 1U;
        }
        else
        {
            _S1722 = false;
        }
        bool _S1723;
        if(_S1722)
        {
            _S1723 = b_6 > _S1489;
        }
        else
        {
            _S1723 = false;
        }
        bool _S1724;
        if(_S1723)
        {
            _S1724 = b_6 == _S1488;
        }
        else
        {
            _S1724 = false;
        }
        bool _S1725;
        if(_S1724)
        {
            bool _S1726 = _S1491 == 1U;
            if(_S1726)
            {
                _S1725 = true;
            }
            else
            {
                _S1725 = _S1491 == 2U;
            }
        }
        else
        {
            _S1725 = false;
        }
        if(_S1725)
        {
            bool _S1727 = collides_0 != (_S1491 == 2U);
            if(_S1727)
            {
                return _S1486;
            }
            float3  _S1728 = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1728 / make_float3 (first_r_0->jac), density_11 / first_r_0->jac);
        }
        uint _S1729 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1730 = _S1729 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1731 = insertBits_0(strata_1, b_6, 5U, 5U);
        uint _S1732 = insertBits_0(_S1731, 1U, 10U, 2U);
        uint _S1733 = insertBits_0(_S1732, (&prev_1)->lobe, 15U, 3U);
        bool _S1734 = (&prev_1)->inside;
        uint _S1735 = _slang_select(_S1734, 1U,0U);
        uint _S1736 = insertBits_0(_S1733, _S1735, 22U, 1U);
        (&here_0)->path = _S1736;
        uint _S1737 = (&here_0)->path;
        bool _S1738 = wavelength_15 > 0.0f;
        uint _S1739 = _slang_select(_S1738, 1U,0U);
        uint _S1740 = insertBits_0(_S1737, _S1739, 23U, 1U);
        (&here_0)->path = _S1740;
        float _S1741 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1741;
        fcptWithReservoirHit((&here_0), (&hit_3));
        bool _S1742;
        if(replay_2)
        {
            _S1742 = _S1490 == 1U;
        }
        else
        {
            _S1742 = false;
        }
        bool _S1743;
        if(_S1742)
        {
            _S1743 = b_6 == _S1489;
        }
        else
        {
            _S1743 = false;
        }
        bool _S1744 = b_6 == _S1503;
        bool _S1745;
        if(_S1744)
        {
            bool _S1746 = !scatter_2;
            if(_S1746)
            {
                _S1745 = true;
            }
            else
            {
                bool _S1747 = _S1490 != 1U;
                if(_S1747)
                {
                    _S1745 = _S1490 != 3U;
                }
                else
                {
                    _S1745 = false;
                }
            }
        }
        else
        {
            _S1745 = false;
        }
        bool _S1748;
        if(_S1745)
        {
            _S1748 = _S1490 == 2U;
        }
        else
        {
            _S1748 = false;
        }
        bool _S1749;
        if(_S1748)
        {
            _S1749 = !_S1672;
        }
        else
        {
            _S1749 = false;
        }
        bool _S1750;
        if(_S1749)
        {
            _S1750 = _S1491 != 4U;
        }
        else
        {
            _S1750 = false;
        }
        bool _S1751 = _S1489 == _S1488;
        bool _S1752;
        if(_S1751)
        {
            _S1752 = _S1491 == 0U;
        }
        else
        {
            _S1752 = false;
        }
        bool _S1753;
        if(_S1752)
        {
            _S1753 = ((&hit_3)->instance_index) == (_S1504.instance_index);
        }
        else
        {
            _S1753 = false;
        }
        bool _S1754;
        if(_S1753)
        {
            _S1754 = ((&hit_3)->triangle_index) == (_S1504.triangle_index);
        }
        else
        {
            _S1754 = false;
        }
        bool _S1755;
        if(_S1754)
        {
            _S1755 = _S1672;
        }
        else
        {
            _S1755 = false;
        }
        bool _S1756 = _slang_select(_S1743, _S1755,_S1750);
        bool _S1757;
        if(nee_3)
        {
            _S1757 = _slang_select(replay_2, _S1756,scatter_2);
        }
        else
        {
            _S1757 = false;
        }
        TreeSample _S1758 = TreeSample_x24init_0(_S1485, _S1485, 0.0f, 0U);
        uint2  _S1759 = make_uint2 (0U);
        float2  _S1760 = make_float2 (0.0f);
        FKHit _S1761 = Hit_x24init_0(_S1760, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1762 = _S1761;
        ShadowContext _S1763 = ShadowContext_x24init_0(_S1485, _S1485, _S1759, _S1485, 0U, 0U, false, 0.0f, 0.0f, &_S1762, false);
        bool _S1764;
        if(nee_3)
        {
            _S1764 = _S1716;
        }
        else
        {
            _S1764 = false;
        }
        ShadowContext context_5;
        if(_S1764)
        {
            uint _S1765 = arrivalLobe_0(b_6, (&prev_1)->lobe);
            FKMedium _S1766 = (fcptOutsideMedium((hit_3)));
            FKSurface _S1767 = surface_12;
            FKHit _S1768 = hit_3;
            FKMedium _S1769 = _S1766;
            ShadowContext _S1770 = shadowContext_0(&_S1767, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_6, _S1765, (&hit_3)->distance, width_3, &_S1768, _S1696, &_S1769);
            context_5 = _S1770;
        }
        else
        {
            context_5 = _S1763;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1757)
        {
            float3  light_n_0 = (&surface_12)->smooth_n;
            float3  _S1771 = _slang_select(_S1696, _S1485,light_n_0);
            uint _S1772 = noiseAddress(_S1516, b_6);
            ShadowContext _S1773 = context_5;
            TreeSample _S1774 = sampleLightTree_0((&ray_3)->origin, _S1771, (&surface_12)->geometry_n, (&surface_12)->geometry_offset, _S1700, _S1772, &_S1773);
            bool _S1775 = any_1((_S1774.radiance) != _S1485);
            if(_S1775)
            {
                uint _S1776 = (fcptMaxBounces());
                bool _S1777 = b_6 < _S1776;
                if(_S1696)
                {
                    FKSurface _S1778 = surface_12;
                    TreeSample _S1779 = _S1774;
                    float3  _S1780 = hairLight_0(&_S1778, (&ray_3)->unit_direction, &_S1779, _S1777);
                    lit_0 = _S1780;
                }
                else
                {
                    if(_S1706)
                    {
                        TreeSample _S1781 = _S1774;
                        FKSurface _S1782 = surface_12;
                        float3  _S1783 = closuresLight_0((&ray_3)->unit_direction, &_S1781, &_S1782, wavelength_15, _S1703, _S1777);
                        lit_0 = _S1783;
                    }
                    else
                    {
                        float _S1784 = _S1703.x;
                        float _S1785 = _S1703.y;
                        TreeSample _S1786 = _S1774;
                        BSDFMaterial _S1787 = material_31;
                        Facets _S1788 = facets_8;
                        float3  _S1789 = lightBSDF_0((&ray_3)->unit_direction, &_S1786, (&surface_12)->smooth_n, (&surface_12)->geometry_n, &_S1787, _S1784, _S1785, _S1777, &_S1788);
                        lit_0 = _S1789;
                    }
                }
            }
            else
            {
                lit_0 = _S1485;
            }
            light_4 = _S1774;
        }
        else
        {
            light_4 = _S1758;
            lit_0 = _S1485;
        }
        bool _S1790;
        bool viewed_1;
        bool _S1791;
        bool refracted_9;
        bool _S1792;
        bool _S1793;
        float3  throughput_6;
        float density_13;
        if(_S1743)
        {
            bool _S1794 = !_S1672;
            if(_S1794)
            {
                return _S1486;
            }
            uint _S1795 = extractBits_0(_S1487, 23U, 1U);
            bool _S1796 = _S1738 != (_S1795 == 1U);
            if(_S1796)
            {
                return _S1486;
            }
            float3  throughput_7 = throughput_5 * make_float3 (geometry_density_0);
            float density_14 = density_11 * geometry_density_0;
            if(_S1751)
            {
                _S1790 = _S1491 == 1U;
            }
            else
            {
                _S1790 = false;
            }
            if(_S1790)
            {
                float3  _S1797 = pathColor(throughput_7 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1797 / make_float3 (first_r_0->jac), density_14 / first_r_0->jac);
            }
            if(_S1751)
            {
                viewed_1 = _S1491 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1798 = !nee_3;
                if(_S1798)
                {
                    passed_0 = true;
                }
                else
                {
                    float _S1799 = rgb_to_greyscale(light_4.radiance);
                    passed_0 = !(_S1799 > 0.0f);
                }
                if(passed_0)
                {
                    return _S1486;
                }
                float3  _S1800 = pathColor(throughput_7 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1800 / make_float3 (first_r_0->jac), density_14 / first_r_0->jac);
            }
            if(_S1751)
            {
                _S1791 = _S1491 == 4U;
            }
            else
            {
                _S1791 = false;
            }
            if(_S1791)
            {
                bool _S1801 = !nee_3;
                if(_S1801)
                {
                    return _S1486;
                }
                if(_S1696)
                {
                    Facets _S1802 = drawFacets((&ray_3)->unit_direction, (&surface_12)->smooth_n, material_31, (&surface_12)->random_state);
                    facets_8 = _S1802;
                }
                if(_S1706)
                {
                    float _S1803 = _S1703.x;
                    float _S1804 = _S1703.y;
                    float _S1805 = environmentPdf_0(first_r_0->dir);
                    float3  _S1806 = closuresSky_0((&ray_3)->unit_direction, first_r_0->dir, (&surface_12)->smooth_n, (&surface_12)->geometry_n, (&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_15, _S1803, _S1804, is_inside_7, (&surface_12)->random_state, _S1805, b_6 + 1U);
                    float3  _S1807 = pathColor(throughput_7 * (_S1806 * first_r_0->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1807 / make_float3 (first_r_0->jac), density_14 / first_r_0->jac);
                }
                bool _S1808 = (fcptWorldReadsPath());
                if(_S1808)
                {
                    float3  _S1809 = first_r_0->dir;
                    float _S1810 = environmentPdf_0(first_r_0->dir);
                    FKSurface _S1811 = surface_12;
                    BSDFMaterial _S1812 = material_31;
                    Facets _S1813 = facets_8;
                    FixedArray<float3 , 6>  terms_7;
                    FixedArray<float, 6>  pdfs_9;
                    float3  _S1814 = skyLobes_0((&ray_3)->unit_direction, _S1809, &_S1811, &_S1812, _S1703, is_inside_7, &_S1813, _S1810, &terms_7, &pdfs_9);
                    uint _S1815 = b_6 + 1U;
                    FixedArray<float3 , 6>  _S1816 = terms_7;
                    FixedArray<float, 6>  _S1817 = pdfs_9;
                    float3  _S1818 = skyColor_0(_S1809, &_S1816, &_S1817, _S1815);
                    float3  _S1819 = pathColor(throughput_7 * (_S1818 * first_r_0->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1819 / make_float3 (first_r_0->jac), density_14 / first_r_0->jac);
                }
                float _S1820 = environmentPdf_0(first_r_0->dir);
                float3  _S1821 = skyBSDF((&ray_3)->unit_direction, first_r_0->dir, surface_12, material_31, _S1703, is_inside_7, facets_8, _S1820);
                float3  _S1822 = pathColor(throughput_7 * _S1821 * first_r_0->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1822 / make_float3 (first_r_0->jac), density_14 / first_r_0->jac);
            }
            uint _S1823 = extractBits_0(_S1487, 21U, 1U);
            bool _S1824 = nee_3 != (_S1823 == 1U);
            if(_S1824)
            {
                return _S1486;
            }
            throughput_6 = throughput_7;
            density_13 = density_14;
        }
        else
        {
            if(replay_2)
            {
                _S1790 = _S1744;
            }
            else
            {
                _S1790 = false;
            }
            if(_S1790)
            {
                bool _S1825 = !scatter_2;
                if(_S1825)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1826 = _S1490 != 1U;
                    if(_S1826)
                    {
                        viewed_1 = _S1490 != 3U;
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
                bool _S1827 = _S1490 == 2U;
                if(_S1827)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S1672;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = _S1491 == 4U;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    if(_S1696)
                    {
                        return _S1486;
                    }
                    uint _S1828 = noiseAddress(_S1516, b_6);
                    FKRay _S1829 = ray_3;
                    FKSurface _S1830 = surface_12;
                    Facets _S1831 = facets_8;
                    ShadowContext _S1832 = context_5;
                    SkySample _S1833 = sampleSky_0(&_S1829, &_S1830, wavelength_15, _S1703, is_inside_7, _S1828, &_S1831, &_S1832);
                    float3  _S1834 = pathColor(throughput_5 * _S1833.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1834, 1.0f);
                }
                if(_S1827)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S1672;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float _S1835 = rgb_to_greyscale(light_4.radiance);
                    bool _S1836 = !(_S1835 > 0.0f);
                    if(_S1836)
                    {
                        return _S1486;
                    }
                    float3  _S1837 = pathColor(throughput_5 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1837, 1.0f);
                }
                if(_S1502)
                {
                    passed_0 = _S1491 == 2U;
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
                    float3  _S1838 = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1838, 1.0f);
                }
                if(_S1502)
                {
                    passed_0 = _S1491 == 1U;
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
                    passed_0 = !_S1672;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float3  _S1839 = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1839, 1.0f);
                }
                return _S1486;
            }
            else
            {
                if(_S1715)
                {
                    _S1791 = scatter_2;
                }
                else
                {
                    _S1791 = false;
                }
                if(_S1791)
                {
                    bool _S1840 = b_6 > 0U;
                    if(_S1840)
                    {
                        Reservoir candidate_4 = chain_1;
                        if(_S1730)
                        {
                            float3  _S1841 = safeDivide(throughput_5 * emission_1, chain_throughput_1);
                            (&candidate_4)->radiance = _S1841;
                        }
                        else
                        {
                            if(_S1672)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1842 = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S1843 = withEnd(candidate_4, 1U, b_6, _S1842);
                        offer(sel_5, _S1843, _S1842 * make_float3 (scale_6) / make_float3 (density_11));
                    }
                    else
                    {
                        float3  _S1844 = pathColor(throughput_5 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S1845 = sel_5->glow + _S1844;
                        sel_5->glow = _S1845;
                    }
                    if(nee_3)
                    {
                        float3  _S1846 = pathColor(throughput_5 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_5 = chain_1;
                        if(_S1730)
                        {
                            float3  _S1847 = safeDivide(_S1846, chain_throughput_1);
                            (&candidate_5)->radiance = _S1847;
                        }
                        else
                        {
                            if(_S1672)
                            {
                                candidate_5 = here_0;
                                uint _S1848 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1848;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1849 = insertBits_0(strata_1, b_6 + 1U, 5U, 5U);
                                uint _S1850 = insertBits_0(_S1849, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1850;
                            }
                        }
                        Reservoir _S1851 = withEnd(candidate_5, 0U, b_6, _S1846);
                        offer(sel_5, _S1851, _S1846 * make_float3 (scale_6) / make_float3 (density_11));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1696;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S1852 = environmentMapped_0();
                        _S1792 = _S1852;
                    }
                    else
                    {
                        _S1792 = false;
                    }
                    if(_S1792)
                    {
                        uint _S1853 = (fcptMaxBounces());
                        _S1793 = b_6 < _S1853;
                    }
                    else
                    {
                        _S1793 = false;
                    }
                    if(_S1793)
                    {
                        uint _S1854 = noiseAddress(_S1516, b_6);
                        FKRay _S1855 = ray_3;
                        FKSurface _S1856 = surface_12;
                        Facets _S1857 = facets_8;
                        ShadowContext _S1858 = context_5;
                        SkySample _S1859 = sampleSky_0(&_S1855, &_S1856, wavelength_15, _S1703, is_inside_7, _S1854, &_S1857, &_S1858);
                        float3  _S1860 = pathColor(throughput_5 * _S1859.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1730)
                        {
                            float3  _S1861 = safeDivide(_S1860, chain_throughput_1);
                            (&candidate_6)->radiance = _S1861;
                        }
                        else
                        {
                            if(_S1672)
                            {
                                candidate_6 = here_0;
                                uint _S1862 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1862;
                                (&candidate_6)->dir = _S1859.dir;
                                (&candidate_6)->radiance = _S1859.radiance;
                            }
                            else
                            {
                                uint _S1863 = insertBits_0(strata_1, b_6 + 1U, 5U, 5U);
                                uint _S1864 = insertBits_0(_S1863, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1864;
                            }
                        }
                        Reservoir _S1865 = withEnd(candidate_6, 4U, b_6, _S1860);
                        offer(sel_5, _S1865, _S1860 * make_float3 (scale_6) / make_float3 (density_11));
                    }
                }
            }
            throughput_6 = throughput_5;
            density_13 = density_11;
        }
        if(scatter_2)
        {
            uint _S1866 = (fcptMaxBounces());
            _S1790 = b_6 <= _S1866;
        }
        else
        {
            _S1790 = false;
        }
        bool wrong_side_0;
        bool _S1867;
        bool _S1868;
        bool _S1869;
        bool _S1870;
        bool straight_0;
        bool _S1871;
        bool _S1872;
        bool _S1873;
        bool _S1874;
        bool _S1875;
        bool collides_1;
        bool _S1876;
        bool _S1877;
        bool _S1878;
        bool _S1879;
        bool _S1880;
        bool _S1881;
        bool _S1882;
        bool _S1883;
        bool _S1884;
        bool _S1885;
        bool passes_0;
        uint b_9;
        float3  throughput_8;
        float3  f_15;
        float3  throughput_9;
        float3  throughput_10;
        float sky_pdf_3;
        float spread_4;
        float density_15;
        float density_16;
        if(_S1790)
        {
            if(replay_2)
            {
                viewed_1 = _S1744;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1886 = extractBits_0(_S1487, 15U, 3U);
            uint _S1887 = extractBits_0(_S1487, 18U, 3U);
            uint _S1888 = _slang_select(_S1743, _S1887,_S1886);
            float3  _S1889 = first_r_0->dir;
            bool refracted_10 = _S1888 == 1U;
            SampleBSDF _S1890 = SampleBSDF_x24init_0(_S1485, _S1485, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1890;
            if(_S1706)
            {
                _S1791 = !_S1696;
            }
            else
            {
                _S1791 = false;
            }
            Facets facets_9;
            BSDFMaterial material_32;
            if(_S1791)
            {
                ClosurePick_0 _S1891 = closuresPick_0((&ray_3)->unit_direction, (&surface_12)->smooth_n, (&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_15, (&surface_12)->random_state);
                bool _S1892 = (_S1891.total_4) > 0.0f;
                if(_S1892)
                {
                    material_32 = _S1891.material_25;
                    facets_9 = _S1891.facets_5;
                }
                else
                {
                    material_32 = material_31;
                    facets_9 = facets_8;
                }
                sky_pdf_3 = _S1891.total_4;
            }
            else
            {
                material_32 = material_31;
                sky_pdf_3 = 1.0f;
                facets_9 = facets_8;
            }
            if(viewed_1)
            {
                uint _S1893 = extractBits_0(_S1487, 22U, 1U);
                bool _S1894 = is_inside_7 != (_S1893 == 1U);
                if(_S1894)
                {
                    return _S1486;
                }
                bool _S1895 = _S1490 == 1U;
                if(_S1895)
                {
                    float3  _S1896 = (fcptHitPosition((_S1504)));
                    throughput_8 = _S1896;
                }
                else
                {
                    throughput_8 = reconnection_0;
                }
                if(refracted_10)
                {
                    refracted_9 = true;
                }
                else
                {
                    BSDFMaterial _S1897 = material_32;
                    bool _S1898 = isTranslucent_0(&_S1897);
                    if(_S1898)
                    {
                        refracted_9 = _S1888 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S1899 = (&surface_12)->smooth_n;
                        float3  _S1900 = throughput_8 - (&ray_3)->origin;
                        float3  _S1901 = _slang_select(_S1895, _S1900,_S1889);
                        _S1792 = (dot_0(_S1899, _S1901) * _S1673) < 0.0f;
                    }
                    else
                    {
                        _S1792 = false;
                    }
                    refracted_9 = _S1792;
                }
                if(_S1895)
                {
                    float3  _S1902 = (&ray_3)->origin;
                    float _S1903 = (&surface_12)->geometry_offset;
                    float3  _S1904 = (&surface_12)->smooth_n;
                    float3  _S1905 = - (&surface_12)->smooth_n;
                    bool _S1906 = is_inside_7 != refracted_9;
                    float3  _S1907 = _slang_select(_S1906, _S1905,_S1904);
                    float3  _S1908 = throughput_8 - (_S1902 + make_float3 (_S1903) * _S1907);
                    float3  _S1909 = ((((_S1908)) * make_float3(rnorm3df(((_S1908)).x, ((_S1908)).y, ((_S1908)).z))));
                    f_15 = _S1909;
                }
                else
                {
                    f_15 = _S1889;
                }
                bool _S1910 = !_S1696;
                if(_S1910)
                {
                    bool _S1911 = wrongSide_0(is_inside_7, refracted_9, f_15, (&surface_12)->geometry_n);
                    _S1792 = _S1911;
                }
                else
                {
                    _S1792 = false;
                }
                if(_S1792)
                {
                    return _S1486;
                }
                float3  _S1912 = throughput_8;
                throughput_8 = f_15;
                b_9 = _S1888;
                wrong_side_0 = false;
                f_15 = _S1912;
            }
            else
            {
                bool _S1913 = !_S1743;
                if(_S1913)
                {
                    if(_S1706)
                    {
                        refracted_9 = !_S1696;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1792 = !(sky_pdf_3 > 0.0f);
                    }
                    else
                    {
                        _S1792 = false;
                    }
                    if(_S1792)
                    {
                        if(replay_2)
                        {
                            return _S1486;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1696)
                    {
                        SampleBSDF _S1914 = (fcptSampleHair(((&surface_12)->hair), (material_32.albedo), (material_32.specular_tint), ((&ray_3)->unit_direction), ((&surface_12)->random_state)));
                        bsdf_sampled_0 = _S1914;
                    }
                    else
                    {
                        SampleBSDF _S1915 = sampleBSDF((&ray_3)->unit_direction, (&surface_12)->smooth_n, material_32, _S1703.x, _S1703.y, facets_9, (&surface_12)->random_state, _S1760);
                        bsdf_sampled_0 = _S1915;
                    }
                    if(_S1696)
                    {
                        _S1793 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1793 = false;
                    }
                    if(_S1793)
                    {
                        if(replay_2)
                        {
                            return _S1486;
                        }
                        break;
                    }
                    bool _S1916 = !_S1696;
                    if(_S1916)
                    {
                        bool _S1917 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n);
                        wrong_side_0 = _S1917;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S1867 = (material_32.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1867 = false;
                    }
                    if(_S1867)
                    {
                        _S1868 = (material_32.roughness) > 0.0f;
                    }
                    else
                    {
                        _S1868 = false;
                    }
                    if(_S1868)
                    {
                        float _S1918 = _S1703.x;
                        float _S1919 = _S1703.y;
                        Facets _S1920 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n, material_32, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1921 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n, material_32, _S1918, _S1919, _S1920, (&bsdf_sampled_0)->random_state, _S1760);
                        (&bsdf_sampled_0)->unit_direction = _S1921.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1921.refracted;
                        (&bsdf_sampled_0)->throughput = _S1921.throughput;
                        (&bsdf_sampled_0)->lobe = _S1921.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1922 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n)) * (&surface_12)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1922;
                        }
                    }
                    if(_S1706)
                    {
                        _S1869 = _S1916;
                    }
                    else
                    {
                        _S1869 = false;
                    }
                    if(_S1869)
                    {
                        float3  _S1923 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_3);
                        (&bsdf_sampled_0)->throughput = _S1923;
                    }
                    uint _S1924 = (&bsdf_sampled_0)->lobe;
                    float3  _S1925 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1926 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1927 = (&bsdf_sampled_0)->pdf;
                    float _S1928 = _slang_select(wrong_side_0, 0.0f,_S1927);
                    (&lobe_5)->pdf = _S1928;
                    throughput_8 = _S1925;
                    b_9 = _S1924;
                    refracted_9 = _S1926;
                }
                else
                {
                    throughput_8 = _S1889;
                    b_9 = _S1888;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1792 = true;
            }
            else
            {
                _S1792 = _S1743;
            }
            float3  chain_throughput_2;
            if(_S1792)
            {
                if(_S1696)
                {
                    SampleBSDF _S1929 = (fcptConnectHair(((&surface_12)->hair), (material_32.albedo), (material_32.specular_tint), ((&ray_3)->unit_direction), (throughput_8)));
                    lobe_5 = _S1929;
                }
                else
                {
                    bool _S1930 = !_S1706;
                    if(_S1930)
                    {
                        _S1793 = true;
                    }
                    else
                    {
                        _S1793 = sky_pdf_3 > 0.0f;
                    }
                    if(_S1793)
                    {
                        float3  _S1931 = (&ray_3)->unit_direction;
                        float3  _S1932 = negate_0(_S1931);
                        float _S1933 = sign_0(_S1673);
                        float3  _S1934 = (&surface_12)->smooth_n * make_float3 (_S1933);
                        float _S1935 = dot_0(_S1934, throughput_8);
                        float _S1936 = material_32.roughness;
                        float _S1937 = _S1936 * _S1936;
                        AnisotropicFrame _S1938 = anisotropicFrame(material_32, _S1934);
                        SheenProfile _S1939 = sheenProfile(_S1932, _S1934, material_32);
                        CoatFrame _S1940 = coatFrame(material_32, _S1934);
                        float3  _S1941 = coatSeries(_S1940, material_32);
                        float3  _S1942 = reflectedHalf(_S1931, throughput_8);
                        bool _S1943 = b_9 == 1U;
                        if(_S1943)
                        {
                            float3  _S1944 = refractedHalf(_S1931, throughput_8, (&surface_12)->smooth_n, _S1703.x, _S1703.y);
                            throughput_9 = _S1944;
                        }
                        else
                        {
                            throughput_9 = _S1942;
                        }
                        Facets _S1945 = facets_9;
                        float3  _S1946 = facets_9.coat_h;
                        bool _S1947 = (dot_0(_S1946, _S1946)) > 0.0f;
                        float3  _S1948 = _slang_select(_S1947, _S1942,_S1485);
                        float _S1949 = _S1703.x;
                        float _S1950 = _S1703.y;
                        Weights _S1951 = lobeWeights(_S1931, _S1932, _S1934, facets_9.h, _S1945.coat_h, throughput_9, _S1948, _S1938, _S1939, _S1940, _S1941, material_32, _S1949, _S1950);
                        switch(b_9)
                        {
                        case 0U:
                            {
                                float _S1952 = diffusePDF(_S1935, (F32_abs((_S1673))), material_32, _S1951);
                                float3  _S1953 = diffuseBSDF(throughput_8, _S1934, material_32, _S1951);
                                spread_4 = _S1952;
                                throughput_10 = _S1953;
                                break;
                            }
                        case 1U:
                            {
                                float _S1954 = dot_0(throughput_8, throughput_9);
                                float _S1955 = vndfPDF(_S1932, throughput_9, _S1934, (F32_abs((_S1673))), _S1937, _S1938, _S1951.v_dot_h);
                                float _S1956 = refractPDF(_S1954, _S1955, _S1951, _S1949, _S1950);
                                float _S1957 = maskingG1(throughput_8, _S1934, -1.0f, _S1937, _S1938);
                                float3  _S1958 = refractBSDF(_S1957, material_32, _S1951);
                                spread_4 = _S1956;
                                throughput_10 = _S1958;
                                break;
                            }
                        case 4U:
                            {
                                float _S1959 = sheenVelvetPDF(_S1935, (F32_abs((_S1673))), _S1951);
                                float3  _S1960 = sheenVelvetBSDF(throughput_8, _S1932, _S1942, _S1934, material_32, _S1951);
                                spread_4 = _S1959;
                                throughput_10 = _S1960;
                                break;
                            }
                        case 5U:
                            {
                                float _S1961 = coatPDF(_S1932, _S1948, _S1940, _S1951);
                                float3  _S1962 = coatBSDF(_S1951);
                                spread_4 = _S1961;
                                throughput_10 = _S1962;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S1963 = toonProfile(_S1932, _S1934, material_32);
                                float _S1964 = toonPDF(throughput_8, _S1934, _S1963, _S1951);
                                float3  _S1965 = toonBSDF(throughput_8, _S1934, _S1963, _S1951);
                                spread_4 = _S1964;
                                throughput_10 = _S1965;
                                break;
                            }
                        default:
                            {
                                float _S1966 = vndfPDF(_S1932, throughput_9, _S1934, (F32_abs((_S1673))), _S1937, _S1938, _S1951.v_dot_h);
                                float _S1967 = reflectPDF(_S1966, _S1951);
                                float _S1968 = maskingG1(throughput_8, _S1934, 1.0f, _S1937, _S1938);
                                float3  _S1969 = reflectBSDF(_S1968, _S1951);
                                spread_4 = _S1967;
                                throughput_10 = _S1969;
                                break;
                            }
                        }
                        bool _S1970 = spread_4 > 0.0f;
                        if(_S1970)
                        {
                            if(_S1706)
                            {
                                float3  lobe_throughput_0 = throughput_10 * make_float3 (sky_pdf_3);
                                chain_throughput_2 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_2 = throughput_10;
                            }
                            SampleBSDF _S1971 = SampleBSDF_x24init_0(throughput_8, chain_throughput_2, (&surface_12)->random_state, _S1943, b_9, spread_4);
                            lobe_5 = _S1971;
                        }
                    }
                }
            }
            bool _S1972 = b_9 == 0U;
            if(_S1972)
            {
                _S1793 = true;
            }
            else
            {
                _S1793 = b_9 == 4U;
            }
            if(_S1793)
            {
                _S1867 = true;
            }
            else
            {
                _S1867 = b_9 == 6U;
            }
            BSDFMaterial _S1973 = material_32;
            BSDFMaterial _S1974 = material_32;
            bool _S1975 = b_9 == 5U;
            float _S1976 = _slang_select(_S1975, _S1974.coat_roughness,_S1973.roughness);
            bool _S1977 = !_S1696;
            if(_S1977)
            {
                _S1868 = !_S1867;
            }
            else
            {
                _S1868 = false;
            }
            if(_S1868)
            {
                bool _S1978 = _S1976 == 0.0f;
                if(_S1978)
                {
                    _S1869 = true;
                }
                else
                {
                    bool _S1979 = b_9 == 1U;
                    if(_S1979)
                    {
                        _S1869 = (_S1703.x) == (_S1703.y);
                    }
                    else
                    {
                        _S1869 = false;
                    }
                }
            }
            else
            {
                _S1869 = false;
            }
            if(_S1977)
            {
                _S1870 = b_9 == 1U;
            }
            else
            {
                _S1870 = false;
            }
            if(_S1870)
            {
                straight_0 = (material_32.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1871 = _S1977;
            }
            else
            {
                _S1871 = false;
            }
            if(_S1871)
            {
                _S1872 = b_9 == 1U;
            }
            else
            {
                _S1872 = false;
            }
            if(_S1872)
            {
                _S1873 = (_S1703.x) == (_S1703.y);
            }
            else
            {
                _S1873 = false;
            }
            BSDFMaterial _S1980 = material_32;
            bool _S1981 = isTranslucent_0(&_S1980);
            if(_S1981)
            {
                _S1874 = _S1972;
            }
            else
            {
                _S1874 = false;
            }
            if(_S1874)
            {
                _S1875 = (dot_0(throughput_8, (&surface_12)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1875 = false;
            }
            bool _S1982 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1982)
            {
                if(_S1867)
                {
                    collides_1 = true;
                }
                else
                {
                    collides_1 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_3)->distance * (&hit_3)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                collides_1 = false;
            }
            bool _S1983 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1983)
            {
                if(_S1867)
                {
                    _S1876 = true;
                }
                else
                {
                    _S1876 = _S1976 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1876 = false;
            }
            bool _S1984 = _S1491 == 1U;
            if(_S1984)
            {
                _S1877 = true;
            }
            else
            {
                _S1877 = _S1491 == 2U;
            }
            bool _S1985 = environmentMapped_0();
            if(nee_3)
            {
                _S1878 = !_S1869;
            }
            else
            {
                _S1878 = false;
            }
            if(_S1878)
            {
                _S1879 = !wrong_side_0;
            }
            else
            {
                _S1879 = false;
            }
            if(_S1879)
            {
                _S1880 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S1880 = false;
            }
            if(_S1880)
            {
                if(_S1743)
                {
                    _S1881 = collides_1;
                }
                else
                {
                    _S1881 = false;
                }
                if(_S1881)
                {
                    if(_S1877)
                    {
                        _S1882 = true;
                    }
                    else
                    {
                        if(_S1751)
                        {
                            _S1882 = _S1499;
                        }
                        else
                        {
                            _S1882 = false;
                        }
                        if(_S1882)
                        {
                            _S1883 = _S1985;
                        }
                        else
                        {
                            _S1883 = false;
                        }
                        _S1882 = _S1883;
                    }
                }
                else
                {
                    _S1882 = false;
                }
                if(_S1882)
                {
                    _S1883 = true;
                }
                else
                {
                    bool _S1986 = !_S1743;
                    if(_S1986)
                    {
                        uint _S1987 = (fcptMaxBounces());
                        _S1883 = b_6 < _S1987;
                    }
                    else
                    {
                        _S1883 = false;
                    }
                    if(_S1883)
                    {
                        bool _S1988 = !viewed_1;
                        if(_S1988)
                        {
                            _S1884 = true;
                        }
                        else
                        {
                            if(_S1876)
                            {
                                if(_S1877)
                                {
                                    _S1884 = true;
                                }
                                else
                                {
                                    bool _S1989 = _S1490 == 3U;
                                    if(_S1989)
                                    {
                                        _S1884 = _S1985;
                                    }
                                    else
                                    {
                                        _S1884 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S1884 = false;
                            }
                        }
                    }
                    else
                    {
                        _S1884 = false;
                    }
                    _S1883 = _S1884;
                }
                _S1881 = _S1883;
            }
            else
            {
                _S1881 = false;
            }
            float _S1990 = (&lobe_5)->pdf;
            if(_S1706)
            {
                _S1882 = _S1977;
            }
            else
            {
                _S1882 = false;
            }
            if(_S1882)
            {
                _S1883 = _S1881;
            }
            else
            {
                _S1883 = false;
            }
            if(_S1883)
            {
                if(refracted_9)
                {
                    _S1884 = true;
                }
                else
                {
                    BSDFMaterial _S1991 = material_32;
                    bool _S1992 = isTranslucent_0(&_S1991);
                    if(_S1992)
                    {
                        _S1884 = _S1972;
                    }
                    else
                    {
                        _S1884 = false;
                    }
                    if(_S1884)
                    {
                        _S1885 = (dot_0((&surface_12)->smooth_n, throughput_8) * _S1673) < 0.0f;
                    }
                    else
                    {
                        _S1885 = false;
                    }
                    _S1884 = _S1885;
                }
                float _S1993 = closuresDensity_0((&ray_3)->unit_direction, throughput_8, (&surface_12)->smooth_n, (&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_15, _S1703.x, _S1703.y, _S1884, (&surface_12)->random_state);
                spread_4 = _S1993;
            }
            else
            {
                spread_4 = _S1990;
            }
            if(nee_3)
            {
                _S1884 = !_S1869;
            }
            else
            {
                _S1884 = false;
            }
            if(_S1884)
            {
                _S1885 = !wrong_side_0;
            }
            else
            {
                _S1885 = false;
            }
            bool _S1994;
            if(_S1885)
            {
                float3  _S1995 = (&surface_12)->smooth_n;
                float3  _S1996 = - (&surface_12)->smooth_n;
                float3  _S1997 = _slang_select(_S1875, _S1996,_S1995);
                float3  _S1998 = (&ray_3)->origin;
                float3  _S1999 = (&surface_12)->smooth_n;
                float3  _S2000 = _slang_select(_S1700, _S1485,_S1999);
                NEEVertex _S2001 = NEEVertex_x24init_0(false, spread_4, _S1998, _S2000, (&ray_3)->origin + make_float3 ((&surface_12)->geometry_offset) * _S1997);
                nee_vertex_1 = _S2001;
            }
            else
            {
                if(_S1696)
                {
                    passes_0 = true;
                }
                else
                {
                    passes_0 = b_9 != 1U;
                }
                if(passes_0)
                {
                    _S1994 = true;
                }
                else
                {
                    _S1994 = (_S1703.x) != (_S1703.y);
                }
                if(_S1994)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1743)
            {
                bool _S2002 = !collides_1;
                if(_S2002)
                {
                    return _S1486;
                }
                bool _S2003 = _S1491 != 1U;
                if(_S2003)
                {
                    passes_0 = _S1491 != 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1751)
                    {
                        passed_0 = _S1499;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        float _S2004 = _slang_select(nee_3, spread_4,0.0f);
                        float _S2005 = escapeWeight_0(_S2004, _S1889);
                        density_15 = _S2005;
                    }
                    else
                    {
                        density_15 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_6 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * first_r_0->radiance * make_float3 (density_15) / make_float3 (first_r_0->jac), density_13 * (&lobe_5)->pdf / first_r_0->jac);
                }
                float3  _S2006 = throughput_6 * make_float3 ((&lobe_5)->pdf);
                float _S2007 = density_13 * (&lobe_5)->pdf;
                throughput_9 = _S2006;
                density_15 = _S2007;
            }
            else
            {
                throughput_9 = throughput_6;
                density_15 = density_13;
            }
            uint _S2008 = (fcptLayers((hit_3)));
            bool _S2009 = _S2008 > 1U;
            if(_S2009)
            {
                passes_0 = (b_9 == 1U) != passed_0;
            }
            else
            {
                passes_0 = false;
            }
            if(viewed_1)
            {
                _S1994 = passes_0;
            }
            else
            {
                _S1994 = false;
            }
            if(_S1994)
            {
                return _S1486;
            }
            bool _S2010;
            if(replay_2)
            {
                _S2010 = b_6 <= _S1503;
            }
            else
            {
                _S2010 = false;
            }
            bool _S2011;
            if(_S2010)
            {
                _S2011 = _S1672;
            }
            else
            {
                _S2011 = false;
            }
            bool _S2012;
            if(_S2011)
            {
                _S2012 = collides_1;
            }
            else
            {
                _S2012 = false;
            }
            bool _S2013;
            if(_S2012)
            {
                _S2013 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S2013 = !_S1876;
                }
                else
                {
                    _S2013 = false;
                }
            }
            if(_S2013)
            {
                return _S1486;
            }
            if(viewed_1)
            {
                float3  _S2014 = throughput_9 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S2015 = (&lobe_5)->pdf;
                throughput_10 = _S2014;
                density_16 = _S2015;
            }
            else
            {
                float3  _S2016 = throughput_9 * max_0((&lobe_5)->throughput, _S1485);
                throughput_10 = _S2016;
                density_16 = density_15;
            }
            bool _S2017;
            if(_S1715)
            {
                _S2017 = !_S1730;
            }
            else
            {
                _S2017 = false;
            }
            bool _S2018;
            if(_S2017)
            {
                _S2018 = _S1672;
            }
            else
            {
                _S2018 = false;
            }
            bool _S2019;
            if(_S2018)
            {
                _S2019 = collides_1;
            }
            else
            {
                _S2019 = false;
            }
            if(_S2019)
            {
                chain_1 = here_0;
                uint _S2020 = insertBits_0((&chain_1)->path, b_9, 18U, 3U);
                uint _S2021 = _slang_select(nee_3, 1U,0U);
                uint _S2022 = insertBits_0(_S2020, _S2021, 21U, 1U);
                (&chain_1)->path = _S2022;
                float _S2023 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S2023;
                (&chain_1)->dir = throughput_8;
                chain_throughput_2 = throughput_10;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S2024 = Vertex_x24init_0(_S1876, b_9, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_12)->geometry_n, throughput_8)))), is_inside_7);
            prev_1 = _S2024;
            bool _S2025 = b_9 == 1U;
            bool _S2026;
            if(_S2025)
            {
                _S2026 = (_S1703.x) == (_S1703.y);
            }
            else
            {
                _S2026 = false;
            }
            float sky_pdf_4 = _slang_select(_S2026, sky_pdf_1,spread_4);
            float _S2027 = _slang_select(_S1696, 0.0f,sky_pdf_4);
            float _S2028 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S2029 = !_S1869;
            float _S2030 = _slang_select(_S2029, _S2028,0.0f);
            float _S2031 = spread_1 + _S2030;
            bool _S2032;
            if(refracted_9)
            {
                _S2032 = !_S1875;
            }
            else
            {
                _S2032 = false;
            }
            bool is_inside_8;
            if(_S2032)
            {
                bool _S2033 = !is_inside_7;
                is_inside_8 = _S2033;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S2034 = surface_12;
            bool _S2035 = boundsVolume_0(&_S2034);
            bool _S2036;
            if(_S2035)
            {
                _S2036 = !passes_0;
            }
            else
            {
                _S2036 = false;
            }
            if(_S2036)
            {
                FKSurface faced_2 = surface_12;
                float3  _S2037 = (&surface_12)->geometry_n;
                float3  _S2038 = - (&surface_12)->geometry_n;
                float3  _S2039 = _slang_select(turned_1, _S2038,_S2037);
                (&faced_2)->geometry_n = _S2039;
                FKMedium _S2040 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2041 = (fcptOutsideMedium((hit_3)));
                FKSurface _S2042 = faced_2;
                FKMedium _S2043 = _S2040;
                FKMedium _S2044 = _S2041;
                MediumSides _S2045 = mediumSides_0(&_S2042, &_S2043, filling_2, (&ray_3)->unit_direction, &_S2044);
                bool _S2046 = ((dot_0(throughput_8, (&surface_12)->geometry_n)) > 0.0f) == ((dot_0((&surface_12)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2047 = _slang_select(_S2046, _S2045.front.scatter,_S2045.behind.scatter);
                scatter_in_0 = _S2047;
                float3  _S2048 = scatter_in_0;
                float _S2049 = upsample(scatter_in_0, wavelength_15);
                float3  _S2050 = make_float3 (_S2049);
                float3  _S2051 = _slang_select(_S1738, _S2050,_S2048);
                scatter_in_0 = _S2051;
                float3  _S2052 = _slang_select(_S2046, _S2045.front.extinction,_S2045.behind.extinction);
                extinction_in_0 = _S2052;
                float3  _S2053 = extinction_in_0;
                float _S2054 = upsample(extinction_in_0, wavelength_15);
                float3  _S2055 = make_float3 (_S2054);
                float3  _S2056 = _slang_select(_S1738, _S2055,_S2053);
                extinction_in_0 = _S2056;
                float _S2057 = _slang_select(_S2046, _S2045.front.g,_S2045.behind.g);
                g_in_0 = _S2057;
                uint _S2058 = _S2045.fillings.x;
                uint _S2059 = _S2045.fillings.y;
                uint _S2060 = _slang_select(_S2046, _S2059,_S2058);
                bool _S2061 = (fcptVaryingUsed());
                uint _S2062 = _slang_select(_S2061, _S2060,4294967295U);
                filling_2 = _S2062;
            }
            (&ray_3)->unit_direction = throughput_8;
            bool _S2063 = !passes_0;
            if(_S2063)
            {
                float _S2064 = (&surface_12)->geometry_offset;
                float _S2065 = _slang_select(straight_0, 0.0f,_S2064);
                float3  _S2066 = (&surface_12)->smooth_n;
                float3  _S2067 = - (&surface_12)->smooth_n;
                bool _S2068 = is_inside_8 != _S1875;
                float3  _S2069 = _slang_select(_S2068, _S2067,_S2066);
                float3  _S2070 = (&ray_3)->origin + make_float3 (_S2065) * _S2069;
                (&ray_3)->origin = _S2070;
            }
            throughput_9 = throughput_10;
            chain_throughput_1 = chain_throughput_2;
            density_15 = density_16;
            viewed_1 = _S1873;
            sky_pdf_3 = _S2027;
            spread_4 = _S2031;
            reconnection_0 = f_15;
            is_inside_6 = is_inside_8;
        }
        else
        {
            (&prev_1)->rough = false;
            (&prev_1)->pdf = 0.0f;
            throughput_9 = throughput_6;
            density_15 = density_13;
            passes_0 = false;
            viewed_1 = viewed_0;
            sky_pdf_3 = 0.0f;
            spread_4 = spread_1;
            straight_0 = false;
            is_inside_6 = is_inside_7;
        }
        uint _S2071 = (fcptMaxBounces());
        bool _S2072 = b_6 >= _S2071;
        if(_S2072)
        {
            if(nee_3)
            {
                _S1791 = true;
            }
            else
            {
                _S1791 = !scatter_2;
            }
            if(_S1791)
            {
                refracted_9 = true;
            }
            else
            {
                uint _S2073 = (fcptMaxBounces());
                refracted_9 = b_6 > _S2073;
            }
            _S1791 = refracted_9;
        }
        else
        {
            _S1791 = false;
        }
        if(replay_2)
        {
            refracted_9 = _S1791;
        }
        else
        {
            refracted_9 = false;
        }
        if(refracted_9)
        {
            return _S1486;
        }
        if(_S1715)
        {
            if(collides_0)
            {
                float3  _S2074 = pathColor(throughput_9 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_7 = chain_1;
                uint _S2075 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2076 = _S2075 == 1U;
                if(_S2076)
                {
                    float3  _S2077 = safeDivide(_S2074, chain_throughput_1);
                    (&candidate_7)->radiance = _S2077;
                }
                Reservoir _S2078 = withEnd(candidate_7, 2U, b_6, _S2074);
                offer(sel_5, _S2078, _S2074 * make_float3 (scale_6) / make_float3 (density_15));
            }
            if(collides_0)
            {
                _S1792 = true;
            }
            else
            {
                _S1792 = scatter_2;
            }
            if(_S1792)
            {
                float _S2079 = survivalProbability(abs_0(throughput_9), density_15);
                density_16 = _S2079;
            }
            else
            {
                density_16 = 1.0f;
            }
            if(_S1791)
            {
                _S1793 = true;
            }
            else
            {
                bool _S2080 = density_16 < 1.0f;
                if(_S2080)
                {
                    uint _S2081 = noiseAddress(_S1516, b_6);
                    Random _S2082 = draw(_S2081, 8U);
                    _S1793 = density_16 < (_S2082.value);
                }
                else
                {
                    _S1793 = false;
                }
            }
            if(_S1793)
            {
                break;
            }
            float _S2083 = density_15 * density_16;
            density_16 = _S2083;
        }
        else
        {
            density_16 = density_15;
        }
        uint _S2084 = layer_1 ^ 1U;
        uint _S2085 = _slang_select(passes_0, _S2084,0U);
        if(passes_0)
        {
            (&prev_1)->rough = false;
            (&hit_3)->distance = 0.0f;
            b_9 = b_6;
            viewed_0 = viewed_1;
            throughput_3 = throughput_9;
            density_11 = density_16;
            sky_pdf_1 = sky_pdf_3;
            spread_1 = spread_4;
            uint _S2086 = b_9 + 1U;
            raster_1 = _S1634;
            b_6 = _S2086;
            layer_1 = _S2085;
            passed_0 = passes_0;
            continue;
        }
        if(straight_0)
        {
            _S1792 = true;
        }
        else
        {
            _S1792 = _S1696;
        }
        if(_S1792)
        {
            _S1793 = true;
        }
        else
        {
            _S1793 = collides_0;
        }
        bool _S2087 = !_S1793;
        if(_S2087)
        {
            hit_3 = _S1761;
        }
        FKRay _S2088 = ray_3;
        float _S2089 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            wrong_side_0 = _S1744;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            _S1867 = _S1490 == 1U;
        }
        else
        {
            _S1867 = false;
        }
        float _S2090 = _slang_select(_S1867, _S2089,4.294967296e+09f);
        FKHit _S2091 = (fcptTraverseInstanceBVH((_S2088), (_S1641), (_S2090), (!_S1696), (hit_3), (viewed_1)));
        hit_3 = _S2091;
        if(replay_2)
        {
            _S1868 = _S1744;
        }
        else
        {
            _S1868 = false;
        }
        if(_S1868)
        {
            _S1869 = _S1490 == 1U;
        }
        else
        {
            _S1869 = false;
        }
        if(_S1869)
        {
            _S1870 = ((&hit_3)->instance_index) == (_S1504.instance_index);
        }
        else
        {
            _S1870 = false;
        }
        if(_S1870)
        {
            _S1871 = ((&hit_3)->triangle_index) == (_S1504.triangle_index);
        }
        else
        {
            _S1871 = false;
        }
        if(_S1871)
        {
            (&hit_3)->uv = _S1504.uv;
            float _S2092 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_3)->distance = _S2092;
        }
        if(replay_2)
        {
            _S1872 = _S1744;
        }
        else
        {
            _S1872 = false;
        }
        if(_S1872)
        {
            _S1873 = _S1490 == 3U;
        }
        else
        {
            _S1873 = false;
        }
        if(_S1873)
        {
            _S1874 = ((&hit_3)->instance_index) != 4294967295U;
        }
        else
        {
            _S1874 = false;
        }
        if(_S1874)
        {
            return _S1486;
        }
        Reservoir _S2093 = chain_1;
        uint _S2094 = filling_2;
        for(;;)
        {
            bool _S2095 = (fcptVaryingUsed());
            if(_S2095)
            {
                _S1875 = _S2094 != 4294967295U;
            }
            else
            {
                _S1875 = false;
            }
            if(_S1875)
            {
                float _S2096 = (fcptMajorant((_S2094)));
                bool _S2097 = _S2096 > 0.0f;
                collides_1 = _S2097;
            }
            else
            {
                bool _S2098 = any_1(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2098;
            }
            if(replay_2)
            {
                _S1876 = _S1744;
            }
            else
            {
                _S1876 = false;
            }
            if(_S1876)
            {
                _S1877 = _S1490 == 1U;
            }
            else
            {
                _S1877 = false;
            }
            if(_S1877)
            {
                _S1878 = collides_1;
            }
            else
            {
                _S1878 = false;
            }
            if(_S1878)
            {
                ended_0 = _S1486;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_12 = density_16;
                throughput_8 = throughput_9;
                b_9 = b_6;
                _S1879 = true;
                break;
            }
            bool _S2099 = (&prev_1)->rough;
            if(_S2099)
            {
                _S1879 = !collides_1;
            }
            else
            {
                _S1879 = false;
            }
            (&prev_1)->rough = _S1879;
            uint _S2100 = b_6 + 320U;
            bool _S2101 = b_6 == 4294967295U;
            uint _S2102 = _slang_select(_S2101, 384U,_S2100);
            uint _S2103 = stream(_S1516, _S2102);
            uint tracking_1 = _S2103;
            weight_2 = _S1509;
            glowed_0 = _S1485;
            b_9 = b_6;
            throughput_10 = throughput_9;
            density_12 = density_16;
            spread_2 = spread_4;
            width_4 = width_3;
            sky_pdf_2 = sky_pdf_3;
            for(;;)
            {
                if(((&hit_3)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1484 = int(2);
                    break;
                }
                float _S2104 = (&hit_3)->distance;
                if(_S1875)
                {
                    float3  _S2105 = (&ray_3)->origin;
                    float3  _S2106 = (&ray_3)->unit_direction;
                    float _S2107 = (&hit_3)->distance;
                    bool _S2108 = b_9 == 4294967295U;
                    uint _S2109 = _slang_select(_S2108, 0U,b_9);
                    uint _S2110 = (&prev_1)->lobe;
                    uint _S2111 = _slang_select(_S2108, 3U,_S2110);
                    float _S2112 = (fcptTrackMedium((_S2094), (_S2105), (_S2106), (_S2107), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2109), (_S2111), (_S2108)));
                    spread_3 = _S2112;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2113 = noiseAddress(_S1516, b_9);
                        Random _S2114 = draw(_S2113, 10U);
                        float _S2115 = 3.0f * _S2114.value;
                        uint _S2116 = (U32_min((uint(_S2115)), (2U)));
                        float _S2117 = - (F32_log((1.0f - (_S2115 - float(_S2116))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2116);
                        spread_3 = _S2117;
                    }
                    else
                    {
                        spread_3 = _S2104;
                    }
                }
                bool _S2118 = !(spread_3 < ((&hit_3)->distance));
                if(_S2118)
                {
                    _S1484 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1875)
                {
                    _S1880 = _S1715;
                }
                else
                {
                    _S1880 = false;
                }
                if(_S1880)
                {
                    uint _S2119 = b_9 + 1U;
                    uint _S2120 = (fcptMaxBounces());
                    _S1881 = _S2119 <= _S2120;
                }
                else
                {
                    _S1881 = false;
                }
                if(_S1881)
                {
                    float3  _S2121 = pathColor(throughput_10 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2122 = _S2121 / make_float3 (density_12);
                    float3  _S2123 = sel_5->glow + _S2122;
                    sel_5->glow = _S2123;
                }
                else
                {
                }
                glowed_0 = _S1485;
                uint b_10 = b_9 + 1U;
                uint _S2124 = (fcptMaxBounces());
                bool _S2125 = b_10 > _S2124;
                if(_S2125)
                {
                    _S1484 = int(1);
                    ended_0 = _S1486;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_8 = throughput_10;
                    b_7 = b_10;
                    break;
                }
                float3  _S2126 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2126;
                bool _S2127 = !_S1875;
                if(_S2127)
                {
                    float3  _S2128 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2129 = throughput_10 * _S2128;
                    throughput_8 = _S2129;
                }
                else
                {
                    if(_S1738)
                    {
                        float _S2130 = upsample(weight_2, wavelength_15);
                        float3  _S2131 = throughput_10 * make_float3 (_S2130);
                        throughput_8 = _S2131;
                    }
                    else
                    {
                        float3  _S2132 = throughput_10 * weight_2;
                        throughput_8 = _S2132;
                    }
                }
                uint _S2133 = stream(_S1516, b_10 + 320U);
                tracking_1 = _S2133;
                weight_2 = _S1509;
                float width_9 = width_4 + spread_2 * spread_3;
                float _S2134 = spread_2 + 3.14159274101257324f;
                if(_S1715)
                {
                    _S1882 = true;
                }
                else
                {
                    bool _S2135 = b_10 == _S1503;
                    if(_S2135)
                    {
                        _S1882 = _S2127;
                    }
                    else
                    {
                        _S1882 = false;
                    }
                }
                if(_S1882)
                {
                    float3  _S2136 = (&ray_3)->origin;
                    float3  _S2137 = (&ray_3)->unit_direction;
                    float3  _S2138 = (&ray_3)->unit_direction;
                    uint _S2139 = noiseAddress(_S1516, b_10);
                    float3  _S2140 = extinction_in_0;
                    float3  _S2141 = extinction_in_0;
                    uint2  _S2142 = make_uint2 (_S2094);
                    float3  _S2143 = (&ray_3)->unit_direction;
                    uint _S2144 = arrivalLobe_0(b_10, (&prev_1)->lobe);
                    FKHit _S2145 = _S1761;
                    ShadowContext _S2146 = ShadowContext_x24init_0(_S2140, _S2141, _S2142, _S2143, b_10, _S2144, false, spread_3, width_9, &_S2145, false);
                    ShadowContext _S2147 = _S2146;
                    TreeSample _S2148 = sampleLightTree_0(_S2136, _S2137, _S2138, 0.0f, true, _S2139, &_S2147);
                    float _S2149 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2148.dir));
                    uint _S2150 = (fcptMaxBounces());
                    bool _S2151 = b_10 < _S2150;
                    if(_S2151)
                    {
                        _S1883 = (_S2148.density) > 0.0f;
                    }
                    else
                    {
                        _S1883 = false;
                    }
                    float _S2152 = _slang_select(_S1883, _S2149,0.0f);
                    float3  _S2153 = throughput_8 * _S2148.radiance;
                    float _S2154 = powerHeuristic(_S2148.density, _S2152);
                    float3  _S2155 = pathColor(_S2153 * make_float3 (_S2149 * _S2154), spectral_weight_1, wavelength_15);
                    f_15 = _S2155;
                }
                else
                {
                    f_15 = _S1485;
                }
                if(replay_2)
                {
                    _S1883 = b_10 == _S1503;
                }
                else
                {
                    _S1883 = false;
                }
                if(_S1883)
                {
                    bool _S2156 = _S1490 == 2U;
                    if(_S2156)
                    {
                        float _S2157 = resamplingTarget(f_15);
                        _S1884 = _S2157 > 0.0f;
                    }
                    else
                    {
                        _S1884 = false;
                    }
                    if(_S1884)
                    {
                        Shift _S2158 = Shift_x24init_0(f_15, 1.0f);
                        _S1484 = int(1);
                        ended_0 = _S2158;
                        spread_3 = _S2134;
                        width_5 = width_9;
                        b_7 = b_10;
                        break;
                    }
                    _S1484 = int(1);
                    ended_0 = _S1486;
                    spread_3 = _S2134;
                    width_5 = width_9;
                    b_7 = b_10;
                    break;
                }
                if(replay_2)
                {
                    uint _S2159 = (fcptMaxBounces());
                    _S1884 = b_10 >= _S2159;
                }
                else
                {
                    _S1884 = false;
                }
                if(_S1884)
                {
                    _S1484 = int(1);
                    ended_0 = _S1486;
                    spread_3 = _S2134;
                    width_5 = width_9;
                    b_7 = b_10;
                    break;
                }
                if(_S1715)
                {
                    Reservoir candidate_8 = _S2093;
                    uint _S2160 = extractBits_0(_S2093.path, 24U, 8U);
                    uint _S2161 = insertBits_0(0U, _S2160, 24U, 8U);
                    uint _S2162 = extractBits_0(_S2093.path, 10U, 2U);
                    bool _S2163 = _S2162 == 1U;
                    if(_S2163)
                    {
                        float3  _S2164 = safeDivide(f_15, chain_throughput_1);
                        (&candidate_8)->radiance = _S2164;
                    }
                    else
                    {
                        uint _S2165 = insertBits_0(_S2161, b_10 + 1U, 5U, 5U);
                        uint _S2166 = insertBits_0(_S2165, 2U, 10U, 2U);
                        (&candidate_8)->path = _S2166;
                    }
                    Reservoir _S2167 = withEnd(candidate_8, 0U, b_10, f_15);
                    offer(sel_5, _S2167, f_15 * make_float3 (scale_6) / make_float3 (density_12));
                    float _S2168 = survivalProbability(abs_0(throughput_8), density_12);
                    uint _S2169 = (fcptMaxBounces());
                    bool _S2170 = b_10 >= _S2169;
                    if(_S2170)
                    {
                        _S1885 = true;
                    }
                    else
                    {
                        bool _S2171 = _S2168 < 1.0f;
                        if(_S2171)
                        {
                            uint _S2172 = noiseAddress(_S1516, b_10);
                            Random _S2173 = draw(_S2172, 8U);
                            _S1885 = _S2168 < (_S2173.value);
                        }
                        else
                        {
                            _S1885 = false;
                        }
                    }
                    if(_S1885)
                    {
                        _S1484 = int(1);
                        ended_0 = _S1486;
                        spread_3 = _S2134;
                        width_5 = width_9;
                        b_7 = b_10;
                        break;
                    }
                    float _S2174 = density_12 * _S2168;
                    density_12 = _S2174;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2175 = noiseAddress(_S1516, b_10);
                float3  _S2176 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2175, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2176;
                NEEVertex _S2177 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1485, (&ray_3)->origin);
                nee_vertex_1 = _S2177;
                Vertex _S2178 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_1 = _S2178;
                float _S2179 = (&prev_1)->pdf;
                FKRay _S2180 = ray_3;
                FKHit _S2181 = (fcptTraverseInstanceBVH((_S2180), (true), (4.294967296e+09f), (false), (_S1761), (false)));
                hit_3 = _S2181;
                b_9 = b_10;
                throughput_10 = throughput_8;
                spread_2 = _S2134;
                width_4 = width_9;
                sky_pdf_2 = _S2179;
            }
            if(_S1484 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_9 = b_7;
                _S1879 = true;
                break;
            }
            ended_0 = _S1486;
            throughput_8 = throughput_10;
            _S1879 = false;
            break;
        }
        if(_S1879)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1880 = b_9 == b_6;
        }
        else
        {
            _S1880 = false;
        }
        bool _S2182 = ((&hit_3)->instance_index) == 4294967295U;
        if(_S2182)
        {
            uint _S2183 = (fcptMaxBounces());
            bool _S2184 = b_9 >= _S2183;
            if(_S2184)
            {
                passed_0 = !straight_0;
            }
            else
            {
                passed_0 = false;
            }
            if(passed_0)
            {
                return _S1486;
            }
            Reservoir _S2185 = chain_1;
            FKRay _S2186 = ray_3;
            Vertex _S2187 = prev_1;
            NEEVertex _S2188 = nee_vertex_1;
            Shift _S2189 = escape_0(first_r_0, replay_2, _S1503, _S1490, _S1488, _S1491, scale_6, strata_1, &_S2185, chain_throughput_1, b_9, &_S2186, throughput_8, density_12, &_S2187, &_S2188, sky_pdf_2, spectral_weight_1, wavelength_15, sel_5);
            return _S2189;
        }
        FKHit _S2190 = hit_3;
        uint _S2191 = filling_2;
        float3  _S2192 = scatter_in_0;
        float3  _S2193 = extinction_in_0;
        float3  _S2194 = weight_2;
        float3  _S2195 = glowed_0;
        uint _S2196 = (fcptMaxBounces());
        bool _S2197 = b_9 >= _S2196;
        float3  _S2198 = _slang_select(_S2197, _S1485,_S2195);
        float3  _S2199 = (&ray_3)->origin + make_float3 (_S2190.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2199;
        bool _S2200 = (fcptVaryingUsed());
        if(_S2200)
        {
            _S1881 = _S2191 != 4294967295U;
        }
        else
        {
            _S1881 = false;
        }
        if(_S1881)
        {
            if(_S1715)
            {
                float3  _S2201 = pathColor(throughput_8 * _S2198, spectral_weight_1, wavelength_15);
                float3  _S2202 = _S2201 / make_float3 (density_12);
                float3  _S2203 = sel_5->glow + _S2202;
                sel_5->glow = _S2203;
            }
            else
            {
            }
            float3  _S2204 = throughput_8 * _S2194;
            throughput_10 = _S2204;
        }
        else
        {
            bool _S2205 = any_1(_S2193 > _S1485);
            if(_S2205)
            {
                float3  _S2206 = flightWeight_0(_S2192, _S2193, _S2190.distance, false);
                float3  _S2207 = throughput_8 * _S2206;
                throughput_10 = _S2207;
            }
            else
            {
                throughput_10 = throughput_8;
            }
        }
        float width_10 = width_4 + spread_2 * _S2190.distance;
        viewed_0 = _S1880;
        width_3 = width_10;
        throughput_3 = throughput_10;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2086 = b_9 + 1U;
        raster_1 = _S1634;
        b_6 = _S2086;
        layer_1 = _S2085;
        passed_0 = passes_0;
    }
    return _S1486;
}

static __device__ float4  asfloat_0(uint4  x_22)
{
    float4  result_13;
    int i_29 = int(0);
    for(;;)
    {
        if(i_29 < int(4))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_13, i_29) = (U32_asfloat((_slang_vector_get_element(x_22, i_29))));
        i_29 = i_29 + int(1);
    }
    return result_13;
}

__device__ void offerShifted(Selection * sel_6, Reservoir r_7, Shift shifted_0, float mis_0)
{
    Reservoir candidate_9 = r_7;
    float3  _S2208 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_9)->f = _S2208;
    float _S2209 = r_7.jac * shifted_0.jac;
    (&candidate_9)->jac = _S2209;
    offer(sel_6, candidate_9, make_float3 (mis_0) * shifted_0.f * make_float3 (r_7.w));
    return;
}

__device__ Reservoir finalize(Selection sel_7, float c_2)
{
    Reservoir r_8 = sel_7.r;
    float _S2210 = resamplingTarget((&r_8)->f);
    float _S2211 = sel_7.w_sum / _S2210;
    bool _S2212 = _S2210 > 0.0f;
    float _S2213 = _slang_select(_S2212, _S2211,0.0f);
    (&r_8)->w = _S2213;
    (&r_8)->c = c_2;
    return r_8;
}

static __device__ uint2  asuint_0(float2  x_23)
{
    uint2  result_14;
    int i_30 = int(0);
    for(;;)
    {
        if(i_30 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_14, i_30) = (F32_asuint((_slang_vector_get_element(x_23, i_30))));
        i_30 = i_30 + int(1);
    }
    return result_14;
}

static __device__ void restir_spatial_0(uint3  global_invocation_id_0)
{
    uint2  _S2214 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S2215 = make_int2 ((int)_S2214.x, (int)_S2214.y);
    float3  _S2216 = make_float3 (0.0f);
    float2  _S2217 = make_float2 (0.0f);
    FKHit _S2218 = Hit_x24init_0(_S2217, 0U, 0U, 0U, 0.0f);
    Domain _S2219 = Domain_x24init_0(_S2216, _S2216, &_S2218, 0.0f, 0.0f, _S2217);
    Domain dom_7 = _S2219;
    bool _S2220 = (fcptCurrentDomain((_S2215), (&dom_7)));
    bool _S2221 = !_S2220;
    if(_S2221)
    {
        Reservoir _S2222 = (Reservoir{});
        fcptStoreReservoirPrevious((_S2215), (_S2222), ((&dom_7)->hit));
        return;
    }
    Reservoir _S2223 = (fcptLoadReservoirTemporal((_S2215)));
    FixedArray<int2 , 3>  partners_0;
    FixedArray<float, 3>  c_n_0;
    uint t_8 = 0U;
    uint domains_0 = 0U;
    float count_8 = 0.0f;
    float c_sum_0 = _S2223.c;
    for(;;)
    {
        uint _S2224 = (fcptRestirNeighbours());
        if(t_8 < _S2224)
        {
        }
        else
        {
            break;
        }
        int2  _S2225 = partner_0(_S2215, t_8);
        partners_0[t_8] = _S2225;
        Domain neighbor_0 = _S2219;
        bool _S2226 = (fcptCurrentDomain((_S2225), (&neighbor_0)));
        if(_S2226)
        {
            uint domains_1 = domains_0 | (1U << t_8);
            float count_9 = count_8 + 1.0f;
            uint4  _S2227 = (fcptReservoirTemporal((_S2225), (0U)));
            float _S2228 = (U32_asfloat((_S2227.w)));
            c_n_0[t_8] = _S2228;
            float c_sum_1 = c_sum_0 + c_n_0[t_8];
            domains_0 = domains_1;
            count_8 = count_9;
            c_sum_0 = c_sum_1;
        }
        uint t_9 = t_8 + 1U;
        t_8 = t_9;
    }
    float _S2229 = _S2223.c / (F32_max((count_8), (1.0f)));
    float _S2230 = resamplingTarget(_S2223.f);
    bool _S2231 = count_8 == 0.0f;
    float _S2232 = _slang_select(_S2231, 1.0f,0.0f);
    Selection _S2233 = (Selection{});
    Selection sel_8 = _S2233;
    uint _S2234 = (fcptFrame());
    uint _S2235 = hash(_S2234);
    uint _S2236 = global_invocation_id_0.x;
    uint2  _S2237 = (fcptRenderSize());
    uint _S2238 = stream(_S2235, _S2236 + _S2237.x * global_invocation_id_0.y);
    uint _S2239 = stream(_S2238, 195U);
    (&sel_8)->random_state = _S2239;
    t_8 = 0U;
    float canonical_mis_0 = _S2232;
    for(;;)
    {
        uint _S2240 = (fcptRestirNeighbours());
        if(t_8 < _S2240)
        {
        }
        else
        {
            break;
        }
        int2  _S2241 = partners_0[t_8];
        bool _S2242 = ((domains_0 >> t_8) & 1U) != 0U;
        if(_S2242)
        {
            float _S2243 = (c_n_0[t_8] + _S2229) / c_sum_0;
            bool _S2244 = _S2230 > 0.0f;
            float canonical_mis_1;
            if(_S2244)
            {
                uint4  _S2245 = (fcptShiftData((_S2215), (t_8)));
                float4  _S2246 = asfloat_0(_S2245);
                float _S2247 = _S2243 * _S2229 * _S2230;
                float _S2248 = _S2229 * _S2230;
                float _S2249 = resamplingTarget(float3 {_S2246.x, _S2246.y, _S2246.z});
                float canonical_mis_2 = canonical_mis_0 + _S2247 / (_S2248 + c_n_0[t_8] * _S2249);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            uint4  _S2250 = (fcptShiftData((_S2241), (t_8)));
            float4  _S2251 = asfloat_0(_S2250);
            float3  _S2252 = float3 {_S2251.x, _S2251.y, _S2251.z};
            bool _S2253 = any_1(_S2252 != _S2216);
            bool _S2254;
            if(_S2253)
            {
                _S2254 = (c_n_0[t_8]) > 0.0f;
            }
            else
            {
                _S2254 = false;
            }
            if(_S2254)
            {
                Reservoir _S2255 = (fcptLoadReservoirTemporal((_S2241)));
                float _S2256 = resamplingTarget(_S2255.f);
                Shift _S2257 = Shift_x24init_0(_S2252, _S2251.w);
                float _S2258 = _S2243 * c_n_0[t_8] * _S2256;
                float _S2259 = c_n_0[t_8] * _S2256;
                float _S2260 = resamplingTarget(_S2252);
                offerShifted(&sel_8, _S2255, _S2257, _S2258 / (_S2259 + _S2229 * _S2260));
            }
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_10 = t_8 + 1U;
        t_8 = t_10;
    }
    offerShifted(&sel_8, _S2223, Shift_x24init_0(_S2223.f, 1.0f), canonical_mis_0);
    Reservoir _S2261 = finalize(sel_8, c_sum_0);
    fcptStoreReservoirPrevious((_S2215), (_S2261), ((&dom_7)->hit));
    fcptStorePreviousLayer((_S2215), (5U), (make_uint4 (asuint_0((&(&dom_7)->hit)->uv).x, asuint_0((&(&dom_7)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S2215), (make_float4 ((&sel_8)->color.x, (&sel_8)->color.y, (&sel_8)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_24)
{
    uint3  result_15;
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
        *_slang_vector_get_element_ptr(&result_15, i_31) = (F32_asuint((_slang_vector_get_element(x_24, i_31))));
        i_31 = i_31 + int(1);
    }
    return result_15;
}

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_1)
{
    uint _S2262 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S2263 = _S2262 != 4294967295U;
    if(_S2263)
    {
        uint2  _S2264 = make_uint2 (_S2262, _S2262 >> 14U) & make_uint2 (16383U);
        int2  _S2265 = make_int2 ((int)_S2264.x, (int)_S2264.y);
        ShiftJob _S2266 = (ShiftJob{});
        ShiftJob shift_job_0 = _S2266;
        Shift _S2267 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S2268 = _S2262 >> 28U;
        bool _S2269 = spatialJob_0(_S2265, _S2268, &shift_job_0, true);
        Shift shifted_1;
        if(_S2269)
        {
            Domain _S2270 = (&shift_job_0)->dom;
            Reservoir _S2271 = (&shift_job_0)->r;
            Shift _S2272 = passShift_0(&_S2270, &_S2271);
            shifted_1 = _S2272;
        }
        else
        {
            shifted_1 = _S2267;
        }
        fcptStoreShiftData((_S2265), (_S2268), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S2273 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S2274 = _S2273 != 4294967295U;
    if(_S2274)
    {
        uint2  _S2275 = make_uint2 (_S2273, _S2273 >> 14U) & make_uint2 (16383U);
        int2  _S2276 = make_int2 ((int)_S2275.x, (int)_S2275.y);
        int2  _S2277 = storedNeighbor_0(_S2276);
        uint _S2278 = _S2273 >> 28U;
        Shift _S2279 = temporalShiftAt_0(_S2276, _S2277, _S2278);
        fcptStoreTemporalShift((_S2276), (_S2278), (make_uint4 (asuint_1(_S2279.f).x, asuint_1(_S2279.f).y, asuint_1(_S2279.f).z, (F32_asuint((_S2279.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_9, float b_11, float t_11)
{
    return a_9 + (b_11 - a_9) * t_11;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S2280 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S2281 = make_int2 ((int)_S2280.x, (int)_S2280.y);
    float3  _S2282 = make_float3 (0.0f);
    float2  _S2283 = make_float2 (0.0f);
    FKHit _S2284 = Hit_x24init_0(_S2283, 0U, 0U, 0U, 0.0f);
    Domain _S2285 = Domain_x24init_0(_S2282, _S2282, &_S2284, 0.0f, 0.0f, _S2283);
    Domain dom_8 = _S2285;
    bool _S2286 = (fcptCurrentDomain((_S2281), (&dom_8)));
    bool _S2287 = !_S2286;
    if(_S2287)
    {
        Reservoir _S2288 = (Reservoir{});
        fcptStoreReservoirTemporal((_S2281), (_S2288), ((&dom_8)->hit));
        return;
    }
    Reservoir _S2289 = (fcptLoadReservoirInitial((_S2281)));
    bool _S2290 = (fcptTemporalQueued());
    bool _S2291 = (fcptSceneUnchanged());
    bool _S2292;
    if(_S2291)
    {
        _S2292 = true;
    }
    else
    {
        _S2292 = !_S2290;
    }
    int2  q_3;
    if(_S2292)
    {
        int2  _S2293 = sampleNeighbor_0(_S2281, _S2289.seed);
        q_3 = _S2293;
    }
    else
    {
        int2  _S2294 = storedNeighbor_0(_S2281);
        q_3 = _S2294;
    }
    bool _S2295 = (q_3.x) >= int(0);
    Reservoir r_9;
    if(_S2295)
    {
        Reservoir _S2296 = (fcptLoadReservoirPrevious((q_3)));
        float _S2297 = (F32_min((_S2296.c), (20.0f)));
        uint _S2298 = (fcptRestirDecorrelation());
        bool _S2299 = _S2298 == 1U;
        float c_t_0;
        if(_S2299)
        {
            uint4  _S2300 = (fcptDuplication((q_3)));
            float _S2301 = (U32_asfloat((_S2300.x)));
            float _S2302 = interpolate_0(20.0f, 1.0f, (F32_pow((_S2301), (0.10000000149011612f))));
            float _S2303 = (F32_min((_S2296.c), (_S2302)));
            c_t_0 = _S2303;
        }
        else
        {
            c_t_0 = _S2297;
        }
        bool _S2304 = (fcptSceneUnchanged());
        float4  _S2305 = make_float4 (_S2296.f.x, _S2296.f.y, _S2296.f.z, 1.0f);
        bool _S2306 = !_S2304;
        if(_S2306)
        {
            _S2292 = _S2290;
        }
        else
        {
            _S2292 = false;
        }
        float4  to_current_0;
        if(_S2292)
        {
            uint4  _S2307 = (fcptTemporalShift((_S2281), (0U)));
            float4  _S2308 = asfloat_0(_S2307);
            to_current_0 = _S2308;
        }
        else
        {
            if(_S2306)
            {
                _S2292 = !_S2290;
            }
            else
            {
                _S2292 = false;
            }
            if(_S2292)
            {
                Shift _S2309 = temporalShiftAt_0(_S2281, q_3, 0U);
                float4  _S2310 = make_float4 (_S2309.f.x, _S2309.f.y, _S2309.f.z, _S2309.jac);
                to_current_0 = _S2310;
            }
            else
            {
                to_current_0 = _S2305;
            }
        }
        Domain own_3 = _S2285;
        if(_S2304)
        {
            _S2292 = true;
        }
        else
        {
            bool _S2311 = (fcptPreviousScenes());
            bool _S2312 = !_S2311;
            if(_S2312)
            {
                _S2292 = (_S2289.w) > 0.0f;
            }
            else
            {
                _S2292 = false;
            }
            if(_S2292)
            {
                bool _S2313 = (fcptStoredDomainInitial((_S2281), (_S2289.seed), (&own_3)));
                _S2292 = _S2313;
            }
            else
            {
                _S2292 = false;
            }
            if(_S2292)
            {
                Domain _S2314 = (fcptPreviousDomain((q_3), (_S2289.seed)));
                Domain _S2315 = _S2314;
                Domain _S2316 = own_3;
                bool _S2317 = sameDomain_0(&_S2315, &_S2316);
                _S2292 = _S2317;
            }
            else
            {
                _S2292 = false;
            }
        }
        float4  _S2318 = make_float4 (_S2289.f.x, _S2289.f.y, _S2289.f.z, 1.0f);
        bool _S2319 = !_S2292;
        if(_S2319)
        {
            _S2292 = _S2290;
        }
        else
        {
            _S2292 = false;
        }
        float4  to_previous_0;
        if(_S2292)
        {
            uint4  _S2320 = (fcptTemporalShift((_S2281), (1U)));
            float4  _S2321 = asfloat_0(_S2320);
            to_previous_0 = _S2321;
        }
        else
        {
            if(_S2319)
            {
                _S2292 = !_S2290;
            }
            else
            {
                _S2292 = false;
            }
            if(_S2292)
            {
                Shift _S2322 = temporalShiftAt_0(_S2281, q_3, 1U);
                float4  _S2323 = make_float4 (_S2322.f.x, _S2322.f.y, _S2322.f.z, _S2322.jac);
                to_previous_0 = _S2323;
            }
            else
            {
                to_previous_0 = _S2318;
            }
        }
        float _S2324 = resamplingTarget(_S2289.f);
        float _S2325 = resamplingTarget(_S2296.f);
        Selection _S2326 = (Selection{});
        Selection sel_9 = _S2326;
        uint _S2327 = (fcptFrame());
        uint _S2328 = hash(_S2327);
        uint _S2329 = global_invocation_id_1.x;
        uint2  _S2330 = (fcptRenderSize());
        uint _S2331 = stream(_S2328, _S2329 + _S2330.x * global_invocation_id_1.y);
        uint _S2332 = stream(_S2331, 194U);
        (&sel_9)->random_state = _S2332;
        float _S2333 = _S2289.c * _S2324;
        float4  _S2334 = to_previous_0;
        float _S2335 = resamplingTarget(float3 {_S2334.x, _S2334.y, _S2334.z});
        float _S2336 = _S2333 / (_S2333 + c_t_0 * _S2335);
        float _S2337 = c_t_0 * _S2325;
        float4  _S2338 = to_current_0;
        float3  _S2339 = float3 {_S2338.x, _S2338.y, _S2338.z};
        float _S2340 = resamplingTarget(_S2339);
        float _S2341 = _S2337 / (_S2337 + _S2289.c * _S2340);
        float2  _S2342 = make_float2 (_S2336, _S2341);
        offerShifted(&sel_9, _S2289, Shift_x24init_0(_S2289.f, 1.0f), _S2336);
        offerShifted(&sel_9, _S2296, Shift_x24init_0(_S2339, to_current_0.w), _S2341);
        Reservoir _S2343 = finalize(sel_9, _S2289.c + c_t_0);
        r_9 = _S2343;
    }
    else
    {
        r_9 = _S2289;
    }
    fcptStoreReservoirTemporal((_S2281), (r_9), ((&dom_8)->hit));
    return;
}

static __device__ void restir_initial_regen_0(uint3  global_invocation_id_2)
{
    uint2  _S2344 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S2345 = make_int2 ((int)_S2344.x, (int)_S2344.y);
    float3  _S2346 = make_float3 (0.0f);
    float2  _S2347 = make_float2 (0.0f);
    FKHit _S2348 = Hit_x24init_0(_S2347, 0U, 0U, 0U, 0.0f);
    Domain _S2349 = Domain_x24init_0(_S2346, _S2346, &_S2348, 0.0f, 0.0f, _S2347);
    Domain dom_9 = _S2349;
    uint _S2350 = global_invocation_id_2.x;
    uint2  _S2351 = (fcptRenderSize());
    uint _S2352 = _S2350 + _S2351.x * global_invocation_id_2.y;
    bool _S2353 = (fcptCurrentDomain((_S2345), (&dom_9)));
    bool _S2354 = !_S2353;
    if(_S2354)
    {
        Reservoir _S2355 = (Reservoir{});
        fcptStoreReservoirInitial((_S2345), (_S2355), ((&dom_9)->hit));
        fcptStorePathColor((_S2352), (make_float4 (0.0f)));
        return;
    }
    uint _S2356 = (fcptFrame());
    uint _S2357 = hash(_S2356);
    uint _S2358 = stream(_S2357, _S2352);
    Selection _S2359 = (Selection{});
    Selection initial_0 = _S2359;
    (&initial_0)->random_state = _S2352;
    (&initial_0)->sums = true;
    uint _S2360 = stream(_S2358, 0U);
    (&(&initial_0)->r)->seed = _S2360;
    FKHit _S2361 = (&dom_9)->hit;
    uint _S2362 = (fcptSamples());
    float _S2363 = 1.0f / float(_S2362);
    float3  seen_3 = _S2346;
    uint _S2364 = (fcptFrame());
    Domain _S2365 = dom_9;
    Reservoir r_10;
    Domain path_2;
    bool _S2366 = beginPath_0(_S2345, _S2352, _S2364, &_S2365, _S2363, &r_10, &path_2, &seen_3);
    bool _S2367;
    if(_S2366)
    {
        _S2367 = ((&(&initial_0)->r)->seed) == ((&r_10)->seed);
    }
    else
    {
        _S2367 = false;
    }
    FKHit hit_4;
    if(_S2367)
    {
        FKHit _S2368 = (&path_2)->hit;
        hit_4 = _S2368;
    }
    else
    {
        hit_4 = _S2361;
    }
    if(_S2366)
    {
        _S2367 = true;
    }
    else
    {
        bool _S2369 = nextPath_0(&initial_0, _S2363, seen_3, &r_10, &path_2);
        _S2367 = _S2369;
    }
    if(_S2367)
    {
        Shift _S2370 = (fcptWalkRegen((path_2), (r_10), (_S2363), (&initial_0)));
    }
    Reservoir _S2371 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S2345), (_S2371), (hit_4));
    return;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_3)
{
    uint2  _S2372 = uint2 {global_invocation_id_3.x, global_invocation_id_3.y};
    int2  _S2373 = make_int2 ((int)_S2372.x, (int)_S2372.y);
    float3  _S2374 = make_float3 (0.0f);
    float2  _S2375 = make_float2 (0.0f);
    FKHit _S2376 = Hit_x24init_0(_S2375, 0U, 0U, 0U, 0.0f);
    Domain _S2377 = Domain_x24init_0(_S2374, _S2374, &_S2376, 0.0f, 0.0f, _S2375);
    Domain dom_10 = _S2377;
    bool _S2378 = (fcptCurrentDomain((_S2373), (&dom_10)));
    bool _S2379 = !_S2378;
    if(_S2379)
    {
        Reservoir _S2380 = (Reservoir{});
        fcptStoreReservoirInitial((_S2373), (_S2380), ((&dom_10)->hit));
        return;
    }
    uint _S2381 = global_invocation_id_3.x;
    uint2  _S2382 = (fcptRenderSize());
    uint _S2383 = _S2381 + _S2382.x * global_invocation_id_3.y;
    uint _S2384 = (fcptFrame());
    uint _S2385 = hash(_S2384);
    uint _S2386 = stream(_S2385, _S2383);
    Selection _S2387 = (Selection{});
    Selection initial_1 = _S2387;
    uint _S2388 = stream(_S2386, 193U);
    (&initial_1)->random_state = _S2388;
    bool _S2389 = (fcptRestirUsed());
    bool _S2390 = !_S2389;
    (&initial_1)->sums = _S2390;
    uint _S2391 = stream(_S2386, 0U);
    (&(&initial_1)->r)->seed = _S2391;
    FKHit _S2392 = (&dom_10)->hit;
    uint _S2393 = (fcptSamples());
    float _S2394 = 1.0f / float(_S2393);
    FKHit hit_5 = _S2392;
    uint i_32 = 0U;
    float3  seen_4 = _S2374;
    for(;;)
    {
        uint _S2395 = (fcptSamples());
        if(i_32 < _S2395)
        {
        }
        else
        {
            break;
        }
        Reservoir _S2396 = (Reservoir{});
        Reservoir r_11 = _S2396;
        uint _S2397 = (fcptFrame());
        uint _S2398 = (fcptSamples());
        uint _S2399 = _S2397 * _S2398 + i_32;
        uint _S2400 = noiseOrigin(_S2372, _S2399);
        (&r_11)->seed = _S2400;
        uint _S2401 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S2402 = wavelengthStratum(_S2383, _S2399);
        uint _S2403 = insertBits_0(_S2401, _S2402, 25U, 7U);
        (&r_11)->path = _S2403;
        Domain path_3 = dom_10;
        bool _S2404 = seedDomain_0(_S2373, (&r_11)->seed, &path_3);
        bool _S2405 = !_S2404;
        if(_S2405)
        {
            float3  _S2406 = (fcptMissed((_S2373), (path_3), (_S2394)));
            float3  seen_5 = seen_4 + _S2406;
            seen_4 = seen_5;
            uint i_33 = i_32 + 1U;
            i_32 = i_33;
            continue;
        }
        Domain _S2407 = path_3;
        Reservoir _S2408 = r_11;
        Shift _S2409 = passWalk_0(&_S2407, &_S2408, false, _S2394, &initial_1);
        bool _S2410 = ((&(&initial_1)->r)->seed) == ((&r_11)->seed);
        FKHit hit_6;
        if(_S2410)
        {
            FKHit _S2411 = (&path_3)->hit;
            hit_6 = _S2411;
        }
        else
        {
            hit_6 = hit_5;
        }
        hit_5 = hit_6;
        uint i_33 = i_32 + 1U;
        i_32 = i_33;
    }
    uint _S2412 = (fcptSamples());
    float3  seen_6 = seen_4 + (&initial_1)->glow / make_float3 (float(_S2412));
    float3  _S2413 = seen_6 + (&initial_1)->color;
    bool _S2414 = (&initial_1)->sums;
    float3  _S2415 = _slang_select(_S2414, _S2413,seen_6);
    fcptAddColor((_S2373), (make_float4 (_S2415.x, _S2415.y, _S2415.z, 1.0f)));
    Reservoir _S2416 = finalize(initial_1, 1.0f);
    fcptStoreReservoirInitial((_S2373), (_S2416), (hit_5));
    return;
}

static __device__ Shift walkPaths_1(Domain * first_4, Reservoir * first_r_1, bool replay_3, float scale_7, Selection * sel_10)
{
    bool collides_2;
    bool viewed_2;
    bool passed_1;
    bool turned_2;
    bool is_inside_9;
    bool passes_1;
    bool passed_2;
    uint b_12;
    uint layer_2;
    float3  spectral_weight_2;
    float3  throughput_11;
    float3  chain_throughput_3;
    float density_17;
    float spread_5;
    float width_11;
    float sky_pdf_5;
    float wavelength_17;
    float threshold_1;
    int _S2417;
    Shift ended_1;
    float density_18;
    float spread_6;
    float width_12;
    float sky_pdf_6;
    uint b_13;
    float spread_7;
    float width_13;
    Domain dom_11 = *first_4;
    Reservoir r_12 = *first_r_1;
    float3  _S2418 = make_float3 (0.0f);
    Shift _S2419 = Shift_x24init_0(_S2418, 0.0f);
    uint _S2420 = extractBits_0((&r_12)->path, 0U, 5U);
    uint _S2421 = extractBits_0((&r_12)->path, 5U, 5U);
    uint _S2422 = extractBits_0((&r_12)->path, 10U, 2U);
    uint _S2423 = extractBits_0((&r_12)->path, 12U, 3U);
    bool path_done_0;
    if(replay_3)
    {
        bool _S2424 = _S2423 == 4U;
        uint _S2425 = _slang_select(_S2424, 1U,0U);
        uint _S2426 = _S2420 + _S2425;
        uint _S2427 = (fcptMaxBounces());
        bool _S2428 = _S2423 == 1U;
        if(_S2428)
        {
            path_done_0 = true;
        }
        else
        {
            path_done_0 = _S2423 == 2U;
        }
        uint _S2429 = _slang_select(path_done_0, 1U,0U);
        path_done_0 = _S2426 > (_S2427 + _S2429);
    }
    else
    {
        path_done_0 = false;
    }
    if(path_done_0)
    {
        return _S2419;
    }
    uint _S2430 = _S2421 - 1U;
    bool _S2431 = _S2423 == 3U;
    uint _S2432 = _slang_select(_S2431, 1U,0U);
    uint _S2433 = _S2420 + _S2432;
    bool _S2434 = _S2422 == 0U;
    uint _S2435 = _slang_select(_S2434, _S2433,_S2430);
    FKHit _S2436 = (fcptReservoirHit((r_12)));
    FKRay ray_4;
    FKHit hit_7;
    float3  scatter_in_1;
    float3  weight_3;
    float3  glowed_1;
    float3  extinction_in_1;
    float g_in_1;
    uint filling_3;
    NEEVertex nee_vertex_2;
    Vertex prev_2;
    Reservoir chain_2;
    Domain _S2437 = dom_11;
    Reservoir _S2438 = r_12;
    float3  _S2439 = _S2437.x1 - _S2437.x0;
    float3  _S2440 = ((((_S2439)) * make_float3(rnorm3df(((_S2439)).x, ((_S2439)).y, ((_S2439)).z))));
    FKRay _S2441 = Ray_x24init_0(_S2437.x1, _S2440);
    ray_4 = _S2441;
    hit_7 = _S2437.hit;
    scatter_in_1 = _S2418;
    float3  _S2442 = make_float3 (1.0f);
    weight_3 = _S2442;
    glowed_1 = _S2418;
    extinction_in_1 = _S2418;
    g_in_1 = 0.0f;
    filling_3 = 4294967295U;
    float width_14 = _S2437.width + _S2437.spread * length_0(_S2439);
    NEEVertex _S2443 = NEEVertex_x24init_0(true, 0.0f, _S2418, _S2418, _S2418);
    nee_vertex_2 = _S2443;
    Vertex _S2444 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    prev_2 = _S2444;
    Reservoir _S2445 = (Reservoir{});
    chain_2 = _S2445;
    (&chain_2)->seed = _S2438.seed;
    uint _S2446 = extractBits_0(_S2438.path, 24U, 8U);
    uint strata_2 = insertBits_0(0U, _S2446, 24U, 8U);
    (&chain_2)->path = strata_2;
    (&ray_4)->origin = (&dom_11)->x0;
    float _S2447 = length_0((&dom_11)->x1 - (&dom_11)->x0);
    (&hit_7)->distance = _S2447;
    FKMedium _S2448 = (fcptCameraMedium(((&ray_4)->unit_direction), ((&hit_7)->distance), (&filling_3)));
    uint _S2449 = filling_3;
    bool _S2450 = (fcptVaryingUsed());
    uint _S2451 = _slang_select(_S2450, _S2449,4294967295U);
    filling_3 = _S2451;
    scatter_in_1 = _S2448.scatter;
    extinction_in_1 = _S2448.extinction;
    g_in_1 = _S2448.g;
    Domain _S2452 = dom_11;
    Reservoir _S2453 = r_12;
    Reservoir _S2454 = chain_2;
    uint _S2455 = filling_3;
    for(;;)
    {
        bool _S2456 = (fcptVaryingUsed());
        if(_S2456)
        {
            path_done_0 = _S2455 != 4294967295U;
        }
        else
        {
            path_done_0 = false;
        }
        if(path_done_0)
        {
            float _S2457 = (fcptMajorant((_S2455)));
            bool _S2458 = _S2457 > 0.0f;
            collides_2 = _S2458;
        }
        else
        {
            bool _S2459 = any_1(scatter_in_1 > make_float3 (0.0f));
            collides_2 = _S2459;
        }
        if(replay_3)
        {
            viewed_2 = 4294967295U == _S2435;
        }
        else
        {
            viewed_2 = false;
        }
        if(viewed_2)
        {
            viewed_2 = _S2422 == 1U;
        }
        else
        {
            viewed_2 = false;
        }
        if(viewed_2)
        {
            viewed_2 = collides_2;
        }
        else
        {
            viewed_2 = false;
        }
        if(viewed_2)
        {
            ended_1 = _S2419;
            sky_pdf_5 = 0.0f;
            spread_5 = _S2437.spread;
            width_11 = _S2452.width;
            density_17 = 1.0f;
            throughput_11 = _S2442;
            b_12 = 4294967295U;
            path_done_0 = true;
            break;
        }
        bool _S2460 = (&prev_2)->rough;
        if(_S2460)
        {
            viewed_2 = !collides_2;
        }
        else
        {
            viewed_2 = false;
        }
        (&prev_2)->rough = viewed_2;
        uint _S2461 = stream(_S2453.seed, 384U);
        uint tracking_2 = _S2461;
        weight_3 = _S2442;
        glowed_1 = _S2418;
        b_12 = 4294967295U;
        spectral_weight_2 = _S2442;
        density_17 = 1.0f;
        spread_5 = _S2437.spread;
        width_11 = _S2452.width;
        sky_pdf_5 = 0.0f;
        for(;;)
        {
            if(((&hit_7)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S2417 = int(1);
                break;
            }
            float _S2462 = (&hit_7)->distance;
            if(path_done_0)
            {
                float3  _S2463 = (&ray_4)->origin;
                float3  _S2464 = (&ray_4)->unit_direction;
                float _S2465 = (&hit_7)->distance;
                bool _S2466 = b_12 == 4294967295U;
                uint _S2467 = _slang_select(_S2466, 0U,b_12);
                uint _S2468 = (&prev_2)->lobe;
                uint _S2469 = _slang_select(_S2466, 3U,_S2468);
                float _S2470 = (fcptTrackMedium((_S2455), (_S2463), (_S2464), (_S2465), (&tracking_2), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S2467), (_S2469), (_S2466)));
                wavelength_17 = _S2470;
            }
            else
            {
                if(collides_2)
                {
                    uint _S2471 = noiseAddress(_S2453.seed, b_12);
                    Random _S2472 = draw(_S2471, 10U);
                    float _S2473 = 3.0f * _S2472.value;
                    uint _S2474 = (U32_min((uint(_S2473)), (2U)));
                    float _S2475 = - (F32_log((1.0f - (_S2473 - float(_S2474))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S2474);
                    wavelength_17 = _S2475;
                }
                else
                {
                    wavelength_17 = _S2462;
                }
            }
            bool _S2476 = !(wavelength_17 < ((&hit_7)->distance));
            if(_S2476)
            {
                _S2417 = int(1);
                break;
            }
            fcptScattered((scatter_in_1), (extinction_in_1));
            if(path_done_0)
            {
                viewed_2 = !replay_3;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                uint _S2477 = b_12 + 1U;
                uint _S2478 = (fcptMaxBounces());
                passed_1 = _S2477 <= _S2478;
            }
            else
            {
                passed_1 = false;
            }
            if(passed_1)
            {
                float3  _S2479 = pathColor(spectral_weight_2 * glowed_1, _S2442, 0.0f);
                float3  _S2480 = _S2479 / make_float3 (density_17);
                float3  _S2481 = sel_10->glow + _S2480;
                sel_10->glow = _S2481;
            }
            else
            {
            }
            glowed_1 = _S2418;
            uint b_14 = b_12 + 1U;
            uint _S2482 = (fcptMaxBounces());
            bool _S2483 = b_14 > _S2482;
            if(_S2483)
            {
                _S2417 = int(0);
                ended_1 = _S2419;
                wavelength_17 = spread_5;
                threshold_1 = width_11;
                throughput_11 = spectral_weight_2;
                layer_2 = b_14;
                break;
            }
            float3  _S2484 = (&ray_4)->origin + make_float3 (wavelength_17) * (&ray_4)->unit_direction;
            (&ray_4)->origin = _S2484;
            bool _S2485 = !path_done_0;
            if(_S2485)
            {
                float3  _S2486 = flightWeight_0(scatter_in_1, extinction_in_1, wavelength_17, true);
                float3  _S2487 = spectral_weight_2 * _S2486;
                throughput_11 = _S2487;
            }
            else
            {
                float3  _S2488 = spectral_weight_2 * weight_3;
                throughput_11 = _S2488;
            }
            uint _S2489 = stream(_S2453.seed, b_14 + 320U);
            tracking_2 = _S2489;
            weight_3 = _S2442;
            float width_15 = width_11 + spread_5 * wavelength_17;
            float _S2490 = spread_5 + 3.14159274101257324f;
            bool _S2491 = !replay_3;
            if(_S2491)
            {
                turned_2 = true;
            }
            else
            {
                bool _S2492 = b_14 == _S2435;
                if(_S2492)
                {
                    turned_2 = _S2485;
                }
                else
                {
                    turned_2 = false;
                }
            }
            if(turned_2)
            {
                float3  _S2493 = (&ray_4)->origin;
                float3  _S2494 = (&ray_4)->unit_direction;
                float3  _S2495 = (&ray_4)->unit_direction;
                uint _S2496 = noiseAddress(_S2453.seed, b_14);
                float3  _S2497 = extinction_in_1;
                float3  _S2498 = extinction_in_1;
                uint2  _S2499 = make_uint2 (_S2455);
                float3  _S2500 = (&ray_4)->unit_direction;
                uint _S2501 = arrivalLobe_0(b_14, (&prev_2)->lobe);
                FKHit _S2502 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S2503 = _S2502;
                ShadowContext _S2504 = ShadowContext_x24init_0(_S2497, _S2498, _S2499, _S2500, b_14, _S2501, false, wavelength_17, width_15, &_S2503, false);
                ShadowContext _S2505 = _S2504;
                TreeSample _S2506 = sampleLightTree_0(_S2493, _S2494, _S2495, 0.0f, true, _S2496, &_S2505);
                float _S2507 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S2506.dir));
                uint _S2508 = (fcptMaxBounces());
                bool _S2509 = b_14 < _S2508;
                if(_S2509)
                {
                    is_inside_9 = (_S2506.density) > 0.0f;
                }
                else
                {
                    is_inside_9 = false;
                }
                float _S2510 = _slang_select(is_inside_9, _S2507,0.0f);
                float3  _S2511 = throughput_11 * _S2506.radiance;
                float _S2512 = powerHeuristic(_S2506.density, _S2510);
                float3  _S2513 = pathColor(_S2511 * make_float3 (_S2507 * _S2512), _S2442, 0.0f);
                chain_throughput_3 = _S2513;
            }
            else
            {
                chain_throughput_3 = _S2418;
            }
            if(replay_3)
            {
                is_inside_9 = b_14 == _S2435;
            }
            else
            {
                is_inside_9 = false;
            }
            if(is_inside_9)
            {
                bool _S2514 = _S2422 == 2U;
                if(_S2514)
                {
                    float _S2515 = resamplingTarget(chain_throughput_3);
                    path_done_0 = _S2515 > 0.0f;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    Shift _S2516 = Shift_x24init_0(chain_throughput_3, 1.0f);
                    _S2417 = int(0);
                    ended_1 = _S2516;
                    wavelength_17 = _S2490;
                    threshold_1 = width_15;
                    layer_2 = b_14;
                    break;
                }
                _S2417 = int(0);
                ended_1 = _S2419;
                wavelength_17 = _S2490;
                threshold_1 = width_15;
                layer_2 = b_14;
                break;
            }
            if(replay_3)
            {
                uint _S2517 = (fcptMaxBounces());
                passes_1 = b_14 >= _S2517;
            }
            else
            {
                passes_1 = false;
            }
            if(passes_1)
            {
                _S2417 = int(0);
                ended_1 = _S2419;
                wavelength_17 = _S2490;
                threshold_1 = width_15;
                layer_2 = b_14;
                break;
            }
            if(_S2491)
            {
                Reservoir candidate_10 = _S2454;
                uint _S2518 = extractBits_0(_S2454.path, 24U, 8U);
                uint _S2519 = insertBits_0(0U, _S2518, 24U, 8U);
                uint _S2520 = extractBits_0(_S2454.path, 10U, 2U);
                bool _S2521 = _S2520 == 1U;
                if(_S2521)
                {
                    float3  _S2522 = safeDivide(chain_throughput_3, _S2418);
                    (&candidate_10)->radiance = _S2522;
                }
                else
                {
                    uint _S2523 = insertBits_0(_S2519, b_14 + 1U, 5U, 5U);
                    uint _S2524 = insertBits_0(_S2523, 2U, 10U, 2U);
                    (&candidate_10)->path = _S2524;
                }
                Reservoir _S2525 = withEnd(candidate_10, 0U, b_14, chain_throughput_3);
                offer(sel_10, _S2525, chain_throughput_3 * make_float3 (scale_7) / make_float3 (density_17));
                float _S2526 = survivalProbability(abs_0(throughput_11), density_17);
                uint _S2527 = (fcptMaxBounces());
                bool _S2528 = b_14 >= _S2527;
                if(_S2528)
                {
                    passed_2 = true;
                }
                else
                {
                    bool _S2529 = _S2526 < 1.0f;
                    if(_S2529)
                    {
                        uint _S2530 = noiseAddress(_S2453.seed, b_14);
                        Random _S2531 = draw(_S2530, 8U);
                        passed_2 = _S2526 < (_S2531.value);
                    }
                    else
                    {
                        passed_2 = false;
                    }
                }
                if(passed_2)
                {
                    _S2417 = int(0);
                    ended_1 = _S2419;
                    wavelength_17 = _S2490;
                    threshold_1 = width_15;
                    layer_2 = b_14;
                    break;
                }
                float _S2532 = density_17 * _S2526;
                density_17 = _S2532;
            }
            else
            {
            }
            float phase_pdf_2 = 0.0f;
            uint _S2533 = noiseAddress(_S2453.seed, b_14);
            float3  _S2534 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S2533, &phase_pdf_2);
            (&ray_4)->unit_direction = _S2534;
            NEEVertex _S2535 = NEEVertex_x24init_0(false, phase_pdf_2, (&ray_4)->origin, _S2418, (&ray_4)->origin);
            nee_vertex_2 = _S2535;
            Vertex _S2536 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_2 = _S2536;
            float _S2537 = (&prev_2)->pdf;
            FKRay _S2538 = ray_4;
            FKHit _S2539 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S2540 = (fcptTraverseInstanceBVH((_S2538), (true), (4.294967296e+09f), (false), (_S2539), (false)));
            hit_7 = _S2540;
            b_12 = b_14;
            spectral_weight_2 = throughput_11;
            spread_5 = _S2490;
            width_11 = width_15;
            sky_pdf_5 = _S2537;
        }
        if(_S2417 != int(1))
        {
            spread_5 = wavelength_17;
            width_11 = threshold_1;
            b_12 = layer_2;
            path_done_0 = true;
            break;
        }
        ended_1 = _S2419;
        throughput_11 = spectral_weight_2;
        path_done_0 = false;
        break;
    }
    if(path_done_0)
    {
        return ended_1;
    }
    bool _S2541 = b_12 == 4294967295U;
    bool _S2542 = ((&hit_7)->instance_index) == 4294967295U;
    if(_S2542)
    {
        Reservoir _S2543 = r_12;
        Reservoir _S2544 = chain_2;
        FKRay _S2545 = ray_4;
        Vertex _S2546 = prev_2;
        NEEVertex _S2547 = nee_vertex_2;
        Shift _S2548 = escape_0(&_S2543, replay_3, _S2435, _S2422, _S2420, _S2423, scale_7, strata_2, &_S2544, _S2418, b_12, &_S2545, throughput_11, density_17, &_S2546, &_S2547, sky_pdf_5, _S2442, 0.0f, sel_10);
        return _S2548;
    }
    FKHit _S2549 = hit_7;
    uint _S2550 = filling_3;
    float3  _S2551 = scatter_in_1;
    float3  _S2552 = extinction_in_1;
    float3  _S2553 = weight_3;
    float3  _S2554 = glowed_1;
    float3  _S2555 = (&ray_4)->origin + make_float3 (_S2549.distance) * (&ray_4)->unit_direction;
    (&ray_4)->origin = _S2555;
    bool _S2556 = (fcptVaryingUsed());
    if(_S2556)
    {
        path_done_0 = _S2550 != 4294967295U;
    }
    else
    {
        path_done_0 = false;
    }
    if(path_done_0)
    {
        bool _S2557 = !replay_3;
        if(_S2557)
        {
            float3  _S2558 = pathColor(throughput_11 * _S2554, _S2442, 0.0f);
            float3  _S2559 = _S2558 / make_float3 (density_17);
            float3  _S2560 = sel_10->glow + _S2559;
            sel_10->glow = _S2560;
        }
        else
        {
        }
        float3  _S2561 = throughput_11 * _S2553;
        throughput_11 = _S2561;
    }
    else
    {
        bool _S2562 = any_1(_S2552 > _S2418);
        if(_S2562)
        {
            float3  _S2563 = flightWeight_0(_S2551, _S2552, _S2549.distance, false);
            float3  _S2564 = throughput_11 * _S2563;
            throughput_11 = _S2564;
        }
        else
        {
        }
    }
    float width_16 = width_11 + spread_5 * _S2549.distance;
    float2  _S2565 = (&dom_11)->raster;
    uint _S2566 = b_12 + 1U;
    path_done_0 = false;
    float2  raster_2 = _S2565;
    viewed_2 = _S2541;
    b_12 = _S2566;
    width_11 = width_16;
    layer_2 = 0U;
    passed_1 = false;
    wavelength_17 = 0.0f;
    threshold_1 = 0.0f;
    spectral_weight_2 = _S2442;
    uint strata_3 = strata_2;
    turned_2 = false;
    is_inside_9 = false;
    chain_throughput_3 = _S2418;
    float3  reconnection_1 = _S2418;
    passes_1 = false;
    for(;;)
    {
        bool turned_3;
        bool is_inside_10;
        bool viewed_3;
        bool passes_2;
        bool path_done_1;
        uint b_15;
        uint layer_3;
        float3  throughput_12;
        float3  spectral_weight_3;
        float3  chain_throughput_4;
        float3  reconnection_2;
        float width_17;
        float wavelength_18;
        float threshold_2;
        float density_19;
        float sky_pdf_7;
        float spread_8;
        float2  raster_3;
        if(path_done_0)
        {
            if(replay_3)
            {
                collides_2 = true;
            }
            else
            {
                bool _S2567 = regenerating_0(sel_10->sums);
                collides_2 = !_S2567;
            }
            if(collides_2)
            {
                passed_2 = true;
            }
            else
            {
                bool _S2568 = nextPath_0(sel_10, scale_7, _S2418, &r_12, &dom_11);
                passed_2 = !_S2568;
            }
            if(passed_2)
            {
                break;
            }
            Domain _S2569 = dom_11;
            Reservoir _S2570 = r_12;
            float3  _S2571 = _S2569.x1 - _S2569.x0;
            float3  _S2572 = ((((_S2571)) * make_float3(rnorm3df(((_S2571)).x, ((_S2571)).y, ((_S2571)).z))));
            FKRay _S2573 = Ray_x24init_0(_S2569.x1, _S2572);
            ray_4 = _S2573;
            hit_7 = _S2569.hit;
            scatter_in_1 = _S2418;
            weight_3 = _S2442;
            glowed_1 = _S2418;
            extinction_in_1 = _S2418;
            g_in_1 = 0.0f;
            filling_3 = 4294967295U;
            float width_18 = _S2569.width + _S2569.spread * length_0(_S2571);
            nee_vertex_2 = _S2443;
            prev_2 = _S2444;
            Reservoir _S2574 = (Reservoir{});
            chain_2 = _S2574;
            (&chain_2)->seed = _S2570.seed;
            uint _S2575 = extractBits_0(_S2570.path, 24U, 8U);
            uint strata_4 = insertBits_0(0U, _S2575, 24U, 8U);
            (&chain_2)->path = strata_4;
            (&ray_4)->origin = (&dom_11)->x0;
            float _S2576 = length_0((&dom_11)->x1 - (&dom_11)->x0);
            (&hit_7)->distance = _S2576;
            Domain _S2577 = dom_11;
            FKHit _S2578 = hit_7;
            uint _S2579 = filling_3;
            float3  _S2580 = scatter_in_1;
            float3  _S2581 = extinction_in_1;
            float3  _S2582 = weight_3;
            float3  _S2583 = glowed_1;
            float3  _S2584 = (&ray_4)->origin + make_float3 (_S2578.distance) * (&ray_4)->unit_direction;
            (&ray_4)->origin = _S2584;
            bool _S2585 = (fcptVaryingUsed());
            if(_S2585)
            {
                turned_3 = _S2579 != 4294967295U;
            }
            else
            {
                turned_3 = false;
            }
            if(turned_3)
            {
                bool _S2586 = !replay_3;
                if(_S2586)
                {
                    float3  _S2587 = pathColor(_S2583, _S2442, 0.0f);
                    float3  _S2588 = sel_10->glow + _S2587;
                    sel_10->glow = _S2588;
                }
                else
                {
                }
                throughput_12 = _S2582;
            }
            else
            {
                bool _S2589 = any_1(_S2581 > _S2418);
                if(_S2589)
                {
                    float3  _S2590 = flightWeight_0(_S2580, _S2581, _S2578.distance, false);
                    throughput_12 = _S2590;
                }
                else
                {
                    throughput_12 = _S2442;
                }
            }
            float width_19 = _S2577.width + _S2569.spread * _S2578.distance;
            float2  _S2591 = (&dom_11)->raster;
            raster_3 = _S2591;
            b_15 = 0U;
            width_17 = width_19;
            layer_3 = 0U;
            passed_2 = false;
            wavelength_18 = 0.0f;
            threshold_2 = 0.0f;
            turned_3 = false;
            is_inside_10 = false;
            spectral_weight_3 = _S2442;
            density_19 = 1.0f;
            strata_3 = strata_4;
            chain_throughput_4 = _S2418;
            reconnection_2 = _S2418;
            viewed_3 = true;
            sky_pdf_7 = 0.0f;
            spread_8 = _S2569.spread;
            passes_2 = false;
            path_done_1 = false;
        }
        else
        {
            raster_3 = raster_2;
            b_15 = b_12;
            width_17 = width_11;
            layer_3 = layer_2;
            passed_2 = passed_1;
            wavelength_18 = wavelength_17;
            throughput_12 = throughput_11;
            threshold_2 = threshold_1;
            turned_3 = turned_2;
            is_inside_10 = is_inside_9;
            spectral_weight_3 = spectral_weight_2;
            density_19 = density_17;
            chain_throughput_4 = chain_throughput_3;
            reconnection_2 = reconnection_1;
            viewed_3 = viewed_2;
            sky_pdf_7 = sky_pdf_5;
            spread_8 = spread_5;
            passes_2 = passes_1;
            path_done_1 = path_done_0;
        }
        float2  _S2592 = make_float2 (-1.0f);
        bool _S2593 = (fcptLampsUsed());
        if(_S2593)
        {
            collides_2 = ((&hit_7)->is_point_light) == 1U;
        }
        else
        {
            collides_2 = false;
        }
        bool _S2594;
        if(replay_3)
        {
            _S2594 = _S2422 == 1U;
        }
        else
        {
            _S2594 = false;
        }
        bool _S2595;
        if(_S2594)
        {
            _S2595 = b_15 == _S2421;
        }
        else
        {
            _S2595 = false;
        }
        bool _S2596;
        if(_S2595)
        {
            bool _S2597 = ((&hit_7)->instance_index) != (_S2436.instance_index);
            if(_S2597)
            {
                _S2596 = true;
            }
            else
            {
                _S2596 = ((&hit_7)->triangle_index) != (_S2436.triangle_index);
            }
        }
        else
        {
            _S2596 = false;
        }
        if(_S2596)
        {
            return _S2419;
        }
        FKMedium _S2598 = Medium_x24init_0(_S2418, _S2418, 0.0f);
        BSDFMaterial _S2599 = Material_x24init_0(_S2418, _S2418, 0.0f, 0.0f, 0.0f, 0.0f, _S2418, _S2442, 1.0f, _S2418, _S2418, 0.5f, 0.0f, 0.0f, _S2418, 0.0f, _S2418, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S2442, _S2418);
        FKMedium _S2600 = _S2598;
        FKSurface _S2601 = Surface_x24init_0(_S2418, _S2418, 0.0f, &_S2599, false, 0U, 1.0f, false, &_S2600, 4294967295U, _S2418, 0U, 0U);
        FKSurface surface_13 = _S2601;
        bool _S2602 = !collides_2;
        bool scatter_3;
        bool is_inside_11;
        float3  throughput_13;
        float3  front_n_1;
        float geometry_density_2;
        if(_S2602)
        {
            uint _S2603 = noiseAddress((&r_12)->seed, b_15);
            uint _S2604 = arrivalLobe_0(b_15, (&prev_2)->lobe);
            FKSurface _S2605 = (fcptSurfaceAtPath((hit_7), ((&ray_4)->origin), (_S2603), (width_17), (layer_3), (b_15), (_S2604), ((&ray_4)->unit_direction), (raster_3)));
            surface_13 = _S2605;
            float3  _S2606 = (&(&surface_13)->material)->emissive;
            float3  _S2607 = _slang_select(passed_2, _S2418,_S2606);
            (&(&surface_13)->material)->emissive = _S2607;
            uint _S2608 = noiseAddress((&r_12)->seed, b_15);
            Random _S2609 = draw(_S2608, 9U);
            FKSurface _S2610 = surface_13;
            FKSurface _S2611 = uncovered_0(&_S2610, _S2609.value);
            surface_13 = _S2611;
            float3  _S2612 = (&surface_13)->smooth_n;
            float _S2613 = facingSign((&(&surface_13)->material)->transmission, (&surface_13)->geometry_n, (&ray_4)->unit_direction);
            bool _S2614 = _S2613 < 0.0f;
            bool _S2615 = ((&(&surface_13)->material)->transmission) > 0.0f;
            if(_S2615)
            {
                bool _S2616 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_13)->geometry_n);
                scatter_3 = _S2616;
            }
            else
            {
                scatter_3 = false;
            }
            FKSurface _S2617 = surface_13;
            FKSurface _S2618 = facingRay_0(&_S2617, (&ray_4)->unit_direction);
            surface_13 = _S2618;
            if(passed_2)
            {
                bool _S2619 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_13)->geometry_n);
                is_inside_11 = _S2619;
            }
            else
            {
                is_inside_11 = scatter_3;
            }
            if(is_inside_11)
            {
                float _S2620 = (&hit_7)->distance;
                float3  _S2621 = (&(&surface_13)->material)->absorption;
                float _S2622 = upsample((&(&surface_13)->material)->absorption, wavelength_18);
                float3  _S2623 = make_float3 (_S2622);
                bool _S2624 = wavelength_18 > 0.0f;
                float3  _S2625 = _slang_select(_S2624, _S2623,_S2621);
                float3  _S2626 = beerLambert(_S2620, _S2625);
                float3  _S2627 = throughput_12 * _S2626;
                throughput_13 = _S2627;
            }
            else
            {
                throughput_13 = throughput_12;
            }
            bool _S2628 = !(&surface_13)->skip;
            float geometry_density_3 = (F32_abs((dot_0((&surface_13)->geometry_n, (&ray_4)->unit_direction)))) / ((&hit_7)->distance * (&hit_7)->distance);
            bool _S2629 = b_15 == _S2566;
            if(_S2629)
            {
                float _S2630 = 0.00251327408477664f / geometry_density_3;
                geometry_density_2 = _S2630;
            }
            else
            {
                geometry_density_2 = threshold_2;
            }
            float _S2631 = geometry_density_2;
            scatter_3 = _S2628;
            geometry_density_2 = geometry_density_3;
            threshold_1 = _S2631;
            front_n_1 = _S2612;
            turned_2 = _S2614;
        }
        else
        {
            scatter_3 = false;
            geometry_density_2 = 0.0f;
            threshold_1 = threshold_2;
            throughput_13 = throughput_12;
            front_n_1 = _S2418;
            turned_2 = turned_3;
            is_inside_11 = is_inside_10;
        }
        bool _S2632;
        if(scatter_3)
        {
            _S2632 = (&prev_2)->rough;
        }
        else
        {
            _S2632 = false;
        }
        bool _S2633;
        if(_S2632)
        {
            _S2633 = ((&prev_2)->pdf * geometry_density_2 * threshold_1) <= 1.0f;
        }
        else
        {
            _S2633 = false;
        }
        float _S2634 = dot_0((&surface_13)->smooth_n, - (&ray_4)->unit_direction);
        bool _S2635 = (fcptDispersionUsed());
        bool _S2636;
        if(_S2635)
        {
            _S2636 = wavelength_18 == 0.0f;
        }
        else
        {
            _S2636 = false;
        }
        bool _S2637;
        if(_S2636)
        {
            _S2637 = scatter_3;
        }
        else
        {
            _S2637 = false;
        }
        bool _S2638;
        if(_S2637)
        {
            bool _S2639 = dispersive((&surface_13)->material);
            _S2638 = _S2639;
        }
        else
        {
            _S2638 = false;
        }
        float3  throughput_14;
        if(_S2638)
        {
            uint _S2640 = stream((&r_12)->seed, 512U);
            Random _S2641 = pcg(_S2640);
            uint _S2642 = extractBits_0((&r_12)->path, 25U, 7U);
            float _S2643 = (float(_S2642) + _S2641.value) / 128.0f;
            uint _S2644 = extractBits_0((&r_12)->path, 24U, 1U);
            bool _S2645 = _S2644 == 1U;
            float _S2646 = _slang_select(_S2645, _S2643,_S2641.value);
            float2  _S2647 = sampleWavelength(_S2646);
            float wavelength_19 = _S2647.x;
            float3  _S2648 = wavelengthWeights(wavelength_19);
            float3  _S2649 = _S2648 / make_float3 (_S2647.y);
            float _S2650 = upsample(throughput_13, wavelength_19);
            float3  _S2651 = make_float3 (_S2650);
            float _S2652 = upsample(scatter_in_1, wavelength_19);
            float3  _S2653 = make_float3 (_S2652);
            scatter_in_1 = _S2653;
            float _S2654 = upsample(extinction_in_1, wavelength_19);
            float3  _S2655 = make_float3 (_S2654);
            extinction_in_1 = _S2655;
            wavelength_17 = wavelength_19;
            throughput_14 = _S2651;
            spectral_weight_2 = _S2649;
        }
        else
        {
            wavelength_17 = wavelength_18;
            throughput_14 = throughput_13;
            spectral_weight_2 = spectral_weight_3;
        }
        BSDFMaterial material_33 = pathMaterial((&surface_13)->material, wavelength_17);
        bool _S2656 = (fcptHairUsed());
        bool _S2657;
        if(_S2656)
        {
            _S2657 = (dot_0((&surface_13)->hair, (&surface_13)->hair)) > 0.0f;
        }
        else
        {
            _S2657 = false;
        }
        bool _S2658;
        if(_S2657)
        {
            _S2658 = true;
        }
        else
        {
            BSDFMaterial _S2659 = material_33;
            bool _S2660 = isTranslucent_0(&_S2659);
            _S2658 = _S2660;
        }
        bool _S2661;
        if(_S2658)
        {
            _S2661 = true;
        }
        else
        {
            bool _S2662 = (material_33.transmission) > 0.0f;
            if(_S2662)
            {
                uint _S2663 = (fcptLayers((hit_7)));
                _S2661 = _S2663 == 1U;
            }
            else
            {
                _S2661 = false;
            }
        }
        float2  _S2664 = wavelengthEta(material_33, _S2634, wavelength_17);
        Facets facets_10;
        if(_S2657)
        {
            Facets _S2665 = Facets_x24init_0(_S2418, _S2418);
            facets_10 = _S2665;
        }
        else
        {
            Facets _S2666 = drawFacets((&ray_4)->unit_direction, (&surface_13)->smooth_n, material_33, (&surface_13)->random_state);
            facets_10 = _S2666;
        }
        bool _S2667 = ((&surface_13)->closure_count) >= 2U;
        bool nee_4;
        if(scatter_3)
        {
            uint _S2668 = (fcptMaxBounces());
            nee_4 = b_15 <= _S2668;
        }
        else
        {
            nee_4 = false;
        }
        bool _S2669;
        if(nee_4)
        {
            _S2669 = _S2667;
        }
        else
        {
            _S2669 = false;
        }
        bool nee_5;
        if(_S2669)
        {
            bool _S2670 = closuresNEE((&surface_13)->closure_offset, (&surface_13)->closure_count, wavelength_17, _S2634, _S2664.x, _S2664.y);
            nee_5 = _S2670;
        }
        else
        {
            if(nee_4)
            {
                bool _S2671 = neeDecision(material_33, _S2634, _S2664.x, _S2664.y);
                nee_5 = _S2671;
            }
            else
            {
                nee_5 = nee_4;
            }
        }
        bool _S2672;
        if(passed_2)
        {
            _S2672 = true;
        }
        else
        {
            _S2672 = layer_3 != 0U;
        }
        bool nee_6;
        if(_S2672)
        {
            nee_6 = false;
        }
        else
        {
            nee_6 = nee_5;
        }
        float3  _S2673 = emitted_0(material_33.emissive, (&ray_4)->unit_direction, front_n_1);
        float3  emission_3;
        if(collides_2)
        {
            uint _S2674 = arrivalLobe_0(b_15, (&prev_2)->lobe);
            float3  _S2675 = (fcptCalculatePointLightContrib(((&hit_7)->instance_index), ((&ray_4)->unit_direction), (b_15), (_S2674), ((&hit_7)->distance)));
            emission_3 = _S2675;
        }
        else
        {
            emission_3 = _S2673;
        }
        bool _S2676 = !replay_3;
        bool _S2677;
        if(_S2676)
        {
            _S2677 = true;
        }
        else
        {
            _S2677 = b_15 >= _S2435;
        }
        bool _S2678;
        if(_S2677)
        {
            float _S2679 = rgb_to_greyscale(emission_3);
            _S2678 = _S2679 > 0.0f;
        }
        else
        {
            _S2678 = false;
        }
        float3  emission_4;
        if(_S2678)
        {
            NEEVertex _S2680 = nee_vertex_2;
            FKHit _S2681 = hit_7;
            float _S2682 = emissionWeight_0(&_S2680, &_S2681, (&ray_4)->origin);
            float3  emission_5 = emission_3 * make_float3 (_S2682);
            emission_4 = emission_5;
        }
        else
        {
            emission_4 = emission_3;
        }
        bool _S2683;
        if(replay_3)
        {
            _S2683 = _S2422 == 1U;
        }
        else
        {
            _S2683 = false;
        }
        bool _S2684;
        if(_S2683)
        {
            _S2684 = b_15 > _S2421;
        }
        else
        {
            _S2684 = false;
        }
        bool _S2685;
        if(_S2684)
        {
            _S2685 = b_15 == _S2420;
        }
        else
        {
            _S2685 = false;
        }
        bool _S2686;
        if(_S2685)
        {
            bool _S2687 = _S2423 == 1U;
            if(_S2687)
            {
                _S2686 = true;
            }
            else
            {
                _S2686 = _S2423 == 2U;
            }
        }
        else
        {
            _S2686 = false;
        }
        if(_S2686)
        {
            bool _S2688 = collides_2 != (_S2423 == 2U);
            if(_S2688)
            {
                return _S2419;
            }
            float3  _S2689 = pathColor(throughput_14 * emission_4, spectral_weight_2, wavelength_17);
            return Shift_x24init_0(_S2689 / make_float3 ((&r_12)->jac), density_19 / (&r_12)->jac);
        }
        uint _S2690 = extractBits_0((&chain_2)->path, 10U, 2U);
        bool _S2691 = _S2690 == 1U;
        Reservoir here_1 = chain_2;
        uint _S2692 = insertBits_0(strata_3, b_15, 5U, 5U);
        uint _S2693 = insertBits_0(_S2692, 1U, 10U, 2U);
        uint _S2694 = insertBits_0(_S2693, (&prev_2)->lobe, 15U, 3U);
        bool _S2695 = (&prev_2)->inside;
        uint _S2696 = _slang_select(_S2695, 1U,0U);
        uint _S2697 = insertBits_0(_S2694, _S2696, 22U, 1U);
        (&here_1)->path = _S2697;
        uint _S2698 = (&here_1)->path;
        bool _S2699 = wavelength_17 > 0.0f;
        uint _S2700 = _slang_select(_S2699, 1U,0U);
        uint _S2701 = insertBits_0(_S2698, _S2700, 23U, 1U);
        (&here_1)->path = _S2701;
        float _S2702 = (&prev_2)->pdf * geometry_density_2;
        (&here_1)->jac = _S2702;
        fcptWithReservoirHit((&here_1), (&hit_7));
        bool _S2703;
        if(replay_3)
        {
            _S2703 = _S2422 == 1U;
        }
        else
        {
            _S2703 = false;
        }
        bool _S2704;
        if(_S2703)
        {
            _S2704 = b_15 == _S2421;
        }
        else
        {
            _S2704 = false;
        }
        bool _S2705 = b_15 == _S2435;
        bool _S2706;
        if(_S2705)
        {
            bool _S2707 = !scatter_3;
            if(_S2707)
            {
                _S2706 = true;
            }
            else
            {
                bool _S2708 = _S2422 != 1U;
                if(_S2708)
                {
                    _S2706 = _S2422 != 3U;
                }
                else
                {
                    _S2706 = false;
                }
            }
        }
        else
        {
            _S2706 = false;
        }
        bool _S2709;
        if(_S2706)
        {
            _S2709 = _S2422 == 2U;
        }
        else
        {
            _S2709 = false;
        }
        bool _S2710;
        if(_S2709)
        {
            _S2710 = !_S2633;
        }
        else
        {
            _S2710 = false;
        }
        bool _S2711;
        if(_S2710)
        {
            _S2711 = _S2423 != 4U;
        }
        else
        {
            _S2711 = false;
        }
        bool _S2712 = _S2421 == _S2420;
        bool _S2713;
        if(_S2712)
        {
            _S2713 = _S2423 == 0U;
        }
        else
        {
            _S2713 = false;
        }
        bool _S2714;
        if(_S2713)
        {
            _S2714 = ((&hit_7)->instance_index) == (_S2436.instance_index);
        }
        else
        {
            _S2714 = false;
        }
        bool _S2715;
        if(_S2714)
        {
            _S2715 = ((&hit_7)->triangle_index) == (_S2436.triangle_index);
        }
        else
        {
            _S2715 = false;
        }
        bool _S2716;
        if(_S2715)
        {
            _S2716 = _S2633;
        }
        else
        {
            _S2716 = false;
        }
        bool _S2717 = _slang_select(_S2704, _S2716,_S2711);
        bool _S2718;
        if(nee_6)
        {
            _S2718 = _slang_select(replay_3, _S2717,scatter_3);
        }
        else
        {
            _S2718 = false;
        }
        TreeSample _S2719 = TreeSample_x24init_0(_S2418, _S2418, 0.0f, 0U);
        uint2  _S2720 = make_uint2 (0U);
        float2  _S2721 = make_float2 (0.0f);
        FKHit _S2722 = Hit_x24init_0(_S2721, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S2723 = _S2722;
        ShadowContext _S2724 = ShadowContext_x24init_0(_S2418, _S2418, _S2720, _S2418, 0U, 0U, false, 0.0f, 0.0f, &_S2723, false);
        bool _S2725;
        if(nee_6)
        {
            _S2725 = _S2677;
        }
        else
        {
            _S2725 = false;
        }
        ShadowContext context_6;
        if(_S2725)
        {
            uint _S2726 = arrivalLobe_0(b_15, (&prev_2)->lobe);
            FKMedium _S2727 = (fcptOutsideMedium((hit_7)));
            FKSurface _S2728 = surface_13;
            FKHit _S2729 = hit_7;
            FKMedium _S2730 = _S2727;
            ShadowContext _S2731 = shadowContext_0(&_S2728, turned_2, extinction_in_1, filling_3, (&ray_4)->unit_direction, b_15, _S2726, (&hit_7)->distance, width_17, &_S2729, _S2657, &_S2730);
            context_6 = _S2731;
        }
        else
        {
            context_6 = _S2724;
        }
        float3  lit_1;
        TreeSample light_5;
        if(_S2718)
        {
            float3  light_n_1 = (&surface_13)->smooth_n;
            float3  _S2732 = _slang_select(_S2657, _S2418,light_n_1);
            uint _S2733 = noiseAddress((&r_12)->seed, b_15);
            ShadowContext _S2734 = context_6;
            TreeSample _S2735 = sampleLightTree_0((&ray_4)->origin, _S2732, (&surface_13)->geometry_n, (&surface_13)->geometry_offset, _S2661, _S2733, &_S2734);
            bool _S2736 = any_1((_S2735.radiance) != _S2418);
            if(_S2736)
            {
                uint _S2737 = (fcptMaxBounces());
                bool _S2738 = b_15 < _S2737;
                if(_S2657)
                {
                    FKSurface _S2739 = surface_13;
                    TreeSample _S2740 = _S2735;
                    float3  _S2741 = hairLight_0(&_S2739, (&ray_4)->unit_direction, &_S2740, _S2738);
                    lit_1 = _S2741;
                }
                else
                {
                    if(_S2667)
                    {
                        TreeSample _S2742 = _S2735;
                        FKSurface _S2743 = surface_13;
                        float3  _S2744 = closuresLight_0((&ray_4)->unit_direction, &_S2742, &_S2743, wavelength_17, _S2664, _S2738);
                        lit_1 = _S2744;
                    }
                    else
                    {
                        float _S2745 = _S2664.x;
                        float _S2746 = _S2664.y;
                        TreeSample _S2747 = _S2735;
                        BSDFMaterial _S2748 = material_33;
                        Facets _S2749 = facets_10;
                        float3  _S2750 = lightBSDF_0((&ray_4)->unit_direction, &_S2747, (&surface_13)->smooth_n, (&surface_13)->geometry_n, &_S2748, _S2745, _S2746, _S2738, &_S2749);
                        lit_1 = _S2750;
                    }
                }
            }
            else
            {
                lit_1 = _S2418;
            }
            light_5 = _S2735;
        }
        else
        {
            light_5 = _S2719;
            lit_1 = _S2418;
        }
        bool _S2751;
        bool viewed_4;
        bool _S2752;
        bool refracted_11;
        bool _S2753;
        bool _S2754;
        float3  throughput_15;
        float density_20;
        if(_S2704)
        {
            bool _S2755 = !_S2633;
            if(_S2755)
            {
                return _S2419;
            }
            uint _S2756 = extractBits_0((&r_12)->path, 23U, 1U);
            bool _S2757 = _S2699 != (_S2756 == 1U);
            if(_S2757)
            {
                return _S2419;
            }
            float3  throughput_16 = throughput_14 * make_float3 (geometry_density_2);
            float density_21 = density_19 * geometry_density_2;
            if(_S2712)
            {
                _S2751 = _S2423 == 1U;
            }
            else
            {
                _S2751 = false;
            }
            if(_S2751)
            {
                float3  _S2758 = pathColor(throughput_16 * emission_4, spectral_weight_2, wavelength_17);
                return Shift_x24init_0(_S2758 / make_float3 ((&r_12)->jac), density_21 / (&r_12)->jac);
            }
            if(_S2712)
            {
                viewed_4 = _S2423 == 0U;
            }
            else
            {
                viewed_4 = false;
            }
            if(viewed_4)
            {
                bool _S2759 = !nee_6;
                if(_S2759)
                {
                    path_done_0 = true;
                }
                else
                {
                    float _S2760 = rgb_to_greyscale(light_5.radiance);
                    path_done_0 = !(_S2760 > 0.0f);
                }
                if(path_done_0)
                {
                    return _S2419;
                }
                float3  _S2761 = pathColor(throughput_16 * lit_1, spectral_weight_2, wavelength_17);
                return Shift_x24init_0(_S2761 / make_float3 ((&r_12)->jac), density_21 / (&r_12)->jac);
            }
            if(_S2712)
            {
                _S2752 = _S2423 == 4U;
            }
            else
            {
                _S2752 = false;
            }
            if(_S2752)
            {
                bool _S2762 = !nee_6;
                if(_S2762)
                {
                    return _S2419;
                }
                if(_S2657)
                {
                    Facets _S2763 = drawFacets((&ray_4)->unit_direction, (&surface_13)->smooth_n, material_33, (&surface_13)->random_state);
                    facets_10 = _S2763;
                }
                if(_S2667)
                {
                    float _S2764 = _S2664.x;
                    float _S2765 = _S2664.y;
                    float _S2766 = environmentPdf_0((&r_12)->dir);
                    float3  _S2767 = closuresSky_0((&ray_4)->unit_direction, (&r_12)->dir, (&surface_13)->smooth_n, (&surface_13)->geometry_n, (&surface_13)->closure_offset, (&surface_13)->closure_count, wavelength_17, _S2764, _S2765, is_inside_11, (&surface_13)->random_state, _S2766, b_15 + 1U);
                    float3  _S2768 = pathColor(throughput_16 * (_S2767 * (&r_12)->radiance), spectral_weight_2, wavelength_17);
                    return Shift_x24init_0(_S2768 / make_float3 ((&r_12)->jac), density_21 / (&r_12)->jac);
                }
                bool _S2769 = (fcptWorldReadsPath());
                if(_S2769)
                {
                    float _S2770 = environmentPdf_0((&r_12)->dir);
                    FKSurface _S2771 = surface_13;
                    BSDFMaterial _S2772 = material_33;
                    Facets _S2773 = facets_10;
                    FixedArray<float3 , 6>  terms_8;
                    FixedArray<float, 6>  pdfs_10;
                    float3  _S2774 = skyLobes_0((&ray_4)->unit_direction, (&r_12)->dir, &_S2771, &_S2772, _S2664, is_inside_11, &_S2773, _S2770, &terms_8, &pdfs_10);
                    uint _S2775 = b_15 + 1U;
                    FixedArray<float3 , 6>  _S2776 = terms_8;
                    FixedArray<float, 6>  _S2777 = pdfs_10;
                    float3  _S2778 = skyColor_0((&r_12)->dir, &_S2776, &_S2777, _S2775);
                    float3  _S2779 = pathColor(throughput_16 * (_S2778 * (&r_12)->radiance), spectral_weight_2, wavelength_17);
                    return Shift_x24init_0(_S2779 / make_float3 ((&r_12)->jac), density_21 / (&r_12)->jac);
                }
                float _S2780 = environmentPdf_0((&r_12)->dir);
                float3  _S2781 = skyBSDF((&ray_4)->unit_direction, (&r_12)->dir, surface_13, material_33, _S2664, is_inside_11, facets_10, _S2780);
                float3  _S2782 = pathColor(throughput_16 * _S2781 * (&r_12)->radiance, spectral_weight_2, wavelength_17);
                return Shift_x24init_0(_S2782 / make_float3 ((&r_12)->jac), density_21 / (&r_12)->jac);
            }
            uint _S2783 = extractBits_0((&r_12)->path, 21U, 1U);
            bool _S2784 = nee_6 != (_S2783 == 1U);
            if(_S2784)
            {
                return _S2419;
            }
            throughput_15 = throughput_16;
            density_20 = density_21;
        }
        else
        {
            if(replay_3)
            {
                _S2751 = _S2705;
            }
            else
            {
                _S2751 = false;
            }
            if(_S2751)
            {
                bool _S2785 = !scatter_3;
                if(_S2785)
                {
                    viewed_4 = true;
                }
                else
                {
                    bool _S2786 = _S2422 != 1U;
                    if(_S2786)
                    {
                        viewed_4 = _S2422 != 3U;
                    }
                    else
                    {
                        viewed_4 = false;
                    }
                }
            }
            else
            {
                viewed_4 = false;
            }
            if(viewed_4)
            {
                bool _S2787 = _S2422 == 2U;
                if(_S2787)
                {
                    path_done_0 = nee_6;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S2633;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = _S2423 == 4U;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    if(_S2657)
                    {
                        return _S2419;
                    }
                    uint _S2788 = noiseAddress((&r_12)->seed, b_15);
                    FKRay _S2789 = ray_4;
                    FKSurface _S2790 = surface_13;
                    Facets _S2791 = facets_10;
                    ShadowContext _S2792 = context_6;
                    SkySample _S2793 = sampleSky_0(&_S2789, &_S2790, wavelength_17, _S2664, is_inside_11, _S2788, &_S2791, &_S2792);
                    float3  _S2794 = pathColor(throughput_14 * _S2793.color, spectral_weight_2, wavelength_17);
                    return Shift_x24init_0(_S2794, 1.0f);
                }
                if(_S2787)
                {
                    path_done_0 = nee_6;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S2633;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float _S2795 = rgb_to_greyscale(light_5.radiance);
                    bool _S2796 = !(_S2795 > 0.0f);
                    if(_S2796)
                    {
                        return _S2419;
                    }
                    float3  _S2797 = pathColor(throughput_14 * lit_1, spectral_weight_2, wavelength_17);
                    return Shift_x24init_0(_S2797, 1.0f);
                }
                if(_S2434)
                {
                    path_done_0 = _S2423 == 2U;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = collides_2;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float3  _S2798 = pathColor(throughput_14 * emission_4, spectral_weight_2, wavelength_17);
                    return Shift_x24init_0(_S2798, 1.0f);
                }
                if(_S2434)
                {
                    path_done_0 = _S2423 == 1U;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = scatter_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S2633;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float3  _S2799 = pathColor(throughput_14 * emission_4, spectral_weight_2, wavelength_17);
                    return Shift_x24init_0(_S2799, 1.0f);
                }
                return _S2419;
            }
            else
            {
                if(_S2676)
                {
                    _S2752 = scatter_3;
                }
                else
                {
                    _S2752 = false;
                }
                if(_S2752)
                {
                    bool _S2800 = b_15 > 0U;
                    if(_S2800)
                    {
                        Reservoir candidate_11 = chain_2;
                        if(_S2691)
                        {
                            float3  _S2801 = safeDivide(throughput_14 * emission_4, chain_throughput_4);
                            (&candidate_11)->radiance = _S2801;
                        }
                        else
                        {
                            if(_S2633)
                            {
                                candidate_11 = here_1;
                            }
                        }
                        float3  _S2802 = pathColor(throughput_14 * emission_4, spectral_weight_2, wavelength_17);
                        Reservoir _S2803 = withEnd(candidate_11, 1U, b_15, _S2802);
                        offer(sel_10, _S2803, _S2802 * make_float3 (scale_7) / make_float3 (density_19));
                    }
                    else
                    {
                        float3  _S2804 = pathColor(throughput_14 * emission_4, spectral_weight_2, wavelength_17);
                        float3  _S2805 = sel_10->glow + _S2804;
                        sel_10->glow = _S2805;
                    }
                    if(nee_6)
                    {
                        float3  _S2806 = pathColor(throughput_14 * lit_1, spectral_weight_2, wavelength_17);
                        Reservoir candidate_12 = chain_2;
                        if(_S2691)
                        {
                            float3  _S2807 = safeDivide(_S2806, chain_throughput_4);
                            (&candidate_12)->radiance = _S2807;
                        }
                        else
                        {
                            if(_S2633)
                            {
                                candidate_12 = here_1;
                                uint _S2808 = insertBits_0((&candidate_12)->path, 1U, 21U, 1U);
                                (&candidate_12)->path = _S2808;
                                (&candidate_12)->dir = light_5.dir;
                                (&candidate_12)->radiance = light_5.radiance;
                            }
                            else
                            {
                                uint _S2809 = insertBits_0(strata_3, b_15 + 1U, 5U, 5U);
                                uint _S2810 = insertBits_0(_S2809, 2U, 10U, 2U);
                                (&candidate_12)->path = _S2810;
                            }
                        }
                        Reservoir _S2811 = withEnd(candidate_12, 0U, b_15, _S2806);
                        offer(sel_10, _S2811, _S2806 * make_float3 (scale_7) / make_float3 (density_19));
                    }
                    if(nee_6)
                    {
                        refracted_11 = !_S2657;
                    }
                    else
                    {
                        refracted_11 = false;
                    }
                    if(refracted_11)
                    {
                        bool _S2812 = environmentMapped_0();
                        _S2753 = _S2812;
                    }
                    else
                    {
                        _S2753 = false;
                    }
                    if(_S2753)
                    {
                        uint _S2813 = (fcptMaxBounces());
                        _S2754 = b_15 < _S2813;
                    }
                    else
                    {
                        _S2754 = false;
                    }
                    if(_S2754)
                    {
                        uint _S2814 = noiseAddress((&r_12)->seed, b_15);
                        FKRay _S2815 = ray_4;
                        FKSurface _S2816 = surface_13;
                        Facets _S2817 = facets_10;
                        ShadowContext _S2818 = context_6;
                        SkySample _S2819 = sampleSky_0(&_S2815, &_S2816, wavelength_17, _S2664, is_inside_11, _S2814, &_S2817, &_S2818);
                        float3  _S2820 = pathColor(throughput_14 * _S2819.color, spectral_weight_2, wavelength_17);
                        Reservoir candidate_13 = chain_2;
                        if(_S2691)
                        {
                            float3  _S2821 = safeDivide(_S2820, chain_throughput_4);
                            (&candidate_13)->radiance = _S2821;
                        }
                        else
                        {
                            if(_S2633)
                            {
                                candidate_13 = here_1;
                                uint _S2822 = insertBits_0((&candidate_13)->path, 1U, 21U, 1U);
                                (&candidate_13)->path = _S2822;
                                (&candidate_13)->dir = _S2819.dir;
                                (&candidate_13)->radiance = _S2819.radiance;
                            }
                            else
                            {
                                uint _S2823 = insertBits_0(strata_3, b_15 + 1U, 5U, 5U);
                                uint _S2824 = insertBits_0(_S2823, 2U, 10U, 2U);
                                (&candidate_13)->path = _S2824;
                            }
                        }
                        Reservoir _S2825 = withEnd(candidate_13, 4U, b_15, _S2820);
                        offer(sel_10, _S2825, _S2820 * make_float3 (scale_7) / make_float3 (density_19));
                    }
                }
            }
            throughput_15 = throughput_14;
            density_20 = density_19;
        }
        if(scatter_3)
        {
            uint _S2826 = (fcptMaxBounces());
            _S2751 = b_15 <= _S2826;
        }
        else
        {
            _S2751 = false;
        }
        bool wrong_side_1;
        bool _S2827;
        bool _S2828;
        bool _S2829;
        bool _S2830;
        bool straight_1;
        bool _S2831;
        bool _S2832;
        bool _S2833;
        bool _S2834;
        bool _S2835;
        bool collides_3;
        bool _S2836;
        bool _S2837;
        bool _S2838;
        bool _S2839;
        bool _S2840;
        bool _S2841;
        bool _S2842;
        bool _S2843;
        bool _S2844;
        bool _S2845;
        bool passes_3;
        bool is_inside_12;
        uint b_16;
        float3  reconnection_3;
        float3  throughput_17;
        float3  throughput_18;
        float3  throughput_19;
        float3  chain_throughput_5;
        float sky_pdf_8;
        float spread_9;
        float density_22;
        float density_23;
        if(_S2751)
        {
            if(replay_3)
            {
                viewed_4 = _S2705;
            }
            else
            {
                viewed_4 = false;
            }
            uint _S2846 = extractBits_0((&r_12)->path, 15U, 3U);
            uint _S2847 = extractBits_0((&r_12)->path, 18U, 3U);
            uint _S2848 = _slang_select(_S2704, _S2847,_S2846);
            float3  _S2849 = (&r_12)->dir;
            bool refracted_12 = _S2848 == 1U;
            SampleBSDF _S2850 = SampleBSDF_x24init_0(_S2418, _S2418, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S2850;
            if(_S2667)
            {
                _S2752 = !_S2657;
            }
            else
            {
                _S2752 = false;
            }
            Facets facets_11;
            BSDFMaterial material_34;
            if(_S2752)
            {
                ClosurePick_0 _S2851 = closuresPick_0((&ray_4)->unit_direction, (&surface_13)->smooth_n, (&surface_13)->closure_offset, (&surface_13)->closure_count, wavelength_17, (&surface_13)->random_state);
                bool _S2852 = (_S2851.total_4) > 0.0f;
                if(_S2852)
                {
                    material_34 = _S2851.material_25;
                    facets_11 = _S2851.facets_5;
                }
                else
                {
                    material_34 = material_33;
                    facets_11 = facets_10;
                }
                sky_pdf_8 = _S2851.total_4;
            }
            else
            {
                material_34 = material_33;
                sky_pdf_8 = 1.0f;
                facets_11 = facets_10;
            }
            if(viewed_4)
            {
                uint _S2853 = extractBits_0((&r_12)->path, 22U, 1U);
                bool _S2854 = is_inside_11 != (_S2853 == 1U);
                if(_S2854)
                {
                    return _S2419;
                }
                bool _S2855 = _S2422 == 1U;
                if(_S2855)
                {
                    float3  _S2856 = (fcptHitPosition((_S2436)));
                    reconnection_3 = _S2856;
                }
                else
                {
                    reconnection_3 = reconnection_2;
                }
                if(refracted_12)
                {
                    refracted_11 = true;
                }
                else
                {
                    BSDFMaterial _S2857 = material_34;
                    bool _S2858 = isTranslucent_0(&_S2857);
                    if(_S2858)
                    {
                        refracted_11 = _S2848 == 0U;
                    }
                    else
                    {
                        refracted_11 = false;
                    }
                    if(refracted_11)
                    {
                        float3  _S2859 = (&surface_13)->smooth_n;
                        float3  _S2860 = (&r_12)->dir;
                        float3  _S2861 = reconnection_3 - (&ray_4)->origin;
                        float3  _S2862 = _slang_select(_S2855, _S2861,_S2860);
                        _S2753 = (dot_0(_S2859, _S2862) * _S2634) < 0.0f;
                    }
                    else
                    {
                        _S2753 = false;
                    }
                    refracted_11 = _S2753;
                }
                if(_S2855)
                {
                    float3  _S2863 = (&ray_4)->origin;
                    float _S2864 = (&surface_13)->geometry_offset;
                    float3  _S2865 = (&surface_13)->smooth_n;
                    float3  _S2866 = - (&surface_13)->smooth_n;
                    bool _S2867 = is_inside_11 != refracted_11;
                    float3  _S2868 = _slang_select(_S2867, _S2866,_S2865);
                    float3  _S2869 = reconnection_3 - (_S2863 + make_float3 (_S2864) * _S2868);
                    float3  _S2870 = ((((_S2869)) * make_float3(rnorm3df(((_S2869)).x, ((_S2869)).y, ((_S2869)).z))));
                    throughput_17 = _S2870;
                }
                else
                {
                    throughput_17 = _S2849;
                }
                bool _S2871 = !_S2657;
                if(_S2871)
                {
                    bool _S2872 = wrongSide_0(is_inside_11, refracted_11, throughput_17, (&surface_13)->geometry_n);
                    _S2753 = _S2872;
                }
                else
                {
                    _S2753 = false;
                }
                if(_S2753)
                {
                    return _S2419;
                }
                float3  _S2873 = reconnection_3;
                reconnection_3 = throughput_17;
                b_16 = _S2848;
                wrong_side_1 = false;
                throughput_17 = _S2873;
            }
            else
            {
                bool _S2874 = !_S2704;
                if(_S2874)
                {
                    if(_S2667)
                    {
                        refracted_11 = !_S2657;
                    }
                    else
                    {
                        refracted_11 = false;
                    }
                    if(refracted_11)
                    {
                        _S2753 = !(sky_pdf_8 > 0.0f);
                    }
                    else
                    {
                        _S2753 = false;
                    }
                    if(_S2753)
                    {
                        if(replay_3)
                        {
                            return _S2419;
                        }
                        b_16 = b_15;
                        path_done_0 = true;
                        viewed_2 = viewed_3;
                        width_11 = width_17;
                        layer_2 = layer_3;
                        passed_1 = passed_2;
                        throughput_11 = throughput_15;
                        density_17 = density_20;
                        is_inside_12 = is_inside_11;
                        chain_throughput_5 = chain_throughput_4;
                        reconnection_3 = reconnection_2;
                        sky_pdf_5 = sky_pdf_7;
                        spread_5 = spread_8;
                        passes_3 = passes_2;
                        uint _S2875 = b_16 + 1U;
                        raster_2 = _S2592;
                        b_12 = _S2875;
                        is_inside_9 = is_inside_12;
                        chain_throughput_3 = chain_throughput_5;
                        reconnection_1 = reconnection_3;
                        passes_1 = passes_3;
                        continue;
                    }
                    SampleBSDF bsdf_sampled_1;
                    if(_S2657)
                    {
                        SampleBSDF _S2876 = (fcptSampleHair(((&surface_13)->hair), (material_34.albedo), (material_34.specular_tint), ((&ray_4)->unit_direction), ((&surface_13)->random_state)));
                        bsdf_sampled_1 = _S2876;
                    }
                    else
                    {
                        SampleBSDF _S2877 = sampleBSDF((&ray_4)->unit_direction, (&surface_13)->smooth_n, material_34, _S2664.x, _S2664.y, facets_11, (&surface_13)->random_state, _S2721);
                        bsdf_sampled_1 = _S2877;
                    }
                    if(_S2657)
                    {
                        _S2754 = !(((&bsdf_sampled_1)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S2754 = false;
                    }
                    if(_S2754)
                    {
                        if(replay_3)
                        {
                            return _S2419;
                        }
                        b_16 = b_15;
                        path_done_0 = true;
                        viewed_2 = viewed_3;
                        width_11 = width_17;
                        layer_2 = layer_3;
                        passed_1 = passed_2;
                        throughput_11 = throughput_15;
                        density_17 = density_20;
                        is_inside_12 = is_inside_11;
                        chain_throughput_5 = chain_throughput_4;
                        reconnection_3 = reconnection_2;
                        sky_pdf_5 = sky_pdf_7;
                        spread_5 = spread_8;
                        passes_3 = passes_2;
                        uint _S2875 = b_16 + 1U;
                        raster_2 = _S2592;
                        b_12 = _S2875;
                        is_inside_9 = is_inside_12;
                        chain_throughput_3 = chain_throughput_5;
                        reconnection_1 = reconnection_3;
                        passes_1 = passes_3;
                        continue;
                    }
                    bool _S2878 = !_S2657;
                    if(_S2878)
                    {
                        bool _S2879 = wrongSide_0(is_inside_11, (&bsdf_sampled_1)->refracted, (&bsdf_sampled_1)->unit_direction, (&surface_13)->geometry_n);
                        wrong_side_1 = _S2879;
                    }
                    else
                    {
                        wrong_side_1 = false;
                    }
                    if(wrong_side_1)
                    {
                        _S2827 = (material_34.transmission) > 0.0f;
                    }
                    else
                    {
                        _S2827 = false;
                    }
                    if(_S2827)
                    {
                        _S2828 = (material_34.roughness) > 0.0f;
                    }
                    else
                    {
                        _S2828 = false;
                    }
                    if(_S2828)
                    {
                        float _S2880 = _S2664.x;
                        float _S2881 = _S2664.y;
                        Facets _S2882 = drawFacets((&bsdf_sampled_1)->unit_direction, (&surface_13)->geometry_n, material_34, (&bsdf_sampled_1)->random_state);
                        SampleBSDF _S2883 = sampleBSDF((&bsdf_sampled_1)->unit_direction, (&surface_13)->geometry_n, material_34, _S2880, _S2881, _S2882, (&bsdf_sampled_1)->random_state, _S2721);
                        (&bsdf_sampled_1)->unit_direction = _S2883.unit_direction;
                        (&bsdf_sampled_1)->refracted = _S2883.refracted;
                        (&bsdf_sampled_1)->throughput = _S2883.throughput;
                        (&bsdf_sampled_1)->lobe = _S2883.lobe;
                    }
                    else
                    {
                        if(wrong_side_1)
                        {
                            float3  _S2884 = (&bsdf_sampled_1)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_1)->unit_direction, (&surface_13)->geometry_n)) * (&surface_13)->geometry_n;
                            (&bsdf_sampled_1)->unit_direction = _S2884;
                        }
                    }
                    if(_S2667)
                    {
                        _S2829 = _S2878;
                    }
                    else
                    {
                        _S2829 = false;
                    }
                    if(_S2829)
                    {
                        float3  _S2885 = (&bsdf_sampled_1)->throughput * make_float3 (sky_pdf_8);
                        (&bsdf_sampled_1)->throughput = _S2885;
                    }
                    uint _S2886 = (&bsdf_sampled_1)->lobe;
                    float3  _S2887 = (&bsdf_sampled_1)->unit_direction;
                    bool _S2888 = (&bsdf_sampled_1)->refracted;
                    lobe_6 = bsdf_sampled_1;
                    float _S2889 = (&bsdf_sampled_1)->pdf;
                    float _S2890 = _slang_select(wrong_side_1, 0.0f,_S2889);
                    (&lobe_6)->pdf = _S2890;
                    reconnection_3 = _S2887;
                    b_16 = _S2886;
                    refracted_11 = _S2888;
                }
                else
                {
                    reconnection_3 = _S2849;
                    b_16 = _S2848;
                    wrong_side_1 = false;
                    refracted_11 = refracted_12;
                }
                throughput_17 = reconnection_2;
            }
            if(viewed_4)
            {
                _S2753 = true;
            }
            else
            {
                _S2753 = _S2704;
            }
            if(_S2753)
            {
                if(_S2657)
                {
                    SampleBSDF _S2891 = (fcptConnectHair(((&surface_13)->hair), (material_34.albedo), (material_34.specular_tint), ((&ray_4)->unit_direction), (reconnection_3)));
                    lobe_6 = _S2891;
                }
                else
                {
                    bool _S2892 = !_S2667;
                    if(_S2892)
                    {
                        _S2754 = true;
                    }
                    else
                    {
                        _S2754 = sky_pdf_8 > 0.0f;
                    }
                    if(_S2754)
                    {
                        float3  _S2893 = (&ray_4)->unit_direction;
                        float3  _S2894 = negate_0(_S2893);
                        float _S2895 = sign_0(_S2634);
                        float3  _S2896 = (&surface_13)->smooth_n * make_float3 (_S2895);
                        float _S2897 = dot_0(_S2896, reconnection_3);
                        float _S2898 = material_34.roughness;
                        float _S2899 = _S2898 * _S2898;
                        AnisotropicFrame _S2900 = anisotropicFrame(material_34, _S2896);
                        SheenProfile _S2901 = sheenProfile(_S2894, _S2896, material_34);
                        CoatFrame _S2902 = coatFrame(material_34, _S2896);
                        float3  _S2903 = coatSeries(_S2902, material_34);
                        float3  _S2904 = reflectedHalf(_S2893, reconnection_3);
                        bool _S2905 = b_16 == 1U;
                        if(_S2905)
                        {
                            float3  _S2906 = refractedHalf(_S2893, reconnection_3, (&surface_13)->smooth_n, _S2664.x, _S2664.y);
                            throughput_18 = _S2906;
                        }
                        else
                        {
                            throughput_18 = _S2904;
                        }
                        Facets _S2907 = facets_11;
                        float3  _S2908 = facets_11.coat_h;
                        bool _S2909 = (dot_0(_S2908, _S2908)) > 0.0f;
                        float3  _S2910 = _slang_select(_S2909, _S2904,_S2418);
                        float _S2911 = _S2664.x;
                        float _S2912 = _S2664.y;
                        Weights _S2913 = lobeWeights(_S2893, _S2894, _S2896, facets_11.h, _S2907.coat_h, throughput_18, _S2910, _S2900, _S2901, _S2902, _S2903, material_34, _S2911, _S2912);
                        switch(b_16)
                        {
                        case 0U:
                            {
                                float _S2914 = diffusePDF(_S2897, (F32_abs((_S2634))), material_34, _S2913);
                                float3  _S2915 = diffuseBSDF(reconnection_3, _S2896, material_34, _S2913);
                                spread_9 = _S2914;
                                throughput_19 = _S2915;
                                break;
                            }
                        case 1U:
                            {
                                float _S2916 = dot_0(reconnection_3, throughput_18);
                                float _S2917 = vndfPDF(_S2894, throughput_18, _S2896, (F32_abs((_S2634))), _S2899, _S2900, _S2913.v_dot_h);
                                float _S2918 = refractPDF(_S2916, _S2917, _S2913, _S2911, _S2912);
                                float _S2919 = maskingG1(reconnection_3, _S2896, -1.0f, _S2899, _S2900);
                                float3  _S2920 = refractBSDF(_S2919, material_34, _S2913);
                                spread_9 = _S2918;
                                throughput_19 = _S2920;
                                break;
                            }
                        case 4U:
                            {
                                float _S2921 = sheenVelvetPDF(_S2897, (F32_abs((_S2634))), _S2913);
                                float3  _S2922 = sheenVelvetBSDF(reconnection_3, _S2894, _S2904, _S2896, material_34, _S2913);
                                spread_9 = _S2921;
                                throughput_19 = _S2922;
                                break;
                            }
                        case 5U:
                            {
                                float _S2923 = coatPDF(_S2894, _S2910, _S2902, _S2913);
                                float3  _S2924 = coatBSDF(_S2913);
                                spread_9 = _S2923;
                                throughput_19 = _S2924;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2925 = toonProfile(_S2894, _S2896, material_34);
                                float _S2926 = toonPDF(reconnection_3, _S2896, _S2925, _S2913);
                                float3  _S2927 = toonBSDF(reconnection_3, _S2896, _S2925, _S2913);
                                spread_9 = _S2926;
                                throughput_19 = _S2927;
                                break;
                            }
                        default:
                            {
                                float _S2928 = vndfPDF(_S2894, throughput_18, _S2896, (F32_abs((_S2634))), _S2899, _S2900, _S2913.v_dot_h);
                                float _S2929 = reflectPDF(_S2928, _S2913);
                                float _S2930 = maskingG1(reconnection_3, _S2896, 1.0f, _S2899, _S2900);
                                float3  _S2931 = reflectBSDF(_S2930, _S2913);
                                spread_9 = _S2929;
                                throughput_19 = _S2931;
                                break;
                            }
                        }
                        bool _S2932 = spread_9 > 0.0f;
                        if(_S2932)
                        {
                            if(_S2667)
                            {
                                float3  lobe_throughput_1 = throughput_19 * make_float3 (sky_pdf_8);
                                chain_throughput_5 = lobe_throughput_1;
                            }
                            else
                            {
                                chain_throughput_5 = throughput_19;
                            }
                            SampleBSDF _S2933 = SampleBSDF_x24init_0(reconnection_3, chain_throughput_5, (&surface_13)->random_state, _S2905, b_16, spread_9);
                            lobe_6 = _S2933;
                        }
                    }
                }
            }
            bool _S2934 = b_16 == 0U;
            if(_S2934)
            {
                _S2754 = true;
            }
            else
            {
                _S2754 = b_16 == 4U;
            }
            if(_S2754)
            {
                _S2827 = true;
            }
            else
            {
                _S2827 = b_16 == 6U;
            }
            BSDFMaterial _S2935 = material_34;
            BSDFMaterial _S2936 = material_34;
            bool _S2937 = b_16 == 5U;
            float _S2938 = _slang_select(_S2937, _S2936.coat_roughness,_S2935.roughness);
            bool _S2939 = !_S2657;
            if(_S2939)
            {
                _S2828 = !_S2827;
            }
            else
            {
                _S2828 = false;
            }
            if(_S2828)
            {
                bool _S2940 = _S2938 == 0.0f;
                if(_S2940)
                {
                    _S2829 = true;
                }
                else
                {
                    bool _S2941 = b_16 == 1U;
                    if(_S2941)
                    {
                        _S2829 = (_S2664.x) == (_S2664.y);
                    }
                    else
                    {
                        _S2829 = false;
                    }
                }
            }
            else
            {
                _S2829 = false;
            }
            if(_S2939)
            {
                _S2830 = b_16 == 1U;
            }
            else
            {
                _S2830 = false;
            }
            if(_S2830)
            {
                straight_1 = (material_34.ior) == 1.0f;
            }
            else
            {
                straight_1 = false;
            }
            if(viewed_3)
            {
                _S2831 = _S2939;
            }
            else
            {
                _S2831 = false;
            }
            if(_S2831)
            {
                _S2832 = b_16 == 1U;
            }
            else
            {
                _S2832 = false;
            }
            if(_S2832)
            {
                _S2833 = (_S2664.x) == (_S2664.y);
            }
            else
            {
                _S2833 = false;
            }
            BSDFMaterial _S2942 = material_34;
            bool _S2943 = isTranslucent_0(&_S2942);
            if(_S2943)
            {
                _S2834 = _S2934;
            }
            else
            {
                _S2834 = false;
            }
            if(_S2834)
            {
                _S2835 = (dot_0(reconnection_3, (&surface_13)->geometry_n)) < 0.0f;
            }
            else
            {
                _S2835 = false;
            }
            bool _S2944 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2944)
            {
                if(_S2827)
                {
                    collides_3 = true;
                }
                else
                {
                    collides_3 = ((&lobe_6)->pdf * (&prev_2)->cos / ((&hit_7)->distance * (&hit_7)->distance) * threshold_1) <= 1.0f;
                }
            }
            else
            {
                collides_3 = false;
            }
            bool _S2945 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2945)
            {
                if(_S2827)
                {
                    _S2836 = true;
                }
                else
                {
                    _S2836 = _S2938 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S2836 = false;
            }
            bool _S2946 = _S2423 == 1U;
            if(_S2946)
            {
                _S2837 = true;
            }
            else
            {
                _S2837 = _S2423 == 2U;
            }
            bool _S2947 = environmentMapped_0();
            if(nee_6)
            {
                _S2838 = !_S2829;
            }
            else
            {
                _S2838 = false;
            }
            if(_S2838)
            {
                _S2839 = !wrong_side_1;
            }
            else
            {
                _S2839 = false;
            }
            if(_S2839)
            {
                _S2840 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S2840 = false;
            }
            if(_S2840)
            {
                if(_S2704)
                {
                    _S2841 = collides_3;
                }
                else
                {
                    _S2841 = false;
                }
                if(_S2841)
                {
                    if(_S2837)
                    {
                        _S2842 = true;
                    }
                    else
                    {
                        if(_S2712)
                        {
                            _S2842 = _S2431;
                        }
                        else
                        {
                            _S2842 = false;
                        }
                        if(_S2842)
                        {
                            _S2843 = _S2947;
                        }
                        else
                        {
                            _S2843 = false;
                        }
                        _S2842 = _S2843;
                    }
                }
                else
                {
                    _S2842 = false;
                }
                if(_S2842)
                {
                    _S2843 = true;
                }
                else
                {
                    bool _S2948 = !_S2704;
                    if(_S2948)
                    {
                        uint _S2949 = (fcptMaxBounces());
                        _S2843 = b_15 < _S2949;
                    }
                    else
                    {
                        _S2843 = false;
                    }
                    if(_S2843)
                    {
                        bool _S2950 = !viewed_4;
                        if(_S2950)
                        {
                            _S2844 = true;
                        }
                        else
                        {
                            if(_S2836)
                            {
                                if(_S2837)
                                {
                                    _S2844 = true;
                                }
                                else
                                {
                                    bool _S2951 = _S2422 == 3U;
                                    if(_S2951)
                                    {
                                        _S2844 = _S2947;
                                    }
                                    else
                                    {
                                        _S2844 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S2844 = false;
                            }
                        }
                    }
                    else
                    {
                        _S2844 = false;
                    }
                    _S2843 = _S2844;
                }
                _S2841 = _S2843;
            }
            else
            {
                _S2841 = false;
            }
            float _S2952 = (&lobe_6)->pdf;
            if(_S2667)
            {
                _S2842 = _S2939;
            }
            else
            {
                _S2842 = false;
            }
            if(_S2842)
            {
                _S2843 = _S2841;
            }
            else
            {
                _S2843 = false;
            }
            if(_S2843)
            {
                if(refracted_11)
                {
                    _S2844 = true;
                }
                else
                {
                    BSDFMaterial _S2953 = material_34;
                    bool _S2954 = isTranslucent_0(&_S2953);
                    if(_S2954)
                    {
                        _S2844 = _S2934;
                    }
                    else
                    {
                        _S2844 = false;
                    }
                    if(_S2844)
                    {
                        _S2845 = (dot_0((&surface_13)->smooth_n, reconnection_3) * _S2634) < 0.0f;
                    }
                    else
                    {
                        _S2845 = false;
                    }
                    _S2844 = _S2845;
                }
                float _S2955 = closuresDensity_0((&ray_4)->unit_direction, reconnection_3, (&surface_13)->smooth_n, (&surface_13)->closure_offset, (&surface_13)->closure_count, wavelength_17, _S2664.x, _S2664.y, _S2844, (&surface_13)->random_state);
                spread_9 = _S2955;
            }
            else
            {
                spread_9 = _S2952;
            }
            if(nee_6)
            {
                _S2844 = !_S2829;
            }
            else
            {
                _S2844 = false;
            }
            if(_S2844)
            {
                _S2845 = !wrong_side_1;
            }
            else
            {
                _S2845 = false;
            }
            bool _S2956;
            if(_S2845)
            {
                float3  _S2957 = (&surface_13)->smooth_n;
                float3  _S2958 = - (&surface_13)->smooth_n;
                float3  _S2959 = _slang_select(_S2835, _S2958,_S2957);
                float3  _S2960 = (&ray_4)->origin;
                float3  _S2961 = (&surface_13)->smooth_n;
                float3  _S2962 = _slang_select(_S2661, _S2418,_S2961);
                NEEVertex _S2963 = NEEVertex_x24init_0(false, spread_9, _S2960, _S2962, (&ray_4)->origin + make_float3 ((&surface_13)->geometry_offset) * _S2959);
                nee_vertex_2 = _S2963;
            }
            else
            {
                if(_S2657)
                {
                    passes_3 = true;
                }
                else
                {
                    passes_3 = b_16 != 1U;
                }
                if(passes_3)
                {
                    _S2956 = true;
                }
                else
                {
                    _S2956 = (_S2664.x) != (_S2664.y);
                }
                if(_S2956)
                {
                    (&nee_vertex_2)->none = true;
                }
            }
            if(_S2704)
            {
                bool _S2964 = !collides_3;
                if(_S2964)
                {
                    return _S2419;
                }
                bool _S2965 = _S2423 != 1U;
                if(_S2965)
                {
                    passes_3 = _S2423 != 2U;
                }
                else
                {
                    passes_3 = false;
                }
                if(passes_3)
                {
                    if(_S2712)
                    {
                        path_done_0 = _S2431;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        float _S2966 = _slang_select(nee_6, spread_9,0.0f);
                        float _S2967 = escapeWeight_0(_S2966, (&r_12)->dir);
                        density_22 = _S2967;
                    }
                    else
                    {
                        density_22 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_15 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * (&r_12)->radiance * make_float3 (density_22) / make_float3 ((&r_12)->jac), density_20 * (&lobe_6)->pdf / (&r_12)->jac);
                }
                float3  _S2968 = throughput_15 * make_float3 ((&lobe_6)->pdf);
                float _S2969 = density_20 * (&lobe_6)->pdf;
                throughput_18 = _S2968;
                density_22 = _S2969;
            }
            else
            {
                throughput_18 = throughput_15;
                density_22 = density_20;
            }
            uint _S2970 = (fcptLayers((hit_7)));
            bool _S2971 = _S2970 > 1U;
            if(_S2971)
            {
                passes_3 = (b_16 == 1U) != passed_2;
            }
            else
            {
                passes_3 = false;
            }
            if(viewed_4)
            {
                _S2956 = passes_3;
            }
            else
            {
                _S2956 = false;
            }
            if(_S2956)
            {
                return _S2419;
            }
            bool _S2972;
            if(replay_3)
            {
                _S2972 = b_15 <= _S2435;
            }
            else
            {
                _S2972 = false;
            }
            bool _S2973;
            if(_S2972)
            {
                _S2973 = _S2633;
            }
            else
            {
                _S2973 = false;
            }
            bool _S2974;
            if(_S2973)
            {
                _S2974 = collides_3;
            }
            else
            {
                _S2974 = false;
            }
            bool _S2975;
            if(_S2974)
            {
                _S2975 = true;
            }
            else
            {
                if(viewed_4)
                {
                    _S2975 = !_S2836;
                }
                else
                {
                    _S2975 = false;
                }
            }
            if(_S2975)
            {
                return _S2419;
            }
            if(viewed_4)
            {
                float3  _S2976 = throughput_18 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2977 = (&lobe_6)->pdf;
                throughput_19 = _S2976;
                density_23 = _S2977;
            }
            else
            {
                float3  _S2978 = throughput_18 * max_0((&lobe_6)->throughput, _S2418);
                throughput_19 = _S2978;
                density_23 = density_22;
            }
            bool _S2979;
            if(_S2676)
            {
                _S2979 = !_S2691;
            }
            else
            {
                _S2979 = false;
            }
            bool _S2980;
            if(_S2979)
            {
                _S2980 = _S2633;
            }
            else
            {
                _S2980 = false;
            }
            bool _S2981;
            if(_S2980)
            {
                _S2981 = collides_3;
            }
            else
            {
                _S2981 = false;
            }
            if(_S2981)
            {
                chain_2 = here_1;
                uint _S2982 = insertBits_0((&chain_2)->path, b_16, 18U, 3U);
                uint _S2983 = _slang_select(nee_6, 1U,0U);
                uint _S2984 = insertBits_0(_S2982, _S2983, 21U, 1U);
                (&chain_2)->path = _S2984;
                float _S2985 = (&chain_2)->jac * (&lobe_6)->pdf;
                (&chain_2)->jac = _S2985;
                (&chain_2)->dir = reconnection_3;
                chain_throughput_5 = throughput_19;
            }
            else
            {
                chain_throughput_5 = chain_throughput_4;
            }
            Vertex _S2986 = Vertex_x24init_0(_S2836, b_16, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_13)->geometry_n, reconnection_3)))), is_inside_11);
            prev_2 = _S2986;
            bool _S2987 = b_16 == 1U;
            bool _S2988;
            if(_S2987)
            {
                _S2988 = (_S2664.x) == (_S2664.y);
            }
            else
            {
                _S2988 = false;
            }
            float sky_pdf_9 = _slang_select(_S2988, sky_pdf_7,spread_9);
            float _S2989 = _slang_select(_S2657, 0.0f,sky_pdf_9);
            float _S2990 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            bool _S2991 = !_S2829;
            float _S2992 = _slang_select(_S2991, _S2990,0.0f);
            float _S2993 = spread_8 + _S2992;
            bool _S2994;
            if(refracted_11)
            {
                _S2994 = !_S2835;
            }
            else
            {
                _S2994 = false;
            }
            if(_S2994)
            {
                bool _S2995 = !is_inside_11;
                is_inside_12 = _S2995;
            }
            else
            {
                is_inside_12 = is_inside_11;
            }
            FKSurface _S2996 = surface_13;
            bool _S2997 = boundsVolume_0(&_S2996);
            bool _S2998;
            if(_S2997)
            {
                _S2998 = !passes_3;
            }
            else
            {
                _S2998 = false;
            }
            if(_S2998)
            {
                FKSurface faced_3 = surface_13;
                float3  _S2999 = (&surface_13)->geometry_n;
                float3  _S3000 = - (&surface_13)->geometry_n;
                float3  _S3001 = _slang_select(turned_2, _S3000,_S2999);
                (&faced_3)->geometry_n = _S3001;
                FKMedium _S3002 = Medium_x24init_0(scatter_in_1, extinction_in_1, g_in_1);
                FKMedium _S3003 = (fcptOutsideMedium((hit_7)));
                FKSurface _S3004 = faced_3;
                FKMedium _S3005 = _S3002;
                FKMedium _S3006 = _S3003;
                MediumSides _S3007 = mediumSides_0(&_S3004, &_S3005, filling_3, (&ray_4)->unit_direction, &_S3006);
                bool _S3008 = ((dot_0(reconnection_3, (&surface_13)->geometry_n)) > 0.0f) == ((dot_0((&surface_13)->geometry_n, (&faced_3)->geometry_n)) > 0.0f);
                float3  _S3009 = _slang_select(_S3008, _S3007.front.scatter,_S3007.behind.scatter);
                scatter_in_1 = _S3009;
                float3  _S3010 = scatter_in_1;
                float _S3011 = upsample(scatter_in_1, wavelength_17);
                float3  _S3012 = make_float3 (_S3011);
                float3  _S3013 = _slang_select(_S2699, _S3012,_S3010);
                scatter_in_1 = _S3013;
                float3  _S3014 = _slang_select(_S3008, _S3007.front.extinction,_S3007.behind.extinction);
                extinction_in_1 = _S3014;
                float3  _S3015 = extinction_in_1;
                float _S3016 = upsample(extinction_in_1, wavelength_17);
                float3  _S3017 = make_float3 (_S3016);
                float3  _S3018 = _slang_select(_S2699, _S3017,_S3015);
                extinction_in_1 = _S3018;
                float _S3019 = _slang_select(_S3008, _S3007.front.g,_S3007.behind.g);
                g_in_1 = _S3019;
                uint _S3020 = _S3007.fillings.x;
                uint _S3021 = _S3007.fillings.y;
                uint _S3022 = _slang_select(_S3008, _S3021,_S3020);
                bool _S3023 = (fcptVaryingUsed());
                uint _S3024 = _slang_select(_S3023, _S3022,4294967295U);
                filling_3 = _S3024;
            }
            (&ray_4)->unit_direction = reconnection_3;
            bool _S3025 = !passes_3;
            if(_S3025)
            {
                float _S3026 = (&surface_13)->geometry_offset;
                float _S3027 = _slang_select(straight_1, 0.0f,_S3026);
                float3  _S3028 = (&surface_13)->smooth_n;
                float3  _S3029 = - (&surface_13)->smooth_n;
                bool _S3030 = is_inside_12 != _S2835;
                float3  _S3031 = _slang_select(_S3030, _S3029,_S3028);
                float3  _S3032 = (&ray_4)->origin + make_float3 (_S3027) * _S3031;
                (&ray_4)->origin = _S3032;
            }
            throughput_18 = throughput_19;
            density_22 = density_23;
            viewed_4 = _S2833;
            reconnection_3 = throughput_17;
            sky_pdf_8 = _S2989;
            spread_9 = _S2993;
        }
        else
        {
            (&prev_2)->rough = false;
            (&prev_2)->pdf = 0.0f;
            throughput_18 = throughput_15;
            chain_throughput_5 = chain_throughput_4;
            density_22 = density_20;
            viewed_4 = viewed_3;
            passes_3 = passes_2;
            reconnection_3 = reconnection_2;
            is_inside_12 = is_inside_11;
            sky_pdf_8 = 0.0f;
            spread_9 = spread_8;
            straight_1 = false;
        }
        uint _S3033 = (fcptMaxBounces());
        bool _S3034 = b_15 >= _S3033;
        if(_S3034)
        {
            if(nee_6)
            {
                _S2752 = true;
            }
            else
            {
                _S2752 = !scatter_3;
            }
            if(_S2752)
            {
                refracted_11 = true;
            }
            else
            {
                uint _S3035 = (fcptMaxBounces());
                refracted_11 = b_15 > _S3035;
            }
            _S2752 = refracted_11;
        }
        else
        {
            _S2752 = false;
        }
        if(replay_3)
        {
            refracted_11 = _S2752;
        }
        else
        {
            refracted_11 = false;
        }
        if(refracted_11)
        {
            return _S2419;
        }
        if(_S2676)
        {
            if(collides_2)
            {
                float3  _S3036 = pathColor(throughput_18 * emission_4, spectral_weight_2, wavelength_17);
                Reservoir candidate_14 = chain_2;
                uint _S3037 = extractBits_0((&chain_2)->path, 10U, 2U);
                bool _S3038 = _S3037 == 1U;
                if(_S3038)
                {
                    float3  _S3039 = safeDivide(_S3036, chain_throughput_5);
                    (&candidate_14)->radiance = _S3039;
                }
                Reservoir _S3040 = withEnd(candidate_14, 2U, b_15, _S3036);
                offer(sel_10, _S3040, _S3036 * make_float3 (scale_7) / make_float3 (density_22));
            }
            if(collides_2)
            {
                _S2753 = true;
            }
            else
            {
                _S2753 = scatter_3;
            }
            if(_S2753)
            {
                float _S3041 = survivalProbability(abs_0(throughput_18), density_22);
                density_23 = _S3041;
            }
            else
            {
                density_23 = 1.0f;
            }
            if(_S2752)
            {
                _S2754 = true;
            }
            else
            {
                bool _S3042 = density_23 < 1.0f;
                if(_S3042)
                {
                    uint _S3043 = noiseAddress((&r_12)->seed, b_15);
                    Random _S3044 = draw(_S3043, 8U);
                    _S2754 = density_23 < (_S3044.value);
                }
                else
                {
                    _S2754 = false;
                }
            }
            if(_S2754)
            {
                b_16 = b_15;
                path_done_0 = true;
                viewed_2 = viewed_4;
                width_11 = width_17;
                layer_2 = layer_3;
                passed_1 = passed_2;
                throughput_11 = throughput_18;
                density_17 = density_22;
                sky_pdf_5 = sky_pdf_8;
                spread_5 = spread_9;
                uint _S2875 = b_16 + 1U;
                raster_2 = _S2592;
                b_12 = _S2875;
                is_inside_9 = is_inside_12;
                chain_throughput_3 = chain_throughput_5;
                reconnection_1 = reconnection_3;
                passes_1 = passes_3;
                continue;
            }
            float _S3045 = density_22 * density_23;
            density_23 = _S3045;
        }
        else
        {
            density_23 = density_22;
        }
        uint _S3046 = layer_3 ^ 1U;
        uint _S3047 = _slang_select(passes_3, _S3046,0U);
        if(passes_3)
        {
            (&prev_2)->rough = false;
            (&hit_7)->distance = 0.0f;
            b_16 = b_15;
            path_done_0 = path_done_1;
            viewed_2 = viewed_4;
            width_11 = width_17;
            layer_2 = _S3047;
            passed_1 = passes_3;
            throughput_11 = throughput_18;
            density_17 = density_23;
            sky_pdf_5 = sky_pdf_8;
            spread_5 = spread_9;
            passes_3 = false;
            uint _S2875 = b_16 + 1U;
            raster_2 = _S2592;
            b_12 = _S2875;
            is_inside_9 = is_inside_12;
            chain_throughput_3 = chain_throughput_5;
            reconnection_1 = reconnection_3;
            passes_1 = passes_3;
            continue;
        }
        if(straight_1)
        {
            _S2753 = true;
        }
        else
        {
            _S2753 = _S2657;
        }
        if(_S2753)
        {
            _S2754 = true;
        }
        else
        {
            _S2754 = collides_2;
        }
        bool _S3048 = !_S2754;
        if(_S3048)
        {
            hit_7 = _S2722;
        }
        FKRay _S3049 = ray_4;
        float _S3050 = distance_1(reconnection_3, (&ray_4)->origin) * 1.0010000467300415f;
        if(replay_3)
        {
            wrong_side_1 = _S2705;
        }
        else
        {
            wrong_side_1 = false;
        }
        if(wrong_side_1)
        {
            _S2827 = _S2422 == 1U;
        }
        else
        {
            _S2827 = false;
        }
        float _S3051 = _slang_select(_S2827, _S3050,4.294967296e+09f);
        FKHit _S3052 = (fcptTraverseInstanceBVH((_S3049), (_S2602), (_S3051), (!_S2657), (hit_7), (viewed_4)));
        hit_7 = _S3052;
        if(replay_3)
        {
            _S2828 = _S2705;
        }
        else
        {
            _S2828 = false;
        }
        if(_S2828)
        {
            _S2829 = _S2422 == 1U;
        }
        else
        {
            _S2829 = false;
        }
        if(_S2829)
        {
            _S2830 = ((&hit_7)->instance_index) == (_S2436.instance_index);
        }
        else
        {
            _S2830 = false;
        }
        if(_S2830)
        {
            _S2831 = ((&hit_7)->triangle_index) == (_S2436.triangle_index);
        }
        else
        {
            _S2831 = false;
        }
        if(_S2831)
        {
            (&hit_7)->uv = _S2436.uv;
            float _S3053 = distance_1(reconnection_3, (&ray_4)->origin);
            (&hit_7)->distance = _S3053;
        }
        if(replay_3)
        {
            _S2832 = _S2705;
        }
        else
        {
            _S2832 = false;
        }
        if(_S2832)
        {
            _S2833 = _S2422 == 3U;
        }
        else
        {
            _S2833 = false;
        }
        if(_S2833)
        {
            _S2834 = ((&hit_7)->instance_index) != 4294967295U;
        }
        else
        {
            _S2834 = false;
        }
        if(_S2834)
        {
            return _S2419;
        }
        Reservoir _S3054 = r_12;
        Reservoir _S3055 = chain_2;
        uint _S3056 = filling_3;
        for(;;)
        {
            bool _S3057 = (fcptVaryingUsed());
            if(_S3057)
            {
                _S2835 = _S3056 != 4294967295U;
            }
            else
            {
                _S2835 = false;
            }
            if(_S2835)
            {
                float _S3058 = (fcptMajorant((_S3056)));
                bool _S3059 = _S3058 > 0.0f;
                collides_3 = _S3059;
            }
            else
            {
                bool _S3060 = any_1(scatter_in_1 > make_float3 (0.0f));
                collides_3 = _S3060;
            }
            if(replay_3)
            {
                _S2836 = _S2705;
            }
            else
            {
                _S2836 = false;
            }
            if(_S2836)
            {
                _S2837 = _S2422 == 1U;
            }
            else
            {
                _S2837 = false;
            }
            if(_S2837)
            {
                _S2838 = collides_3;
            }
            else
            {
                _S2838 = false;
            }
            if(_S2838)
            {
                ended_1 = _S2419;
                sky_pdf_6 = sky_pdf_8;
                spread_6 = spread_9;
                width_12 = width_17;
                density_18 = density_23;
                throughput_17 = throughput_18;
                b_16 = b_15;
                _S2839 = true;
                break;
            }
            bool _S3061 = (&prev_2)->rough;
            if(_S3061)
            {
                _S2839 = !collides_3;
            }
            else
            {
                _S2839 = false;
            }
            (&prev_2)->rough = _S2839;
            uint _S3062 = b_15 + 320U;
            bool _S3063 = b_15 == 4294967295U;
            uint _S3064 = _slang_select(_S3063, 384U,_S3062);
            uint _S3065 = stream(_S3054.seed, _S3064);
            uint tracking_3 = _S3065;
            weight_3 = _S2442;
            glowed_1 = _S2418;
            b_16 = b_15;
            throughput_19 = throughput_18;
            density_18 = density_23;
            spread_6 = spread_9;
            width_12 = width_17;
            sky_pdf_6 = sky_pdf_8;
            for(;;)
            {
                if(((&hit_7)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S2417 = int(2);
                    break;
                }
                float _S3066 = (&hit_7)->distance;
                if(_S2835)
                {
                    float3  _S3067 = (&ray_4)->origin;
                    float3  _S3068 = (&ray_4)->unit_direction;
                    float _S3069 = (&hit_7)->distance;
                    bool _S3070 = b_16 == 4294967295U;
                    uint _S3071 = _slang_select(_S3070, 0U,b_16);
                    uint _S3072 = (&prev_2)->lobe;
                    uint _S3073 = _slang_select(_S3070, 3U,_S3072);
                    float _S3074 = (fcptTrackMedium((_S3056), (_S3067), (_S3068), (_S3069), (&tracking_3), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S3071), (_S3073), (_S3070)));
                    spread_7 = _S3074;
                }
                else
                {
                    if(collides_3)
                    {
                        uint _S3075 = noiseAddress(_S3054.seed, b_16);
                        Random _S3076 = draw(_S3075, 10U);
                        float _S3077 = 3.0f * _S3076.value;
                        uint _S3078 = (U32_min((uint(_S3077)), (2U)));
                        float _S3079 = - (F32_log((1.0f - (_S3077 - float(_S3078))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S3078);
                        spread_7 = _S3079;
                    }
                    else
                    {
                        spread_7 = _S3066;
                    }
                }
                bool _S3080 = !(spread_7 < ((&hit_7)->distance));
                if(_S3080)
                {
                    _S2417 = int(2);
                    break;
                }
                fcptScattered((scatter_in_1), (extinction_in_1));
                if(_S2835)
                {
                    _S2840 = _S2676;
                }
                else
                {
                    _S2840 = false;
                }
                if(_S2840)
                {
                    uint _S3081 = b_16 + 1U;
                    uint _S3082 = (fcptMaxBounces());
                    _S2841 = _S3081 <= _S3082;
                }
                else
                {
                    _S2841 = false;
                }
                if(_S2841)
                {
                    float3  _S3083 = pathColor(throughput_19 * glowed_1, spectral_weight_2, wavelength_17);
                    float3  _S3084 = _S3083 / make_float3 (density_18);
                    float3  _S3085 = sel_10->glow + _S3084;
                    sel_10->glow = _S3085;
                }
                else
                {
                }
                glowed_1 = _S2418;
                uint b_17 = b_16 + 1U;
                uint _S3086 = (fcptMaxBounces());
                bool _S3087 = b_17 > _S3086;
                if(_S3087)
                {
                    _S2417 = int(1);
                    ended_1 = _S2419;
                    spread_7 = spread_6;
                    width_13 = width_12;
                    throughput_17 = throughput_19;
                    b_13 = b_17;
                    break;
                }
                float3  _S3088 = (&ray_4)->origin + make_float3 (spread_7) * (&ray_4)->unit_direction;
                (&ray_4)->origin = _S3088;
                bool _S3089 = !_S2835;
                if(_S3089)
                {
                    float3  _S3090 = flightWeight_0(scatter_in_1, extinction_in_1, spread_7, true);
                    float3  _S3091 = throughput_19 * _S3090;
                    throughput_17 = _S3091;
                }
                else
                {
                    if(_S2699)
                    {
                        float _S3092 = upsample(weight_3, wavelength_17);
                        float3  _S3093 = throughput_19 * make_float3 (_S3092);
                        throughput_17 = _S3093;
                    }
                    else
                    {
                        float3  _S3094 = throughput_19 * weight_3;
                        throughput_17 = _S3094;
                    }
                }
                uint _S3095 = stream(_S3054.seed, b_17 + 320U);
                tracking_3 = _S3095;
                weight_3 = _S2442;
                float width_20 = width_12 + spread_6 * spread_7;
                float _S3096 = spread_6 + 3.14159274101257324f;
                if(_S2676)
                {
                    _S2842 = true;
                }
                else
                {
                    bool _S3097 = b_17 == _S2435;
                    if(_S3097)
                    {
                        _S2842 = _S3089;
                    }
                    else
                    {
                        _S2842 = false;
                    }
                }
                float3  f_16;
                if(_S2842)
                {
                    float3  _S3098 = (&ray_4)->origin;
                    float3  _S3099 = (&ray_4)->unit_direction;
                    float3  _S3100 = (&ray_4)->unit_direction;
                    uint _S3101 = noiseAddress(_S3054.seed, b_17);
                    float3  _S3102 = extinction_in_1;
                    float3  _S3103 = extinction_in_1;
                    uint2  _S3104 = make_uint2 (_S3056);
                    float3  _S3105 = (&ray_4)->unit_direction;
                    uint _S3106 = arrivalLobe_0(b_17, (&prev_2)->lobe);
                    FKHit _S3107 = _S2722;
                    ShadowContext _S3108 = ShadowContext_x24init_0(_S3102, _S3103, _S3104, _S3105, b_17, _S3106, false, spread_7, width_20, &_S3107, false);
                    ShadowContext _S3109 = _S3108;
                    TreeSample _S3110 = sampleLightTree_0(_S3098, _S3099, _S3100, 0.0f, true, _S3101, &_S3109);
                    float _S3111 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S3110.dir));
                    uint _S3112 = (fcptMaxBounces());
                    bool _S3113 = b_17 < _S3112;
                    if(_S3113)
                    {
                        _S2843 = (_S3110.density) > 0.0f;
                    }
                    else
                    {
                        _S2843 = false;
                    }
                    float _S3114 = _slang_select(_S2843, _S3111,0.0f);
                    float3  _S3115 = throughput_17 * _S3110.radiance;
                    float _S3116 = powerHeuristic(_S3110.density, _S3114);
                    float3  _S3117 = pathColor(_S3115 * make_float3 (_S3111 * _S3116), spectral_weight_2, wavelength_17);
                    f_16 = _S3117;
                }
                else
                {
                    f_16 = _S2418;
                }
                if(replay_3)
                {
                    _S2843 = b_17 == _S2435;
                }
                else
                {
                    _S2843 = false;
                }
                if(_S2843)
                {
                    bool _S3118 = _S2422 == 2U;
                    if(_S3118)
                    {
                        float _S3119 = resamplingTarget(f_16);
                        _S2844 = _S3119 > 0.0f;
                    }
                    else
                    {
                        _S2844 = false;
                    }
                    if(_S2844)
                    {
                        Shift _S3120 = Shift_x24init_0(f_16, 1.0f);
                        _S2417 = int(1);
                        ended_1 = _S3120;
                        spread_7 = _S3096;
                        width_13 = width_20;
                        b_13 = b_17;
                        break;
                    }
                    _S2417 = int(1);
                    ended_1 = _S2419;
                    spread_7 = _S3096;
                    width_13 = width_20;
                    b_13 = b_17;
                    break;
                }
                if(replay_3)
                {
                    uint _S3121 = (fcptMaxBounces());
                    _S2844 = b_17 >= _S3121;
                }
                else
                {
                    _S2844 = false;
                }
                if(_S2844)
                {
                    _S2417 = int(1);
                    ended_1 = _S2419;
                    spread_7 = _S3096;
                    width_13 = width_20;
                    b_13 = b_17;
                    break;
                }
                if(_S2676)
                {
                    Reservoir candidate_15 = _S3055;
                    uint _S3122 = extractBits_0(_S3055.path, 24U, 8U);
                    uint _S3123 = insertBits_0(0U, _S3122, 24U, 8U);
                    uint _S3124 = extractBits_0(_S3055.path, 10U, 2U);
                    bool _S3125 = _S3124 == 1U;
                    if(_S3125)
                    {
                        float3  _S3126 = safeDivide(f_16, chain_throughput_5);
                        (&candidate_15)->radiance = _S3126;
                    }
                    else
                    {
                        uint _S3127 = insertBits_0(_S3123, b_17 + 1U, 5U, 5U);
                        uint _S3128 = insertBits_0(_S3127, 2U, 10U, 2U);
                        (&candidate_15)->path = _S3128;
                    }
                    Reservoir _S3129 = withEnd(candidate_15, 0U, b_17, f_16);
                    offer(sel_10, _S3129, f_16 * make_float3 (scale_7) / make_float3 (density_18));
                    float _S3130 = survivalProbability(abs_0(throughput_17), density_18);
                    uint _S3131 = (fcptMaxBounces());
                    bool _S3132 = b_17 >= _S3131;
                    if(_S3132)
                    {
                        _S2845 = true;
                    }
                    else
                    {
                        bool _S3133 = _S3130 < 1.0f;
                        if(_S3133)
                        {
                            uint _S3134 = noiseAddress(_S3054.seed, b_17);
                            Random _S3135 = draw(_S3134, 8U);
                            _S2845 = _S3130 < (_S3135.value);
                        }
                        else
                        {
                            _S2845 = false;
                        }
                    }
                    if(_S2845)
                    {
                        _S2417 = int(1);
                        ended_1 = _S2419;
                        spread_7 = _S3096;
                        width_13 = width_20;
                        b_13 = b_17;
                        break;
                    }
                    float _S3136 = density_18 * _S3130;
                    density_18 = _S3136;
                }
                else
                {
                }
                float phase_pdf_3 = 0.0f;
                uint _S3137 = noiseAddress(_S3054.seed, b_17);
                float3  _S3138 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S3137, &phase_pdf_3);
                (&ray_4)->unit_direction = _S3138;
                NEEVertex _S3139 = NEEVertex_x24init_0(false, phase_pdf_3, (&ray_4)->origin, _S2418, (&ray_4)->origin);
                nee_vertex_2 = _S3139;
                Vertex _S3140 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_12);
                prev_2 = _S3140;
                float _S3141 = (&prev_2)->pdf;
                FKRay _S3142 = ray_4;
                FKHit _S3143 = (fcptTraverseInstanceBVH((_S3142), (true), (4.294967296e+09f), (false), (_S2722), (false)));
                hit_7 = _S3143;
                b_16 = b_17;
                throughput_19 = throughput_17;
                spread_6 = _S3096;
                width_12 = width_20;
                sky_pdf_6 = _S3141;
            }
            if(_S2417 != int(2))
            {
                spread_6 = spread_7;
                width_12 = width_13;
                b_16 = b_13;
                _S2839 = true;
                break;
            }
            ended_1 = _S2419;
            throughput_17 = throughput_19;
            _S2839 = false;
            break;
        }
        if(_S2839)
        {
            if(replay_3)
            {
                return ended_1;
            }
            path_done_0 = true;
            viewed_2 = viewed_4;
            width_11 = width_12;
            layer_2 = _S3047;
            passed_1 = passes_3;
            throughput_11 = throughput_17;
            density_17 = density_18;
            sky_pdf_5 = sky_pdf_6;
            spread_5 = spread_6;
            passes_3 = false;
            uint _S2875 = b_16 + 1U;
            raster_2 = _S2592;
            b_12 = _S2875;
            is_inside_9 = is_inside_12;
            chain_throughput_3 = chain_throughput_5;
            reconnection_1 = reconnection_3;
            passes_1 = passes_3;
            continue;
        }
        if(viewed_4)
        {
            _S2840 = b_16 == b_15;
        }
        else
        {
            _S2840 = false;
        }
        bool _S3144 = ((&hit_7)->instance_index) == 4294967295U;
        if(_S3144)
        {
            if(replay_3)
            {
                uint _S3145 = (fcptMaxBounces());
                _S2841 = b_16 >= _S3145;
            }
            else
            {
                _S2841 = false;
            }
            if(_S2841)
            {
                _S2842 = !straight_1;
            }
            else
            {
                _S2842 = false;
            }
            if(_S2842)
            {
                return _S2419;
            }
            if(replay_3)
            {
                Reservoir _S3146 = r_12;
                Reservoir _S3147 = chain_2;
                FKRay _S3148 = ray_4;
                Vertex _S3149 = prev_2;
                NEEVertex _S3150 = nee_vertex_2;
                Shift _S3151 = escape_0(&_S3146, replay_3, _S2435, _S2422, _S2420, _S2423, scale_7, strata_3, &_S3147, chain_throughput_5, b_16, &_S3148, throughput_17, density_18, &_S3149, &_S3150, sky_pdf_6, spectral_weight_2, wavelength_17, sel_10);
                return _S3151;
            }
            uint _S3152 = (fcptMaxBounces());
            bool _S3153 = b_16 < _S3152;
            if(_S3153)
            {
                _S2843 = true;
            }
            else
            {
                _S2843 = straight_1;
            }
            if(_S2843)
            {
                Reservoir _S3154 = r_12;
                Reservoir _S3155 = chain_2;
                FKRay _S3156 = ray_4;
                Vertex _S3157 = prev_2;
                NEEVertex _S3158 = nee_vertex_2;
                Shift _S3159 = escape_0(&_S3154, replay_3, _S2435, _S2422, _S2420, _S2423, scale_7, strata_3, &_S3155, chain_throughput_5, b_16, &_S3156, throughput_17, density_18, &_S3157, &_S3158, sky_pdf_6, spectral_weight_2, wavelength_17, sel_10);
            }
            path_done_0 = true;
            viewed_2 = _S2840;
            width_11 = width_12;
            layer_2 = _S3047;
            passed_1 = passes_3;
            throughput_11 = throughput_17;
            density_17 = density_18;
            sky_pdf_5 = sky_pdf_6;
            spread_5 = spread_6;
            passes_3 = false;
            uint _S2875 = b_16 + 1U;
            raster_2 = _S2592;
            b_12 = _S2875;
            is_inside_9 = is_inside_12;
            chain_throughput_3 = chain_throughput_5;
            reconnection_1 = reconnection_3;
            passes_1 = passes_3;
            continue;
        }
        FKHit _S3160 = hit_7;
        uint _S3161 = filling_3;
        float3  _S3162 = scatter_in_1;
        float3  _S3163 = extinction_in_1;
        float3  _S3164 = weight_3;
        float3  _S3165 = glowed_1;
        uint _S3166 = (fcptMaxBounces());
        bool _S3167 = b_16 >= _S3166;
        float3  _S3168 = _slang_select(_S3167, _S2418,_S3165);
        float3  _S3169 = (&ray_4)->origin + make_float3 (_S3160.distance) * (&ray_4)->unit_direction;
        (&ray_4)->origin = _S3169;
        bool _S3170 = (fcptVaryingUsed());
        if(_S3170)
        {
            _S2841 = _S3161 != 4294967295U;
        }
        else
        {
            _S2841 = false;
        }
        if(_S2841)
        {
            if(_S2676)
            {
                float3  _S3171 = pathColor(throughput_17 * _S3168, spectral_weight_2, wavelength_17);
                float3  _S3172 = _S3171 / make_float3 (density_18);
                float3  _S3173 = sel_10->glow + _S3172;
                sel_10->glow = _S3173;
            }
            else
            {
            }
            float3  _S3174 = throughput_17 * _S3164;
            throughput_19 = _S3174;
        }
        else
        {
            bool _S3175 = any_1(_S3163 > _S2418);
            if(_S3175)
            {
                float3  _S3176 = flightWeight_0(_S3162, _S3163, _S3160.distance, false);
                float3  _S3177 = throughput_17 * _S3176;
                throughput_19 = _S3177;
            }
            else
            {
                throughput_19 = throughput_17;
            }
        }
        float width_21 = width_12 + spread_6 * _S3160.distance;
        path_done_0 = path_done_1;
        viewed_2 = _S2840;
        width_11 = width_21;
        layer_2 = _S3047;
        passed_1 = passes_3;
        throughput_11 = throughput_19;
        density_17 = density_18;
        sky_pdf_5 = sky_pdf_6;
        spread_5 = spread_6;
        passes_3 = false;
        uint _S2875 = b_16 + 1U;
        raster_2 = _S2592;
        b_12 = _S2875;
        is_inside_9 = is_inside_12;
        chain_throughput_3 = chain_throughput_5;
        reconnection_1 = reconnection_3;
        passes_1 = passes_3;
    }
    return _S2419;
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
    Random _S3178 = pcg(state_4);
    Random _S3179 = pcg(_S3178.state);
    float _S3180 = 6.28318548202514648f * _S3178.value;
    float _S3181 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S3179.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S3179.state, _S3181 * (F32_cos((_S3180))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S3182;
    (&_S3182)->state = state_5;
    (&_S3182)->value = value_2;
    return _S3182;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S3183 = normal_distribution(state_6);
    Random _S3184 = normal_distribution(_S3183.state);
    Random _S3185 = normal_distribution(_S3184.state);
    float3  _S3186 = make_float3 (_S3183.value, _S3184.value, _S3185.value);
    float3  _S3187 = ((((_S3186)) * make_float3(rnorm3df(((_S3186)).x, ((_S3186)).y, ((_S3186)).z))));
    return RandomSphere_x24init_0(_S3185.state, _S3187);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_17)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S3188 = (F32_abs((dot_0(n_17, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S3188)
    {
        float3  _S3189 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S3189;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S3190 = cross_0(n_17, a_11);
    float3  _S3191 = ((((_S3190)) * make_float3(rnorm3df(((_S3190)).x, ((_S3190)).y, ((_S3190)).z))));
    float3  _S3192 = cross_0(n_17, _S3191);
    return make_float3 (dot_0(v_12, _S3191), dot_0(v_12, n_17), dot_0(v_12, _S3192));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_18)
{
    float3  t_12;
    float3  _S3193 = p1_0 - p0_0;
    float3  _S3194 = p2_0 - p0_0;
    float2  _S3195 = uv1_0 - uv0_0;
    float2  _S3196 = uv2_0 - uv0_0;
    float _S3197 = _S3195.x;
    float _S3198 = _S3196.y;
    float _S3199 = _S3195.y;
    float _S3200 = _S3196.x;
    float _S3201 = _S3197 * _S3198 - _S3199 * _S3200;
    float _S3202 = 1.0f / _S3201;
    float3  t_13 = (_S3193 * make_float3 (_S3198) - _S3194 * make_float3 (_S3199)) * make_float3 (_S3202);
    float3  _S3203 = (_S3194 * make_float3 (_S3197) - _S3193 * make_float3 (_S3200)) * make_float3 (_S3202);
    for(;;)
    {
        float3  _S3204 = t_13 - n_18 * make_float3 (dot_0(n_18, t_13));
        bool _S3205 = (dot_0(_S3204, _S3204)) > 0.0f;
        if(_S3205)
        {
            float3  _S3206 = ((((_S3204)) * make_float3(rnorm3df(((_S3204)).x, ((_S3204)).y, ((_S3204)).z))));
            t_12 = _S3206;
            break;
        }
        float3  _S3207 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_18);
        float3  _S3208 = ((((_S3207)) * make_float3(rnorm3df(((_S3207)).x, ((_S3207)).y, ((_S3207)).z))));
        t_12 = _S3208;
        break;
    }
    bool _S3209 = (dot_0(cross_0(n_18, t_12), _S3203)) > 0.0f;
    if(_S3209)
    {
        float3  _S3210 = negate_0(t_12);
        t_12 = _S3210;
    }
    float3  _S3211 = cross_0(n_18, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S3211, n_18);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_1)
{
    float3  _S3212 = t1_0 - t0_0;
    float3  _S3213 = t2_2 - t0_0;
    float3  _S3214 = t2_2 - t1_0;
    float _S3215 = (F32_min((length_0(_S3212)), ((F32_min((length_0(_S3213)), (length_0(_S3214)))))));
    float3  _S3216 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S3217 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S3218 = dot_0(geometry_n_5, _S3217);
    float3  _S3219 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S3220 = dot_0(geometry_n_5, _S3219);
    float3  _S3221 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S3222 = acos_0(min_1(abs_0(make_float3 (_S3218, _S3220, dot_0(geometry_n_5, _S3221))), make_float3 (1.0f)));
    float3  _S3223 = clamp_1(tan_0(_S3222), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S3216 * _S3223, uvw_0), 0.0f, _S3215 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S3224 = transmission_2 > 0.0f;
    bool _S3225;
    if(_S3224)
    {
        _S3225 = true;
    }
    else
    {
        float _S3226 = rgb_to_greyscale(translucent_1);
        _S3225 = _S3226 > 0.0f;
    }
    return _S3225;
}

__device__ Weights normalWeights(float3  in_dir_18, float3  n_19, BSDFMaterial material_35, float eta_i_14, float eta_o_13)
{
    float3  _S3227 = negate_0(in_dir_18);
    float _S3228 = sign_0(dot_0(n_19, _S3227));
    float3  _S3229 = n_19 * make_float3 (_S3228);
    CoatFrame _S3230 = coatFrame(material_35, _S3229);
    float3  _S3231 = make_float3 (0.0f);
    bool _S3232 = (material_35.coat) > 0.0f;
    float3  _S3233 = _slang_select(_S3232, _S3230.normal,_S3231);
    AnisotropicFrame _S3234 = anisotropicFrame(material_35, _S3229);
    SheenProfile _S3235 = sheenProfile(_S3227, _S3229, material_35);
    float3  _S3236 = coatSeries(_S3230, material_35);
    Weights _S3237 = lobeWeights(in_dir_18, _S3227, _S3229, _S3229, _S3233, _S3229, _S3233, _S3234, _S3235, _S3230, _S3236, material_35, eta_i_14, eta_o_13);
    return _S3237;
}

__device__ float stratifiedWavelengthU(uint pixel_2, uint n_20, float u_6)
{
    uint _S3238 = wavelengthStratum(pixel_2, n_20);
    return (float(_S3238) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_36)
{
    return make_float3 (material_36.transmission * (1.0f - material_36.metallic)) * sqrt_0(material_36.albedo);
}

__device__ float hairRow(float3  in_dir_19, float3  t_14, float3  out_dir_5, uint p_17, float w_21, float alpha_9, uint nt_0)
{
    uint _S3239 = p_17 % 4U;
    float _S3240 = w_21 * HAIR_WIDTHS_0[_S3239];
    float _S3241 = (F32_asin((clamp_0(dot_0(out_dir_5, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_19, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S3239] * alpha_9;
    return ((F32_asinh((_S3241 / _S3240))) / (F32_asinh((3.14159274101257324f / _S3240))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_20, float3  t_15, float3  out_dir_6, uint np_0)
{
    float3  _S3242 = worldToTangent(out_dir_6, t_15);
    float3  _S3243 = worldToTangent(in_dir_20, t_15);
    return (F32_frac((((F32_atan2((_S3242.z), (_S3242.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S3243.z), (1.17549435082228751e-38f - _S3243.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_21, float3  t_16, uint p_18, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S3244 = worldToTangent(in_dir_21, t_16);
    uint _S3245 = p_18 % 4U;
    float _S3246 = w_22 * HAIR_WIDTHS_0[_S3245];
    float _S3247 = (F32_asin((clamp_0(dot_0(in_dir_21, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S3245] * alpha_10 + _S3246 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S3246))))));
    float _S3248 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S3244.z), (1.17549435082228751e-38f - _S3244.x)));
    float _S3249 = (F32_cos((_S3247)));
    float3  _S3250 = tangentToWorld(make_float3 (_S3249 * (F32_cos((_S3248))), (F32_sin((_S3247))), _S3249 * (F32_sin((_S3248)))), t_16);
    return _S3250;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_21, BSDFMaterial material_37, float coverage_1)
{
    float3  _S3251 = make_float3 (0.0f);
    bool _S3252 = (material_37.ior) == 1.0f;
    float3  through_3;
    if(_S3252)
    {
        float3  _S3253 = straightThrough(material_37);
        through_3 = _S3253;
    }
    else
    {
        through_3 = _S3251;
    }
    CoatFrame _S3254 = coatFrame(material_37, n_21);
    bool _S3255 = (_S3254.ior) > 0.0f;
    if(_S3255)
    {
        float _S3256 = fresnel((F32_abs((dot_0(_S3254.normal, toward_1)))), 1.0f, _S3254.ior);
        float3  _S3257 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S3256) * material_37.coat_tint, material_37.coat);
        float3  through_4 = through_3 * _S3257;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_22, float3  n_22, uint offset_7, uint count_10, float wavelength_20, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S3258 = closuresPick_0(in_dir_22, n_22, offset_7, count_10, wavelength_20, random_init_1);
    float3  _S3259 = make_float3 (0.0f);
    SampleBSDF _S3260 = SampleBSDF_x24init_0(_S3259, _S3259, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S3260;
    bool _S3261 = !((_S3258.total_4) > 0.0f);
    if(_S3261)
    {
        return sample_1;
    }
    SampleBSDF _S3262 = sampleBSDF(in_dir_22, n_22, _S3258.material_25, eta_i_15, eta_o_14, _S3258.facets_5, random_init_1, make_float2 (0.0f));
    sample_1 = _S3262;
    float3  _S3263 = (&sample_1)->throughput * make_float3 (_S3258.total_4);
    (&sample_1)->throughput = _S3263;
    bool _S3264 = count_10 > 1U;
    bool _S3265;
    if(_S3264)
    {
        _S3265 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S3265 = false;
    }
    if(_S3265)
    {
        float density_24;
        float3  _S3266 = closuresBSDF(in_dir_22, (&sample_1)->unit_direction, n_22, offset_7, count_10, wavelength_20, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_24);
        (&sample_1)->pdf = density_24;
    }
    return sample_1;
}

__device__ float rayLight(FKLight light_6, float4  a_row_0, float4  b_row_0, FKRay ray_5, float max_len_1)
{
    float3  a_12 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S3267 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S3268 = !((dot_0(a_12, a_12)) > 0.0f);
    bool _S3269;
    if(_S3268)
    {
        _S3269 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S3269 = false;
    }
    float3  a_13;
    float3  b_18;
    if(_S3269)
    {
        Matrix<float, 3, 3>  _S3270 = softDisk(light_6.position, light_6.variance, ray_5.origin);
        float3  _S3271 = _S3270.rows[int(1)] - _S3270.rows[int(0)];
        float3  _S3272 = _S3270.rows[int(2)] - _S3270.rows[int(0)];
        a_13 = _S3271;
        b_18 = _S3272;
    }
    else
    {
        a_13 = a_12;
        b_18 = _S3267;
    }
    float _S3273 = dot_0(a_13, a_13);
    bool _S3274 = !(_S3273 > 0.0f);
    if(_S3274)
    {
        FKRay _S3275 = ray_5;
        float _S3276 = raySphere_0(light_6.position, light_6.variance, &_S3275, max_len_1);
        return _S3276;
    }
    float3  _S3277 = cross_0(a_13, b_18);
    float _S3278 = dot_0(ray_5.unit_direction, _S3277);
    bool _S3279 = !(_S3278 > 0.0f);
    if(_S3279)
    {
        return 4.294967296e+09f;
    }
    float _S3280 = dot_0(light_6.position - ray_5.origin, _S3277) / _S3278;
    bool _S3281 = _S3280 > 0.0000152587890625f;
    if(_S3281)
    {
        _S3269 = _S3280 < max_len_1;
    }
    else
    {
        _S3269 = false;
    }
    bool _S3282 = !_S3269;
    if(_S3282)
    {
        return 4.294967296e+09f;
    }
    float3  _S3283 = ray_5.origin + make_float3 (_S3280) * ray_5.unit_direction - light_6.position;
    float _S3284 = dot_0(_S3283, a_13) / _S3273;
    float _S3285 = dot_0(_S3283, b_18) / dot_0(b_18, b_18);
    float2  _S3286 = make_float2 (_S3284, _S3285);
    float _S3287 = (F32_max((_S3284 * _S3284), (_S3285 * _S3285)));
    float _S3288 = dot_1(_S3286, _S3286);
    bool _S3289 = (a_row_0.w) > 0.0f;
    float _S3290 = _slang_select(_S3289, _S3288,_S3287);
    bool _S3291 = _S3290 <= 1.0f;
    float _S3292 = _slang_select(_S3291, _S3280,4.294967296e+09f);
    return _S3292;
}

__device__ Shift walk_hook(Domain dom_12, Reservoir r_13, bool replay_4, float scale_8, Selection * sel_11)
{
    Domain _S3293 = dom_12;
    Reservoir _S3294 = r_13;
    Shift _S3295 = walkPaths_0(&_S3293, &_S3294, replay_4, scale_8, sel_11);
    return _S3295;
}

__device__ Shift walk_regen_hook(Domain dom_13, Reservoir r_14, float scale_9, Selection * sel_12)
{
    Domain _S3296 = dom_13;
    Reservoir _S3297 = r_14;
    Shift _S3298 = walkPaths_1(&_S3296, &_S3297, false, scale_9, sel_12);
    return _S3298;
}

__device__ void restir_initial_hook(uint3  global_invocation_id_4)
{
    restir_initial_0(global_invocation_id_4);
    return;
}

__device__ void restir_initial_regen_hook(uint3  global_invocation_id_5)
{
    restir_initial_regen_0(global_invocation_id_5);
    return;
}

__device__ void restir_temporal_hook(uint3  global_invocation_id_6)
{
    restir_temporal_0(global_invocation_id_6);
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

__device__ void restir_spatial_hook(uint3  global_invocation_id_7)
{
    restir_spatial_0(global_invocation_id_7);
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
        uint _S3299 = size_1 - 1U;
        uint _S3300 = (x_27 + size_1 / 2U) & _S3299;
        bool _S3301 = i_36 < 2U;
        uint _S3302 = _slang_select(_S3301, x_27,_S3300);
        uint l_5 = _S3302;
        uint r_15 = y_6;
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
            uint _S3303 = hash(((r_15 ^ (t_17 << 16U)) ^ (k_18 << 28U)) ^ ((i_36 & 1U) << 31U));
            uint _S3304 = l_5 ^ (_S3303 & _S3299);
            uint k_19 = k_18 + 1U;
            l_5 = r_15;
            r_15 = _S3304;
            k_18 = k_19;
        }
        uint _S3305 = l_5 + r_15 * size_1;
        uint _S3306 = size_1 * size_1;
        bool _S3307 = _S3306 >= 65536U;
        if(_S3307)
        {
            uint _S3308 = _S3305 / (_S3306 / 65536U);
            ranks_0[i_36] = _S3308;
        }
        else
        {
            uint _S3309 = 65536U / _S3306;
            uint _S3310 = _S3305 * _S3309;
            ranks_0[i_36] = _S3310;
        }
        uint i_37 = i_36 + 1U;
        i_36 = i_37;
    }
    bool _S3311 = (ranks_0[int(0)]) == 65535U;
    bool _S3312;
    if(_S3311)
    {
        _S3312 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S3312 = false;
    }
    bool _S3313 = (ranks_0[int(2)]) == 65535U;
    bool _S3314;
    if(_S3313)
    {
        _S3314 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S3314 = false;
    }
    if(_S3312)
    {
        _S3312 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S3312 = false;
    }
    if(_S3312)
    {
        _S3312 = true;
    }
    else
    {
        if(_S3314)
        {
            _S3312 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S3312 = false;
        }
    }
    uint _S3315 = ranks_0[int(0)];
    uint _S3316 = ranks_0[int(1)];
    uint _S3317 = ranks_0[int(3)];
    uint _S3318 = _slang_select(_S3312, _S3317,_S3316);
    return _S3315 | (_S3318 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S3319 = hash(sweep_0 * 7919U + 1U);
    uint _S3320 = size_2 / 16U;
    uint _S3321 = block_0 % _S3320;
    uint _S3322 = block_0 / _S3320;
    uint _S3323 = _S3322 % _S3320;
    uint _S3324 = block_0 / (_S3320 * _S3320);
    uint3  _S3325 = make_uint3 (_S3321, _S3323, _S3324);
    uint3  _S3326 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S3325 * make_uint3 (16U) + _S3326 * make_uint3 (8U) + make_uint3 (_S3319 & 7U, (_S3319 >> 3U) & 7U, (_S3319 >> 6U) & 7U);
}

#undef Matrix
