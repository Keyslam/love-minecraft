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
vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords)
{
    vec4 texturecolor = Texel(tex, texture_coords);
    return texturecolor * color;
}
#endif
