//#vertex quad.vsh
#ifdef _YY_GLSLES_
precision highp float;
#endif
varying vec2 v_uv;
uniform vec4 u_colour;
void main() { gl_FragColor = u_colour + texture2D(gm_BaseTexture, v_uv) * 1e-20; }
