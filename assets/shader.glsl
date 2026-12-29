varying vec3 fromCamera;

#ifdef VERTEX
uniform mat4 projection;
uniform mat4 view;
uniform mat4 model;
uniform vec3 cameraPosition;

vec4 position(mat4 transform_projection, vec4 vertex_position)
{
    vec4 worldPosition = model * vertex_position;
    fromCamera = worldPosition.xyz - cameraPosition;
    return projection * view * worldPosition;
}
#endif

#ifdef PIXEL
uniform ArrayImage MainTex;

uniform vec3 fogColor;
uniform float fogStart;
uniform float fogEnd;

void effect()
{
    vec4 texturecolor = Texel(MainTex, VaryingTexCoord.xyz);
    vec4 color = texturecolor * VaryingColor;

    float fog = smoothstep(fogStart, fogEnd, length(fromCamera.xz));

    love_PixelColor = vec4(mix(color.rgb, fogColor, fog), color.a);
}
#endif
