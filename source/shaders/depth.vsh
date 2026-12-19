//#include vertex.glsl
uniform vec4 u_z;        // how far a point is: dot(xyz, point) + w
varying vec3 v_uvz;
void main()
{
    place();
    vec3 p = point(in_Position);
    gl_Position = to_clip(p) * vec4(1.0, u_flip, 1.0, 1.0);
    // every attribute has to be used, or GameMaker numbers them differently than in the vertex buffer
    v_uvz = vec3(in_TextureCoord, dot(u_z.xyz, p) + u_z.w + (in_Normal.x + in_Colour.r + in_TextureCoord1.x + in_TextureCoord2.x) * 1e-20);
}
