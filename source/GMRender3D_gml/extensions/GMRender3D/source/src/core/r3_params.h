// Written by tools/make_spec.py: the numbers of the GML enums
#pragma once
namespace r3::P
{
namespace Error
{
enum : int { Ok_ = 0, NotReady_ = -1, InvalidHandle_ = -2, WrongKind_ = -3, InvalidArgument_ = -4, NotFound_ = -5, InvalidData_ = -6, NotSupported_ = -7, BufferTooSmall_ = -8, OutOfMemory_ = -9, Graphics_ = -10 };
}
namespace Path
{
enum : int { Filament_ = 0, Light_ = 1, Best_ = 2 };
}
namespace Kind
{
enum : int { None_ = 0, Scene_ = 1, View_ = 2, Model_ = 3, Node_ = 4, Material_ = 5, Mesh_ = 6, Texture_ = 7 };
}
namespace Sky
{
enum : int { Strength_ = 0, Rotation_ = 1, Visible_ = 2, Blur_ = 3 };
}
namespace Node
{
enum : int { X_ = 0, Y_ = 1, Z_ = 2, RotationX_ = 3, RotationY_ = 4, RotationZ_ = 5, ScaleX_ = 6, ScaleY_ = 7, ScaleZ_ = 8, WorldX_ = 9, WorldY_ = 10, WorldZ_ = 11, Visible_ = 12, CastShadow_ = 13, ReceiveShadow_ = 14, Pickable_ = 15, Mask_ = 16, User_ = 17 };
}
namespace Space
{
enum : int { Parent_ = 0, Model_ = 1, World_ = 2 };
}
namespace Layout
{
enum : int { Matrix_ = 0, Matrix3x4_ = 1, Position_ = 2, PositionQuaternion_ = 3, PositionRotationScale_ = 4, PositionQuaternionScale_ = 5 };
}
namespace Light
{
enum : int { Sun_ = 0, Point_ = 1, Spot_ = 2 };
}
namespace LightParam
{
enum : int { Strength_ = 0, Range_ = 1, Radius_ = 2, Angle_ = 3, Blend_ = 4, CastShadow_ = 5, ShadowSize_ = 6, ShadowBias_ = 7, ShadowDistance_ = 8, ShadowSteps_ = 9 };
}
namespace Material
{
enum : int { Lit_ = 0, Unlit_ = 1, Glass_ = 2, Toon_ = 3, Water_ = 4 };
}
namespace MaterialParam
{
enum : int { Metal_ = 0, Roughness_ = 1, Specular_ = 2, Alpha_ = 3, AlphaCutoff_ = 4, AlphaMode_ = 5, DoubleSided_ = 6, NormalStrength_ = 7, Occlusion_ = 8, GlowStrength_ = 9, ClearCoat_ = 10, ClearCoatRoughness_ = 11, Transmission_ = 12, Ior_ = 13, Thickness_ = 14, TileX_ = 15, TileY_ = 16, OffsetX_ = 17, OffsetY_ = 18, ScrollX_ = 19, ScrollY_ = 20, ToonSteps_ = 21, OutlineWidth_ = 22, WaveHeight_ = 23, WaveLength_ = 24, WaveSpeed_ = 25, DepthWrite_ = 26, VertexColor_ = 27 };
}
namespace MaterialColor
{
enum : int { Base_ = 0, Glow_ = 1, Outline_ = 2, Deep_ = 3 };
}
namespace Picture
{
enum : int { Base_ = 0, Normal_ = 1, MetalRoughness_ = 2, Occlusion_ = 3, Glow_ = 4 };
}
namespace Anim
{
enum : int { Time_ = 0, Speed_ = 1, Loop_ = 2, Clip_ = 3, Seconds_ = 4, Playing_ = 5 };
}
namespace Quality
{
enum : int { Low_ = 0, Medium_ = 1, High_ = 2, Ultra_ = 3 };
}
namespace View
{
enum : int { Exposure_ = 0, ToneCurve_ = 1, Contrast_ = 2, Saturation_ = 3, Temperature_ = 4, Scale_ = 5, SmoothEdges_ = 6, Samples_ = 7, Temporal_ = 8, Shadows_ = 9, ShadowKind_ = 10, ShadowSoftness_ = 11, Bloom_ = 12, BloomSize_ = 13, Occlusion_ = 14, OcclusionRadius_ = 15, OcclusionQuality_ = 16, Reflections_ = 17, Refraction_ = 18, FogDensity_ = 19, FogStart_ = 20, FogHeight_ = 21, FogFalloff_ = 22, FogSun_ = 23, FocusDistance_ = 24, FocusBlur_ = 25, Vignette_ = 26, Grain_ = 27, Blur_ = 28, Outline_ = 29, Delay_ = 30, Mask_ = 31 };
}
namespace ViewColor
{
enum : int { Background_ = 0, Fog_ = 1, Vignette_ = 2, Outline_ = 3 };
}
namespace Tone
{
enum : int { Neutral_ = 0, Aces_ = 1, Filmic_ = 2, Agx_ = 3, Linear_ = 4 };
}
namespace Shadow
{
enum : int { Hard_ = 0, Soft_ = 1, Real_ = 2 };
}
namespace Vertex
{
enum : int { Position_ = 1, Normal_ = 2, Color_ = 4, Texcoord_ = 8, Tangent_ = 16, Texcoord2_ = 32 };
}
namespace Index
{
enum : int { None_ = 0, U16_ = 1, U32_ = 2 };
}
namespace Stat
{
enum : int { Nodes_ = 0, Drawn_ = 1, DrawCalls_ = 2, Triangles_ = 3, UpdateMs_ = 4, RenderMs_ = 5, GraphicsMs_ = 6, WaitMs_ = 7, DelayFrames_ = 8 };
}
}  // namespace r3::P
