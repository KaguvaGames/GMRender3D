// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum Render3DError
{
    Ok = 0,
    NotReady = -1,
    InvalidHandle = -2,
    WrongKind = -3,
    InvalidArgument = -4,
    NotFound = -5,
    InvalidData = -6,
    NotSupported = -7,
    BufferTooSmall = -8,
    OutOfMemory = -9,
    Graphics = -10
}

enum Render3DPath
{
    Filament = 0,
    Light = 1,
    Best = 2
}

enum Render3DKind
{
    None = 0,
    Scene = 1,
    View = 2,
    Model = 3,
    Node = 4,
    Material = 5,
    Mesh = 6,
    Texture = 7
}

enum Render3DSky
{
    Strength = 0,
    Rotation = 1,
    Visible = 2,
    Blur = 3
}

enum Render3DNode
{
    X = 0,
    Y = 1,
    Z = 2,
    RotationX = 3,
    RotationY = 4,
    RotationZ = 5,
    ScaleX = 6,
    ScaleY = 7,
    ScaleZ = 8,
    WorldX = 9,
    WorldY = 10,
    WorldZ = 11,
    Visible = 12,
    CastShadow = 13,
    ReceiveShadow = 14,
    Pickable = 15,
    Mask = 16,
    User = 17
}

enum Render3DSpace
{
    Parent = 0,
    Model = 1,
    World = 2
}

enum Render3DLayout
{
    Matrix = 0,
    Matrix3x4 = 1,
    Position = 2,
    PositionQuaternion = 3,
    PositionRotationScale = 4,
    PositionQuaternionScale = 5
}

enum Render3DLight
{
    Sun = 0,
    Point = 1,
    Spot = 2
}

enum Render3DLightParam
{
    Strength = 0,
    Range = 1,
    Radius = 2,
    Angle = 3,
    Blend = 4,
    CastShadow = 5,
    ShadowSize = 6,
    ShadowBias = 7,
    ShadowDistance = 8,
    ShadowSteps = 9
}

enum Render3DMaterial
{
    Lit = 0,
    Unlit = 1,
    Glass = 2,
    Toon = 3,
    Water = 4
}

enum Render3DMaterialParam
{
    Metal = 0,
    Roughness = 1,
    Specular = 2,
    Alpha = 3,
    AlphaCutoff = 4,
    AlphaMode = 5,
    DoubleSided = 6,
    NormalStrength = 7,
    Occlusion = 8,
    GlowStrength = 9,
    ClearCoat = 10,
    ClearCoatRoughness = 11,
    Transmission = 12,
    Ior = 13,
    Thickness = 14,
    TileX = 15,
    TileY = 16,
    OffsetX = 17,
    OffsetY = 18,
    ScrollX = 19,
    ScrollY = 20,
    ToonSteps = 21,
    OutlineWidth = 22,
    WaveHeight = 23,
    WaveLength = 24,
    WaveSpeed = 25,
    DepthWrite = 26,
    VertexColor = 27
}

enum Render3DMaterialColor
{
    Base = 0,
    Glow = 1,
    Outline = 2,
    Deep = 3
}

enum Render3DPicture
{
    Base = 0,
    Normal = 1,
    MetalRoughness = 2,
    Occlusion = 3,
    Glow = 4
}

enum Render3DAnim
{
    Time = 0,
    Speed = 1,
    Loop = 2,
    Clip = 3,
    Seconds = 4,
    Playing = 5
}

enum Render3DQuality
{
    Low = 0,
    Medium = 1,
    High = 2,
    Ultra = 3
}

enum Render3DView
{
    Exposure = 0,
    ToneCurve = 1,
    Contrast = 2,
    Saturation = 3,
    Temperature = 4,
    Scale = 5,
    SmoothEdges = 6,
    Samples = 7,
    Temporal = 8,
    Shadows = 9,
    ShadowKind = 10,
    ShadowSoftness = 11,
    Bloom = 12,
    BloomSize = 13,
    Occlusion = 14,
    OcclusionRadius = 15,
    OcclusionQuality = 16,
    Reflections = 17,
    Refraction = 18,
    FogDensity = 19,
    FogStart = 20,
    FogHeight = 21,
    FogFalloff = 22,
    FogSun = 23,
    FocusDistance = 24,
    FocusBlur = 25,
    Vignette = 26,
    Grain = 27,
    Blur = 28,
    Outline = 29,
    Delay = 30,
    Mask = 31
}

enum Render3DViewColor
{
    Background = 0,
    Fog = 1,
    Vignette = 2,
    Outline = 3
}

enum Render3DTone
{
    Neutral = 0,
    Aces = 1,
    Filmic = 2,
    Agx = 3,
    Linear = 4
}

enum Render3DShadow
{
    Hard = 0,
    Soft = 1,
    Real = 2
}

enum Render3DVertex
{
    Position = 1,
    Normal = 2,
    Color = 4,
    Texcoord = 8,
    Tangent = 16,
    Texcoord2 = 32
}

enum Render3DIndex
{
    None = 0,
    U16 = 1,
    U32 = 2
}

enum Render3DStat
{
    Nodes = 0,
    Drawn = 1,
    DrawCalls = 2,
    Triangles = 3,
    UpdateMs = 4,
    RenderMs = 5,
    GraphicsMs = 6,
    WaitMs = 7,
    DelayFrames = 8
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.Render3DVector}
 */
function Render3DVector() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 152004817;

    self.x = undefined;
    self.y = undefined;
    self.z = undefined;

}

/**
 * @returns {Struct.Render3DPoint}
 */
function Render3DPoint() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2241653100;

    self.x = undefined;
    self.y = undefined;
    self.depth = undefined;
    self.visible = undefined;

}

/**
 * @returns {Struct.Render3DRay}
 */
function Render3DRay() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2280602278;

    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.dx = undefined;
    self.dy = undefined;
    self.dz = undefined;

}

/**
 * @returns {Struct.Render3DHit}
 */
function Render3DHit() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3502890523;

    self.node = undefined;
    self.root = undefined;
    self.distance = undefined;
    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.nx = undefined;
    self.ny = undefined;
    self.nz = undefined;
    self.u = undefined;
    self.v = undefined;
    self.part = undefined;
    self.triangle = undefined;

}

/**
 * @returns {Struct.Render3DBounds}
 */
function Render3DBounds() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3698491115;

    self.x1 = undefined;
    self.y1 = undefined;
    self.z1 = undefined;
    self.x2 = undefined;
    self.y2 = undefined;
    self.z2 = undefined;

}

/**
 * @returns {Struct.Render3DModelInfo}
 */
function Render3DModelInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3695066387;

    self.nodes = undefined;
    self.meshes = undefined;
    self.materials = undefined;
    self.textures = undefined;
    self.clips = undefined;
    self.bones = undefined;
    self.morphs = undefined;
    self.lights = undefined;
    self.cameras = undefined;
    self.vertices = undefined;
    self.triangles = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __Render3DVector_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.Render3DVector} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __Render3DVector_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

    }
}

/**
 * @func __Render3DVector_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.Render3DVector}
 * @ignore
 */
function __Render3DVector_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new Render3DVector();
    with (_inst)
    {
        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __Render3DPoint_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.Render3DPoint} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __Render3DPoint_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: depth, type: Float64
        if (!is_numeric(self.depth)) show_error($"{_where} :: self.depth expected number", true);
        buffer_write(_buffer, buffer_f64, self.depth);

        // field: visible, type: Bool
        if (!is_bool(self.visible)) show_error($"{_where} :: self.visible expected bool", true);
        buffer_write(_buffer, buffer_bool, self.visible);

    }
}

/**
 * @func __Render3DPoint_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.Render3DPoint}
 * @ignore
 */
function __Render3DPoint_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new Render3DPoint();
    with (_inst)
    {
        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: depth, type: Float64
        self.depth = buffer_read(_buffer, buffer_f64);

        // field: visible, type: Bool
        self.visible = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __Render3DRay_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.Render3DRay} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __Render3DRay_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: dx, type: Float64
        if (!is_numeric(self.dx)) show_error($"{_where} :: self.dx expected number", true);
        buffer_write(_buffer, buffer_f64, self.dx);

        // field: dy, type: Float64
        if (!is_numeric(self.dy)) show_error($"{_where} :: self.dy expected number", true);
        buffer_write(_buffer, buffer_f64, self.dy);

        // field: dz, type: Float64
        if (!is_numeric(self.dz)) show_error($"{_where} :: self.dz expected number", true);
        buffer_write(_buffer, buffer_f64, self.dz);

    }
}

/**
 * @func __Render3DRay_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.Render3DRay}
 * @ignore
 */
function __Render3DRay_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new Render3DRay();
    with (_inst)
    {
        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: dx, type: Float64
        self.dx = buffer_read(_buffer, buffer_f64);

        // field: dy, type: Float64
        self.dy = buffer_read(_buffer, buffer_f64);

        // field: dz, type: Float64
        self.dz = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __Render3DHit_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.Render3DHit} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __Render3DHit_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: node, type: Float64
        if (!is_numeric(self.node)) show_error($"{_where} :: self.node expected number", true);
        buffer_write(_buffer, buffer_f64, self.node);

        // field: root, type: Float64
        if (!is_numeric(self.root)) show_error($"{_where} :: self.root expected number", true);
        buffer_write(_buffer, buffer_f64, self.root);

        // field: distance, type: Float64
        if (!is_numeric(self.distance)) show_error($"{_where} :: self.distance expected number", true);
        buffer_write(_buffer, buffer_f64, self.distance);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: nx, type: Float64
        if (!is_numeric(self.nx)) show_error($"{_where} :: self.nx expected number", true);
        buffer_write(_buffer, buffer_f64, self.nx);

        // field: ny, type: Float64
        if (!is_numeric(self.ny)) show_error($"{_where} :: self.ny expected number", true);
        buffer_write(_buffer, buffer_f64, self.ny);

        // field: nz, type: Float64
        if (!is_numeric(self.nz)) show_error($"{_where} :: self.nz expected number", true);
        buffer_write(_buffer, buffer_f64, self.nz);

        // field: u, type: Float64
        if (!is_numeric(self.u)) show_error($"{_where} :: self.u expected number", true);
        buffer_write(_buffer, buffer_f64, self.u);

        // field: v, type: Float64
        if (!is_numeric(self.v)) show_error($"{_where} :: self.v expected number", true);
        buffer_write(_buffer, buffer_f64, self.v);

        // field: part, type: Int32
        if (!is_numeric(self.part)) show_error($"{_where} :: self.part expected number", true);
        buffer_write(_buffer, buffer_s32, self.part);

        // field: triangle, type: Int32
        if (!is_numeric(self.triangle)) show_error($"{_where} :: self.triangle expected number", true);
        buffer_write(_buffer, buffer_s32, self.triangle);

    }
}

/**
 * @func __Render3DHit_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.Render3DHit}
 * @ignore
 */
function __Render3DHit_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new Render3DHit();
    with (_inst)
    {
        // field: node, type: Float64
        self.node = buffer_read(_buffer, buffer_f64);

        // field: root, type: Float64
        self.root = buffer_read(_buffer, buffer_f64);

        // field: distance, type: Float64
        self.distance = buffer_read(_buffer, buffer_f64);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: nx, type: Float64
        self.nx = buffer_read(_buffer, buffer_f64);

        // field: ny, type: Float64
        self.ny = buffer_read(_buffer, buffer_f64);

        // field: nz, type: Float64
        self.nz = buffer_read(_buffer, buffer_f64);

        // field: u, type: Float64
        self.u = buffer_read(_buffer, buffer_f64);

        // field: v, type: Float64
        self.v = buffer_read(_buffer, buffer_f64);

        // field: part, type: Int32
        self.part = buffer_read(_buffer, buffer_s32);

        // field: triangle, type: Int32
        self.triangle = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __Render3DBounds_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.Render3DBounds} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __Render3DBounds_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x1, type: Float64
        if (!is_numeric(self.x1)) show_error($"{_where} :: self.x1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.x1);

        // field: y1, type: Float64
        if (!is_numeric(self.y1)) show_error($"{_where} :: self.y1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.y1);

        // field: z1, type: Float64
        if (!is_numeric(self.z1)) show_error($"{_where} :: self.z1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.z1);

        // field: x2, type: Float64
        if (!is_numeric(self.x2)) show_error($"{_where} :: self.x2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.x2);

        // field: y2, type: Float64
        if (!is_numeric(self.y2)) show_error($"{_where} :: self.y2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.y2);

        // field: z2, type: Float64
        if (!is_numeric(self.z2)) show_error($"{_where} :: self.z2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.z2);

    }
}

/**
 * @func __Render3DBounds_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.Render3DBounds}
 * @ignore
 */
function __Render3DBounds_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new Render3DBounds();
    with (_inst)
    {
        // field: x1, type: Float64
        self.x1 = buffer_read(_buffer, buffer_f64);

        // field: y1, type: Float64
        self.y1 = buffer_read(_buffer, buffer_f64);

        // field: z1, type: Float64
        self.z1 = buffer_read(_buffer, buffer_f64);

        // field: x2, type: Float64
        self.x2 = buffer_read(_buffer, buffer_f64);

        // field: y2, type: Float64
        self.y2 = buffer_read(_buffer, buffer_f64);

        // field: z2, type: Float64
        self.z2 = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __Render3DModelInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.Render3DModelInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __Render3DModelInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: nodes, type: Int32
        if (!is_numeric(self.nodes)) show_error($"{_where} :: self.nodes expected number", true);
        buffer_write(_buffer, buffer_s32, self.nodes);

        // field: meshes, type: Int32
        if (!is_numeric(self.meshes)) show_error($"{_where} :: self.meshes expected number", true);
        buffer_write(_buffer, buffer_s32, self.meshes);

        // field: materials, type: Int32
        if (!is_numeric(self.materials)) show_error($"{_where} :: self.materials expected number", true);
        buffer_write(_buffer, buffer_s32, self.materials);

        // field: textures, type: Int32
        if (!is_numeric(self.textures)) show_error($"{_where} :: self.textures expected number", true);
        buffer_write(_buffer, buffer_s32, self.textures);

        // field: clips, type: Int32
        if (!is_numeric(self.clips)) show_error($"{_where} :: self.clips expected number", true);
        buffer_write(_buffer, buffer_s32, self.clips);

        // field: bones, type: Int32
        if (!is_numeric(self.bones)) show_error($"{_where} :: self.bones expected number", true);
        buffer_write(_buffer, buffer_s32, self.bones);

        // field: morphs, type: Int32
        if (!is_numeric(self.morphs)) show_error($"{_where} :: self.morphs expected number", true);
        buffer_write(_buffer, buffer_s32, self.morphs);

        // field: lights, type: Int32
        if (!is_numeric(self.lights)) show_error($"{_where} :: self.lights expected number", true);
        buffer_write(_buffer, buffer_s32, self.lights);

        // field: cameras, type: Int32
        if (!is_numeric(self.cameras)) show_error($"{_where} :: self.cameras expected number", true);
        buffer_write(_buffer, buffer_s32, self.cameras);

        // field: vertices, type: Int32
        if (!is_numeric(self.vertices)) show_error($"{_where} :: self.vertices expected number", true);
        buffer_write(_buffer, buffer_s32, self.vertices);

        // field: triangles, type: Int32
        if (!is_numeric(self.triangles)) show_error($"{_where} :: self.triangles expected number", true);
        buffer_write(_buffer, buffer_s32, self.triangles);

    }
}

/**
 * @func __Render3DModelInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.Render3DModelInfo}
 * @ignore
 */
function __Render3DModelInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new Render3DModelInfo();
    with (_inst)
    {
        // field: nodes, type: Int32
        self.nodes = buffer_read(_buffer, buffer_s32);

        // field: meshes, type: Int32
        self.meshes = buffer_read(_buffer, buffer_s32);

        // field: materials, type: Int32
        self.materials = buffer_read(_buffer, buffer_s32);

        // field: textures, type: Int32
        self.textures = buffer_read(_buffer, buffer_s32);

        // field: clips, type: Int32
        self.clips = buffer_read(_buffer, buffer_s32);

        // field: bones, type: Int32
        self.bones = buffer_read(_buffer, buffer_s32);

        // field: morphs, type: Int32
        self.morphs = buffer_read(_buffer, buffer_s32);

        // field: lights, type: Int32
        self.lights = buffer_read(_buffer, buffer_s32);

        // field: cameras, type: Int32
        self.cameras = buffer_read(_buffer, buffer_s32);

        // field: vertices, type: Int32
        self.vertices = buffer_read(_buffer, buffer_s32);

        // field: triangles, type: Int32
        self.triangles = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

/**
 * @param {Real} _device
 * @param {Real} _context
 * @returns {Real}
 */
function __render3d_set_graphics(_device, _context)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _device, type: Int64
    if (!is_numeric(_device)) show_error($"{_GMFUNCTION_} :: _device expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _device);

    // param: _context, type: Int64
    if (!is_numeric(_context)) show_error($"{_GMFUNCTION_} :: _context expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _context);

    var __return_value__ = ____render3d_set_graphics(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __render3d_set_files (no wrapper is required)


// Skipping function __render3d_init (no wrapper is required)


// Skipping function __render3d_supports (no wrapper is required)


// Skipping function render3d_shutdown (no wrapper is required)


// Skipping function render3d_is_ready (no wrapper is required)


// Skipping function render3d_get_path (no wrapper is required)


// Skipping function render3d_get_version (no wrapper is required)


// Skipping function render3d_get_card (no wrapper is required)


// Skipping function render3d_last_error (no wrapper is required)


// Skipping function render3d_last_error_code (no wrapper is required)


// Skipping function render3d_is_valid (no wrapper is required)


// Skipping function render3d_handle_kind (no wrapper is required)


// Skipping function render3d_update (no wrapper is required)


// Skipping function render3d_get_stat (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function render3d_prepare(_callback)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRender3D_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = __render3d_prepare(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function render3d_scene_create (no wrapper is required)


// Skipping function render3d_scene_destroy (no wrapper is required)


// Skipping function render3d_scene_set (no wrapper is required)


// Skipping function render3d_scene_get (no wrapper is required)


// Skipping function render3d_scene_set_sky_colors (no wrapper is required)


// Skipping function render3d_scene_load_sky (no wrapper is required)


/**
 * @param {Real} _scene
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function render3d_scene_load_sky_buffer(_scene, _buffer, _offset, _size)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _scene, type: Float64
    if (!is_numeric(_scene)) show_error($"{_GMFUNCTION_} :: _scene expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _scene);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __render3d_scene_load_sky_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _scene
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _dx
 * @param {Real} _dy
 * @param {Real} _dz
 * @param {Real} _distance
 * @param {Real} _mask
 * @returns {Struct.Render3DHit}
 */
function render3d_scene_raycast(_scene, _x, _y, _z, _dx, _dy, _dz, _distance, _mask)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _scene, type: Float64
    if (!is_numeric(_scene)) show_error($"{_GMFUNCTION_} :: _scene expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _scene);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _dx, type: Float64
    if (!is_numeric(_dx)) show_error($"{_GMFUNCTION_} :: _dx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dx);

    // param: _dy, type: Float64
    if (!is_numeric(_dy)) show_error($"{_GMFUNCTION_} :: _dy expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dy);

    // param: _dz, type: Float64
    if (!is_numeric(_dz)) show_error($"{_GMFUNCTION_} :: _dz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dz);

    // param: _distance, type: Float64
    if (!is_numeric(_distance)) show_error($"{_GMFUNCTION_} :: _distance expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _distance);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __render3d_scene_raycast(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __Render3DHit_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function render3d_model_load (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function render3d_model_load_buffer(_buffer, _offset, _size)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __render3d_model_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _path
 * @param {Function} _callback
 * @returns {Real}
 */
function render3d_model_load_async(_path, _callback)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRender3D_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __render3d_model_load_async(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function render3d_model_destroy (no wrapper is required)


/**
 * @param {Real} _model
 * @returns {Struct.Render3DModelInfo}
 */
function render3d_model_get_info(_model)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __render3d_model_get_info(_model, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __Render3DModelInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _model
 * @returns {Struct.Render3DBounds}
 */
function render3d_model_get_bounds(_model)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __render3d_model_get_bounds(_model, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __Render3DBounds_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function render3d_model_get_clip_name (no wrapper is required)


// Skipping function render3d_model_get_clip_seconds (no wrapper is required)


// Skipping function render3d_model_find_clip (no wrapper is required)


// Skipping function render3d_model_get_material (no wrapper is required)


// Skipping function render3d_model_find_material (no wrapper is required)


// Skipping function render3d_mesh_create_box (no wrapper is required)


// Skipping function render3d_mesh_create_sphere (no wrapper is required)


// Skipping function render3d_mesh_create_plane (no wrapper is required)


// Skipping function render3d_mesh_create_cylinder (no wrapper is required)


// Skipping function render3d_mesh_create_capsule (no wrapper is required)


// Skipping function render3d_mesh_create_torus (no wrapper is required)


/**
 * @param {Id.Buffer} _vertices
 * @param {Real} _offset
 * @param {Real} _count
 * @param {Real} _format
 * @param {Id.Buffer} _indices
 * @param {Real} _index_offset
 * @param {Real} _index_count
 * @param {Real} _index_type
 * @returns {Real}
 */
function render3d_mesh_create_buffer(_vertices, _offset, _count, _format, _indices, _index_offset, _index_count, _index_type)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _vertices, type: Buffer
    if (!buffer_exists(_vertices)) show_error($"{_GMFUNCTION_} :: _vertices expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_vertices), buffer_get_size(_vertices));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _format, type: Int32
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _format);

    // param: _indices, type: Buffer
    if (!buffer_exists(_indices)) show_error($"{_GMFUNCTION_} :: _indices expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_indices), buffer_get_size(_indices));

    // param: _index_offset, type: Int32
    if (!is_numeric(_index_offset)) show_error($"{_GMFUNCTION_} :: _index_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_offset);

    // param: _index_count, type: Int32
    if (!is_numeric(_index_count)) show_error($"{_GMFUNCTION_} :: _index_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_count);

    // param: _index_type, type: Int32
    if (!is_numeric(_index_type)) show_error($"{_GMFUNCTION_} :: _index_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_type);

    var __return_value__ = __render3d_mesh_create_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _mesh
 * @param {Id.Buffer} _vertices
 * @param {Real} _offset
 * @returns {Real}
 */
function render3d_mesh_update(_mesh, _vertices, _offset)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _mesh, type: Float64
    if (!is_numeric(_mesh)) show_error($"{_GMFUNCTION_} :: _mesh expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mesh);

    // param: _vertices, type: Buffer
    if (!buffer_exists(_vertices)) show_error($"{_GMFUNCTION_} :: _vertices expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_vertices), buffer_get_size(_vertices));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __render3d_mesh_update(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function render3d_mesh_destroy (no wrapper is required)


/**
 * @param {Real} _mesh
 * @returns {Struct.Render3DBounds}
 */
function render3d_mesh_get_bounds(_mesh)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __render3d_mesh_get_bounds(_mesh, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __Render3DBounds_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function render3d_node_create (no wrapper is required)


// Skipping function render3d_node_create_model (no wrapper is required)


// Skipping function render3d_node_create_mesh (no wrapper is required)


// Skipping function render3d_node_create_light (no wrapper is required)


/**
 * @param {Real} _scene
 * @param {Real} _source
 * @param {Real} _material
 * @param {Real} _count
 * @param {Id.Buffer} _handles
 * @param {Real} _offset
 * @returns {Real}
 */
function render3d_node_create_many(_scene, _source, _material, _count, _handles, _offset)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _scene, type: Float64
    if (!is_numeric(_scene)) show_error($"{_GMFUNCTION_} :: _scene expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _scene);

    // param: _source, type: Float64
    if (!is_numeric(_source)) show_error($"{_GMFUNCTION_} :: _source expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _source);

    // param: _material, type: Float64
    if (!is_numeric(_material)) show_error($"{_GMFUNCTION_} :: _material expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _material);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _handles, type: Buffer
    if (!buffer_exists(_handles)) show_error($"{_GMFUNCTION_} :: _handles expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_handles), buffer_get_size(_handles));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __render3d_node_create_many(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function render3d_node_destroy (no wrapper is required)


// Skipping function render3d_node_set_position (no wrapper is required)


// Skipping function render3d_node_set_rotation (no wrapper is required)


// Skipping function render3d_node_set_quaternion (no wrapper is required)


// Skipping function render3d_node_set_scale (no wrapper is required)


// Skipping function render3d_node_set_transform (no wrapper is required)


// Skipping function render3d_node_look_at (no wrapper is required)


// Skipping function render3d_node_set_extra_rotation (no wrapper is required)


// Skipping function render3d_node_set_motion (no wrapper is required)


// Skipping function render3d_node_set (no wrapper is required)


// Skipping function render3d_node_get (no wrapper is required)


/**
 * @param {Real} _node
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @returns {Struct.Render3DVector}
 */
function render3d_node_to_world(_node, _x, _y, _z)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _node, type: Float64
    if (!is_numeric(_node)) show_error($"{_GMFUNCTION_} :: _node expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _node);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __render3d_node_to_world(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __Render3DVector_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function render3d_node_set_parent (no wrapper is required)


// Skipping function render3d_node_get_parent (no wrapper is required)


// Skipping function render3d_node_get_scene (no wrapper is required)


// Skipping function render3d_node_count_children (no wrapper is required)


// Skipping function render3d_node_get_child (no wrapper is required)


// Skipping function render3d_node_find (no wrapper is required)


// Skipping function render3d_node_get_name (no wrapper is required)


// Skipping function render3d_node_set_name (no wrapper is required)


/**
 * @param {Real} _node
 * @returns {Struct.Render3DBounds}
 */
function render3d_node_get_bounds(_node)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __render3d_node_get_bounds(_node, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __Render3DBounds_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function render3d_node_set_material (no wrapper is required)


// Skipping function render3d_node_get_material (no wrapper is required)


// Skipping function render3d_node_set_morph (no wrapper is required)


// Skipping function render3d_node_find_morph (no wrapper is required)


/**
 * @param {Id.Buffer} _handles
 * @param {Real} _handles_offset
 * @param {Real} _count
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _stride
 * @param {Real} _layout
 * @param {Real} _space
 * @returns {Real}
 */
function render3d_nodes_set_transforms(_handles, _handles_offset, _count, _buffer, _offset, _stride, _layout, _space)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handles, type: Buffer
    if (!buffer_exists(_handles)) show_error($"{_GMFUNCTION_} :: _handles expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_handles), buffer_get_size(_handles));

    // param: _handles_offset, type: Int32
    if (!is_numeric(_handles_offset)) show_error($"{_GMFUNCTION_} :: _handles_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handles_offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _stride, type: Int32
    if (!is_numeric(_stride)) show_error($"{_GMFUNCTION_} :: _stride expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stride);

    // param: _layout, type: Int32
    if (!is_numeric(_layout)) show_error($"{_GMFUNCTION_} :: _layout expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _layout);

    // param: _space, type: Int32
    if (!is_numeric(_space)) show_error($"{_GMFUNCTION_} :: _space expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _space);

    var __return_value__ = __render3d_nodes_set_transforms(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _handles
 * @param {Real} _handles_offset
 * @param {Real} _count
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function render3d_nodes_set_motions(_handles, _handles_offset, _count, _buffer, _offset)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handles, type: Buffer
    if (!buffer_exists(_handles)) show_error($"{_GMFUNCTION_} :: _handles expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_handles), buffer_get_size(_handles));

    // param: _handles_offset, type: Int32
    if (!is_numeric(_handles_offset)) show_error($"{_GMFUNCTION_} :: _handles_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handles_offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __render3d_nodes_set_motions(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _handles
 * @param {Real} _handles_offset
 * @param {Real} _count
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _space
 * @returns {Real}
 */
function render3d_nodes_write_matrices(_handles, _handles_offset, _count, _buffer, _offset, _space)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handles, type: Buffer
    if (!buffer_exists(_handles)) show_error($"{_GMFUNCTION_} :: _handles expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_handles), buffer_get_size(_handles));

    // param: _handles_offset, type: Int32
    if (!is_numeric(_handles_offset)) show_error($"{_GMFUNCTION_} :: _handles_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handles_offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _space, type: Int32
    if (!is_numeric(_space)) show_error($"{_GMFUNCTION_} :: _space expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _space);

    var __return_value__ = __render3d_nodes_write_matrices(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function render3d_anim_play (no wrapper is required)


// Skipping function render3d_anim_stop (no wrapper is required)


// Skipping function render3d_anim_set (no wrapper is required)


// Skipping function render3d_anim_get (no wrapper is required)


/**
 * @param {Real} _node
 * @param {Function} _callback
 * @returns {Real}
 */
function render3d_anim_on_end(_node, _callback)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRender3D_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _node, type: Float64
    if (!is_numeric(_node)) show_error($"{_GMFUNCTION_} :: _node expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _node);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = __render3d_anim_on_end(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function render3d_light_set (no wrapper is required)


// Skipping function render3d_light_get (no wrapper is required)


// Skipping function render3d_light_set_color (no wrapper is required)


// Skipping function render3d_material_create (no wrapper is required)


// Skipping function render3d_material_clone (no wrapper is required)


// Skipping function render3d_material_destroy (no wrapper is required)


// Skipping function render3d_material_set (no wrapper is required)


// Skipping function render3d_material_get (no wrapper is required)


// Skipping function render3d_material_set_color (no wrapper is required)


// Skipping function render3d_material_set_texture (no wrapper is required)


// Skipping function render3d_texture_load (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function render3d_texture_load_buffer(_buffer, _offset, _size)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __render3d_texture_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _width
 * @param {Real} _height
 * @returns {Real}
 */
function render3d_texture_create(_buffer, _offset, _width, _height)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    var __return_value__ = __render3d_texture_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _texture
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function render3d_texture_update(_texture, _buffer, _offset)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _texture, type: Float64
    if (!is_numeric(_texture)) show_error($"{_GMFUNCTION_} :: _texture expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _texture);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __render3d_texture_update(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function render3d_texture_destroy (no wrapper is required)


// Skipping function render3d_texture_set_sampling (no wrapper is required)


// Skipping function render3d_view_create (no wrapper is required)


// Skipping function __render3d_view_destroy (no wrapper is required)


// Skipping function render3d_view_set_size (no wrapper is required)


// Skipping function render3d_view_get_width (no wrapper is required)


// Skipping function render3d_view_get_height (no wrapper is required)


// Skipping function render3d_view_get_scene (no wrapper is required)


// Skipping function render3d_view_set_scene (no wrapper is required)


// Skipping function render3d_view_set_camera (no wrapper is required)


// Skipping function render3d_view_set_up (no wrapper is required)


// Skipping function render3d_view_set_camera_node (no wrapper is required)


// Skipping function render3d_view_set_lens (no wrapper is required)


// Skipping function render3d_view_set_ortho (no wrapper is required)


// Skipping function render3d_view_set (no wrapper is required)


// Skipping function render3d_view_get (no wrapper is required)


// Skipping function render3d_view_set_color (no wrapper is required)


// Skipping function render3d_view_set_quality (no wrapper is required)


/**
 * @param {Real} _view
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @returns {Struct.Render3DPoint}
 */
function render3d_view_to_screen(_view, _x, _y, _z)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _view, type: Float64
    if (!is_numeric(_view)) show_error($"{_GMFUNCTION_} :: _view expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _view);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __render3d_view_to_screen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __Render3DPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _view
 * @param {Real} _x
 * @param {Real} _y
 * @returns {Struct.Render3DRay}
 */
function render3d_view_to_ray(_view, _x, _y)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _view, type: Float64
    if (!is_numeric(_view)) show_error($"{_GMFUNCTION_} :: _view expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _view);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __render3d_view_to_ray(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __Render3DRay_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _view
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _mask
 * @returns {Struct.Render3DHit}
 */
function render3d_view_pick(_view, _x, _y, _mask)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _view, type: Float64
    if (!is_numeric(_view)) show_error($"{_GMFUNCTION_} :: _view expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _view);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __render3d_view_pick(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __Render3DHit_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _view
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function render3d_view_write_matrices(_view, _buffer, _offset)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _view, type: Float64
    if (!is_numeric(_view)) show_error($"{_GMFUNCTION_} :: _view expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _view);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __render3d_view_write_matrices(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __render3d_view_render (no wrapper is required)


// Skipping function __render3d_view_blit (no wrapper is required)


/**
 * @param {Real} _view
 * @param {Id.Buffer} _buffer
 * @returns {Real}
 */
function __render3d_light_frame(_view, _buffer)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _view, type: Float64
    if (!is_numeric(_view)) show_error($"{_GMFUNCTION_} :: _view expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _view);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    var __return_value__ = ____render3d_light_frame(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _part
 * @param {Real} _copies
 * @param {Real} _node
 * @param {Id.Buffer} _buffer
 * @returns {Real}
 */
function __render3d_light_mesh(_part, _copies, _node, _buffer)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _part, type: Float64
    if (!is_numeric(_part)) show_error($"{_GMFUNCTION_} :: _part expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _part);

    // param: _copies, type: Int32
    if (!is_numeric(_copies)) show_error($"{_GMFUNCTION_} :: _copies expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _copies);

    // param: _node, type: Float64
    if (!is_numeric(_node)) show_error($"{_GMFUNCTION_} :: _node expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _node);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    var __return_value__ = ____render3d_light_mesh(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _material
 * @param {Id.Buffer} _buffer
 * @returns {Real}
 */
function __render3d_light_material(_material, _buffer)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _material, type: Float64
    if (!is_numeric(_material)) show_error($"{_GMFUNCTION_} :: _material expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _material);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    var __return_value__ = ____render3d_light_material(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _texture
 * @param {Id.Buffer} _buffer
 * @returns {Real}
 */
function __render3d_light_texture(_texture, _buffer)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _texture, type: Float64
    if (!is_numeric(_texture)) show_error($"{_GMFUNCTION_} :: _texture expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _texture);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    var __return_value__ = ____render3d_light_texture(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _scene
 * @param {Id.Buffer} _buffer
 * @returns {Real}
 */
function __render3d_light_sky(_scene, _buffer)
{
    var __available__ = __GMRender3D_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _scene, type: Float64
    if (!is_numeric(_scene)) show_error($"{_GMFUNCTION_} :: _scene expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _scene);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRender3D_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    var __return_value__ = ____render3d_light_sky(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMRender3D_get_decoders()
{
    static __decoders__ = [
        __Render3DVector_decode,
        __Render3DPoint_decode,
        __Render3DRay_decode,
        __Render3DHit_decode,
        __Render3DBounds_decode,
        __Render3DModelInfo_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMRender3D_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMRender3D_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMRender3D_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMRender3D_is_available()
{
    static __available__ = extension_exists("GMRender3D");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export Render3DError, Render3DPath, Render3DKind, Render3DSky, Render3DNode, Render3DSpace, Render3DLayout, Render3DLight, Render3DLightParam, Render3DMaterial, Render3DMaterialParam, Render3DMaterialColor, Render3DPicture, Render3DAnim, Render3DQuality, Render3DView, Render3DViewColor, Render3DTone, Render3DShadow, Render3DVertex, Render3DIndex, Render3DStat, Render3DVector, Render3DPoint, Render3DRay, Render3DHit, Render3DBounds, Render3DModelInfo, __render3d_set_graphics, render3d_prepare, render3d_scene_load_sky_buffer, render3d_scene_raycast, render3d_model_load_buffer, render3d_model_load_async, render3d_model_get_info, render3d_model_get_bounds, render3d_mesh_create_buffer, render3d_mesh_update, render3d_mesh_get_bounds, render3d_node_create_many, render3d_node_to_world, render3d_node_get_bounds, render3d_nodes_set_transforms, render3d_nodes_set_motions, render3d_nodes_write_matrices, render3d_anim_on_end, render3d_texture_load_buffer, render3d_texture_create, render3d_texture_update, render3d_view_to_screen, render3d_view_to_ray, render3d_view_pick, render3d_view_write_matrices, __render3d_light_frame, __render3d_light_mesh, __render3d_light_material, __render3d_light_texture, __render3d_light_sky
