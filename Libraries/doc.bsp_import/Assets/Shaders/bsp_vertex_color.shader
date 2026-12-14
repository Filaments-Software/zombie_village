// bsp_vertex_color: a standalone module, the whole shader for Borealis.Vulkan (docs/reference/borealis-standalone-modules.md).

#include "sbox/pass.slangh"

Mode( Forward );
Mode( Depth );
#include "common/features.hlsl"

#include "common/shared.hlsl"

struct VertexInput
{
#include "common/vertexinput.hlsl"

    float4 vColorPaintValues : TEXCOORD5 < Semantic(VertexPaintTintColor);
    > ;
};

struct PixelInput
{
#include "common/pixelinput.hlsl"
};

#if ( PROGRAM == VFX_PROGRAM_VS )
#include "common/vertex.hlsl"

    [shader( "vertex" )] PixelInput MainVs(VertexInput i)
    {
        PixelInput o = ProcessVertex(i);

        ExtraShaderData_t extraShaderData = GetExtraPerInstanceShaderData(i.nInstanceTransformID);
        o.vVertexColor.rgb = SrgbGammaToLinear(i.vColorPaintValues.rgb) * extraShaderData.vTint.rgb;
        // Add your vertex manipulation functions here
        return FinalizeVertex(o);
    }

#endif // VS

#if ( PROGRAM == VFX_PROGRAM_PS )
#include "common/pixel.hlsl"

    [shader( "pixel" )] float4 MainPs(PixelInput i) : SV_Target0
    {
        Material m = Material::Init(i);
        m.Albedo.rgb = i.vVertexColor.rgb;
        /* m.Metalness = 1.0f; // Forces the object to be metalic */
        return ShadingModelStandard::Shade(m);
    }

#endif // PS

