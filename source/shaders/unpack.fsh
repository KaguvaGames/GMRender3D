//#vertex quad.vsh
#ifdef _YY_GLSLES_
precision highp float;
#endif
varying vec2 v_uv;
void main() { vec4 c = texture2D(gm_BaseTexture, v_uv); gl_FragColor = vec4(c.rgb * c.a * c.a * 64.0, 1.0); }
