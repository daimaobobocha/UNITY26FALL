Shader "FX/LightPillar/Black Core Yellow Spark"
{
    Properties
    {
        _MainTex ("Spark Shape", 2D) = "white" {}
        [HDR] _GlowColor ("Yellow Glow", Color) = (16,8,0,1)
        _CoreWidth ("Black Core Width", Range(0.1,0.95)) = 0.65
        _CoreLength ("Black Core Length", Range(0.1,1)) = 0.92
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Transparent" "Queue"="Transparent" }
        Pass
        {
            Tags { "LightMode"="SRPDefaultUnlit" }
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            ZTest LEqual
            Cull Off
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            CBUFFER_START(UnityPerMaterial)
                float4 _GlowColor;
                float _CoreWidth;
                float _CoreLength;
            CBUFFER_END
            struct Attributes { float4 positionOS:POSITION; float2 uv:TEXCOORD0; half4 color:COLOR; };
            struct Varyings { float4 positionCS:SV_POSITION; float2 uv:TEXCOORD0; half alpha:COLOR; };
            Varyings Vert(Attributes input)
            {
                Varyings output;
                output.positionCS=TransformObjectToHClip(input.positionOS.xyz);
                output.uv=input.uv;
                output.alpha=input.color.a;
                return output;
            }
            half4 Frag(Varyings input):SV_Target
            {
                // Both layers use the same particle, UVs and transform.
                half outer=SAMPLE_TEXTURE2D(_MainTex,sampler_MainTex,input.uv).a;
                float2 coreUV=(input.uv-0.5)/float2(_CoreLength,_CoreWidth)+0.5;
                half core=SAMPLE_TEXTURE2D(_MainTex,sampler_MainTex,saturate(coreUV)).a;
                core=smoothstep(0.25,0.8,core);
                half alpha=smoothstep(0.04,0.55,outer)*input.alpha;
                // Alpha blending makes the black center cover the background.
                return half4(_GlowColor.rgb*(1-core),alpha);
            }
            ENDHLSL
        }
    }
}
