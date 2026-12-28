#ifdef VERTEX
uniform mat4 projection;
uniform mat4 view;
uniform mat4 model;

vec4 position(mat4 transform_projection, vec4 vertex_position)
{
    mat4 mvp = projection * view * model;
    return mvp * vertex_position;
}
#endif

#ifdef PIXEL
uniform ArrayImage MainTex;

void effect()
{
    vec4 texturecolor = Texel(MainTex, VaryingTexCoord.xyz);
    love_PixelColor = texturecolor * VaryingColor;
}
#endif
