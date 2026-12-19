#define SKIN
//#vertex line.vsh
//#variants SKIN
#ifdef _YY_GLSLES_
precision highp float;
#endif
varying float v_far;
uniform vec4 u_colour;
void main() { gl_FragColor = vec4(u_colour.rgb, 1.0); }
