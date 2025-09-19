Shader "Custom/S_worldPosDebug"
{
    Properties
    {
        _Scale ("worldPos Scale (tiling)", Float) = 1.0
        _Offset("WorldPos Offset", Vector) = (0,0,0,0)
    }

    SubShader
    {
        Tags { "RenderType" = "Opaque" "Queue"="Geometry"  "RenderPipeline" = "UniversalPipeline" }
        LOD 100
        
        Pass
        {
            Name "Unlit"
            Tags {"LightMode"="UniversalForward"}
            
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION; //Raw per-vertex data from the mesh
            };

            struct Varyings
            {
                float4 positionHCS : SV_POSITION; //Homogeneous clip space position for rasterization
                float3 positionWS : TEXCOORD0;
            };

            CBUFFER_START(UnityPerMaterial) //Defines _Scale and _Offset as GPU uniforms, stored per-material (SRP batcher-friendly).
                float _Scale;
                float4 _Offset;
            CBUFFER_END

            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                float3 posWS = TransformObjectToWorld(IN.positionOS.xyz); //Converts object-space position (positionOS) → world space using TransformObjectToWorld
                OUT.positionWS = posWS;
                OUT.positionHCS = TransformWorldToHClip(posWS);
                return OUT;
            }

            float3 WorldPosToColor(float3 wpos, float scale)
            {
                float3 p = wpos * max(scale, 1e-4);// avoid div-by-zero;
                float3 base = frac(p);
                float3 edge = step(0.98, frac(p));
                return saturate(base + edge * 0.2); 
            }

            half4 frag(Varyings IN) : SV_Target
            {
                float3 wp = IN.positionWS + _Offset.xyz;
                float3 col = WorldPosToColor(wp, _Scale);
                return half4(col,1);
            }
            ENDHLSL
        }
    }
    Fallback Off
}
