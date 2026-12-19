//#vertex quad.vsh
#ifdef _YY_GLSLES_
precision highp float;
#endif
varying vec2 v_uv;
void main() { gl_FragColor = texture2D(gm_BaseTexture, v_uv); }
