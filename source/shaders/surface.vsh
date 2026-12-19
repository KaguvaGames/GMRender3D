//#include vertex.glsl
uniform vec4 u_wave;   // Water: height, 2 pi / length, speed; time
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_tangent;
varying vec4 v_uv;
varying vec4 v_colour;
varying vec4 v_clip;
float wave(vec2 p, float k, vec2 d, float t) { return sin(dot(p, d) * k + t * sqrt(k)); }
void main()
{
    place();
    vec3 p = point(in_Position);
    if (u_wave.x > 0.0)
    {
        float k = u_wave.y, t = u_wave.w * u_wave.z;
        p.y += u_wave.x * (wave(p.xz, k, vec2(0.8, 0.6), t) * 0.5 + wave(p.xz, k * 1.7, vec2(-0.5, 0.87), t) * 0.25 + wave(p.xz, k * 2.9, vec2(0.2, -0.98), t) * 0.15);
    }
    v_clip = to_clip(p);
    gl_Position = v_clip * vec4(1.0, u_flip, 1.0, 1.0);
    v_world = p;
    v_normal = normal_way(in_Normal);
    v_tangent = vec4(way(in_TextureCoord1.xyz), in_TextureCoord1.w);
    v_uv = vec4(in_TextureCoord, in_TextureCoord2.xy);
    v_colour = in_Colour;
}
