#pragma once
#define Matrix SlangMatrix
#include "slang-cuda-prelude.h"

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  exp_0(float3  x_0)
{
    float3  result_0;
    int i_0 = int(0);
    for(;;)
    {
        if(i_0 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_0, i_0) = (F32_exp((_slang_vector_get_element(x_0, i_0))));
        i_0 = i_0 + int(1);
    }
    return result_0;
}

static __device__ float3  log_0(float3  x_1)
{
    float3  result_1;
    int i_1 = int(0);
    for(;;)
    {
        if(i_1 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_1, i_1) = (F32_log((_slang_vector_get_element(x_1, i_1))));
        i_1 = i_1 + int(1);
    }
    return result_1;
}

static __device__ float3  max_0(float3  x_2, float3  y_0)
{
    float3  result_2;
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
        *_slang_vector_get_element_ptr(&result_2, i_2) = (F32_max((_slang_vector_get_element(x_2, i_2)), (_slang_vector_get_element(y_0, i_2))));
        i_2 = i_2 + int(1);
    }
    return result_2;
}

static __device__ float3  sqrt_0(float3  x_3)
{
    float3  result_3;
    int i_3 = int(0);
    for(;;)
    {
        if(i_3 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_3, i_3) = (F32_sqrt((_slang_vector_get_element(x_3, i_3))));
        i_3 = i_3 + int(1);
    }
    return result_3;
}

static __device__ float dot_0(float3  x_4, float3  y_1)
{
    return x_4.x * y_1.x + x_4.y * y_1.y + x_4.z * y_1.z;
}

static __device__ float3  reflect_0(float3  i_4, float3  n_0)
{
    return i_4 - make_float3 (2.0f * dot_0(n_0, i_4)) * n_0;
}

static __device__ float3  refract_0(float3  i_5, float3  n_1, float eta_0)
{
    float _S1 = dot_0(n_1, i_5);
    float _S2 = 1.0f - eta_0 * eta_0 * (1.0f - _S1 * _S1);
    if(_S2 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S1 + (F32_sqrt((_S2)))) * n_1;
}

__device__ static const FixedArray<float, 576>  SHEEN_ALBEDO_0 = { {
    0.62089997529983521f, 0.49450001120567322f, 0.38080000877380371f, 0.28439998626708984f, 0.20010000467300415f, 0.1257999986410141f, 0.05990000069141388f, 0.00109999999403954f, -0.05160000175237656f, -0.09889999777078629f, -0.14159999787807465f, -0.18009999394416809f, -0.2151000052690506f, -0.24690000712871552f, -0.27590000629425049f, -0.30230000615119934f, -0.32649999856948853f, -0.34860000014305115f, -0.36890000104904175f, -0.38760000467300415f, -0.40479999780654907f, -0.42070001363754272f, -0.43439999222755432f, -0.44929999113082886f, 0.59240001440048218f, 0.47049999237060547f, 0.35899999737739563f, 0.26440000534057617f, 0.18150000274181366f, 0.10830000042915344f, 0.04329999908804893f, -0.01470000017434359f, -0.066600002348423f, -0.11339999735355377f, -0.15549999475479126f, -0.19370000064373016f, -0.22820000350475311f, -0.25970000028610229f, -0.28830000758171082f, -0.31450000405311584f, -0.33840000629425049f, -0.36039999127388f, -0.38049998879432678f, -0.39899998903274536f, -0.41609999537467957f, -0.43180000782012939f, -0.44539999961853027f, -0.46070000529289246f, 0.5228000283241272f, 0.40599998831748962f, 0.30259999632835388f, 0.21250000596046448f, 0.13330000638961792f, 0.06319999694824219f, 0.00069999997504056f, -0.05510000139474869f, -0.10520000010728836f, -0.15039999783039093f, -0.19120000302791595f, -0.2281000018119812f, -0.26170000433921814f, -0.2921999990940094f, -0.31999999284744263f, -0.34549999237060547f, -0.36869999766349792f, -0.39010000228881836f, -0.40970000624656677f, -0.42770001292228699f, -0.44440001249313354f, -0.45969998836517334f, -0.47389999032020569f, -0.48800000548362732f, 0.43569999933242798f, 0.32769998908042908f, 0.23160000145435333f, 0.14730000495910645f, 0.07280000299215317f, 0.00659999996423721f, -0.05260000005364418f, -0.10559999942779541f, -0.1534000039100647f, -0.19650000333786011f, -0.23549999296665192f, -0.27090001106262207f, -0.30309998989105225f, -0.33239999413490295f, -0.35920000076293945f, -0.38359999656677246f, -0.40599998831748962f, -0.42660000920295715f, -0.44549998641014099f, -0.46290001273155212f, -0.47900000214576721f, -0.49380001425743103f, -0.50749999284744263f, -0.52090001106262207f, 0.33129999041557312f, 0.23459999263286591f, 0.14740000665187836f, 0.07010000199079514f, 0.00139999995008111f, -0.0601000003516674f, -0.11519999802112579f, -0.16490000486373901f, -0.20970000326633453f, -0.25029999017715454f, -0.28720000386238098f, -0.3206000030040741f, -0.35109999775886536f, -0.37900000810623169f, -0.40439999103546143f, -0.42770001292228699f, -0.44900000095367432f, -0.46869999170303345f, -0.48669999837875366f, -0.5033000111579895f, -0.5187000036239624f, -0.53289997577667236f, -0.54600000381469727f, -0.55860000848770142f, 0.21109999716281891f, 0.12790000438690186f, 0.0511000007390976f, -0.01769999973475933f, -0.07970000058412552f, -0.13549999892711639f, -0.18600000441074371f, -0.23160000145435333f, -0.27300000190734863f, -0.31069999933242798f, -0.34490001201629639f, -0.37619999051094055f, -0.40470001101493835f, -0.43070000410079956f, -0.4546000063419342f, -0.476500004529953f, -0.49660000205039978f, -0.51510000228881836f, -0.53210002183914185f, -0.54780000448226929f, -0.56230002641677856f, -0.57580000162124634f, -0.58819997310638428f, -0.60009998083114624f, 0.0754999965429306f, 0.00800000037997961f, -0.05649999901652336f, -0.11569999903440475f, -0.16979999840259552f, -0.21920000016689301f, -0.26420000195503235f, -0.3052000105381012f, -0.34270000457763672f, -0.37689998745918274f, -0.40819999575614929f, -0.43680000305175781f, -0.46299999952316284f, -0.48710000514984131f, -0.50910001993179321f, -0.52939999103546143f, -0.54809999465942383f, -0.56529998779296875f, -0.5810999870300293f, -0.59570002555847168f, -0.60930001735687256f, -0.6218000054359436f, -0.63340002298355103f, -0.6445000171661377f, -0.07569999992847443f, -0.12489999830722809f, -0.17569999396800995f, -0.22380000352859497f, -0.26890000700950623f, -0.3107999861240387f, -0.34959998726844788f, -0.38539999723434448f, -0.41839998960494995f, -0.44870001077651978f, -0.47659999132156372f, -0.50230002403259277f, -0.52590000629425049f, -0.54759997129440308f, -0.56760001182556152f, -0.58600002527236938f, -0.6029999852180481f, -0.61870002746582031f, -0.63330000638961792f, -0.64670002460479736f, -0.6590999960899353f, -0.67059999704360962f, -0.68129998445510864f, -0.69160002470016479f, -0.24320000410079956f, -0.27120000123977661f, -0.30640000104904175f, -0.34209999442100525f, -0.37700000405311584f, -0.41060000658035278f, -0.44229999184608459f, -0.47220000624656677f, -0.50010001659393311f, -0.52600002288818359f, -0.55010002851486206f, -0.57239997386932373f, -0.59310001134872437f, -0.61220002174377441f, -0.62989997863769531f, -0.64620000123977661f, -0.66140002012252808f, -0.6754000186920166f, -0.68839997053146362f, -0.70039999485015869f, -0.71160000562667847f, -0.72200000286102295f, -0.73159998655319214f, -0.74089998006820679f, -0.42809998989105225f, -0.43149998784065247f, -0.44920000433921814f, -0.47099998593330383f, -0.49459999799728394f, -0.51880002021789551f, -0.54269999265670776f, -0.5658000111579895f, -0.58799999952316284f, -0.60900002717971802f, -0.62870001792907715f, -0.64730000495910645f, -0.6646999716758728f, -0.68080002069473267f, -0.69590002298355103f, -0.70999997854232788f, -0.72299998998641968f, -0.73509997129440308f, -0.74639999866485596f, -0.75690001249313354f, -0.76670002937316895f, -0.77579998970031738f, -0.78430002927780151f, -0.79250001907348633f, -0.63230001926422119f, -0.60759997367858887f, -0.60519999265670776f, -0.61119997501373291f, -0.62209999561309814f, -0.63580000400543213f, -0.65090000629425049f, -0.66659998893737793f, -0.68239998817443848f, -0.69789999723434448f, -0.71289998292922974f, -0.7271999716758728f, -0.74089998006820679f, -0.75379997491836548f, -0.76590001583099365f, -0.77740001678466797f, -0.78810000419616699f, -0.79809999465942383f, -0.80750000476837158f, -0.81629997491836548f, -0.82450002431869507f, -0.83209997415542603f, -0.83929997682571411f, -0.84630000591278076f, -0.85790002346038818f, -0.80119997262954712f, -0.77600002288818359f, -0.76410001516342163f, -0.76059997081756592f, -0.76239997148513794f, -0.76770001649856567f, -0.7750999927520752f, -0.78380000591278076f, -0.79309999942779541f, -0.80279999971389771f, -0.8125f, -0.82200002670288086f, -0.8312000036239624f, -0.8400999903678894f, -0.84859997034072876f, -0.85670000314712524f, -0.86440002918243408f, -0.8716999888420105f, -0.87849998474121094f, -0.88499999046325684f, -0.89099997282028198f, -0.89670002460479736f, -0.90240001678466797f, -1.10769999027252197f, -1.01429998874664307f, -0.96329998970031738f, -0.93110001087188721f, -0.91140002012252808f, -0.89990001916885376f, -0.89410001039505005f, -0.89219999313354492f, -0.89289999008178711f, -0.89539998769760132f, -0.89910000562667847f, -0.9035000205039978f, -0.90850001573562622f, -0.91360002756118774f, -0.9189000129699707f, -0.92419999837875366f, -0.92940002679824829f, -0.93440002202987671f, -0.93930000066757202f, -0.9440000057220459f, -0.94849997758865356f, -0.95270001888275146f, -0.95679998397827148f, -0.96100002527236938f, -1.38499999046325684f, -1.24950003623962402f, -1.16919994354248047f, -1.11409997940063477f, -1.07599997520446777f, -1.0494999885559082f, -1.03129994869232178f, -1.01880002021789551f, -1.01059997081756592f, -1.00539994239807129f, -1.00240004062652588f, -1.00109994411468506f, -1.0009000301361084f, -1.00150001049041748f, -1.00279998779296875f, -1.00440001487731934f, -1.00639998912811279f, -1.00849997997283936f, -1.01069998741149902f, -1.0130000114440918f, -1.01530003547668457f, -1.01750004291534424f, -1.01979994773864746f, -1.02230000495910645f, -1.69420003890991211f, -1.51020002365112305f, -1.39649999141693115f, -1.31540000438690186f, -1.2565000057220459f, -1.21309995651245117f, -1.18079996109008789f, -1.15649998188018799f, -1.13820004463195801f, -1.12440001964569092f, -1.11389994621276855f, -1.10599994659423828f, -1.10010004043579102f, -1.09560000896453857f, -1.09230005741119385f, -1.09000003337860107f, -1.08829998970031738f, -1.08710002899169922f, -1.08640003204345703f, -1.08599996566772461f, -1.08580005168914795f, -1.08580005168914795f, -1.08599996566772461f, -1.0866999626159668f, -2.04089999198913574f, -1.80079996585845947f, -1.64869999885559082f, -1.53789997100830078f, -1.45539999008178711f, -1.392799973487854f, -1.34459996223449707f, -1.30700004100799561f, -1.27730000019073486f, -1.25380003452301025f, -1.23489999771118164f, -1.21959996223449707f, -1.20720005035400391f, -1.19700002670288086f, -1.18859994411468506f, -1.18169999122619629f, -1.17589998245239258f, -1.17100000381469727f, -1.16690003871917725f, -1.16349995136260986f, -1.16059994697570801f, -1.15810000896453857f, -1.15600001811981201f, -1.15470004081726074f, -2.43269991874694824f, -2.12700009346008301f, -1.93060004711151123f, -1.78569996356964111f, -1.67610001564025879f, -1.59159994125366211f, -1.52530002593994141f, -1.47249996662139893f, -1.4299999475479126f, -1.39540004730224609f, -1.36689996719360352f, -1.3432999849319458f, -1.32350003719329834f, -1.30680000782012939f, -1.29270005226135254f, -1.28059995174407959f, -1.27009999752044678f, -1.26110005378723145f, -1.25329995155334473f, -1.24639999866485596f, -1.24039995670318604f, -1.23500001430511475f, -1.23029994964599609f, -1.22669994831085205f, -2.87989997863769531f, -2.49659991264343262f, -2.24860000610351562f, -2.06410002708435059f, -1.92330002784729004f, -1.8135000467300415f, -1.72640001773834229f, -1.65620005130767822f, -1.59899997711181641f, -1.55169999599456787f, -1.51230001449584961f, -1.47909998893737793f, -1.45099997520446777f, -1.42690002918243408f, -1.40610003471374512f, -1.3881000280380249f, -1.37240004539489746f, -1.35860002040863037f, -1.34640002250671387f, -1.33570003509521484f, -1.32609999179840088f, -1.31749999523162842f, -1.30980002880096436f, -1.30359995365142822f, -3.39750003814697266f, -2.92090010643005371f, -2.6119999885559082f, -2.38100004196166992f, -2.20359992980957031f, -2.0643000602722168f, -1.95290005207061768f, -1.86249995231628418f, -1.7882000207901001f, -1.72619998455047607f, -1.67410004138946533f, -1.62989997863769531f, -1.59200000762939453f, -1.55929994583129883f, -1.53090000152587891f, -1.50610005855560303f, -1.48430001735687256f, -1.46500003337860107f, -1.44790005683898926f, -1.43260002136230469f, -1.4189000129699707f, -1.40649998188018799f, -1.39540004730224609f, -1.38629996776580811f, -4.00810003280639648f, -3.41639995574951172f, -3.03419995307922363f, -2.74749994277954102f, -2.52649998664855957f, -2.35209989547729492f, -2.21210002899169922f, -2.09780001640319824f, -2.00309991836547852f, -1.92390000820159912f, -1.85679996013641357f, -1.7994999885559082f, -1.75020003318786621f, -1.70739996433258057f, -1.66999995708465576f, -1.6371999979019165f, -1.60819995403289795f, -1.58239996433258057f, -1.55949997901916504f, -1.53890001773834229f, -1.52040004730224609f, -1.50370001792907715f, -1.48860001564025879f, -1.47609996795654297f, -4.7491002082824707f, -4.00920009613037109f, -3.53640007972717285f, -3.18140006065368652f, -2.90700006484985352f, -2.69000005722045898f, -2.5150001049041748f, -2.37150001525878906f, -2.25230002403259277f, -2.15199995040893555f, -2.06680011749267578f, -1.99370002746582031f, -1.93060004711151123f, -1.87559998035430908f, -1.82739996910095215f, -1.78489995002746582f, -1.74730002880096436f, -1.71379995346069336f, -1.68389999866485596f, -1.65699994564056396f, -1.63279998302459717f, -1.6109999418258667f, -1.59109997749328613f, -1.5746999979019165f, -5.68760013580322266f, -4.74030017852783203f, -4.15259981155395508f, -3.71110010147094727f, -3.36949992179870605f, -3.09859991073608398f, -2.87960004806518555f, -2.69939994812011719f, -2.54920005798339844f, -2.42239999771118164f, -2.31439995765686035f, -2.22140002250671387f, -2.1408998966217041f, -2.07069993019104004f, -2.00900006294250488f, -1.95459997653961182f, -1.90629994869232178f, -1.86329996585845947f, -1.82480001449584961f, -1.79030001163482666f, -1.75919997692108154f, -1.73099994659423828f, -1.70550000667572021f, -1.68429994583129883f, -6.68940019607543945f, -5.34350013732910156f, -4.86259984970092773f, -4.34409999847412109f, -3.93390011787414551f, -3.60269999504089355f, -3.33100008964538574f, -3.10509991645812988f, -2.91510009765625f, -2.75390005111694336f, -2.61590003967285156f, -2.49690008163452148f, -2.3935999870300293f, -2.30340003967285156f, -2.22420001029968262f, -2.15440011024475098f, -2.09240007400512695f, -2.03730010986328125f, -1.98800003528594971f, -1.94369995594024658f, -1.90390002727508545f, -1.86790001392364502f, -1.83480000495910645f, -1.8078000545501709f, -9.69550037384033203f, -7.62489986419677734f, -6.61070013046264648f, -5.72329998016357422f, -5.04829978942871094f, -4.52129983901977539f, -4.10120010375976562f, -3.76049995422363281f, -3.48009991645812988f, -3.24640011787414551f, -3.04959988594055176f, -2.88229990005493164f, -2.738800048828125f, -2.61479997634887695f, -2.50699996948242188f, -2.41269993782043457f, -2.32960009574890137f, -2.25620007514953613f, -2.19090008735656738f, -2.13269996643066406f, -2.08049988746643066f, -2.03349995613098145f, -1.99049997329711914f, -1.95369994640350342f
} };
static __device__ float3  min_0(float3  x_5, float3  y_2)
{
    float3  result_4;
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
        *_slang_vector_get_element_ptr(&result_4, i_6) = (F32_min((_slang_vector_get_element(x_5, i_6)), (_slang_vector_get_element(y_2, i_6))));
        i_6 = i_6 + int(1);
    }
    return result_4;
}

static __device__ float3  clamp_0(float3  x_6, float3  minBound_0, float3  maxBound_0)
{
    return min_0(max_0(x_6, minBound_0), maxBound_0);
}

static __device__ float3  tan_0(float3  x_7)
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
        *_slang_vector_get_element_ptr(&result_5, i_7) = (F32_tan((_slang_vector_get_element(x_7, i_7))));
        i_7 = i_7 + int(1);
    }
    return result_5;
}

static __device__ float3  acos_0(float3  x_8)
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
        *_slang_vector_get_element_ptr(&result_6, i_8) = (F32_acos((_slang_vector_get_element(x_8, i_8))));
        i_8 = i_8 + int(1);
    }
    return result_6;
}

static __device__ float3  abs_0(float3  x_9)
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
        *_slang_vector_get_element_ptr(&result_7, i_9) = (F32_abs((_slang_vector_get_element(x_9, i_9))));
        i_9 = i_9 + int(1);
    }
    return result_7;
}

static __device__ float length_0(float3  x_10)
{
    return (F32_sqrt((dot_0(x_10, x_10))));
}

static __device__ float distance_0(float3  x_11, float3  y_3)
{
    return length_0(x_11 - y_3);
}

static __device__ float3  mul_0(float3  left_0, Matrix<float, 3, 3>  right_0)
{
    float3  result_8;
    int j_0 = int(0);
    for(;;)
    {
        if(j_0 < int(3))
        {
        }
        else
        {
            break;
        }
        int i_10 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_10 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_0, i_10) * _slang_vector_get_element(right_0.rows[i_10], j_0);
            i_10 = i_10 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_8, j_0) = sum_0;
        j_0 = j_0 + int(1);
    }
    return result_8;
}

static __device__ float3  cross_0(float3  left_1, float3  right_1)
{
    float _S3 = left_1.y;
    float _S4 = right_1.z;
    float _S5 = left_1.z;
    float _S6 = right_1.y;
    float _S7 = right_1.x;
    float _S8 = left_1.x;
    return make_float3 (_S3 * _S4 - _S5 * _S6, _S5 * _S7 - _S8 * _S4, _S8 * _S6 - _S3 * _S7);
}

static __device__ float clamp_1(float x_12, float minBound_1, float maxBound_1)
{
    return (F32_min(((F32_max((x_12), (minBound_1)))), (maxBound_1)));
}

__device__ float rgb_to_greyscale(float3  rgb_0)
{
    return dot_0(rgb_0, make_float3 (0.29899999499320984f, 0.58700001239776611f, 0.11400000005960464f));
}

__device__ uint hash(uint x_13)
{
    uint _S9 = x_13 * 747796405U + 2891336453U;
    uint _S10 = ((_S9 >> ((_S9 >> 28U) + 4U)) ^ _S9) * 277803737U;
    return (_S10 >> 22U) ^ _S10;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S11;
    (&_S11)->state = state_0;
    (&_S11)->value = value_0;
    return _S11;
}

__device__ Random pcg(uint state_1)
{
    uint _S12 = hash(state_1);
    float value_1 = float(_S12 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S12, value_1);
}

__device__ Random normal_distribution(uint state_2)
{
    Random _S13 = pcg(state_2);
    Random _S14 = pcg(_S13.state);
    float _S15 = 6.28318548202514648f * _S13.value;
    float _S16 = (F32_sqrt((-2.0f * clamp_1((F32_log((_S14.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S14.state, _S16 * (F32_cos((_S15))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_3, float3  value_2)
{
    RandomSphere _S17;
    (&_S17)->state = state_3;
    (&_S17)->value = value_2;
    return _S17;
}

__device__ RandomSphere random_sphere(uint state_4)
{
    Random _S18 = normal_distribution(state_4);
    Random _S19 = normal_distribution(_S18.state);
    Random _S20 = normal_distribution(_S19.state);
    float3  _S21 = make_float3 (_S18.value, _S19.value, _S20.value);
    float3  _S22 = ((((_S21)) * make_float3(rnorm3df(((_S21)).x, ((_S21)).y, ((_S21)).z))));
    return RandomSphere_x24init_0(_S20.state, _S22);
}

__device__ float trowbridgeReitz(float alpha_0, float n_dot_h_0)
{
    float _S23 = alpha_0 * alpha_0;
    float _S24 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S23 * n_dot_h_0 * n_dot_h_0;
    return _S23 / (F32_max((3.14159274101257324f * _S24 * _S24), (1.17549435082228751e-38f)));
}

__device__ float smithG1(float alpha_1, float n_dot_x_0)
{
    float _S25 = alpha_1 * alpha_1;
    float _S26 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S25 + (1.0f - _S25) * n_dot_x_0 * n_dot_x_0))));
    bool _S27 = alpha_1 > 0.0f;
    float _S28 = _slang_select(_S27, _S26,1.0f);
    return _S28;
}

__device__ float fresnel(float cos_theta_0, float eta_i_0, float eta_o_0)
{
    float _S29 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S30 = eta_i_0 / eta_o_0 * _S29;
    bool _S31 = _S30 < 1.0f;
    float kr_0;
    if(_S31)
    {
        float _S32 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S30 * _S30))))));
        bool _S33 = eta_i_0 == eta_o_0;
        float _S34 = _slang_select(_S33, cos_theta_0,_S32);
        float _S35 = eta_o_0 * cos_theta_0;
        float _S36 = eta_i_0 * _S34;
        float _S37 = (_S35 - _S36) / (_S35 + _S36);
        float _S38 = eta_i_0 * cos_theta_0;
        float _S39 = eta_o_0 * _S34;
        float _S40 = (_S38 - _S39) / (_S38 + _S39);
        float _S41 = (_S37 * _S37 + _S40 * _S40) / 2.0f;
        kr_0 = _S41;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float unshared_0(float x_14)
{
    return x_14;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_2, float U1_0, float U2_0)
{
    float3  _S42 = make_float3 (alpha_2 * Ve_0.x, alpha_2 * Ve_0.y, Ve_0.z);
    float3  _S43 = ((((_S42)) * make_float3(rnorm3df(((_S42)).x, ((_S42)).y, ((_S42)).z))));
    float _S44 = _S43.x;
    float _S45 = _S43.y;
    float _S46 = _S44 * _S44 + _S45 * _S45;
    float3  _S47 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S48 = make_float3 (- _S45, _S44, 0.0f);
    float _S49 = (rsqrtf((_S46)));
    float3  _S50 = _S48 * make_float3 (_S49);
    bool _S51 = _S46 > 0.0f;
    float3  _S52 = _slang_select(_S51, _S50,_S47);
    float3  _S53 = cross_0(_S43, _S52);
    float _S54 = (F32_sqrt((U1_0)));
    float _S55 = 6.28318548202514648f * U2_0;
    float _S56 = _S54 * (F32_cos((_S55)));
    float t2_0 = _S54 * (F32_sin((_S55)));
    float _S57 = 0.5f * (1.0f + _S43.z);
    float t2_1 = (1.0f - _S57) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S56 * _S56)))))) + _S57 * t2_0;
    float3  _S58 = make_float3 (_S56) * _S52 + make_float3 (t2_1) * _S53;
    float _S59 = unshared_0(_S56);
    float _S60 = unshared_0(_S56);
    float3  _S61 = _S58 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S59 * _S60 - t2_1 * t2_1))))))) * _S43;
    float3  _S62 = make_float3 (alpha_2 * _S61.x, alpha_2 * _S61.y, (F32_max((0.0f), (_S61.z))));
    float3  _S63 = ((((_S62)) * make_float3(rnorm3df(((_S62)).x, ((_S62)).y, ((_S62)).z))));
    return _S63;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S64 = (F32_sqrt((random_1_0)));
    float _S65 = 6.28318548202514648f * random_2_0;
    float _S66 = _S64 * (F32_cos((_S65)));
    float _S67 = _S64 * (F32_sin((_S65)));
    float _S68 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S66 * _S66 - _S67 * _S67))))));
    return make_float3 (_S66, _S68, _S67);
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_2)
{
    float3  a_0 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S69 = (F32_abs((dot_0(n_2, a_0)))) > 0.9999847412109375f;
    float3  a_1;
    if(_S69)
    {
        float3  _S70 = make_float3 (1.0f, 0.0f, 0.0f);
        a_1 = _S70;
    }
    else
    {
        a_1 = a_0;
    }
    float3  _S71 = cross_0(n_2, a_1);
    float3  _S72 = ((((_S71)) * make_float3(rnorm3df(((_S71)).x, ((_S71)).y, ((_S71)).z))));
    float3  _S73 = cross_0(n_2, _S72);
    return make_float3 (v_0.x) * _S72 + make_float3 (v_0.y) * n_2 + make_float3 (v_0.z) * _S73;
}

__device__ float3  worldToTangent(float3  v_1, float3  n_3)
{
    float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S74 = (F32_abs((dot_0(n_3, a_2)))) > 0.9999847412109375f;
    float3  a_3;
    if(_S74)
    {
        float3  _S75 = make_float3 (1.0f, 0.0f, 0.0f);
        a_3 = _S75;
    }
    else
    {
        a_3 = a_2;
    }
    float3  _S76 = cross_0(n_3, a_3);
    float3  _S77 = ((((_S76)) * make_float3(rnorm3df(((_S76)).x, ((_S76)).y, ((_S76)).z))));
    float3  _S78 = cross_0(n_3, _S77);
    return make_float3 (dot_0(v_1, _S77), dot_0(v_1, n_3), dot_0(v_1, _S78));
}

static __device__ float3  negate_0(float3  x_15)
{
    return - x_15;
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_4)
{
    float3  _S79 = p1_0 - p0_0;
    float3  _S80 = p2_0 - p0_0;
    float2  _S81 = uv1_0 - uv0_0;
    float2  _S82 = uv2_0 - uv0_0;
    float _S83 = _S81.x;
    float _S84 = _S82.y;
    float _S85 = _S81.y;
    float _S86 = _S82.x;
    float _S87 = _S83 * _S84 - _S85 * _S86;
    float _S88 = 1.0f / _S87;
    float3  t_0 = (_S79 * make_float3 (_S84) - _S80 * make_float3 (_S85)) * make_float3 (_S88);
    float3  _S89 = (_S80 * make_float3 (_S83) - _S79 * make_float3 (_S86)) * make_float3 (_S88);
    float3  _S90 = t_0 - n_4 * make_float3 (dot_0(n_4, t_0));
    float3  _S91 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_4);
    bool _S92 = (dot_0(_S90, _S90)) > 0.0f;
    float3  _S93 = _slang_select(_S92, _S90,_S91);
    float3  _S94 = ((((_S93)) * make_float3(rnorm3df(((_S93)).x, ((_S93)).y, ((_S93)).z))));
    bool _S95 = (dot_0(cross_0(n_4, _S94), _S89)) > 0.0f;
    float3  t_1;
    if(_S95)
    {
        float3  _S96 = negate_0(_S94);
        t_1 = _S96;
    }
    else
    {
        t_1 = _S94;
    }
    float3  _S97 = cross_0(n_4, t_1);
    return makeMatrix<float, 3, 3> (t_1, _S97, n_4);
}

__device__ float3  tangentToWorldNormalMap(float3  v_2, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_2, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_0, float3  uvw_0, float3  position_0)
{
    float3  _S98 = t1_0 - t0_0;
    float3  _S99 = t2_2 - t0_0;
    float3  _S100 = t2_2 - t1_0;
    float _S101 = (F32_min((length_0(_S98)), ((F32_min((length_0(_S99)), (length_0(_S100)))))));
    float3  _S102 = make_float3 (distance_0(position_0, t0_0), distance_0(position_0, t1_0), distance_0(position_0, t2_2));
    float3  _S103 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S104 = dot_0(geometry_n_0, _S103);
    float3  _S105 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S106 = dot_0(geometry_n_0, _S105);
    float3  _S107 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S108 = acos_0(min_0(abs_0(make_float3 (_S104, _S106, dot_0(geometry_n_0, _S107))), make_float3 (1.0f)));
    float3  _S109 = clamp_0(tan_0(_S108), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_1(dot_0(_S102 * _S109, uvw_0), 0.0f, _S101 * 0.125f);
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S110;
    (&_S110)->tangent = tangent_0;
    (&_S110)->alphas = alphas_0;
    return _S110;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_0, float3  n_i_0)
{
    float _S111 = material_0.roughness;
    float _S112 = _S111 * _S111;
    bool _S113 = (material_0.anisotropy) == 0.0f;
    bool _S114;
    if(_S113)
    {
        _S114 = true;
    }
    else
    {
        _S114 = !(_S112 > 0.0f);
    }
    if(_S114)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    float3  _S115 = material_0.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_0.tangent));
    float3  _S116 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
    bool _S117 = (dot_0(_S115, _S115)) > 0.0f;
    float3  _S118 = _slang_select(_S117, _S115,_S116);
    float3  _S119 = ((((_S118)) * make_float3(rnorm3df(((_S118)).x, ((_S118)).y, ((_S118)).z))));
    float _S120 = 6.28318548202514648f * material_0.anisotropic_rotation;
    float _S121 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_0.anisotropy))))));
    float _S122 = 1.0f / _S121;
    bool _S123 = (material_0.anisotropy) < 0.0f;
    float _S124 = _slang_select(_S123, _S122,_S121);
    return AnisotropicFrame_x24init_0(_S119 * make_float3 ((F32_cos((_S120)))) + cross_0(n_i_0, _S119) * make_float3 ((F32_sin((_S120)))), make_float2 (_S112 / _S124, _S112 * _S124));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S125;
    (&_S125)->on = on_0;
    (&_S125)->albedo = albedo_0;
    return _S125;
}

__device__ __forceinline__ SheenProfile sheenProfile(float3  v_3, float3  n_i_1, BSDFMaterial material_1)
{
    SheenProfile _S126 = SheenProfile_x24init_0(false, 0.0f);
    float _S127 = rgb_to_greyscale(material_1.sheen);
    bool _S128 = _S127 > 0.0f;
    SheenProfile profile_0;
    if(_S128)
    {
        float _S129 = clamp_1((F32_sqrt(((F32_max((dot_0(n_i_1, v_3)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S130 = (U32_min((uint(_S129)), (22U)));
        float _S131 = (F32_sqrt((0.05000000074505806f)));
        float _S132 = (clamp_1((F32_sqrt(((F32_max((material_1.sheen_roughness), (0.0f)))))), _S131, 1.0f) - _S131) / (1.0f - _S131) * 23.0f;
        uint _S133 = (U32_min((uint(_S132)), (22U)));
        uint _S134 = _S130 * 24U + _S133;
        float _S135 = _S129 - float(_S130);
        float _S136 = _S132 - float(_S133);
        uint _S137 = _S134 + 24U;
        float _S138 = SHEEN_ALBEDO_0[_S134] + (SHEEN_ALBEDO_0[_S137] - SHEEN_ALBEDO_0[_S134]) * _S135;
        uint _S139 = _S134 + 1U;
        float _S140 = SHEEN_ALBEDO_0[_S139] + (SHEEN_ALBEDO_0[_S137 + 1U] - SHEEN_ALBEDO_0[_S139]) * _S135;
        SheenProfile _S141 = SheenProfile_x24init_0(true, (F32_exp((_S138 + (_S140 - _S138) * _S136))));
        profile_0 = _S141;
    }
    else
    {
        profile_0 = _S126;
    }
    return profile_0;
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_2, float3  n_5)
{
    return make_float3 (dot_0(w_0, t_2), dot_0(w_0, cross_0(n_5, t_2)), dot_0(w_0, n_5));
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_4, float3  n_i_2, float alpha_3, AnisotropicFrame frame_0, uint * random_state_0)
{
    Random _S142 = pcg(*random_state_0);
    Random _S143 = pcg(_S142.state);
    *random_state_0 = _S143.state;
    float _S144 = frame_0.alphas.x;
    bool _S145 = _S144 > 0.0f;
    if(_S145)
    {
        float3  _S146 = anisotropicLocal(v_4, frame_0.tangent, n_i_2);
        float _S147 = frame_0.alphas.y;
        float3  _S148 = make_float3 (_S144 * _S146.x, _S147 * _S146.y, _S146.z);
        float3  _S149 = ((((_S148)) * make_float3(rnorm3df(((_S148)).x, ((_S148)).y, ((_S148)).z))));
        float3  _S150 = sampleGGXVNDF(_S149, 1.0f, _S142.value, _S143.value);
        float3  _S151 = make_float3 (_S144 * _S150.x, _S147 * _S150.y, _S150.z);
        float3  _S152 = ((((_S151)) * make_float3(rnorm3df(((_S151)).x, ((_S151)).y, ((_S151)).z))));
        return make_float3 (_S152.x) * frame_0.tangent + make_float3 (_S152.y) * cross_0(n_i_2, frame_0.tangent) + make_float3 (_S152.z) * n_i_2;
    }
    float3  _S153 = worldToTangent(v_4, n_i_2);
    float3  _S154 = sampleGGXVNDF(float3 {_S153.x, _S153.z, _S153.y}, alpha_3, _S142.value, _S143.value);
    float3  _S155 = float3 {_S154.x, _S154.z, _S154.y};
    float3  _S156 = tangentToWorld(_S155, n_i_2);
    return _S156;
}

static __device__ float sign_0(float e_0)
{
    bool _S157 = e_0 < 0.0f;
    float _S158 = _slang_select(_S157, -1.0f,0.0f);
    bool _S159 = e_0 > 0.0f;
    float _S160 = _slang_select(_S159, 1.0f,_S158);
    return _S160;
}

__device__ float3  sampledHalf(float3  in_dir_0, float3  n_6, BSDFMaterial material_2, uint random_state_1, AnisotropicFrame frame_1)
{
    uint state_5 = random_state_1;
    float3  _S161 = negate_0(in_dir_0);
    float _S162 = sign_0(dot_0(n_6, _S161));
    float _S163 = material_2.roughness;
    float3  _S164 = sampleHalfVector(_S161, n_6 * make_float3 (_S162), _S163 * _S163, frame_1, &state_5);
    return _S164;
}

__device__ float3  refractedHalf(float3  in_dir_1, float3  out_dir_0, float3  n_7, float eta_i_1, float eta_o_1)
{
    float3  _S165 = negate_0(in_dir_1);
    float3  _S166 = negate_0(make_float3 (eta_i_1) * _S165 + make_float3 (eta_o_1) * out_dir_0);
    float3  _S167 = ((((_S166)) * make_float3(rnorm3df(((_S166)).x, ((_S166)).y, ((_S166)).z))));
    float _S168 = sign_0(dot_0(n_7, _S165));
    float _S169 = sign_0(dot_0(_S166, n_7 * make_float3 (_S168)));
    return _S167 * make_float3 (_S169);
}

__device__ float3  reflectedHalf(float3  in_dir_2, float3  out_dir_1)
{
    float3  _S170 = negate_0(in_dir_2);
    float3  _S171 = _S170 + out_dir_1;
    float3  _S172 = ((((_S171)) * make_float3(rnorm3df(((_S171)).x, ((_S171)).y, ((_S171)).z))));
    return _S172;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_1)
{
    float _S173 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S173 / (_S173 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S173)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_2)
{
    float _S174 = alphas_2.x;
    float _S175 = h_0.x / _S174;
    float _S176 = alphas_2.y;
    float _S177 = h_0.y / _S176;
    float _S178 = h_0.z;
    float _S179 = _S175 * _S175 + _S177 * _S177 + _S178 * _S178;
    return 1.0f / (F32_max((3.14159274101257324f * _S174 * _S176 * _S179 * _S179), (1.17549435082228751e-38f)));
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

struct BSDFLobes
{
    float v_dot_h;
    float n_dot_h;
    float3  refracted;
    float3  F;
    float F_greyscale;
    float reflect_weight;
    float3  diffuse_weight;
    float3  refract_weight;
    float p_diffuse;
    float p_reflect;
    float p_refract;
    float translucent_share;
    float3  sheen;
    float p_sheen_velvet;
    float3  view;
    float3  tangent;
    float2  alphas;
    float visible;
};

static __device__ BSDFLobes BSDFLobes_x24init_0(float v_dot_h_0, float n_dot_h_1, float3  refracted_0, float3  F_0, float F_greyscale_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float translucent_share_0, float3  sheen_0, float p_sheen_velvet_0, float3  view_0, float3  tangent_1, float2  alphas_3, float visible_0)
{
    BSDFLobes _S180;
    (&_S180)->v_dot_h = v_dot_h_0;
    (&_S180)->n_dot_h = n_dot_h_1;
    (&_S180)->refracted = refracted_0;
    (&_S180)->F = F_0;
    (&_S180)->F_greyscale = F_greyscale_0;
    (&_S180)->reflect_weight = reflect_weight_0;
    (&_S180)->diffuse_weight = diffuse_weight_0;
    (&_S180)->refract_weight = refract_weight_0;
    (&_S180)->p_diffuse = p_diffuse_0;
    (&_S180)->p_reflect = p_reflect_0;
    (&_S180)->p_refract = p_refract_0;
    (&_S180)->translucent_share = translucent_share_0;
    (&_S180)->sheen = sheen_0;
    (&_S180)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S180)->view = view_0;
    (&_S180)->tangent = tangent_1;
    (&_S180)->alphas = alphas_3;
    (&_S180)->visible = visible_0;
    return _S180;
}

__device__ __forceinline__ BSDFLobes bsdfLobes(float3  in_dir_3, float3  v_5, float3  n_i_3, float3  ggx_n_0, BSDFMaterial material_3, float eta_i_2, float eta_o_2, AnisotropicFrame frame_2, SheenProfile sheen_profile_0)
{
    float _S181 = dot_0(ggx_n_0, v_5);
    float _S182 = dot_0(n_i_3, ggx_n_0);
    float _S183 = eta_i_2 / eta_o_2;
    float3  _S184 = refract_0(in_dir_3, ggx_n_0, _S183);
    float3  _S185 = ((((_S184)) * make_float3(rnorm3df(((_S184)).x, ((_S184)).y, ((_S184)).z))));
    float _S186 = (F32_min(((F32_sqrt((material_3.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S187 = _S186 * _S186;
    float _S188 = (1.0f + _S186) / (1.0f - _S186);
    float _S189 = (F32_abs((_S181)));
    bool _S190 = eta_i_2 > eta_o_2;
    float _S191 = _slang_select(_S190, _S188,1.0f);
    float _S192 = _slang_select(_S190, 1.0f,_S188);
    float _S193 = fresnel(_S189, _S191, _S192);
    bool _S194 = (eta_i_2 * eta_i_2 * (1.0f - _S181 * _S181)) >= (eta_o_2 * eta_o_2);
    float3  _S195 = material_3.specular_tint * make_float3 (_S187);
    float3  _S196 = _S195 + (make_float3 (1.0f) - _S195) * make_float3 (_S193 - _S187) / make_float3 (1.0f - _S187);
    float3  _S197 = make_float3 (1.0f);
    float3  _S198 = _slang_select(_S194, _S197,_S196);
    float3  _S199 = make_float3 (0.0f);
    float3  scale_0;
    float3  sheen_1;
    float3  view_1;
    float sheen_component_0;
    if(sheen_profile_0.on)
    {
        float _S200 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S201 = make_float3 (1.0f) - material_3.sheen * make_float3 (_S200);
        float _S202 = rgb_to_greyscale(material_3.sheen);
        float _S203 = _S202 * _S200;
        float3  _S204 = material_3.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        scale_0 = _S201;
        sheen_component_0 = _S203;
        sheen_1 = _S204;
        view_1 = v_5;
    }
    else
    {
        scale_0 = _S197;
        sheen_component_0 = 0.0f;
        sheen_1 = _S199;
        view_1 = _S199;
    }
    float3  _S205 = mix_0(_S198, material_3.albedo, material_3.metallic);
    float3  F_1 = _S205 * scale_0;
    float _S206 = rgb_to_greyscale(F_1);
    float3  _S207 = reflect_0(in_dir_3, ggx_n_0);
    float _S208 = material_3.roughness;
    float _S209 = smithG1(_S208 * _S208, (F32_max((dot_0(n_i_3, _S207)), (0.0f))));
    bool _S210 = (frame_2.alphas.x) > 0.0f;
    float G1_l_0;
    if(_S210)
    {
        float3  _S211 = anisotropicLocal(_S207, frame_2.tangent, n_i_3);
        float _S212 = anisotropicG1(_S211, frame_2.alphas);
        G1_l_0 = _S212;
    }
    else
    {
        G1_l_0 = _S209;
    }
    float _S213 = 1.0f - material_3.metallic;
    float3  _S214 = make_float3 ((1.0f - material_3.transmission) * _S213) * (make_float3 (1.0f) - _S198 * make_float3 (G1_l_0)) * scale_0;
    float3  _S215 = make_float3 (material_3.transmission * _S213) * (make_float3 (1.0f) - _S198) * scale_0;
    float _S216 = (F32_max((_S206), (0.0f)));
    float _S217 = rgb_to_greyscale(_S214);
    float _S218 = (F32_max((_S217), (0.0f)));
    float _S219 = rgb_to_greyscale(_S215);
    float _S220 = sign_0(length_0(_S185));
    float _S221 = (F32_max((_S219 * _S220), (0.0f)));
    float _S222 = _S216 + _S218 + _S221;
    float _S223 = (F32_min((sheen_component_0), (1.0f)));
    bool _S224 = sheen_component_0 > 0.0f;
    bool _S225;
    if(_S224)
    {
        _S225 = !(_S222 > 0.0f);
    }
    else
    {
        _S225 = false;
    }
    float _S226 = _slang_select(_S225, 1.0f,_S223);
    float _S227 = (1.0f - _S226) / (F32_max((_S222), (0.0000152587890625f)));
    float _S228 = _S218 * _S227;
    float _S229 = _S216 * _S227;
    float _S230 = _S221 * _S227;
    float visible_1;
    if(_S210)
    {
        float3  _S231 = anisotropicLocal(v_5, frame_2.tangent, n_i_3);
        float _S232 = anisotropicG1(_S231, frame_2.alphas);
        float3  _S233 = anisotropicLocal(ggx_n_0, frame_2.tangent, n_i_3);
        float _S234 = anisotropicD(_S233, frame_2.alphas);
        float _S235 = _S232 * _S234;
        visible_1 = _S235;
    }
    else
    {
        visible_1 = 0.0f;
    }
    return BSDFLobes_x24init_0(_S181, _S182, _S185, F_1, _S206, 1.0f, _S214, _S215, _S228, _S229, _S230, 0.0f, sheen_1, _S226, view_1, frame_2.tangent, frame_2.alphas, visible_1);
}

__device__ float translucentShare(BSDFMaterial material_4)
{
    float _S236 = rgb_to_greyscale(material_4.translucent);
    float _S237 = rgb_to_greyscale(material_4.albedo);
    float _S238 = _S236 / (_S237 + _S236);
    bool _S239 = _S236 > 0.0f;
    float _S240 = _slang_select(_S239, _S238,0.0f);
    return _S240;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float l_dot_h_0, float n_i_dot_v_0, float alpha_4, BSDFLobes lobes_0, float eta_i_3, float eta_o_3)
{
    float _S241 = lobes_0.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S242 = lobes_0.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S243 = 1.0f - lobes_0.translucent_share;
    bool _S244 = n_i_dot_l_0 < 0.0f;
    float _S245 = _slang_select(_S244, lobes_0.translucent_share,_S243);
    float _S246 = _S242 * _S245;
    bool _S247 = (lobes_0.translucent_share) > 0.0f;
    float _S248 = _slang_select(_S247, _S246,_S241);
    bool _S249 = n_i_dot_v_0 > 0.0f;
    float _S250 = _slang_select(_S249, _S248,0.0f);
    return _S250;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_4, float alpha_5, BSDFMaterial material_5, BSDFLobes lobes_1)
{
    bool _S251 = (dot_0(n_i_4, l_0)) < 0.0f;
    float3  _S252 = _slang_select(_S251, material_5.translucent,material_5.albedo);
    float _S253 = 1.0f - lobes_1.translucent_share;
    float _S254 = _slang_select(_S251, lobes_1.translucent_share,_S253);
    float3  _S255 = _S252 / make_float3 (_S254);
    bool _S256 = (lobes_1.translucent_share) > 0.0f;
    float3  _S257 = _slang_select(_S256, _S255,material_5.albedo);
    return lobes_1.diffuse_weight * _S257 / make_float3 (lobes_1.p_diffuse);
}

__device__ __forceinline__ float vndfPDF(float n_i_dot_v_1, float alpha_6, BSDFLobes lobes_2)
{
    float _S258 = smithG1(alpha_6, n_i_dot_v_1);
    float _S259 = _S258 * lobes_2.v_dot_h;
    float _S260 = trowbridgeReitz(alpha_6, lobes_2.n_dot_h);
    float _S261 = _S259 * _S260 / n_i_dot_v_1;
    bool _S262 = alpha_6 > 0.0f;
    bool _S263;
    if(_S262)
    {
        _S263 = (lobes_2.v_dot_h) > 0.0f;
    }
    else
    {
        _S263 = false;
    }
    if(_S263)
    {
        _S263 = (lobes_2.n_dot_h) > 0.0f;
    }
    else
    {
        _S263 = false;
    }
    if(_S263)
    {
        _S263 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S263 = false;
    }
    float _S264 = _slang_select(_S263, _S261,0.0f);
    bool _S265 = (lobes_2.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S265)
    {
        float _S266 = lobes_2.visible * lobes_2.v_dot_h / n_i_dot_v_1;
        bool _S267 = (lobes_2.v_dot_h) > 0.0f;
        if(_S267)
        {
            _S263 = (lobes_2.n_dot_h) > 0.0f;
        }
        else
        {
            _S263 = false;
        }
        if(_S263)
        {
            _S263 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S263 = false;
        }
        float _S268 = _slang_select(_S263, _S266,0.0f);
        pdf_h_0 = _S268;
    }
    else
    {
        pdf_h_0 = _S264;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float n_i_dot_l_1, float l_dot_h_1, float n_i_dot_v_2, float alpha_7, BSDFLobes lobes_3, float eta_i_4, float eta_o_4)
{
    float _S269 = vndfPDF(n_i_dot_v_2, alpha_7, lobes_3);
    float _S270 = eta_i_4 * lobes_3.v_dot_h + eta_o_4 * l_dot_h_1;
    float _S271 = lobes_3.p_refract * _S269 * eta_o_4 * eta_o_4 * (F32_abs((l_dot_h_1))) / (_S270 * _S270);
    bool _S272 = eta_i_4 != eta_o_4;
    bool _S273;
    if(_S272)
    {
        _S273 = l_dot_h_1 < 0.0f;
    }
    else
    {
        _S273 = false;
    }
    float _S274 = _slang_select(_S273, _S271,0.0f);
    return _S274;
}

__device__ __forceinline__ float3  refractBSDF(float3  l_1, float3  n_i_5, float alpha_8, BSDFMaterial material_6, BSDFLobes lobes_4)
{
    float _S275 = - dot_0(n_i_5, l_1);
    float _S276 = smithG1(alpha_8, (F32_max((_S275), (0.0f))));
    bool _S277 = (lobes_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S277)
    {
        float3  _S278 = negate_0(n_i_5);
        float3  _S279 = anisotropicLocal(l_1, lobes_4.tangent, _S278);
        float _S280 = anisotropicG1(_S279, lobes_4.alphas);
        G1_l_1 = _S280;
    }
    else
    {
        G1_l_1 = _S276;
    }
    return lobes_4.refract_weight * make_float3 (G1_l_1) * sqrt_0(material_6.albedo) / make_float3 (lobes_4.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_2, float l_dot_h_2, float n_i_dot_v_3, float alpha_9, BSDFLobes lobes_5, float eta_i_5, float eta_o_5)
{
    float _S281 = lobes_5.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S282 = n_i_dot_l_2 > 0.0f;
    bool _S283;
    if(_S282)
    {
        _S283 = n_i_dot_v_3 > 0.0f;
    }
    else
    {
        _S283 = false;
    }
    float _S284 = _slang_select(_S283, _S281,0.0f);
    return _S284;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  n_i_6, float alpha_10, BSDFMaterial material_7, BSDFLobes lobes_6)
{
    float3  _S285 = l_2 + lobes_6.view;
    float3  _S286 = ((((_S285)) * make_float3(rnorm3df(((_S285)).x, ((_S285)).y, ((_S285)).z))));
    float _S287 = dot_0(n_i_6, _S286);
    float _S288 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S289 = (F32_max((dot_0(n_i_6, lobes_6.view)), (0.0f)));
    float _S290 = 1.0f / (F32_max((material_7.sheen_roughness), (0.05000000074505806f)));
    float _S291 = (2.0f + _S290) * (F32_pow(((F32_max((1.0f - _S287 * _S287), (0.0f)))), (0.5f * _S290))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S288 + _S289 - _S288 * _S289)), (0.0000152587890625f)));
    return lobes_6.sheen * make_float3 (_S291 * _S288 * 2.0f * 3.14159274101257324f / lobes_6.p_sheen_velvet);
}

__device__ __forceinline__ float reflectPDF(float n_i_dot_l_3, float l_dot_h_3, float n_i_dot_v_4, float alpha_11, BSDFLobes lobes_7, float eta_i_6, float eta_o_6)
{
    float _S292 = vndfPDF(n_i_dot_v_4, alpha_11, lobes_7);
    float _S293 = lobes_7.p_reflect * _S292 / (4.0f * lobes_7.v_dot_h);
    bool _S294 = _S292 > 0.0f;
    float _S295 = _slang_select(_S294, _S293,0.0f);
    return _S295;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_3, float3  n_i_7, float alpha_12, BSDFMaterial material_8, BSDFLobes lobes_8)
{
    float _S296 = dot_0(n_i_7, l_3);
    float _S297 = smithG1(alpha_12, (F32_max((_S296), (0.0f))));
    bool _S298 = (lobes_8.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S298)
    {
        float3  _S299 = anisotropicLocal(l_3, lobes_8.tangent, n_i_7);
        float _S300 = anisotropicG1(_S299, lobes_8.alphas);
        G1_l_2 = _S300;
    }
    else
    {
        G1_l_2 = _S297;
    }
    return make_float3 (lobes_8.reflect_weight * G1_l_2) * lobes_8.F / make_float3 (lobes_8.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_4, float3  out_dir_2, float3  n_8, BSDFMaterial material_9, float eta_i_7, float eta_o_7, bool refracted_1, uint random_state_2, FixedArray<float3 , 4>  * throughputs_0, FixedArray<float, 4>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S301 = negate_0(in_dir_4);
    float _S302 = dot_0(n_8, _S301);
    float _S303 = sign_0(_S302);
    float3  _S304 = n_8 * make_float3 (_S303);
    AnisotropicFrame _S305 = anisotropicFrame(material_9, _S304);
    float _S306 = dot_0(_S304, out_dir_2);
    float _S307 = material_9.roughness;
    float _S308 = _S307 * _S307;
    SheenProfile _S309 = sheenProfile(_S301, _S304, material_9);
    float _S310 = rgb_to_greyscale(material_9.translucent);
    bool _S311 = _S310 > 0.0f;
    bool _S312 = (dot_0(n_8, out_dir_2) * _S302) < 0.0f;
    uint i_11 = 0U;
    for(;;)
    {
        if(i_11 < 4U)
        {
        }
        else
        {
            break;
        }
        float3  _S313 = make_float3 (0.0f);
        (*throughputs_0)[i_11] = _S313;
        (*pdfs_0)[i_11] = 0.0f;
        uint i_12 = i_11 + 1U;
        i_11 = i_12;
    }
    float3  _S314 = make_float3 (0.0f);
    BSDFLobes _S315 = BSDFLobes_x24init_0(0.0f, 0.0f, _S314, _S314, 0.0f, 0.0f, _S314, _S314, 0.0f, 0.0f, 0.0f, 0.0f, _S314, 0.0f, _S314, _S314, make_float2 (0.0f), 0.0f);
    BSDFLobes lobe_terms_0 = _S315;
    uint half_of_0 = 4294967295U;
    float3  ggx_n_2 = _S314;
    i_11 = 0U;
    for(;;)
    {
        if(i_11 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S316;
        if(i_11 == 3U)
        {
            _S316 = 4U;
        }
        else
        {
            _S316 = i_11;
        }
        bool _S317 = _S316 == 0U;
        bool _S318;
        if(_S317)
        {
            _S318 = _S311;
        }
        else
        {
            _S318 = false;
        }
        bool _S319;
        if(_S318)
        {
            _S319 = _S312;
        }
        else
        {
            _S319 = _S316 == 1U;
        }
        bool _S320 = _S319 != refracted_1;
        if(_S320)
        {
            ggx_n_1 = ggx_n_2;
            uint i_13 = i_11 + 1U;
            ggx_n_2 = ggx_n_1;
            i_11 = i_13;
            continue;
        }
        uint _S321;
        if(_S316 == 4U)
        {
            _S321 = 2U;
        }
        else
        {
            _S321 = _S316;
        }
        bool _S322 = _S321 != half_of_0;
        uint half_of_1;
        if(_S322)
        {
            bool _S323 = _S321 == 0U;
            if(_S323)
            {
                float3  _S324 = sampledHalf(in_dir_4, n_8, material_9, random_state_2, _S305);
                ggx_n_1 = _S324;
            }
            else
            {
                bool _S325 = _S321 == 1U;
                if(_S325)
                {
                    float3  _S326 = refractedHalf(in_dir_4, out_dir_2, n_8, eta_i_7, eta_o_7);
                    ggx_n_1 = _S326;
                }
                else
                {
                    float3  _S327 = reflectedHalf(in_dir_4, out_dir_2);
                    ggx_n_1 = _S327;
                }
            }
            float3  _S328 = negate_0(in_dir_4);
            BSDFLobes _S329 = bsdfLobes(in_dir_4, _S328, _S304, ggx_n_1, material_9, eta_i_7, eta_o_7, _S305, _S309);
            lobe_terms_0 = _S329;
            float _S330 = translucentShare(material_9);
            (&lobe_terms_0)->translucent_share = _S330;
            half_of_1 = _S321;
        }
        else
        {
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S316)
        {
        case 0U:
            {
                float _S331 = diffusePDF(_S306, 0.0f, (F32_abs((_S302))), _S308, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(0)] = _S331;
                float3  _S332 = diffuseBSDF(out_dir_2, _S304, _S308, material_9, lobe_terms_0);
                (*throughputs_0)[int(0)] = _S332;
                break;
            }
        case 1U:
            {
                float _S333 = refractPDF(_S306, dot_0(out_dir_2, ggx_n_1), (F32_abs((_S302))), _S308, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(1)] = _S333;
                float3  _S334 = refractBSDF(out_dir_2, _S304, _S308, material_9, lobe_terms_0);
                (*throughputs_0)[int(1)] = _S334;
                break;
            }
        case 4U:
            {
                float _S335 = sheenVelvetPDF(_S306, 0.0f, (F32_abs((_S302))), _S308, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(3)] = _S335;
                float3  _S336 = sheenVelvetBSDF(out_dir_2, _S304, _S308, material_9, lobe_terms_0);
                (*throughputs_0)[int(3)] = _S336;
                break;
            }
        default:
            {
                float _S337 = reflectPDF(_S306, 0.0f, (F32_abs((_S302))), _S308, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(2)] = _S337;
                float3  _S338 = reflectBSDF(out_dir_2, _S304, _S308, material_9, lobe_terms_0);
                (*throughputs_0)[int(2)] = _S338;
                break;
            }
        }
        half_of_0 = half_of_1;
        uint i_13 = i_11 + 1U;
        ggx_n_2 = ggx_n_1;
        i_11 = i_13;
    }
    i_11 = 0U;
    ggx_n_1 = _S314;
    for(;;)
    {
        if(i_11 < 4U)
        {
        }
        else
        {
            break;
        }
        bool _S339 = ((*pdfs_0)[i_11]) > 0.0f;
        if(_S339)
        {
            float3  f_0 = ggx_n_1 + (*throughputs_0)[i_11] * make_float3 ((*pdfs_0)[i_11]);
            ggx_n_1 = f_0;
        }
        uint i_14 = i_11 + 1U;
        i_11 = i_14;
    }
    return ggx_n_1;
}

struct SampleBSDF
{
    float3  unit_direction;
    float3  throughput;
    uint random_state;
    bool refracted;
    uint lobe;
    float pdf;
};

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_0, float3  throughput_0, uint random_state_3, bool refracted_2, uint lobe_0, float pdf_0)
{
    SampleBSDF _S340;
    (&_S340)->unit_direction = unit_direction_0;
    (&_S340)->throughput = throughput_0;
    (&_S340)->random_state = random_state_3;
    (&_S340)->refracted = refracted_2;
    (&_S340)->lobe = lobe_0;
    (&_S340)->pdf = pdf_0;
    return _S340;
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_0, float3  n_i_8, float n_i_dot_v_5, float alpha_13, BSDFMaterial material_10, BSDFLobes lobes_9, float eta_i_8, float eta_o_8, uint random_state_4)
{
    float3  _S341 = make_float3 (1.0f);
    SampleBSDF _S342 = SampleBSDF_x24init_0(_S341, _S341, 0U, false, 0U, 0.0f);
    SampleBSDF sample_0 = _S342;
    Random _S343 = pcg(random_state_4);
    Random _S344 = pcg(_S343.state);
    (&sample_0)->random_state = _S344.state;
    float3  _S345 = sampleCosWeightedHemisphere(_S343.value, _S344.value);
    bool _S346 = u_0 < (lobes_9.p_diffuse * lobes_9.translucent_share);
    float _S347 = _S345.y;
    float _S348 = - _S347;
    float _S349 = _slang_select(_S346, _S348,_S347);
    float3  _S350 = tangentToWorld(make_float3 (_S345.x, _S349, _S345.z), n_i_8);
    (&sample_0)->unit_direction = _S350;
    (&sample_0)->refracted = _S346;
    (&sample_0)->lobe = 0U;
    float3  _S351 = diffuseBSDF((&sample_0)->unit_direction, n_i_8, alpha_13, material_10, lobes_9);
    (&sample_0)->throughput = _S351;
    float _S352 = diffusePDF(_S349, 0.0f, n_i_dot_v_5, alpha_13, lobes_9, eta_i_8, eta_o_8);
    (&sample_0)->pdf = _S352;
    return sample_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  n_i_9, float n_i_dot_v_6, float alpha_14, BSDFMaterial material_11, BSDFLobes lobes_10, float eta_i_9, float eta_o_9, uint random_state_5)
{
    float3  _S353 = make_float3 (1.0f);
    SampleBSDF _S354 = SampleBSDF_x24init_0(_S353, _S353, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S354;
    Random _S355 = pcg(random_state_5);
    Random _S356 = pcg(_S355.state);
    (&sample_1)->random_state = _S356.state;
    float _S357 = _S355.value;
    float _S358 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S357 * _S357))))));
    float _S359 = 6.28318548202514648f * _S356.value;
    float3  _S360 = tangentToWorld(make_float3 (_S358 * (F32_cos((_S359))), _S355.value, _S358 * (F32_sin((_S359)))), n_i_9);
    (&sample_1)->unit_direction = _S360;
    (&sample_1)->lobe = 4U;
    float3  _S361 = sheenVelvetBSDF((&sample_1)->unit_direction, n_i_9, alpha_14, material_11, lobes_10);
    (&sample_1)->throughput = _S361;
    float _S362 = sheenVelvetPDF(_S355.value, 0.0f, n_i_dot_v_6, alpha_14, lobes_10, eta_i_9, eta_o_9);
    (&sample_1)->pdf = _S362;
    return sample_1;
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_10, float n_i_dot_v_7, float alpha_15, BSDFMaterial material_12, BSDFLobes lobes_11, float eta_i_10, float eta_o_10, uint random_state_6)
{
    float3  _S363 = make_float3 (1.0f);
    SampleBSDF _S364 = SampleBSDF_x24init_0(_S363, _S363, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S364;
    (&sample_2)->unit_direction = lobes_11.refracted;
    (&sample_2)->random_state = random_state_6;
    (&sample_2)->refracted = true;
    (&sample_2)->lobe = 1U;
    float3  _S365 = refractBSDF((&sample_2)->unit_direction, n_i_10, alpha_15, material_12, lobes_11);
    (&sample_2)->throughput = _S365;
    float _S366 = refractPDF(0.0f, dot_0((&sample_2)->unit_direction, ggx_n_3), n_i_dot_v_7, alpha_15, lobes_11, eta_i_10, eta_o_10);
    (&sample_2)->pdf = _S366;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_5, float3  ggx_n_4, float3  n_i_11, float n_i_dot_v_8, float alpha_16, BSDFMaterial material_13, BSDFLobes lobes_12, float eta_i_11, float eta_o_11, uint random_state_7)
{
    float3  _S367 = make_float3 (1.0f);
    SampleBSDF _S368 = SampleBSDF_x24init_0(_S367, _S367, 0U, false, 0U, 0.0f);
    SampleBSDF sample_3 = _S368;
    float3  _S369 = reflect_0(in_dir_5, ggx_n_4);
    float3  _S370 = ((((_S369)) * make_float3(rnorm3df(((_S369)).x, ((_S369)).y, ((_S369)).z))));
    (&sample_3)->unit_direction = _S370;
    (&sample_3)->random_state = random_state_7;
    (&sample_3)->lobe = 2U;
    float3  _S371 = reflectBSDF((&sample_3)->unit_direction, n_i_11, alpha_16, material_13, lobes_12);
    (&sample_3)->throughput = _S371;
    float _S372 = reflectPDF(0.0f, 0.0f, n_i_dot_v_8, alpha_16, lobes_12, eta_i_11, eta_o_11);
    (&sample_3)->pdf = _S372;
    return sample_3;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_6, float3  n_9, BSDFMaterial material_14, float eta_i_12, float eta_o_12, uint random_init_0, float2  screen_space_0)
{
    uint random_state_8 = random_init_0;
    float3  _S373 = negate_0(in_dir_6);
    float _S374 = dot_0(n_9, _S373);
    float _S375 = sign_0(_S374);
    float3  n_i_12 = n_9 * make_float3 (_S375);
    float _S376 = (F32_abs((_S374)));
    float _S377 = material_14.roughness;
    float _S378 = _S377 * _S377;
    AnisotropicFrame _S379 = anisotropicFrame(material_14, n_i_12);
    SheenProfile _S380 = sheenProfile(_S373, n_i_12, material_14);
    float3  _S381 = sampleHalfVector(_S373, n_i_12, _S378, _S379, &random_state_8);
    BSDFLobes _S382 = bsdfLobes(in_dir_6, _S373, n_i_12, _S381, material_14, eta_i_12, eta_o_12, _S379, _S380);
    BSDFLobes lobes_13 = _S382;
    float _S383 = translucentShare(material_14);
    (&lobes_13)->translucent_share = _S383;
    Random _S384 = pcg(random_state_8);
    random_state_8 = _S384.state;
    bool _S385 = (_S384.value) < ((&lobes_13)->p_sheen_velvet);
    if(_S385)
    {
        SampleBSDF _S386 = sheenVelvetSample(n_i_12, _S376, _S378, material_14, lobes_13, eta_i_12, eta_o_12, random_state_8);
        return _S386;
    }
    float _S387 = _S384.value - (&lobes_13)->p_sheen_velvet;
    bool _S388 = _S387 < ((&lobes_13)->p_diffuse);
    if(_S388)
    {
        SampleBSDF _S389 = diffuseSample(_S387, n_i_12, _S376, _S378, material_14, lobes_13, eta_i_12, eta_o_12, random_state_8);
        return _S389;
    }
    bool _S390 = _S387 < ((&lobes_13)->p_diffuse + (&lobes_13)->p_refract);
    if(_S390)
    {
        SampleBSDF _S391 = refractSample(_S381, n_i_12, _S376, _S378, material_14, lobes_13, eta_i_12, eta_o_12, random_state_8);
        return _S391;
    }
    SampleBSDF _S392 = reflectSample(in_dir_6, _S381, n_i_12, _S376, _S378, material_14, lobes_13, eta_i_12, eta_o_12, random_state_8);
    return _S392;
}

__device__ float3  pointLightRadiance(float3  color_0, float intensity_0, float radius_0)
{
    return color_0 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_0 * radius_0);
}

__device__ float3  beerLambert(float distance_1, float3  absorption_0)
{
    float3  _S393 = max_0(absorption_0, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_1) * log_0(_S393));
}

__device__ float2  vertexEta(BSDFMaterial material_15, float n_dot_v_0)
{
    bool _S394 = n_dot_v_0 < 0.0f;
    float _S395 = _slang_select(_S394, material_15.ior,1.0f);
    float _S396 = _slang_select(_S394, 1.0f,material_15.ior);
    return make_float2 (_S395, _S396);
}

__device__ bool neeDecision(BSDFMaterial material_16, float n_dot_v_1, float eta_i_13, float eta_o_13)
{
    float _S397 = fresnel((F32_abs((n_dot_v_1))), eta_i_13, eta_o_13);
    float3  _S398 = mix_0(make_float3 (_S397), material_16.albedo, material_16.metallic);
    float _S399 = rgb_to_greyscale(_S398);
    float _S400 = (F32_max(((1.0f - _S399) * (1.0f - material_16.metallic) * (1.0f - material_16.transmission)), (0.0f)));
    bool _S401 = _S400 > 0.03999999910593033f;
    bool _S402;
    if(_S401)
    {
        _S402 = true;
    }
    else
    {
        _S402 = (material_16.roughness) > 0.10000000149011612f;
    }
    return _S402;
}

__device__ float3  straightThrough(BSDFMaterial material_17)
{
    return make_float3 (material_17.transmission * (1.0f - material_17.metallic)) * sqrt_0(material_17.albedo);
}

__device__ float hairRow(float3  in_dir_7, float3  t_3, float3  out_dir_3, uint p_0, float w_2, float alpha_17, uint nt_0)
{
    uint _S403 = p_0 % 4U;
    float _S404 = w_2 * HAIR_WIDTHS_0[_S403];
    float _S405 = (F32_asin((clamp_1(dot_0(out_dir_3, t_3), -1.0f, 1.0f)))) - (F32_asin((clamp_1(dot_0(in_dir_7, t_3), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S403] * alpha_17;
    return ((F32_asinh((_S405 / _S404))) / (F32_asinh((3.14159274101257324f / _S404))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_8, float3  t_4, float3  out_dir_4, uint np_0)
{
    float3  _S406 = worldToTangent(out_dir_4, t_4);
    float3  _S407 = worldToTangent(in_dir_8, t_4);
    return (F32_frac((((F32_atan2((_S406.z), (_S406.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S407.z), (1.17549435082228751e-38f - _S407.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_9, float3  t_5, uint p_1, float row_0, float column_0, float w_3, float alpha_18, uint nt_1, uint np_1)
{
    float3  _S408 = worldToTangent(in_dir_9, t_5);
    uint _S409 = p_1 % 4U;
    float _S410 = w_3 * HAIR_WIDTHS_0[_S409];
    float _S411 = (F32_asin((clamp_1(dot_0(in_dir_9, t_5), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S409] * alpha_18 + _S410 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S410))))));
    float _S412 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S408.z), (1.17549435082228751e-38f - _S408.x)));
    float _S413 = (F32_cos((_S411)));
    float3  _S414 = tangentToWorld(make_float3 (_S413 * (F32_cos((_S412))), (F32_sin((_S411))), _S413 * (F32_sin((_S412)))), t_5);
    return _S414;
}

__device__ float3  shadowLift(float3  light_n_0, float light_offset_0, float3  start_0, float3  end_0)
{
    float _S415 = sign_0(dot_0(light_n_0, start_0 - end_0));
    return light_n_0 * make_float3 (_S415 * light_offset_0);
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

__device__ float3  occluderTransmittance(float3  toward_0, float3  n_10, BSDFMaterial material_18, float coverage_0)
{
    float3  _S416;
    if((material_18.ior) == 1.0f)
    {
        float3  _S417 = straightThrough(material_18);
        _S416 = _S417;
    }
    else
    {
        _S416 = make_float3 (0.0f);
    }
    return _S416 * make_float3 (coverage_0) + make_float3 (1.0f - coverage_0);
}

__device__ uint stream(uint seed_0, uint index_0)
{
    uint _S418 = hash(index_0);
    uint _S419 = hash(seed_0 ^ _S418);
    return _S419;
}

__device__ float3  safeDivide(float3  a_4, float3  b_0)
{
    float3  _S420 = a_4 / b_0;
    float3  _S421 = make_float3 (0.0f);
    bool3  _S422 = b_0 == _S421;
    float3  _S423 = _slang_select(_S422, _S421,_S420);
    return _S423;
}

struct Selection
{
    Reservoir r;
    float w_sum;
    float3  color;
    uint random_state;
};

__device__ void offer(Selection * sel_0, Reservoir candidate_0, float3  weight_0)
{
    float _S424 = rgb_to_greyscale(weight_0);
    bool _S425 = _S424 > 0.0f;
    bool _S426;
    if(_S425)
    {
        _S426 = _S424 < 3.00000000549775576e+38f;
    }
    else
    {
        _S426 = false;
    }
    bool _S427 = !_S426;
    if(_S427)
    {
        return;
    }
    float _S428 = sel_0->w_sum + _S424;
    sel_0->w_sum = _S428;
    float3  _S429 = sel_0->color + weight_0;
    sel_0->color = _S429;
    Random _S430 = pcg(sel_0->random_state);
    sel_0->random_state = _S430.state;
    bool _S431 = (_S430.value * sel_0->w_sum) <= _S424;
    if(_S431)
    {
        sel_0->r = candidate_0;
    }
    return;
}

__device__ void offerShifted(Selection * sel_1, Reservoir r_0, Shift shifted_0, float mis_0)
{
    Reservoir candidate_1 = r_0;
    float3  _S432 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_1)->f = _S432;
    float _S433 = r_0.jac * shifted_0.jac;
    (&candidate_1)->jac = _S433;
    offer(sel_1, candidate_1, make_float3 (mis_0) * shifted_0.f * make_float3 (r_0.w));
    return;
}

__device__ Reservoir finalize(Selection sel_2, float c_0)
{
    Reservoir r_1 = sel_2.r;
    float _S434 = rgb_to_greyscale((&r_1)->f);
    float _S435 = sel_2.w_sum / _S434;
    bool _S436 = _S434 > 0.0f;
    float _S437 = _slang_select(_S436, _S435,0.0f);
    (&r_1)->w = _S437;
    (&r_1)->c = c_0;
    return r_1;
}

static __device__ uint insertBits_0(uint e_1, uint newbits_0, uint offset_0, uint count_0)
{
    uint _S438 = (1U << count_0) - 1U;
    return (e_1 & (~(_S438 << offset_0))) | ((newbits_0 & _S438) << offset_0);
}

__device__ Reservoir withEnd(Reservoir r_2, uint end_type_0, uint end_1, float3  f_1)
{
    Reservoir candidate_2 = r_2;
    uint _S439 = insertBits_0(r_2.path, end_1, 0U, 5U);
    uint _S440 = insertBits_0(_S439, end_type_0, 12U, 3U);
    (&candidate_2)->path = _S440;
    (&candidate_2)->f = f_1;
    return candidate_2;
}

__device__ float facingSign(float transmission_0, float3  face_0, float3  direction_0)
{
    bool _S441 = transmission_0 > 0.0f;
    bool _S442;
    if(_S441)
    {
        _S442 = true;
    }
    else
    {
        _S442 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S443 = _slang_select(_S442, 1.0f,-1.0f);
    return _S443;
}

__device__ float survivalProbability(float3  throughput_1, float density_0)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_0), (0.0f)))), (1.0f)));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S444 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S445 = cos_a_0 > cos_b_0;
    float _S446 = _slang_select(_S445, 1.0f,_S444);
    return _S446;
}

__device__ float sine(float c_1)
{
    return (F32_sqrt(((F32_max((1.0f - c_1 * c_1), (0.0f))))));
}

__device__ float importance(LightNode node_0, float3  p_2, float3  normal_0)
{
    float3  _S447 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S448 = node_0.high - node_0.low;
    float3  _S449 = p_2 - _S447;
    float3  _S450 = ((((_S449)) * make_float3(rnorm3df(((_S449)).x, ((_S449)).y, ((_S449)).z))));
    float _S451 = dot_0(_S449, _S449);
    float _S452 = dot_0(_S448, _S448) / 4.0f;
    float _S453 = (F32_abs((dot_0(node_0.w, _S450))));
    float _S454 = sine(node_0.cos_theta_o);
    float _S455 = (F32_sqrt(((F32_max((1.0f - _S452 / _S451), (0.0f))))));
    bool _S456 = _S451 < _S452;
    float _S457 = _slang_select(_S456, -1.0f,_S455);
    float _S458 = sine(_S457);
    float _S459 = sine(_S453);
    float _S460 = cosSubClamped(_S459, _S453, _S454, node_0.cos_theta_o);
    float _S461 = sine(_S453);
    float _S462 = _S461 * node_0.cos_theta_o - _S453 * _S454;
    bool _S463 = _S453 > (node_0.cos_theta_o);
    float _S464 = _slang_select(_S463, 0.0f,_S462);
    float _S465 = cosSubClamped(_S464, _S460, _S458, _S457);
    bool _S466 = _S465 <= 0.0f;
    if(_S466)
    {
        return 0.0f;
    }
    float _S467 = - dot_0(_S450, normal_0);
    float _S468 = node_0.phi * _S465 / (F32_max((_S451), (length_0(_S448) / 2.0f)));
    float _S469 = sine(_S467);
    float _S470 = cosSubClamped(_S469, _S467, _S458, _S457);
    bool _S471 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S472 = _slang_select(_S471, 1.0f,_S470);
    return (F32_max((_S468 * _S472), (0.0f)));
}

__device__ float solidAngle(float probability_0, float3  normal_1, float3  toward_1)
{
    return 2.0f * probability_0 * (F32_pow((length_0(toward_1)), (3.0f))) / (F32_abs((dot_0(normal_1, toward_1))));
}

__device__ uint pickChild(LightNode first_0, LightNode second_0, float3  p_3, float3  normal_2, float * pick_0, float * probability_1)
{
    float _S473 = importance(first_0, p_3, normal_2);
    float _S474 = importance(second_0, p_3, normal_2);
    float2  _S475 = make_float2 (_S473, _S474);
    bool _S476 = _S473 == 0.0f;
    bool _S477;
    if(_S476)
    {
        _S477 = _S474 == 0.0f;
    }
    else
    {
        _S477 = false;
    }
    if(_S477)
    {
        return 2U;
    }
    float _S478 = _S473 + _S474;
    bool _S479 = _S474 > 0.0f;
    if(_S479)
    {
        _S477 = (*pick_0 * _S478) >= _S473;
    }
    else
    {
        _S477 = false;
    }
    uint _S480 = uint(_S477);
    float _S481 = (F32_min(((*pick_0 * _S478 - float(_S480) * _S473) / _slang_vector_get_element(_S475, _S480)), (0.99999994039535522f)));
    *pick_0 = _S481;
    float _S482 = *probability_1 * (_slang_vector_get_element(_S475, _S480) / _S478);
    *probability_1 = _S482;
    return _S480;
}

__device__ float childShare(LightNode first_1, LightNode second_1, float3  p_4, float3  normal_3, uint child_0)
{
    float _S483 = importance(first_1, p_4, normal_3);
    float _S484 = importance(second_1, p_4, normal_3);
    float2  _S485 = make_float2 (_S483, _S484);
    float _S486 = _slang_vector_get_element(_S485, child_0) / (_S483 + _S484);
    bool _S487 = _slang_vector_get_element(_S485, child_0) > 0.0f;
    float _S488 = _slang_select(_S487, _S486,0.0f);
    return _S488;
}

__device__ float powerHeuristic(float a_5, float b_1)
{
    float _S489 = 1.0f / (1.0f + b_1 / a_5 * (b_1 / a_5));
    bool _S490 = b_1 > 0.0f;
    float _S491 = _slang_select(_S490, _S489,1.0f);
    return _S491;
}

__device__ float sphereDensity(float3  center_0, float radius_1, float3  p_5)
{
    float3  _S492 = center_0 - p_5;
    float _S493 = radius_1 * radius_1 / dot_0(_S492, _S492);
    bool _S494 = _S493 >= 1.0f;
    if(_S494)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S493)))) / (6.28318548202514648f * _S493);
}

__device__ float3  sampleSphere(float3  center_1, float radius_2, float3  p_6, float u1_0, float u2_0)
{
    float3  _S495 = center_1 - p_6;
    float _S496 = radius_2 * radius_2 / dot_0(_S495, _S495);
    float _S497 = u1_0 * _S496 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S496), (0.0f)))))));
    float _S498 = 2.0f * u1_0;
    bool _S499 = _S496 >= 1.0f;
    float _S500 = _slang_select(_S499, _S498,_S497);
    float _S501 = (F32_sqrt(((F32_max((_S500 * (2.0f - _S500)), (0.0f))))));
    float _S502 = 6.28318548202514648f * u2_0;
    float3  _S503 = make_float3 (_S501 * (F32_cos((_S502))), 1.0f - _S500, _S501 * (F32_sin((_S502))));
    float3  _S504 = ((((_S495)) * make_float3(rnorm3df(((_S495)).x, ((_S495)).y, ((_S495)).z))));
    float3  _S505 = tangentToWorld(_S503, _S504);
    return _S505;
}

#undef Matrix
