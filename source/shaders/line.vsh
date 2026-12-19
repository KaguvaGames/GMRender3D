//#include vertex.glsl
uniform vec4 u_grow;     // metres; or, with y 1, parts of the distance
uniform vec4 u_eye;
varying float v_far;
void main()
{
    place();
    // not the normal but the mean one of all corners here, or the line would tear at sharp edges: 3 bytes in one number, along the
    // tangent, the third side and the normal
    float k = in_TextureCoord2.w + 0.5, a = floor(k / 65536.0), b = floor((k - a * 65536.0) / 256.0);
    vec3 even = vec3(a, b, floor(k - a * 65536.0 - b * 256.0)) / 127.0 - 1.0, side = cross(in_Normal, in_TextureCoord1.xyz);
    vec3 p = point(in_Position), n = normalize(normal_way(in_TextureCoord1.xyz * even.x + side * even.y + in_Normal * even.z) + (in_Colour.r + in_TextureCoord.x) * 1e-20);
    p += n * u_grow.x * (u_grow.y > 0.5 ? distance(p, u_eye.xyz) : 1.0);
    gl_Position = to_clip(p) * vec4(1.0, u_flip, 1.0, 1.0);
    v_far = distance(p, u_eye.xyz);
}
