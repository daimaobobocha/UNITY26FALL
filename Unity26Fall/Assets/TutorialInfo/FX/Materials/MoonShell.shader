Shader "FX/BlackHole/TexturedMoonShell"
{
 Properties {
  _MainTex ("White Crescent PNG", 2D) = "black" {}
  [HDR] _Color ("Moon Color", Color) = (4,4,4,1)
 }
 SubShader {
  Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Transparent" "Queue"="Transparent" }
  Pass {
   Name "TexturedMoonParticle"
   Tags { "LightMode"="SRPDefaultUnlit" }
   Blend SrcAlpha One
   Cull Back
   ZWrite Off
   ZTest LEqual
   HLSLPROGRAM
   #pragma vertex Vert
   #pragma fragment Frag
   #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
   TEXTURE2D(_MainTex);
   SAMPLER(sampler_MainTex);
   CBUFFER_START(UnityPerMaterial)
    half4 _Color;
   CBUFFER_END
   // UV.xy + UV2.x store the unrotated sphere direction. Unlike mesh positions
   // and normals, these coordinates survive particle batching and rotation.
   struct Attributes { float4 positionOS:POSITION; float4 uv:TEXCOORD0; half4 color:COLOR; };
   struct Varyings { float4 positionCS:SV_POSITION; float3 sphereDirection:TEXCOORD0; half4 color:COLOR; };
   Varyings Vert(Attributes input) {
    Varyings output;
    output.positionCS=TransformObjectToHClip(input.positionOS.xyz);
    output.sphereDirection=input.uv.xyz;
    output.color=input.color;
    return output;
   }
   half4 Frag(Varyings input):SV_Target {
    float3 n=normalize(input.sphereDirection);
    // Stereographic projection maps each exact circle to a circle on the sphere.
    // Particle size is controlled by the native Start Size parameter.
    float2 uv=n.xy/max(1.0+n.z,0.0001)*0.5+0.5;
    float2 inside=step(0.0,uv)*step(uv,1.0);
    half mask=SAMPLE_TEXTURE2D(_MainTex,sampler_MainTex,uv).a*inside.x*inside.y*step(-0.95,n.z);
    return half4(_Color.rgb*input.color.rgb,mask*_Color.a*input.color.a);
   }
   ENDHLSL
  }
 }
}
