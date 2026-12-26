--#METADATA#{"CREATABLE_INSTANCES":[],"SERVICES":[],"TYPE_NAMESPACE_FALLBACKS":{"Data":"__RiveDataViewModel"}}

-- =============================================================================
-- Rive Luau Type Definitions — release 1.3.1 / Web 2.61.0
-- Untagged runtime 68fb9d79c2644da77e2742a48f54b334f23ac641. Host capabilities vary.
-- For use with luau-lsp (https://github.com/JohnnyMorganz/luau-lsp)
-- Supported Rive source/reference API with documentation and availability limits.
-- =============================================================================

-- =============================================================================
-- CORE TYPES
-- =============================================================================

--- Luau's standard buffer library plus the numeric conversion helpers that
--- Web 2.61.0 installs on the same global table. The standard members
--- are repeated here because a definitions-file declaration replaces the
--- embedded table rather than merging with it.
declare buffer: {
    create: @checked (size: number) -> buffer,
    fromstring: @checked (str: string) -> buffer,
    tostring: @checked (b: buffer) -> string,
    len: @checked (b: buffer) -> number,
    copy: @checked (target: buffer, targetOffset: number, source: buffer, sourceOffset: number?, count: number?) -> (),
    fill: @checked (b: buffer, offset: number, value: number, count: number?) -> (),
    readi8: @checked (b: buffer, offset: number) -> number,
    readu8: @checked (b: buffer, offset: number) -> number,
    readi16: @checked (b: buffer, offset: number) -> number,
    readu16: @checked (b: buffer, offset: number) -> number,
    readi32: @checked (b: buffer, offset: number) -> number,
    readu32: @checked (b: buffer, offset: number) -> number,
    readf32: @checked (b: buffer, offset: number) -> number,
    readf64: @checked (b: buffer, offset: number) -> number,
    writei8: @checked (b: buffer, offset: number, value: number) -> (),
    writeu8: @checked (b: buffer, offset: number, value: number) -> (),
    writei16: @checked (b: buffer, offset: number, value: number) -> (),
    writeu16: @checked (b: buffer, offset: number, value: number) -> (),
    writei32: @checked (b: buffer, offset: number, value: number) -> (),
    writeu32: @checked (b: buffer, offset: number, value: number) -> (),
    writef32: @checked (b: buffer, offset: number, value: number) -> (),
    writef64: @checked (b: buffer, offset: number, value: number) -> (),
    readstring: @checked (b: buffer, offset: number, count: number) -> string,
    writestring: @checked (b: buffer, offset: number, value: string, count: number?) -> (),
    readbits: @checked (b: buffer, bitOffset: number, bitCount: number) -> number,
    writebits: @checked (b: buffer, bitOffset: number, bitCount: number, value: number) -> (),
    --- Read a signed 64-bit integer at `offset`. This Luau 0.736 value remains
    --- represented as a number in definition consumers without integer types.
    readinteger: @checked (b: buffer, offset: number) -> number,
    --- Write a signed 64-bit integer at `offset`. This Luau 0.736 value remains
    --- represented as a number in definition consumers without integer types.
    writeinteger: @checked (b: buffer, offset: number, value: number) -> (),

    --- Read a 16-bit IEEE 754 half-precision float at `offset`.
    readf16: @checked (b: buffer, offset: number) -> number,
    --- Write a 16-bit IEEE 754 half-precision float at `offset`.
    writef16: @checked (b: buffer, offset: number, value: number) -> (),
    --- Copy `count` fixed-size elements using independent source and
    --- destination strides.
    stridedcopy: @checked (
        dst: buffer,
        dstOffset: number,
        dstStride: number,
        src: buffer,
        srcOffset: number,
        srcStride: number,
        elementSize: number,
        count: number
    ) -> (),
    --- Convert numeric elements between `f16`, `f32`, `u8`, `u8norm`,
    --- `i8norm`, `u16`, `u16norm`, `i16norm`, and `u32`. Components default
    --- to one; omitted strides use packed element sizes.
    convert: @checked (
        dst: buffer,
        dstOffset: number,
        dstFormat: string,
        src: buffer,
        srcOffset: number,
        srcFormat: string,
        count: number,
        components: number?,
        dstStride: number?,
        srcStride: number?
    ) -> (),
}

--- **A 2D point or direction** — the most common type in Rive scripting.
---
--- A Vector holds an `x` and `y` value. Use it for positions, sizes, directions, and offsets.
--- Vectors are **immutable** — you can't change x or y. Every operation returns a NEW vector.
---
--- **Creating vectors:**
--- ```lua
--- local pos = Vector.xy(100, 200)   -- a point at x=100, y=200
--- local zero = Vector.origin()       -- (0, 0)
--- ```
---
--- **Math operators work on vectors:**
--- ```lua
--- local sum = posA + posB            -- add two vectors
--- local moved = pos + Vector.xy(10, 0) -- shift right by 10
--- local scaled = pos * 2             -- double both x and y
--- local flipped = -pos               -- negate both components
--- ```
declare extern type Vector with
    --- **The horizontal value.** Positive = right, negative = left.
    --- Read-only — use `Vector.xy()` to create a new vector with different values.
    x: number
    --- **The vertical value.** Positive = down, negative = up (screen coordinates).
    --- Read-only — use `Vector.xy()` to create a new vector with different values.
    y: number
    --- **The depth value.** Always `0` for vectors created with `Vector.xy()`;
    --- populated by 3D APIs that return a Vector (e.g. `Mat4:transformPoint`).
    --- Editor-validated: `Vector.xy(1, 2).z` returns `0`.
    z: number
    --- Access by index: `vec[1]` is x, `vec[2]` is y, `vec[3]` is z.
    [number]: number

    -- Arithmetic operators (Luau native vector type)
    function __add(self, other: Vector): Vector
    function __sub(self, other: Vector): Vector
    function __mul(self, scalar: number): Vector
    function __div(self, scalar: number): Vector
    function __unm(self): Vector
    --- Component-wise equality. Editor-validated:
    --- `Vector.xy(1, 2) == Vector.xy(1, 2)` is `true`.
    function __eq(self, other: Vector): boolean

    --- @deprecated Use `Vector.length(v)` instead.
    function length(self): number
    --- @deprecated Use `Vector.lengthSquared(v)` instead.
    function lengthSquared(self): number
    --- @deprecated Use `Vector.normalized(v)` instead.
    function normalized(self): Vector
    --- @deprecated Use `Vector.distance(a, b)` instead.
    function distance(self, other: Vector): number
    --- @deprecated Use `Vector.distanceSquared(a, b)` instead.
    function distanceSquared(self, other: Vector): number
    --- @deprecated Use `Vector.dot(a, b)` instead.
    function dot(self, other: Vector): number
    --- @deprecated Use `Vector.lerp(from, to, t)` instead.
    function lerp(self, other: Vector, t: number): Vector
    --- Write x, y, and z as three float32 values (12 bytes) into `output`.
    function writeToBuffer(self, output: buffer, byteOffset: number): ()
    --- Write x, y, z, and `w` as four float32 values (16 bytes) into `output`.
    function writeVec4(self, output: buffer, byteOffset: number, w: number): ()
end

--- **Create and work with 2D points and directions.**
---
--- Vectors are used everywhere — positions, offsets, scales, velocities.
--- ```lua
--- local pos = Vector.xy(100, 200)     -- create a point
--- local len = Vector.length(pos)       -- how far from origin
--- local dir = Vector.normalized(pos)   -- which direction
--- local mid = Vector.lerp(a, b, 0.5)  -- point halfway between a and b
--- ```
declare Vector: {
    --- **Create a 2D point** from x (horizontal) and y (vertical) values.
    --- This is the most common way to create positions, offsets, and sizes.
    --- ```lua
    --- local position = Vector.xy(100, 200)
    --- local offset = Vector.xy(10, -5) -- right 10, up 5
    --- local size = Vector.xy(width, height)
    --- ```
    xy: (x: number, y: number) -> Vector,

    --- **Create a 3D point or direction** from x, y, and z components.
    --- This is primarily used by Mat4 and Early Access GPU scripting.
    xyz: (x: number, y: number, z: number) -> Vector,

    --- **Create a zero vector** (0, 0). Useful as a default or starting point.
    origin: () -> Vector,

    --- **How far a point is from (0,0)** in pixels. For a direction vector, this
    --- is its speed/magnitude.
    --- ```lua
    --- local dist = Vector.length(Vector.xy(3, 4)) -- returns 5
    --- ```
    length: (v: Vector) -> number,

    --- Squared length — faster than `length()`. Use when you only need to compare
    --- distances (avoids expensive square root).
    --- ```lua
    --- if Vector.lengthSquared(v) < radius * radius then -- inside circle
    --- ```
    lengthSquared: (v: Vector) -> number,

    --- **Get the direction only**, ignoring distance. Returns a vector with length = 1.
    --- Useful when you need "which way" but not "how far."
    --- ```lua
    --- local direction = Vector.normalized(velocity) -- which way it's moving
    --- ```
    normalized: (v: Vector) -> Vector,

    --- **Distance between two points** in pixels.
    --- ```lua
    --- local dist = Vector.distance(playerPos, targetPos)
    --- if dist < 50 then -- they're close!
    --- ```
    distance: (a: Vector, b: Vector) -> number,

    --- Squared distance between two points. Faster than `distance()` for comparisons.
    distanceSquared: (a: Vector, b: Vector) -> number,

    --- **Dot product** — measures alignment between two directions.
    --- Returns a number: positive = same direction, 0 = perpendicular, negative = opposite.
    --- ```lua
    --- local facing = Vector.dot(forward, toTarget)
    --- if facing > 0 then -- target is in front
    --- ```
    dot: (a: Vector, b: Vector) -> number,

    --- **Cross product** — tells you which side `b` is relative to `a`.
    --- Positive = `b` is clockwise from `a`, negative = counterclockwise.
    --- The value is the area of the parallelogram formed by the two vectors.
    cross: (a: Vector, b: Vector) -> number,

    --- **3D cross product.** Returns a Vector perpendicular to `a` and `b`.
    --- Use `cross` for the scalar 2D perpendicular-dot operation instead.
    cross3: (a: Vector, b: Vector) -> Vector,

    --- **Move a point** by adding a scaled direction. Shorthand for `a + b * scale`.
    --- Perfect for physics: `pos = Vector.scaleAndAdd(pos, velocity, deltaTime)`
    scaleAndAdd: (a: Vector, b: Vector, scale: number) -> Vector,

    --- **Reverse of scaleAndAdd.** Shorthand for `a - b * scale`.
    scaleAndSub: (a: Vector, b: Vector, scale: number) -> Vector,

    --- **Smoothly blend between two points.** The most useful animation function.
    --- - `t = 0` → returns `from` exactly
    --- - `t = 0.5` → returns the midpoint
    --- - `t = 1` → returns `to` exactly
    --- - Values between 0-1 give smooth transitions
    --- ```lua
    --- local mid = Vector.lerp(startPos, endPos, 0.5) -- halfway
    --- local moving = Vector.lerp(startPos, endPos, progress) -- animate over time
    --- ```
    lerp: (from: Vector, to: Vector, t: number) -> Vector,
}

--- **A color** with red, green, blue, and alpha (transparency) channels.
---
--- Each channel is 0-255 (like CSS/Photoshop). Colors are **immutable** —
--- changing a channel returns a NEW color, leaving the original unchanged.
---
--- At runtime a Color is a plain Luau **number** (an ARGB packed integer) —
--- editor-validated: `type(Color.rgb(255, 0, 0))` is `"number"`, and raw hex
--- literals like `0xFFFF0000` are valid Colors (`0xFFFF0000 == Color.rgb(255, 0, 0)`).
--- This alias matches the Rive editor's own definitions (`export type Color = number`).
---
--- ```lua
--- local red = Color.rgb(255, 0, 0)                -- solid red
--- local semiTransparent = Color.rgba(0, 0, 255, 128)  -- half-transparent blue
--- local faded = Color.opacity(red, 0.3)            -- 30% visible red
--- local blend = Color.lerp(red, blue, 0.5)         -- purple (halfway)
--- ```
export type Color = number

--- **Create and manipulate colors.**
---
--- Colors use 0-255 for each channel (red, green, blue, alpha).
--- Alpha controls transparency: 255 = fully visible, 0 = invisible.
---
--- **Reading/changing channels** — call with 1 arg to read, 2 args to change:
--- ```lua
--- local r = Color.red(myColor)          -- read: returns 0-255
--- local newC = Color.red(myColor, 200)  -- change: returns NEW color
--- ```
declare Color: {
    --- **Create a color with transparency.** All values 0-255.
    --- - `r` = red, `g` = green, `b` = blue, `a` = alpha (transparency)
    --- - Alpha: 255 = fully visible, 128 = half transparent, 0 = invisible
    --- ```lua
    --- local solidRed = Color.rgba(255, 0, 0, 255)
    --- local ghostBlue = Color.rgba(0, 0, 255, 64) -- barely visible blue
    --- ```
    rgba: (r: number, g: number, b: number, a: number) -> Color,

    --- **Create a solid (fully visible) color.** Alpha is automatically 255.
    --- ```lua
    --- local red = Color.rgb(255, 0, 0)
    --- local white = Color.rgb(255, 255, 255)
    --- local black = Color.rgb(0, 0, 0)
    --- ```
    rgb: (r: number, g: number, b: number) -> Color,

    --- **Read or change the red channel** (0-255).
    --- One arg = read: `Color.red(c)` returns the red value.
    --- Two args = change: `Color.red(c, 200)` returns a new color with red set to 200.
    red: ((color: Color) -> number) & ((color: Color, value: number) -> Color),

    --- **Read or change the green channel** (0-255).
    --- `Color.green(c)` to read, `Color.green(c, 200)` to change.
    green: ((color: Color) -> number) & ((color: Color, value: number) -> Color),

    --- **Read or change the blue channel** (0-255).
    --- `Color.blue(c)` to read, `Color.blue(c, 200)` to change.
    blue: ((color: Color) -> number) & ((color: Color, value: number) -> Color),

    --- **Read or change the alpha channel** (0-255).
    --- Alpha controls transparency: 255 = solid, 0 = invisible.
    --- `Color.alpha(c)` to read, `Color.alpha(c, 128)` for half-transparent.
    alpha: ((color: Color) -> number) & ((color: Color, value: number) -> Color),

    --- **Read or change transparency** using 0.0-1.0 range (easier than 0-255 alpha).
    --- - 1.0 = fully visible, 0.5 = half transparent, 0.0 = invisible
    --- ```lua
    --- local faded = Color.opacity(myColor, 0.3) -- 30% visible
    --- ```
    opacity: ((color: Color) -> number) & ((color: Color, value: number) -> Color),

    --- **Smoothly blend between two colors.** Essential for color animations.
    --- - `t = 0` → returns `from`
    --- - `t = 0.5` → returns a 50/50 mix
    --- - `t = 1` → returns `to`
    --- ```lua
    --- local blended = Color.lerp(startColor, endColor, progress)
    --- ```
    lerp: (from: Color, to: Color, t: number) -> Color,

    --- **Convert a Color to normalized floats** — returns an `{r, g, b, a}`
    --- array table with values in the 0.0–1.0 range. Use with `clearColor`
    --- in GPU render pass descriptors.
    --- Editor-validated: `Color.toFloat(Color.rgba(255, 0, 0, 128))`
    --- returns `{ 1.0, 0.0, 0.0, 0.502 }`.
    --- ```lua
    --- local cc = Color.toFloat(Color.rgba(255, 0, 0, 128))
    --- ```
    toFloat: (color: Color) -> { number },
}

--- 2D affine transformation matrix (3x2 components).
---
--- **Fields:** `xx`, `xy`, `yx`, `yy` (rotation/scale), `tx`, `ty` (translation).
--- All fields are **read/write**.
---
--- **Operators:**
--- - `mat * Vector` — transform a point
--- - `mat * mat` — combine transforms (order matters: right is applied first)
--- - `==` — equality
---
--- **Example:**
--- ```lua
--- local move = Mat2D.withTranslation(100, 50)
--- local spin = Mat2D.withRotation(math.pi / 4)
--- local combined = move * spin -- first rotate, then translate
--- local worldPos = combined * localPoint
--- ```
declare extern type Mat2D with
    --- X-axis scale component. Default: 1.
    xx: number
    --- X-axis shear component. Default: 0.
    xy: number
    --- Y-axis shear component. Default: 0.
    yx: number
    --- Y-axis scale component. Default: 1.
    yy: number
    --- X translation (horizontal position).
    tx: number
    --- Y translation (vertical position).
    ty: number
    --- Indexed access: mat[1] through mat[6] = xx, xy, yx, yy, tx, ty
    [number]: number

    -- Operators: mat * mat (combine transforms), mat * vec (transform point)
    __mul: ((self: Mat2D, other: Mat2D) -> Mat2D) & ((self: Mat2D, other: Vector) -> Vector)

    --- Return true when all six matrix components are equal.
    function __eq(self, other: Mat2D): boolean

    --- Compute the inverse of this matrix. Returns nil if the matrix is singular (not invertible).
    --- ```lua
    --- local inv = mat:invert()
    --- if inv then
    ---     local localPoint = inv * worldPoint
    --- end
    --- ```
    function invert(self): Mat2D?
    --- Check if this matrix is the identity transform (no rotation, scale, or translation).
    function isIdentity(self): boolean
end

--- Static constructors for Mat2D.
---
--- **Common patterns:**
--- ```lua
--- local identity = Mat2D.identity()
--- local move = Mat2D.withTranslation(100, 50)
--- local rotate = Mat2D.withRotation(math.rad(45))
--- local scale = Mat2D.withScale(2, 2)
--- local combined = move * rotate * scale
--- ```
declare Mat2D: {
    --- Create a matrix from all 6 components: xx, xy, yx, yy, tx, ty.
    values: (xx: number, xy: number, yx: number, yy: number, tx: number, ty: number) -> Mat2D,

    --- Create an identity matrix (no transformation).
    identity: () -> Mat2D,

    --- Create a translation matrix. Accepts (x, y) or a Vector.
    --- ```lua
    --- local m = Mat2D.withTranslation(100, 50)
    --- ```
    withTranslation: ((x: number, y: number?) -> Mat2D) & ((pos: Vector) -> Mat2D),

    --- Create a rotation matrix from an angle in **radians**.
    --- Use `math.rad(degrees)` to convert from degrees.
    --- ```lua
    --- local m = Mat2D.withRotation(math.rad(45)) -- 45 degrees
    --- ```
    withRotation: (radians: number) -> Mat2D,

    --- Create a scale matrix. Accepts (sx, sy) or a Vector.
    --- ```lua
    --- local m = Mat2D.withScale(2, 0.5) -- stretch x, squish y
    --- ```
    withScale: ((sx: number, sy: number?) -> Mat2D) & ((scale: Vector) -> Mat2D),

    --- Create a matrix with both scale and translation in one call.
    withScaleAndTranslation: ((scale: Vector, translation: Vector) -> Mat2D) & ((sx: number, sy: number, tx: number, ty: number) -> Mat2D),

    --- Compute inverse of `input` and write into `output`. Returns true on success.
    --- More efficient than creating a new matrix — reuses `output`.
    invert: (output: Mat2D, input: Mat2D) -> boolean,
}

--- 4D matrix used by newer runtime scripting APIs for 3D and GPU-oriented work.
---
--- Mat4 stores values in column-major order and supports direct field access
--- through `m11` ... `m44` plus numeric indexes `mat[1]` ... `mat[16]`.
--- Use it for perspective projection, 3D transforms, and passing matrices to
--- GPU buffers.
declare extern type Mat4 with
    m11: number
    m12: number
    m13: number
    m14: number
    m21: number
    m22: number
    m23: number
    m24: number
    m31: number
    m32: number
    m33: number
    m34: number
    m41: number
    m42: number
    m43: number
    m44: number
    --- Indexed access: `mat[1]` through `mat[16]` in column-major order.
    [number]: number

    --- Combine two Mat4 transforms.
    function __mul(self, other: Mat4): Mat4

    --- Return true when all 16 matrix components are equal.
    function __eq(self, other: Mat4): boolean

    --- Return an inverse matrix, or nil if this matrix is singular.
    function invert(self): Mat4?
    --- Return an inverse optimized for affine transforms, or nil if singular.
    function invertAffine(self): Mat4?
    --- Return a transposed copy of this matrix.
    function transpose(self): Mat4
    --- Transform a 3D point with implicit `w = 1`.
    function transformPoint(self, x: number, y: number, z: number): Vector
    --- Transform a 4D vector and return all four output components.
    function transformVec4(self, x: number, y: number, z: number, w: number): (number, number, number, number)
    --- Write all 16 float values into a Luau buffer at `byteOffset`.
    function writeToBuffer(self, output: buffer, byteOffset: number): ()
end

--- Static constructors and in-place helpers for Mat4.
declare Mat4: {
    identity: () -> Mat4,
    values: (
        c0x: number,
        c0y: number,
        c0z: number,
        c0w: number,
        c1x: number,
        c1y: number,
        c1z: number,
        c1w: number,
        c2x: number,
        c2y: number,
        c2z: number,
        c2w: number,
        c3x: number,
        c3y: number,
        c3z: number,
        c3w: number
    ) -> Mat4,
    fromTranslation: (x: number, y: number, z: number) -> Mat4,
    fromScale: (sx: number, sy: number?, sz: number?) -> Mat4,
    fromRotationX: (radians: number) -> Mat4,
    fromRotationY: (radians: number) -> Mat4,
    fromRotationZ: (radians: number) -> Mat4,
    perspective: (fovYRadians: number, aspect: number, near: number, far: number) -> Mat4,
    perspectiveReverseZ: (fovYRadians: number, aspect: number, near: number) -> Mat4,
    --- Create a right-handed view matrix from camera position, target, and up.
    lookAt: (eye: Vector, center: Vector, up: Vector) -> Mat4,
    --- Create a right-handed orthographic projection with depth in [0, 1].
    ortho: (left: number, right: number, bottom: number, top: number, near: number, far: number) -> Mat4,
    multiply: (output: Mat4, a: Mat4, b: Mat4) -> Mat4,
    multiplyAffine: (output: Mat4, a: Mat4, b: Mat4) -> Mat4,
    invert: (output: Mat4, input: Mat4) -> boolean,
    invertAffine: (output: Mat4, input: Mat4) -> boolean,
}

-- =============================================================================
-- DRAWING API
-- =============================================================================

--- **Controls how overlapping shapes blend together** — like Photoshop layer blend modes.
---
--- - `"srcOver"` — **Normal.** New content draws on top (default, use this most of the time).
--- - `"multiply"` — **Darken.** Colors multiply together — great for shadows and tinting.
--- - `"screen"` — **Lighten.** Opposite of multiply — great for glows and highlights.
--- - `"overlay"` — **Contrast.** Darkens darks and lightens lights — adds punch.
--- - `"darken"` — Keeps the darker of the two colors at each pixel.
--- - `"lighten"` — Keeps the lighter of the two colors at each pixel.
--- - `"colorDodge"` — Brightens the background based on the foreground — intense highlights.
--- - `"colorBurn"` — Darkens the background based on the foreground — intense shadows.
--- - `"hardLight"` — Like overlay but controlled by the top layer.
--- - `"softLight"` — Gentle version of hardLight — subtle contrast.
--- - `"difference"` — Subtracts colors — produces inverted/psychedelic effects.
--- - `"exclusion"` — Similar to difference but lower contrast.
--- - `"hue"` / `"saturation"` / `"color"` / `"luminosity"` — HSL component blending.
---
--- ```lua
--- paint.blendMode = "srcOver"   -- normal (default)
--- paint.blendMode = "multiply"  -- darken/shadow effect
--- paint.blendMode = "screen"    -- glow/highlight effect
--- ```
export type BlendMode =
    "srcOver"
    | "multiply"
    | "screen"
    | "overlay"
    | "darken"
    | "lighten"
    | "colorDodge"
    | "colorBurn"
    | "hardLight"
    | "softLight"
    | "difference"
    | "exclusion"
    | "hue"
    | "saturation"
    | "color"
    | "luminosity"
    | "additive"

--- **How the shape is rendered** — filled solid or as an outline.
---
--- - `"fill"` — Fills the entire interior of the shape with color (default).
--- - `"stroke"` — Draws only the outline. Control width with `paint.thickness`.
---
--- ```lua
--- paint.style = "fill"    -- solid shape (default)
--- paint.style = "stroke"  -- outline only
--- ```
export type PaintStyle = "fill" | "stroke"

--- **How stroke endpoints look** — the shape at the start and end of an open line.
---
--- - `"butt"` — Flat cut exactly at the endpoint (default). No overshoot.
--- - `"round"` — Semicircle cap extends past the endpoint. Looks smooth.
--- - `"square"` — Flat cap that extends half the stroke width past the endpoint.
---
--- Only matters for open paths (not closed shapes like circles).
---
--- ```lua
--- paint.cap = "round"  -- smooth rounded endpoints
--- ```
export type StrokeCap = "round" | "butt" | "square"

--- **How stroke corners look** — the shape where two line segments meet.
---
--- - `"miter"` — Sharp pointed corner (default). Can look spiky on tight angles.
--- - `"round"` — Smooth rounded corner. Best for organic shapes.
--- - `"bevel"` — Flat diagonal cut at the corner. Clean, geometric look.
---
--- ```lua
--- paint.join = "round"  -- smooth rounded corners
--- ```
export type StrokeJoin = "round" | "bevel" | "miter"

--- **One color in a gradient transition.** Defines which color appears at which position.
---
--- - `position` — Where along the gradient (0.0 = start, 1.0 = end)
--- - `color` — The color at that position
---
--- ```lua
--- local stops = {
---     { position = 0, color = Color.rgb(255, 0, 0) },   -- red at start
---     { position = 0.5, color = Color.rgb(255, 255, 0) }, -- yellow in middle
---     { position = 1, color = Color.rgb(0, 0, 255) },   -- blue at end
--- }
--- ```
export type GradientStop = {
    position: number,
    color: Color,
}

--- Gradient fill for paint. Create with Gradient.linear() or Gradient.radial().
---
--- **Example:**
--- ```lua
--- local g = Gradient.linear(
---     Vector.xy(0, 0), Vector.xy(100, 0),
---     { { position = 0, color = Color.rgb(255, 0, 0) },
---       { position = 1, color = Color.rgb(0, 0, 255) } }
--- )
--- ```
declare extern type Gradient with
end

--- Static constructors for Gradient.
declare Gradient: {
    --- Create a linear gradient between two points with color stops.
    --- ```lua
    --- local g = Gradient.linear(startPos, endPos, {
    ---     { position = 0, color = Color.rgb(255, 0, 0) },
    ---     { position = 0.5, color = Color.rgb(0, 255, 0) },
    ---     { position = 1, color = Color.rgb(0, 0, 255) },
    --- })
    --- ```
    linear: (from: Vector, to: Vector, stops: { GradientStop }) -> Gradient,

    --- Create a radial gradient from a center point with a radius and color stops.
    --- ```lua
    --- local g = Gradient.radial(center, 50, {
    ---     { position = 0, color = Color.rgba(255, 255, 255, 255) },
    ---     { position = 1, color = Color.rgba(255, 255, 255, 0) },
    --- })
    --- ```
    radial: (center: Vector, radius: number, stops: { GradientStop }) -> Gradient,
}

--- **Settings table for creating or copying a Paint.** Used by `Paint.with()` and `paint:copy()`.
---
--- Every field is optional — only set what you need, defaults handle the rest.
---
--- ```lua
--- local myPaint = Paint.with({
---     style = "stroke",         -- "fill" or "stroke"
---     color = Color.rgb(255, 0, 0),  -- any Color
---     thickness = 3,            -- stroke width in pixels
---     cap = "round",            -- endpoint shape
---     join = "round",           -- corner shape
---     blendMode = "srcOver",    -- how it blends with layers behind
---     feather = 0,              -- edge softness (0 = sharp)
--- })
--- ```
export type PaintDefinition = {
    --- `"fill"` or `"stroke"`. Default: `"fill"`.
    style: PaintStyle?,
    --- Shape color. Default: black.
    color: Color?,
    --- Stroke width in pixels (only matters when style = "stroke").
    thickness: number?,
    --- Endpoint shape for open strokes: `"butt"`, `"round"`, or `"square"`.
    cap: StrokeCap?,
    --- Corner shape where lines meet: `"miter"`, `"round"`, or `"bevel"`.
    join: StrokeJoin?,
    --- How this paint blends with content behind it. Default: `"srcOver"` (normal).
    blendMode: BlendMode?,
    --- Edge softness. 0 = sharp, higher = softer/glowing.
    feather: number?,
    --- Gradient fill. Set a Gradient for color transitions, or `false` to use solid color.
    gradient: (Gradient | false)?,
    --- Transform applied to the gradient. Omitted means identity.
    gradientTransform: Mat2D?,
}

--- **Controls how your shapes look** — the color, fill, stroke, thickness, and blending.
---
--- Every `renderer:drawPath()` call needs a Paint. The Path says WHAT to draw,
--- the Paint says HOW it looks.
---
--- **Two styles:**
--- - `"fill"` (default) — solid filled shape
--- - `"stroke"` — outline only, with adjustable thickness
---
--- **Quick ways to create:**
--- ```lua
--- -- Easiest: define everything at once
--- local fill = Paint.with({ color = Color.rgba(255, 0, 0, 255) })
--- local stroke = Paint.with({
---     style = "stroke",
---     thickness = 3,
---     color = Color.rgb(0, 128, 255),
---     cap = "round",
--- })
---
--- -- Or create and modify
--- local p = Paint.new()   -- starts as black fill
--- p.color = Color.rgb(255, 255, 0)
--- p.style = "stroke"
--- p.thickness = 2
--- ```
declare extern type Paint with
    --- `"fill"` (solid shape) or `"stroke"` (outline only). Default: `"fill"`.
    style: PaintStyle
    --- The color of this paint. Default: black. Change with `paint.color = Color.rgb(...)`.
    color: Color
    --- **Stroke width in pixels.** Only visible when `style = "stroke"`.
    --- Larger values = thicker outlines.
    thickness: number
    --- **How stroke lines end** at their endpoints.
    --- `"butt"` (flat cut), `"round"` (rounded), or `"square"` (extended flat).
    cap: StrokeCap
    --- **How stroke corners look** where two lines meet.
    --- `"miter"` (sharp point), `"round"` (smooth), or `"bevel"` (flat cut).
    join: StrokeJoin
    --- **How this paint blends** with content already on screen.
    --- `"srcOver"` (normal), `"screen"` (lighten), `"multiply"` (darken), etc.
    blendMode: BlendMode
    --- **Edge softness.** 0 = perfectly sharp edges, higher = softer/glowing.
    feather: number
    --- **Gradient fill.** Set a Gradient to fill with a color transition instead of solid color.
    --- Editor-validated: assigning `false` clears an existing gradient (the
    --- property reads back as `nil` afterwards). The declared type models the
    --- read side; to clear via the type checker, use `paint:copy({ gradient = false })`
    --- or a `PaintDefinition` with `gradient = false`.
    gradient: Gradient?
    --- Gradient transform, read back as a Mat2D. The runtime also accepts nil
    --- to reset it; this declaration models the non-null read side.
    gradientTransform: Mat2D
    --- **Make a copy of this paint** with optional changes.
    --- Great for creating variations without modifying the original.
    --- ```lua
    --- local highlight = basePaint:copy({ color = Color.rgb(255, 255, 0) })
    --- ```
    function copy(self, overrides: PaintDefinition?): Paint
end

--- **Create a new Paint** to control how shapes look when drawn.
---
--- ```lua
--- local p = Paint.new()           -- black fill (default)
--- local p = Paint.with({ ... })   -- create with specific properties
--- ```
declare Paint: {
    --- **Create a default Paint** — black fill. Modify properties after creation.
    --- ```lua
    --- local p = Paint.new()
    --- p.style = "stroke"
    --- p.color = Color.rgb(255, 0, 0)
    --- p.thickness = 3
    --- ```
    new: () -> Paint,

    --- **Create a Paint with specific properties** all at once.
    --- All fields are optional — anything you don't set uses the default.
    --- ```lua
    --- local stroke = Paint.with({
    ---     style = "stroke",
    ---     thickness = 2,
    ---     color = Color.rgb(0, 128, 255),
    ---     cap = "round",
    ---     join = "round",
    --- })
    --- ```
    with: (definition: PaintDefinition) -> Paint,
}

--- Measures the total length of a path and provides sampling along it.
--- Obtain via `path:measure()`. Treats entire path as one continuous curve.
---
--- **Example:**
--- ```lua
--- local m = path:measure()
--- local pos, tangent = m:positionAndTangent(m.length / 2)  -- midpoint
--- ```
declare extern type PathMeasure with
    --- Total length of the path in pixels.
    length: number
    --- True if the path is a single closed contour.
    isClosed: boolean
    --- Get position and tangent direction at a distance along the path.
    --- Returns two Vectors: (position, tangent). Tangent is a unit vector.
    --- ```lua
    --- local pos, tan = measure:positionAndTangent(distance)
    --- ```
    function positionAndTangent(self, distance: number): (Vector, Vector)
    --- Transform a point from "path space" to world space.
    --- `point.x` = distance along path, `point.y` = perpendicular offset.
    --- Useful for placing objects along curves.
    --- ```lua
    --- local worldPos = measure:warp(Vector.xy(dist, offset))
    --- ```
    function warp(self, point: Vector): Vector
    --- Extract a segment of the path between two distances and append to `dest`.
    --- ```lua
    --- local segment = Path.new()
    --- measure:extract(0, measure.length * 0.5, segment, true)
    --- ```
    function extract(
        self,
        startDistance: number,
        endDistance: number,
        destination: Path,
        startWithMove: boolean?
    ): ()
end

--- Measures individual contours (subpaths) within a path.
--- Obtain via `path:contours()`. Chain via `.next` to iterate all contours.
---
--- **Example:**
--- ```lua
--- local c = path:contours()
--- while c do
---     print("Contour length:", c.length, "closed:", c.isClosed)
---     c = c.next
--- end
--- ```
declare extern type ContourMeasure with
    --- Length of this individual contour in pixels.
    length: number
    --- True if this contour is closed.
    isClosed: boolean
    --- Next contour in the path, or nil if this is the last one.
    --- Use to iterate: `while c do ... c = c.next end`
    next: ContourMeasure?
    --- Get position and tangent at a distance along this contour.
    --- Returns (position, tangent) — tangent is a unit vector.
    function positionAndTangent(self, distance: number): (Vector, Vector)
    --- Transform a point from contour-local space to world space.
    --- `point.x` = distance along contour, `point.y` = perpendicular offset.
    function warp(self, point: Vector): Vector
    --- Extract a segment of this contour and append to `dest`.
    function extract(
        self,
        startDistance: number,
        endDistance: number,
        destination: Path,
        startWithMove: boolean?
    ): ()
end

--- **The kind of drawing instruction** in a path command.
---
--- Each command in a path is one of these:
--- - `"moveTo"` — Pick up the pen, place it at a new point (1 point)
--- - `"lineTo"` — Draw a straight line to a point (1 point)
--- - `"quadTo"` — Draw a simple curve (2 points: control + end)
--- - `"cubicTo"` — Draw an S-curve (3 points: controlOut + controlIn + end)
--- - `"close"` — Connect back to the start (0 points)
--- - `"none"` — Empty/invalid command
export type CommandType = "none" | "moveTo" | "lineTo" | "quadTo" | "cubicTo" | "close"

--- **Compare command types using string literals directly:**
--- ```lua
--- if cmd.type == "cubicTo" then
---     -- handle curve
--- end
--- ```
--- Note: There is no `CommandType` global table in Rive. Use string literals:
--- `"moveTo"`, `"lineTo"`, `"quadTo"`, `"cubicTo"`, `"close"`, `"none"`.

--- **One drawing instruction inside a path** — move, line, curve, or close.
---
--- Each command has a `type` and control points accessed by index.
--- The number of points depends on the command type:
---
--- | Type | Points | Meaning |
--- |------|--------|---------|
--- | `"moveTo"` | 1 | `cmd[1]` = destination |
--- | `"lineTo"` | 1 | `cmd[1]` = line endpoint |
--- | `"quadTo"` | 2 | `cmd[1]` = control, `cmd[2]` = endpoint |
--- | `"cubicTo"` | 3 | `cmd[1]` = controlOut, `cmd[2]` = controlIn, `cmd[3]` = endpoint |
--- | `"close"` | 0 | no points needed |
---
--- ```lua
--- for i, cmd in ipairs(pathData) do
---     if cmd.type == "lineTo" then
---         local endPoint = cmd[1]
---         print("Line to:", endPoint.x, endPoint.y)
---     end
--- end
--- ```
export type PathCommand = setmetatable<{
    --- **What kind of command** this is (moveTo, lineTo, quadTo, cubicTo, close).
    type: CommandType,
    --- **Control points.** Index with `cmd[1]`, `cmd[2]`, `cmd[3]`.
    --- Each is a Vector. Count depends on command type (use `#cmd`).
    [number]: Vector,
}, {
    --- **Number of control points** carried by this command.
    __len: (self: PathCommand) -> number,
}>

--- Indexed collection of PathCommand objects. Used as input in PathEffect scripts.
--- Supports `#pathData` for count and `ipairs(pathData)` for iteration.
---
--- **Example (in a PathEffect):**
--- ```lua
--- function update(self, pathData, node)
---     for i, cmd in ipairs(pathData) do
---         if cmd.type == "lineTo" then
---             local point = cmd[1]
---             -- modify or rebuild geometry
---         end
---     end
--- end
--- ```
declare extern type PathData with
    [index]: PathCommand
    function __len(self): number
    function contours(self): ContourMeasure?
    function measure(self): PathMeasure
end

--- **A shape you can draw on screen.** Paths are the building blocks of all
--- custom drawing in Rive scripting.
---
--- Think of a Path like an invisible pen on paper:
--- 1. `moveTo()` — pick up the pen and place it somewhere
--- 2. `lineTo()` — draw a straight line to a new point
--- 3. `cubicTo()` — draw a smooth curve
--- 4. `close()` — connect back to where you started
--- 5. Pass it to `renderer:drawPath(path, paint)` to make it visible
---
--- **Winding matters for fills:** the current renderer fills clockwise-wound
--- contours (y points down). A single counter-clockwise contour renders
--- invisible with a fill paint (editor-validated 2026-06-12). Order your
--- points clockwise; there is no fill-rule control in the scripting API.
---
--- ```lua
--- -- Draw a triangle
--- local path = Path.new()
--- path:moveTo(Vector.xy(50, 0))    -- top
--- path:lineTo(Vector.xy(100, 100)) -- bottom right
--- path:lineTo(Vector.xy(0, 100))   -- bottom left
--- path:close()                      -- back to top
---
--- renderer:drawPath(path, myPaint)
--- ```
declare extern type Path with
    --- **Read commands by index.** Each entry is a `PathCommand` — editor-validated:
    --- `path[2].type` returns the command type, `#path[2]` its point count.
    --- ```lua
    --- local cmd = path[2]
    --- if cmd.type == "cubicTo" then print(#cmd, cmd[3].x) end
    --- ```
    [number]: PathCommand
    --- **Number of commands** currently in this path (moveTo, lineTo, cubicTo, close, etc).
    --- ```lua
    --- local count = #path
    --- ```
    function __len(self): number
    --- **Pick up the pen and place it at `point`** without drawing anything.
    --- This starts a new subpath. Always call this before lineTo/cubicTo.
    function moveTo(self, point: Vector): ()
    --- **Draw a straight line** from the current pen position to `point`.
    --- ```lua
    --- path:moveTo(Vector.xy(0, 0))
    --- path:lineTo(Vector.xy(100, 0)) -- horizontal line to the right
    --- ```
    function lineTo(self, point: Vector): ()
    --- **Draw a simple curve** from current position through `control` to `endPoint`.
    --- The curve bends toward the control point but doesn't pass through it.
    function quadTo(self, control: Vector, endPoint: Vector): ()
    --- **Draw a smooth S-curve** using two control points.
    --- This gives you the most control over curve shape.
    ---
    --- - `controlOut` — direction the curve leaves from
    --- - `controlIn` — direction the curve arrives at
    --- - `endPoint` — where the curve ends
    ---
    --- ```lua
    --- path:cubicTo(
    ---     Vector.xy(25, 50),   -- pulls curve down-left
    ---     Vector.xy(75, 50),   -- pulls curve down-right
    ---     Vector.xy(100, 0)    -- end point
    --- )
    --- ```
    function cubicTo(self, controlOut: Vector, controlIn: Vector, endPoint: Vector): ()
    --- **Close the shape** by drawing a straight line back to the last moveTo point.
    --- Call this to make a closed shape (triangle, polygon, etc).
    function close(self): ()
    --- **Erase everything** in this path, making it empty again.
    --- Warning: once a path has been drawn this frame, ANY mutation (reset,
    --- moveTo, lineTo, cubicTo, add, ...) means you must wait until the next
    --- frame before drawing it again. An unchanged path can be drawn multiple
    --- times per frame.
    function reset(self): ()
    --- **Combine two paths together.** Adds all geometry from `other` into this path.
    --- Optionally apply a transform (move/rotate/scale) to the added geometry.
    --- ```lua
    --- path:add(otherPath, Mat2D.withTranslation(50, 0)) -- add shifted copy
    --- ```
    function add(self, other: PathData | Path, transform: Mat2D?): ()
    --- **Get the total length** of this path in pixels. Returns a PathMeasure
    --- that lets you sample positions, tangents, and extract segments.
    --- ```lua
    --- local m = path:measure()
    --- local halfway = m.length / 2
    --- local pos, tangent = m:positionAndTangent(halfway)
    --- ```
    function measure(self): PathMeasure
    --- **Iterate individual subpaths.** Returns the first contour, chain with `.next`.
    --- ```lua
    --- local c = path:contours()
    --- while c do print(c.length) ; c = c.next end
    --- ```
    function contours(self): ContourMeasure?
end

--- **Create a new empty Path** — your starting point for drawing custom shapes.
---
--- After creating, build the shape with moveTo/lineTo/cubicTo/close,
--- then draw it with `renderer:drawPath(path, paint)`.
---
--- ```lua
--- local path = Path.new()
--- path:moveTo(Vector.xy(0, 0))
--- path:lineTo(Vector.xy(100, 50))
--- path:close()
--- ```
declare Path: {
    --- **Create a new empty Path** ready for drawing commands.
    --- ```lua
    --- local path = Path.new()
    --- ```
    new: () -> Path,
}

--- GPU renderer passed to `draw()`. Provides path drawing, image rendering,
--- and a transform/clip stack.
---
--- **Important:** Always pair `save()` with `restore()`. Unbalanced calls cause rendering bugs.
---
--- **Transform stack example:**
--- ```lua
--- function draw(self, renderer)
---     renderer:save()
---     renderer:transform(Mat2D.withTranslation(100, 50))
---     renderer:transform(Mat2D.withRotation(self.angle))
---     renderer:drawPath(self.path, self.paint)
---     renderer:restore()
--- end
--- ```
---
--- **Clipping example:**
--- ```lua
--- renderer:save()
--- renderer:clipPath(maskPath)      -- restrict drawing area
--- renderer:drawPath(content, paint) -- only visible inside mask
--- renderer:restore()               -- remove clip
--- ```
declare extern type Renderer with
    --- **Render a shape on screen.** This is the core drawing call in Rive scripting.
    ---
    --- You give it two things:
    --- - **path** — the shape outline (what to draw)
    --- - **paint** — the visual style (how it looks — color, fill/stroke, thickness)
    ---
    --- Nothing appears on screen until you call this. You can draw multiple
    --- paths per frame — they layer on top of each other in order.
    ---
    --- ```lua
    --- -- Draw a red triangle
    --- local tri = Path.new()
    --- tri:moveTo(Vector.xy(0, 100))
    --- tri:lineTo(Vector.xy(50, 0))
    --- tri:lineTo(Vector.xy(100, 100))
    --- tri:close()
    ---
    --- local red = Paint.with({ color = Color.rgba(255, 0, 0, 255) })
    --- renderer:drawPath(tri, red)
    --- ```
    function drawPath(self, path: Path, paint: Paint): ()
    --- **Display an image on screen** with filtering, blending, and transparency.
    ---
    --- - **image** — loaded via `context:image("name")`
    --- - **sampler** — controls how the image is filtered/tiled
    --- - **blendMode** — how it blends with what's behind (`"srcOver"` is normal)
    --- - **opacity** — 0.0 (invisible) to 1.0 (fully visible)
    ---
    --- ```lua
    --- local img = context:image("myTexture")
    --- local sampler = ImageSampler("clamp", "clamp", "bilinear")
    --- renderer:drawImage(img, sampler, "srcOver", 0.8) -- 80% opacity
    --- ```
    function drawImage(self, image: Image, sampler: ImageSampler, blendMode: BlendMode, opacity: number): ()
    --- Draw an image warped onto a triangle mesh. Advanced — used for distortion effects.
    function drawImageMesh(self, image: Image, sampler: ImageSampler, vertices: VertexBuffer, uvs: VertexBuffer, triangles: TriangleBuffer, blendMode: BlendMode, opacity: number): ()
    --- Draw staged image-mesh instances. Instance values are committed once
    --- per draw; blend/opacity are stored per instance, not extra arguments.
    function drawImageMeshInstanced(self, image: Image, sampler: ImageSampler, vertices: VertexBuffer, uvs: VertexBuffer, triangles: TriangleBuffer, instances: MeshInstances): ()
    --- Multiply subsequent drawing opacity until the matching restore().
    function modulateOpacity(self, opacity: number): ()
    --- Multiply subsequent drawing by an ARGB color until restore().
    --- Check the host. A Web 2.61.0 offscreen tint probe passed on WebGL2 and failed on Canvas.
    function modulateColor(self, color: Color): ()
    --- Replace the current color modulation until restore().
    --- Check the host. A Web 2.61.0 offscreen replacement tint passed on WebGL2 and failed on Canvas.
    function setColorModulation(self, color: Color): ()
    --- **Bookmark the current position/rotation/clip state** so you can return to it later.
    ---
    --- Think of it like "remember where I am." After save(), you can move, rotate,
    --- or clip freely — then call restore() to snap back.
    ---
    --- **IMPORTANT:** Every save() MUST have a matching restore(). Forgetting
    --- restore() causes all subsequent drawing to be wrong.
    ---
    --- ```lua
    --- renderer:save()                -- remember current state
    ---     renderer:transform(...)    -- move/rotate
    ---     renderer:drawPath(...)     -- draw in new position
    --- renderer:restore()             -- snap back to saved state
    --- ```
    function save(self): ()
    --- **Return to the previously saved state.** Undoes all transform() and clipPath()
    --- calls made since the matching save().
    ---
    --- Always call this after save() — they work as a pair.
    function restore(self): ()
    --- **Move, rotate, or scale everything drawn after this call.**
    ---
    --- Transforms stack — calling transform() twice applies both.
    --- Use save/restore to limit the effect.
    ---
    --- ```lua
    --- renderer:save()
    --- renderer:transform(Mat2D.withTranslation(100, 50)) -- shift right & down
    --- renderer:transform(Mat2D.withRotation(math.rad(45))) -- then rotate 45 deg
    --- renderer:drawPath(path, paint) -- drawn at (100,50), rotated
    --- renderer:restore()
    --- ```
    function transform(self, mat: Mat2D): ()
    --- **Mask all future drawing to only appear inside this shape.**
    ---
    --- Like cutting a hole in paper — after clipPath(), only the area inside
    --- the clip path is visible. Everything outside is hidden.
    --- Lasts until the matching restore().
    ---
    --- ```lua
    --- renderer:save()
    --- renderer:clipPath(circlePath) -- cut a circular window
    --- renderer:drawPath(bigRect, paint) -- only the part inside the circle shows
    --- renderer:restore() -- remove the mask
    --- ```
    function clipPath(self, path: Path): ()
end

--- **Vertex position data for mesh rendering.** Used with `renderer:drawImageMesh()`.
--- Create an empty buffer with `VertexBuffer()`.
--- Contains (x, y) positions for each vertex of the mesh.
declare extern type VertexBuffer with
    --- Append one or more vertex positions.
    function add(self, ...: Vector): ()
    --- Remove every vertex so the buffer can be rebuilt.
    function reset(self): ()
end

--- **Triangle indices for mesh rendering.** Used with `renderer:drawImageMesh()`.
--- Create an empty buffer with `TriangleBuffer()`.
--- Defines which vertices connect to form triangles.
declare extern type TriangleBuffer with
    --- Append one triangle from three 1-based vertex indices.
    function add(self, v1: number, v2: number, v3: number): ()
    --- Remove every triangle so the buffer can be rebuilt.
    function reset(self): ()
end

--- Empty mesh buffers. TriangleBuffer:add uses 1-based vertex indices.
declare function VertexBuffer(): VertexBuffer
declare function TriangleBuffer(): TriangleBuffer

--- Per-instance mesh data, staged until Renderer:drawImageMeshInstanced.
declare extern type MeshInstances with
    function resize(self, count: number): ()
    --- Index is zero-based. Optional values default to opacity 1,
    --- additiveness 0, UV translation(0,0), and UV scale(1,1).
    --- Omit trailing UV arguments for defaults. Supplied UV arguments must be Vectors.
    function set(self, index: number, transform: Mat2D, opacity: number?, additiveness: number?, uvTranslate: Vector?, uvScale: Vector?): ()
end

declare function MeshInstances(count: number?): MeshInstances

-- =============================================================================
-- HIERARCHY / SCENE
-- =============================================================================

--- **Read-only snapshot of a node** from the Rive editor's scene hierarchy.
---
--- You receive this in PathEffect scripts — it tells you where the node
--- is positioned, how it's rotated and scaled, and lets you access its
--- path geometry or paint settings.
---
--- **Key properties:**
--- - `position`, `x`, `y` — where the node is (local coordinates)
--- - `rotation` — angle in radians (use `math.deg()` to convert to degrees)
--- - `scale`, `scaleX`, `scaleY` — size multiplier (1 = normal)
--- - `worldTransform` — the full transformation matrix in world space
---
--- **Example (inside a PathEffect):**
--- ```lua
--- function update(self, pathData, node)
---     local angle = node.rotation
---     local pos = node.position
---     print("Node at", pos.x, pos.y, "rotated", math.deg(angle), "degrees")
--- end
--- ```
declare extern type NodeReadData with
    --- Local bounds as minimum and maximum points. Empty nodes have a zero box.
    function bounds(self): (Vector, Vector)
    --- The node's own box in world coordinates.
    function worldBounds(self): (Vector, Vector)
    --- **Where the node is** relative to its parent. A Vector with x and y.
    position: Vector
    --- **Rotation angle in radians.** Use `math.deg(node.rotation)` for degrees.
    --- 0 = no rotation, `math.pi` = 180 degrees.
    rotation: number
    --- **Size multiplier** relative to parent. `Vector.xy(1, 1)` = normal size.
    scale: Vector
    --- **Full transformation in world space** as a Mat2D matrix.
    --- Combines all parent transforms into one. Use to convert between
    --- local and world coordinates.
    worldTransform: Mat2D
    --- **Horizontal position** relative to parent (shortcut for `position.x`).
    x: number
    --- **Vertical position** relative to parent (shortcut for `position.y`).
    y: number
    --- **Horizontal scale** (shortcut for `scale.x`). 1 = normal, 2 = double width.
    scaleX: number
    --- **Vertical scale** (shortcut for `scale.y`). 1 = normal, 0.5 = half height.
    scaleY: number
    --- **Paint settings** if this node is a shape's fill or stroke. nil for non-paint nodes.
    --- Use to read color, style, thickness etc.
    paint: Paint?
    --- **Get this node's shape geometry** as PathData (for reading commands and measuring).
    --- Returns nil if this node isn't a path-type node (like a rectangle or ellipse).
    function asPath(self): PathData?
    --- **Get this node's paint** if it's a fill or stroke node.
    --- Returns nil if this node isn't a paint-type node.
    function asPaint(self): Paint?
end

--- **A node from the Rive scene** that you can read AND write.
---
--- Get it with `artboard:node("name")`. Then move it, rotate it, scale it —
--- your changes appear on screen immediately.
---
--- **Moving a node:**
--- ```lua
--- local shape = artboard:node("MyShape")
--- shape.x = 100          -- move to x=100
--- shape.y = 200          -- move to y=200
--- shape.rotation = math.rad(45)  -- rotate 45 degrees
--- shape.scaleX = 2       -- stretch horizontally
--- ```
---
--- **Walking the hierarchy:**
--- ```lua
--- local parent = shape.parent
--- for _, child in ipairs(shape.children) do
---     print(child.x, child.y)
--- end
--- ```
declare extern type NodeData with
    --- Exported name. Can be empty.
    name: string
    --- Local bounds as minimum and maximum points. Empty nodes have a zero box.
    function bounds(self): (Vector, Vector)
    --- The node's own box in world coordinates.
    function worldBounds(self): (Vector, Vector)
    --- **Where the node is** relative to its parent (read/write).
    position: Vector
    --- **Rotation angle in radians** (read/write).
    --- Use `math.rad(degrees)` to set: `node.rotation = math.rad(45)`
    rotation: number
    --- **Size multiplier** relative to parent (read/write).
    scale: Vector
    --- **Full transformation in world space.** Read-only — reflects all parent transforms.
    worldTransform: Mat2D
    --- **Horizontal position** relative to parent (read/write). Shortcut for `position.x`.
    x: number
    --- **Vertical position** relative to parent (read/write). Shortcut for `position.y`.
    y: number
    --- **Horizontal scale** (read/write). 1 = normal size, 2 = double width.
    scaleX: number
    --- **Vertical scale** (read/write). 1 = normal size, 0.5 = half height.
    scaleY: number
    --- **Paint settings** if this node is a fill or stroke. nil for non-paint nodes.
    paint: Paint?
    --- **All child nodes** of this node (read-only array).
    --- Use `for _, child in ipairs(node.children) do ... end` to iterate.
    children: { NodeData }
    --- **Parent node** in the hierarchy, or nil if this is a root node.
    parent: NodeData?
    --- **Get path geometry** if this is a path-type node. Returns nil otherwise.
    function asPath(self): PathData?
    --- **Get paint settings** if this is a fill/stroke node. Returns nil otherwise.
    function asPaint(self): Paint?
    --- **Set position from a world-space matrix.** The node figures out the right
    --- local position/rotation/scale relative to its parent.
    --- Use when you know where something should be in world space but the node
    --- is nested inside other transformed nodes.
    --- ```lua
    --- local worldPos = Mat2D.withTranslation(300, 200)
    --- node:decompose(worldPos)  -- node moves to (300, 200) in world space
    --- ```
    function decompose(self, worldTransform: Mat2D): ()
end

--- An authored Input<NodeRef>. The target is writable while resolved and alive.
declare extern type NodeRef with
    function get(self): NodeData?
end

--- A borrowed scene. Its nodes can be edited while the owner is alive.
--- A view has no playback, drawing or instancing methods.
declare extern type ArtboardView with
    width: number
    height: number
    children: { NodeData }
    function bounds(self): (Vector, Vector)
    function node(self, name: string): NodeData?
end

-- =============================================================================
-- EVENTS
-- =============================================================================

--- Pointer interaction kind reported by the current Editor reference.
--- Source and current Editor-reference surface; actual input delivery is a
--- separate host/runtime validation step.
export type PointerType =
    "pointerEnter"
    | "pointerExit"
    | "pointerDown"
    | "pointerUp"
    | "pointerMove"
    | "click"
    | "pointerDrag"
    | "unknown"

--- Pointer input event for mouse/touch interaction.
---
--- Received in `pointerDown`, `pointerMove`, `pointerUp`, `pointerExit` callbacks.
--- Call `event:hit()` to consume the event (prevent it from reaching nodes behind).
---
--- **Example:**
--- ```lua
--- function pointerDown(self, event)
---     local pos = event.position  -- local coordinates
---     if isInsideMyArea(pos) then
---         event:hit()  -- consume — nothing behind gets this event
---     end
--- end
--- ```
declare extern type PointerEvent with
    --- Pointer position in local coordinates of the node.
    position: Vector
    --- Position reported for the previous pointer sample.
    previousPosition: Vector
    --- Event timestamp supplied by the runtime host.
    timeStamp: number
    --- Pointer identifier (0 for mouse, unique per finger for multitouch).
    id: number
    --- Current Editor event kind. This is distinct from the callback name so
    --- listener-action payloads can describe enter/click/drag events too.
    type: PointerType
    --- Consume this event. Pass `true` for translucent hit (event still reaches nodes behind).
    --- ```lua
    --- event:hit()      -- opaque: blocks nodes behind
    --- event:hit(true)  -- translucent: nodes behind also receive the event
    --- ```
    function hit(self, isTranslucent: boolean?): ()
end

--- PointerEvent constructor. Used when forwarding events to nested artboards.
declare PointerEvent: {
    --- Create a new PointerEvent. `id` should match the original event ID for proper tracking.
    --- ```lua
    --- -- Forward to child artboard in local coordinates:
    --- local childEvent = PointerEvent.new(event.id, localPos)
    --- childArtboard:pointerDown(childEvent)
    --- ```
    new: (id: number, position: Vector) -> PointerEvent,
}

--- Phase of a keyboard interaction in the current Editor reference.
--- Current Editor reference and released source agree on these phases.
export type KeyPhase = "down" | "repeat" | "up"

--- Keyboard payload exposed by the current Editor reference.
declare extern type KeyboardEvent with
    --- Claim this event. Pass true to let subsequent listeners see it too.
    function hit(self, isTranslucent: boolean?): ()
    --- Numeric Rive key code for the key that changed.
    key: number
    --- True when Shift was held.
    shift: boolean
    --- True when Control was held.
    control: boolean
    --- True when Alt/Option was held.
    alt: boolean
    --- True when Command/Meta was held.
    meta: boolean
    --- `"down"` for key press, `"repeat"` for key repeat, `"up"` for release.
    phase: KeyPhase
end

--- Legacy name retained as an exact alias of `KeyboardEvent`.
export type KeyboardInvocation = KeyboardEvent

--- Wheel/trackpad gesture phase. Direct touch uses PointerEvent instead.
export type ScrollPhase = "begin" | "update" | "end" | "momentum" | "inertiaCancel"

--- Local-space wheel or trackpad event delivered to pointerScroll.
declare extern type ScrollEvent with
    id: number
    position: Vector
    delta: Vector
    phase: ScrollPhase
    precise: boolean
    timeStamp: number
    --- Claim this scroll; an unclaimed event passes to content behind it.
    function hit(self): ()
end

declare ScrollEvent: {
    --- Defaults: update phase, false precise, zero timestamp.
    new: (id: number, position: Vector, delta: Vector, phase: ScrollPhase?, precise: boolean?, timeStamp: number?) -> ScrollEvent,
}

--- Text input payload. This is text after keyboard layout/input-method handling.
--- Current Editor reference and released source expose the text payload;
--- this declaration does not prove target-host keyboard/IME dispatch.
declare extern type TextInput with
    --- Claim this event. Pass true to let subsequent listeners see it too.
    function hit(self, isTranslucent: boolean?): ()
    text: string
end

--- Legacy name retained as an exact alias of `TextInput`.
export type TextInputInvocation = TextInput

--- Focus-change payload for listener actions. The wrapper was first verified
--- at runtime-v0.1.344 and remains in the Web 2.61.0 source/reference surface.
declare extern type FocusEvent with
    isFocus: boolean
end

--- Legacy name retained as an exact alias of `FocusEvent`.
export type FocusInvocation = FocusEvent

--- Reported-event payload. The released wrapper and current Editor reference
--- expose the elapsed time since the reporting keyframe (zero for listeners).
declare extern type ReportedEvent with
    delaySeconds: number
end

--- Compatible legacy name. Older Editor references were opaque; the current
--- source/reference payload now agrees, so both names expose delaySeconds.
export type ReportedEventInvocation = ReportedEvent

--- ViewModel-change payload for listener actions. The current Editor reference
--- retains this event as an opaque payload.
declare extern type ViewModelChange with
end

--- Legacy name retained as an exact alias of `ViewModelChange`.
export type ViewModelChangeInvocation = ViewModelChange

--- Mapping mode reported by current Rive gamepad event payloads.
export type GamepadMappingKind = "standard" | "unknown"

--- Full gamepad state supplied when a device is connected.
--- Source/reference coverage does not establish actual device delivery in a
--- particular host; hardware dispatch remains a separate live check.
declare extern type GamepadConnected with
    deviceId: number
    buttonMask: number
    buttons: { number }
    axes: { number }
    isStandardMapping: boolean
    mapping: GamepadMappingKind
    gamepadMapping: number
    function buttonPressed(self, index: number): boolean
    function buttonValue(self, index: number): number
    function axis(self, index: number): number
    west: boolean
    south: boolean
    north: boolean
    east: boolean
    leftShoulder: boolean
    rightShoulder: boolean
    back: boolean
    forward: boolean
    leftStickButton: boolean
    rightStickButton: boolean
    dpadUp: boolean
    dpadDown: boolean
    dpadLeft: boolean
    dpadRight: boolean
    start: boolean
    leftStick: Vector
    rightStick: Vector
    leftTrigger: number
    rightTrigger: number
    leftTriggerPressed: boolean
    rightTriggerPressed: boolean
end

--- Full post-update gamepad state plus the field changed by this event.
declare extern type GamepadEvent with
    changeKind: string
    changeIndex: number
    changeValue: number
    hasStandardButtonIntent: boolean
    hasStandardAxisIntent: boolean
    intentButton: string?
    intentAxis: string?
    deviceId: number
    buttonMask: number
    buttons: { number }
    axes: { number }
    isStandardMapping: boolean
    mapping: GamepadMappingKind
    gamepadMapping: number
    function buttonPressed(self, index: number): boolean
    function buttonValue(self, index: number): number
    function axis(self, index: number): number
    west: boolean
    south: boolean
    north: boolean
    east: boolean
    leftShoulder: boolean
    rightShoulder: boolean
    back: boolean
    forward: boolean
    leftStickButton: boolean
    rightStickButton: boolean
    dpadUp: boolean
    dpadDown: boolean
    dpadLeft: boolean
    dpadRight: boolean
    start: boolean
    leftStick: Vector
    rightStick: Vector
    leftTrigger: number
    rightTrigger: number
    leftTriggerPressed: boolean
    rightTriggerPressed: boolean
end

--- Device identifier supplied when a gamepad is disconnected.
declare extern type GamepadDisconnected with
    deviceId: number
end

--- Empty payload for listener actions that did not carry event data. The
--- current Editor reference keeps this payload opaque.
declare extern type NoneEvent with
end

--- Legacy name retained as an exact alias of `NoneEvent`.
export type NoneInvocation = NoneEvent

--- Context payload passed to `ListenerAction.performAction()`.
---
--- Listener actions can be triggered by different event kinds. Use the
--- `is...()` guard before reading a payload through the matching `as...()`
--- accessor.
--- Current Editor reference and Web 2.61.0 supply the event-specific
--- dispatch wrappers below. Static types do not establish event delivery.
declare extern type ListenerContext with
    --- True when this listener action was triggered by a pointer event.
    function isPointerEvent(self): boolean
    --- Pointer event payload, or nil when the context is not a pointer event.
    function asPointerEvent(self): PointerEvent?

    --- True when this listener action was triggered by a keyboard event.
    function isKeyboardEvent(self): boolean
    --- Keyboard event payload, or nil when the context is not a keyboard event.
    function asKeyboardEvent(self): KeyboardEvent?

    --- True when this listener action was triggered by text input.
    function isTextInput(self): boolean
    --- Text input payload, or nil when the context is not text input.
    function asTextInput(self): TextInput?

    --- True when this listener action was triggered by focus change.
    function isFocus(self): boolean
    --- Focus payload, or nil when the context is not a focus event.
    function asFocus(self): FocusEvent?

    --- True when this listener action was triggered by a reported event.
    function isReportedEvent(self): boolean
    --- Reported-event payload, or nil when the context is not a reported event.
    function asReportedEvent(self): ReportedEvent?

    --- True when this listener action was triggered by a ViewModel change.
    function isViewModelChange(self): boolean
    --- ViewModel-change payload, or nil when the context is not a ViewModel change.
    function asViewModelChange(self): ViewModelChange?

    --- True when the listener carries a gamepad-connected payload.
    function isGamepadConnected(self): boolean
    --- Connected-gamepad payload, or nil for another listener kind.
    function asGamepadConnected(self): GamepadConnected?
    --- True when the listener carries an incremental gamepad event.
    function isGamepadEvent(self): boolean
    --- Incremental gamepad payload, or nil for another listener kind.
    function asGamepadEvent(self): GamepadEvent?
    --- True when the listener carries a gamepad-disconnected payload.
    function isGamepadDisconnected(self): boolean
    --- Disconnected-gamepad payload, or nil for another listener kind.
    function asGamepadDisconnected(self): GamepadDisconnected?

    --- True when the listener context has no event payload.
    function isNone(self): boolean
    --- Empty payload, or nil when the context has another payload kind.
    function asNone(self): NoneEvent?
end

--- **A function called when a trigger fires.** Used with PropertyTrigger listeners.
--- Receives an optional argument with trigger data.
export type Trigger = (any) -> ()

-- =============================================================================
-- CONTEXT & DATA BINDING
-- =============================================================================

--- **Pattern for adding/removing change callbacks** on a Property.
---
--- Two ways to add a listener:
--- ```lua
--- -- Simple: just a callback function
--- score:addListener(function()
---     print("Score changed to:", score.value)
--- end)
---
--- -- Bound: pass self so the callback can access your script's fields
--- score:addListener(self, function(self)
---     self.display.value = tostring(self.score.value)
--- end)
--- ```
---
--- Remove with the same pattern:
--- ```lua
--- score:removeListener(myCallback)
--- ```
export type Listener<T> =
    (<K>(self: T, obj: K, callback: (K) -> ()) -> ())
    & ((self: T, callback: () -> ()) -> ())

--- **A live value connected to the Rive editor.** Read it, write it, listen for changes.
---
--- Properties are the bridge between your script and the Rive editor's ViewModel.
--- When the editor changes a value, your listener fires. When your script changes
--- `.value`, the editor UI updates automatically.
---
--- **Reading and writing:**
--- ```lua
--- local score = viewModel:getNumber("score")
--- print(score.value)   -- read the current value
--- score.value = 42     -- change it (editor updates immediately)
--- ```
---
--- **Reacting to changes (listeners):**
--- ```lua
--- score:addListener(function()
---     print("Score is now:", score.value)
--- end)
--- ```
export type Property<T> = {
    --- **The current value.** Read it to get the value, write it to change it.
    --- Changes are immediately visible in the Rive editor.
    value: T,
    --- **Get notified when this value changes.** Your callback runs every time
    --- the value is updated — whether by your script or by the editor.
    addListener: Listener<Property<T>>,
    --- **Stop listening** for changes. Pass the same callback you gave to addListener.
    removeListener: Listener<Property<T>>,
}

--- **A number property** from the ViewModel. Read/write via `.value`.
--- ```lua
--- local speed = vm:getNumber("speed")
--- speed.value = 5.0  -- set it
--- print(speed.value)  -- read it
--- ```
export type PropertyNumber = Property<number>

--- **A text property** from the ViewModel. Read/write via `.value`.
--- ```lua
--- local name = vm:getString("playerName")
--- name.value = "Player 1"
--- ```
export type PropertyString = Property<string>

--- **A true/false property** from the ViewModel. Read/write via `.value`.
--- ```lua
--- local active = vm:getBoolean("isActive")
--- if active.value then print("It's on!") end
--- ```
export type PropertyBoolean = Property<boolean>

--- **A color property** from the ViewModel. Read/write via `.value`.
--- ```lua
--- local tint = vm:getColor("tintColor")
--- tint.value = Color.rgb(255, 0, 0)  -- change to red
--- ```
export type PropertyColor = Property<Color>

--- **An image property** from the ViewModel. Read/write via `.value`.
--- The value is an `Image` asset or nil when no image is assigned.
--- ```lua
--- local portrait = vm:getImage("portrait")
--- if portrait and portrait.value then
---     renderer:drawImage(portrait.value, sampler, "srcOver", 1)
--- end
--- ```
export type PropertyImage = Property<Image?>

--- A font asset property. Reads may be nil. The runtime setter requires a
--- non-null Font; this shared read/write Property type cannot reject nil
--- writes statically. Guard reads and assign a concrete replacement Font.
export type PropertyFont = Property<Font?>

--- A blob asset property. The value accepts an opaque `Blob`, a string, a
--- Luau buffer, or nil; empty strings/buffers represent an empty Blob.
export type PropertyBlob = Property<Blob | string | buffer | nil>

--- Trigger property. Call fire() to trigger, addListener() to react.
---
--- **Example:**
--- ```lua
--- local btn = viewModel:getTrigger("onButtonPress")
--- btn:addListener(function()
---     print("Button pressed!")
--- end)
--- -- To fire programmatically:
--- btn:fire()
--- ```
export type PropertyTrigger = {
    fire: (self: PropertyTrigger) -> (),
    addListener: Listener<PropertyTrigger>,
    removeListener: Listener<PropertyTrigger>,
}

--- **Array of valid enum option strings.** Get from `enumProperty:values()`.
--- Use `#options` for count, `options[1]` through `options[#options]` for values.
--- ```lua
--- local options = theme:values()
--- for i = 1, #options do print(i, options[i]) end
--- ```
export type EnumValues = {
    [number]: string,
    __len: (self: EnumValues) -> number,
}

--- Property holding an enum string value. Call values() to get all valid options.
---
--- **Example:**
--- ```lua
--- local theme = viewModel:getEnum("theme")
--- local options = theme:values()
--- for i = 1, #options do print(options[i]) end
--- theme.value = options[1]  -- set to first option
--- ```
export type PropertyEnum = Property<string> & {
    values: (self: PropertyEnum) -> EnumValues,
}

--- ViewModel data binding interface. Connect to editor-defined properties by name.
---
--- Get properties with type-specific getters. Each returns nil if the property
--- doesn't exist on this ViewModel.
---
--- **Example:**
--- ```lua
--- function init(self, context)
---     local vm = context:viewModel()
---     if vm then
---         self.score = vm:getNumber("score")
---         self.name = vm:getString("playerName")
---         self.active = vm:getBoolean("isActive")
---         self.tint = vm:getColor("tintColor")
---         self.items = vm:getList("inventory")
---     end
---     return true
--- end
--- ```
declare extern type ViewModel with
    --- Name of this ViewModel definition. The current Editor reference marks
    --- this field Coming soon; Web 2.61.0 does not expose it as a
    --- dedicated property, so analyzer acceptance is not runtime proof.
    name: string
    --- Get a number property by name. Returns nil if not found.
    --- ```lua
    --- local speed = vm:getNumber("speed")
    --- if speed then print(speed.value) end
    --- ```
    function getNumber(self, name: string): PropertyNumber?
    --- Get a string property by name. Returns nil if not found.
    function getString(self, name: string): PropertyString?
    --- Get a boolean property by name. Returns nil if not found.
    function getBoolean(self, name: string): PropertyBoolean?
    --- Get a color property by name. Returns nil if not found.
    function getColor(self, name: string): PropertyColor?
    --- Get a trigger property by name. Returns nil if not found.
    --- ```lua
    --- local btn = vm:getTrigger("onClick")
    --- btn:addListener(function() print("Clicked!") end)
    --- ```
    function getTrigger(self, name: string): PropertyTrigger?
    --- Get a list property (array of ViewModels) by name. Returns nil if not found.
    --- ```lua
    --- local list = vm:getList("items")
    --- if list then
    ---     for i = 1, list.length do ... end
    --- end
    --- ```
    function getList(self, name: string): PropertyList?
    --- Get a nested ViewModel property by name. Returns nil if not found.
    function getViewModel(self, name: string): PropertyViewModel?
    --- Get an enum property by name. Returns nil if not found.
    function getEnum(self, name: string): PropertyEnum?
    --- Get this item's ViewModel-list index. Returns -1 when not in a list.
    function getIndex(self): number
    --- Get an image property by name. Returns nil if not found.
    function getImage(self, name: string): PropertyImage?
    --- Get a font property by name. Returns nil if not found.
    function getFont(self, name: string): PropertyFont?
    --- Get a blob property by name. Returns nil if not found.
    function getBlob(self, name: string): PropertyBlob?
    --- Assign a BindableArtboard to the property's value, or nil to clear it.
    function getArtboard(self, name: string): Property<BindableArtboard?>?
    --- Create an independent copy of this ViewModel. Pass an optional named
    --- template instance; an unknown name falls back to the default instance.
    --- Changes to the copy won't affect the original.
    function instance(self, instanceName: string?): ViewModel
end

--- **A dynamic list of ViewModel items** — like an array you can add to, remove from, and reorder.
---
--- Get from `vm:getList("name")`. Each item in the list is a ViewModel with its own properties.
--- Think of it like a to-do list, inventory, or any repeating collection.
---
--- **Adding items:**
--- ```lua
--- local list = vm:getList("items")
--- local template = vm:getViewModel("itemTemplate")
--- local newItem = template.value:instance()  -- create a copy
--- list:push(newItem)  -- add to the end
--- ```
---
--- **Reading items:**
--- ```lua
--- for i = 1, list.length do
---     local item = list[i]  -- access by index
---     print(item:getString("name").value)
--- end
--- ```
---
--- **Removing items:**
--- ```lua
--- list:pop()    -- remove last item
--- list:shift()  -- remove first item
--- list:removeAt(3)
--- list:removeAllOf(template)
--- list:clear()
--- ```
export type PropertyList = {
    --- **How many items** are in the list.
    length: number,
    --- **Access items by index.** `list[1]` is the first item. Index starts at 1 (Luau style).
    [number]: ViewModel,
    --- **Add an item to the end** of the list.
    push: (self: PropertyList, vm: ViewModel) -> (),
    --- **Insert an item at a specific position.** Existing items shift forward.
    insert: (self: PropertyList, vm: ViewModel, index: number) -> (),
    --- **Swap two items' positions** in the list. Useful for reordering.
    swap: (self: PropertyList, index1: number, index2: number) -> (),
    --- **Remove one matching item** from the list.
    remove: (self: PropertyList, vm: ViewModel) -> (),
    --- **Remove the item at a 1-based index.** Runtime errors if the index is out of range.
    removeAt: (self: PropertyList, index: number) -> (),
    --- **Remove every item backed by the same ViewModel instance.**
    removeAllOf: (self: PropertyList, vm: ViewModel) -> (),
    --- **Remove all items** from the list.
    clear: (self: PropertyList) -> (),
    --- **Remove and return the last item.** Returns nil if the list is empty.
    pop: (self: PropertyList) -> ViewModel?,
    --- **Remove and return the first item.** Remaining items shift back.
    shift: (self: PropertyList) -> ViewModel?,
    --- **Get notified when items are added, removed, or reordered.**
    addListener: Listener<PropertyList>,
    --- **Stop listening** for list changes.
    removeListener: Listener<PropertyList>,
}

--- **A reference to a nested ViewModel** inside another ViewModel.
--- Access the actual ViewModel through `.value`.
--- ```lua
--- local nested = vm:getViewModel("playerStats")
--- local hp = nested.value:getNumber("health")
--- print(hp.value)
--- ```
export type PropertyViewModel = {
    --- Read or replace the nested ViewModel. Ownership and cycle checks run at runtime.
    value: ViewModel,
}

--- **Navigate up the ViewModel hierarchy.** Useful when a script is on a
--- nested artboard but needs to access data from a parent artboard.
---
--- ```lua
--- local dc = context:dataContext()
--- -- Walk up to find the parent's ViewModel:
--- local parentDC = dc:parent()
--- if parentDC then
---     local parentVM = parentDC:viewModel()
--- end
--- ```
declare extern type DataContext with
    --- **Go up one level** in the ViewModel hierarchy.
    --- Returns nil if you're already at the root (top level).
    function parent(self): DataContext?
    --- **Get the ViewModel at this level.** Returns nil if no ViewModel is bound here.
    function viewModel(self): ViewModel?
end

--- Options for `context:canvas()`.
--- Omit the table or pass zero width/height when a Layout script needs to
--- create a deferred canvas and size it later with `canvas:resize(width, height)`.
export type CanvasOptions = {
    width: number?,
    height: number?,
}

--- Options for `canvas:beginFrame()`.
export type CanvasFrameOptions = {
    --- ARGB integer clear color. Use `0x00000000` for transparent black.
    clearColor: number?,
}

--- Options for `context:gpuCanvas()`.
--- Omit the table or pass zero width/height when the final layout size is not
--- known in `init`; call `gpuCanvas:resize(width, height)` later.
export type GPUCanvasOptions = {
    width: number?,
    height: number?,
}

--- Decoded image pixels returned by `context:decodeImage(blob.data)`.
export type DecodedImage = {
    data: buffer,
    width: number,
    height: number,
}

--- Runtime GPU capability report returned by `context:features()`.
export type GPUFeatures = {
    --- BC compressed texture family support.
    bc: boolean,
    --- ETC2 compressed texture family support.
    etc2: boolean,
    --- ASTC compressed texture family support.
    astc: boolean,
    maxTextureSize2D: number,
    maxTextureSizeCube: number,
    maxTextureSize3D: number,
    anisotropicFiltering: boolean,
    texture3D: boolean,
    --- Web 2.61.0 source. Check before rendering to a slice of a 3D texture.
    --- Texture sampling support alone does not establish this capability.
    depthSlice: boolean,
    textureArrays: boolean,
    colorBufferFloat: boolean,
    colorBufferHalfFloat: boolean,
    perTargetBlend: boolean,
    perTargetWriteMask: boolean,
    drawBaseInstance: boolean,
    depthBiasClamp: boolean,
    maxColorAttachments: number,
    maxUniformBufferSize: number,
    maxSamplers: number,
    maxSamples: number,
    --- Dynamic uniform buffer offsets must be multiples of this alignment.
    minUniformBufferOffsetAlignment: number,
    --- True when a shader can read individual samples of a multisampled texture.
    multisampledTextureRead: boolean,
}

--- Color texture formats accepted by GPU textures, pipelines, and canvas views.
export type ColorFormat =
    "r8unorm" | "rg8unorm" | "rgba8unorm" | "bgra8unorm"
    | "rgba16float" | "rg16float" | "r16float"
    | "rgba32float" | "rgb10a2unorm" | "rg11b10ufloat"

--- Depth and stencil texture formats.
export type DepthFormat =
    "depth16unorm" | "depth24plus-stencil8"
    | "depth32float" | "depth32float-stencil8"

--- Compressed texture formats. Check `context:features()` before using one.
export type CompressedFormat =
    "bc1-rgba-unorm" | "bc3-rgba-unorm" | "bc7-rgba-unorm"
    | "etc2-rgb8unorm" | "etc2-rgba8unorm"
    | "astc-4x4-unorm" | "astc-6x6-unorm" | "astc-8x8-unorm"

export type TextureFormat = ColorFormat | DepthFormat | CompressedFormat
export type TextureType = "2d" | "cube" | "3d" | "2d-array"
export type BufferUsage = "vertex" | "index" | "uniform"
export type BufferUsageArg = BufferUsage | { BufferUsage }
export type CompareFunction =
    "never" | "less" | "equal" | "less-equal"
    | "greater" | "not-equal" | "greater-equal" | "always"
export type Filter = "nearest" | "linear"
export type WrapMode = "repeat" | "mirror-repeat" | "clamp-to-edge"
export type VertexFormat =
    "float32" | "float32x2" | "float32x3" | "float32x4"
    | "uint8x4" | "unorm8x4" | "snorm8x4"
    | "float16x2" | "float16x4"
export type CullMode = "none" | "front" | "back"
export type PrimitiveTopology =
    "triangle-list" | "triangle-strip" | "line-list" | "line-strip" | "point-list"
export type BlendFactor =
    "zero" | "one" | "src" | "one-minus-src"
    | "src-alpha" | "one-minus-src-alpha"
    | "dst" | "one-minus-dst"
    | "dst-alpha" | "one-minus-dst-alpha"
    | "src-alpha-saturated" | "constant" | "one-minus-constant"
export type BlendOp = "add" | "subtract" | "reverse-subtract" | "min" | "max"
export type FaceWinding = "cw" | "ccw"
export type StencilOp =
    "keep" | "zero" | "replace" | "increment-clamp" | "decrement-clamp"
    | "invert" | "increment-wrap" | "decrement-wrap"
export type LoadOp = "clear" | "load"
export type StoreOp = "store" | "discard"

--- Four clear-color channels in `0..1` order: red, green, blue, alpha.
export type GPUColor = { number }

--- GPU buffer descriptor. Use immutable buffers for static vertex or index data.
export type GPUBufferDesc = {
    size: number,
    usage: BufferUsageArg,
    data: buffer?,
    immutable: boolean?,
    label: string?,
}

export type GPUTextureDesc = {
    width: number,
    height: number,
    format: TextureFormat?,
    type: TextureType?,
    renderTarget: boolean?,
    mipmaps: number?,
    layers: number?,
    sampleCount: number?,
    label: string?,
}

export type GPUTextureViewDesc = {
    dimension: TextureType?,
    baseMipLevel: number?,
    mipCount: number?,
    baseLayer: number?,
    layerCount: number?,
}

export type GPUTextureUploadDesc = {
    data: buffer,
    width: number?,
    height: number?,
    depth: number?,
    x: number?,
    y: number?,
    z: number?,
    mipLevel: number?,
    layer: number?,
    bytesPerRow: number?,
    rowsPerImage: number?,
}

export type GPUSamplerDesc = {
    min: Filter?,
    mag: Filter?,
    mipmap: Filter?,
    wrapU: WrapMode?,
    wrapV: WrapMode?,
    wrapW: WrapMode?,
    compare: CompareFunction?,
    minLod: number?,
    maxLod: number?,
    maxAnisotropy: number?,
}

export type PipelineStage = Shader | {
    module: Shader,
    entryPoint: string?,
}

export type VertexAttribute = {
    --- WGSL `@location(N)`.
    slot: number,
    format: VertexFormat,
    offset: number?,
}

export type VertexBufferLayout = {
    stride: number,
    stepMode: ("vertex" | "instance")?,
    attributes: { VertexAttribute },
}

export type BlendState = {
    srcColor: BlendFactor?,
    dstColor: BlendFactor?,
    colorOp: BlendOp?,
    srcAlpha: BlendFactor?,
    dstAlpha: BlendFactor?,
    alphaOp: BlendOp?,
}

export type ColorTarget = {
    format: ColorFormat?,
    blend: BlendState?,
    --- Channel mask such as `"rgba"`, `"rgb"`, `"a"`, `"all"`, or `"none"`.
    writeMask: string?,
}

export type DepthStencilState = {
    format: DepthFormat?,
    compare: CompareFunction?,
    write: boolean?,
    depthBias: number?,
    depthBiasSlopeScale: number?,
    depthBiasClamp: number?,
}

export type StencilFaceState = {
    compare: CompareFunction?,
    failOp: StencilOp?,
    depthFailOp: StencilOp?,
    passOp: StencilOp?,
}

export type GPUPipelineDesc = {
    vertex: PipelineStage,
    fragment: PipelineStage?,
    vertexLayout: { VertexBufferLayout },
    bindGroupLayouts: { GPUBindGroupLayout }?,
    colorTargets: { ColorTarget }?,
    depthStencil: DepthStencilState?,
    stencilFront: StencilFaceState?,
    stencilBack: StencilFaceState?,
    stencilReadMask: number?,
    stencilWriteMask: number?,
    cullMode: CullMode?,
    winding: FaceWinding?,
    topology: PrimitiveTopology?,
    sampleCount: number?,
}

export type GPUBindGroupLayoutDesc = {
    shader: Shader,
    --- Optional separate shader carrying the fragment stage. Accepted
    --- Web 2.61.0 merges its binding map with `shader`.
    fragment: Shader?,
    groupIndex: number,
    dynamicUBOs: { number }?,
    label: string?,
}

export type UBOEntry = {
    slot: number,
    buffer: GPUBuffer,
    offset: number?,
    size: number?,
}

export type TextureEntry = {
    slot: number,
    view: GPUTextureView,
}

export type SamplerEntry = {
    slot: number,
    sampler: GPUSampler,
}

export type GPUBindGroupDesc = {
    layout: GPUBindGroupLayout,
    ubos: { UBOEntry }?,
    textures: { TextureEntry }?,
    samplers: { SamplerEntry }?,
}

export type ColorAttachment = {
    --- For 3D views only. Use a zero-based whole slice within this mip's depth.
    --- Check features().depthSlice first. Bounds and support are checked at runtime.
    depthSlice: number?,
    --- Omit to draw directly into the receiving `GPUCanvas`.
    view: GPUTextureView?,
    --- MSAA resolve target. Usually `gpuCanvas:colorView()`.
    resolveTarget: GPUTextureView?,
    loadOp: LoadOp?,
    storeOp: StoreOp,
    clearColor: GPUColor?,
}

export type DepthStencilAttachment = {
    view: GPUTextureView,
    depthLoadOp: LoadOp?,
    depthStoreOp: StoreOp,
    depthClearValue: number?,
}

export type RenderPassDesc = {
    color: { ColorAttachment }?,
    depthStencil: DepthStencilAttachment?,
}

--- Promise status string returned by `promise:getStatus()`.
export type PromiseStatus = "Pending" | "Fulfilled" | "Rejected" | "Cancelled"

--- Lightweight Promise used by async runtime APIs such as `context:decodeImage()`.
export type Promise<T = any> = {
    andThen: (self: any, onFulfilled: ((T) -> any)?, onRejected: ((any) -> any)?) -> any,
    catch: (self: any, onRejected: (any) -> any) -> any,
    finally: (self: any, callback: () -> ()) -> any,
    cancel: (self: any) -> any,
    onCancel: (self: any, callback: () -> ()) -> any,
    getStatus: (self: any) -> PromiseStatus,
}

--- Create and combine runtime promises.
declare Promise: {
    resolve: <T>(value: T?) -> Promise<T?>,
    reject: (reason: any) -> Promise<never>,
    all: <T>(promises: { Promise<T> }) -> Promise<{ T }>,
    new: <T>(executor: (resolve: (T) -> (), reject: (any) -> (), onCancel: ((() -> ()) -> ())) -> ()) -> Promise<T>,
}

--- Wait for a Promise inside an `async()` coroutine. Returns success plus value/error.
declare function await<T>(promise: Promise<T>): (boolean, T)

--- Run a function in a coroutine and return a Promise for its result.
declare function async<T>(callback: () -> (T | Promise<T>)): Promise<T>

--- Offscreen Rive canvas. Draw normal Rive vector content into it with
--- `beginFrame()` / `endFrame()`, then composite `canvas.image`.
declare extern type Canvas with
    --- Nil while a deferred canvas has not been sized.
    image: Image?
    width: number
    height: number
    function beginFrame(self, options: CanvasFrameOptions?): Renderer
    function endFrame(self): ()
    function resize(self, width: number, height: number): ()
end

--- Compiled WGSL shader asset loaded from the Rive file.
---
--- Get one with `context:shader("asset_name")` using the shader asset name
--- without the `.wgsl` extension. A `Shader` is an opaque GPU module; use it in
--- `GPUPipeline.new()` as a bare stage or `{ module = shader, entryPoint = "vsMain" }`.
declare extern type Shader with
end

--- Create and update GPU memory for vertices, indices, or uniforms.
declare extern type GPUBuffer with
    size: number
    --- Upload bytes into a mutable buffer. Immutable buffers cannot be written after creation.
    --- `destinationOffset`, `sourceOffset`, and `byteLength` are optional; both
    --- source and destination ranges are validated by the runtime.
    function write(self, data: buffer, destinationOffset: number?, sourceOffset: number?, byteLength: number?): ()
end

declare GPUBuffer: {
    --- Create a GPU buffer. `usage` is usually `"vertex"`, `"index"`, or `"uniform"`.
    new: (descriptor: GPUBufferDesc) -> GPUBuffer,
}

--- View into a GPU texture or canvas backing store.
declare extern type GPUTextureView with
    format: TextureFormat
end

--- GPU texture for sampling, render targets, depth buffers, arrays, cubes, or 3D textures.
declare extern type GPUTexture with
    width: number
    height: number
    format: TextureFormat
    function view(self, descriptor: GPUTextureViewDesc?): GPUTextureView
    function upload(self, descriptor: GPUTextureUploadDesc): ()
end

declare GPUTexture: {
    --- Create a GPU texture. Set `renderTarget = true` when the texture will be drawn into.
    new: (descriptor: GPUTextureDesc) -> GPUTexture,
}

--- GPU sampler describing filtering and wrapping for shader texture reads.
declare extern type GPUSampler with
end

declare GPUSampler: {
    new: (descriptor: GPUSamplerDesc?) -> GPUSampler,
}

--- Bind group layout reflected from a shader's WGSL `@group(index)` bindings.
declare extern type GPUBindGroupLayout with
end

declare GPUBindGroupLayout: {
    new: (descriptor: GPUBindGroupLayoutDesc) -> GPUBindGroupLayout,
}

--- Runtime bundle of buffers, textures, and samplers bound to shader slots.
declare extern type GPUBindGroup with
end

declare GPUBindGroup: {
    new: (descriptor: GPUBindGroupDesc) -> GPUBindGroup,
}

--- Compiled GPU pipeline: shader stages plus vertex layout, color/depth state, and topology.
declare extern type GPUPipeline with
    function getBindGroupLayout(self, index: number): GPUBindGroupLayout
end

declare GPUPipeline: {
    new: (descriptor: GPUPipelineDesc) -> GPUPipeline,
}

--- Active GPU render pass. Set a pipeline, bind buffers/resources, draw, then finish.
declare extern type GPURenderPass with
    function setPipeline(self, pipeline: GPUPipeline): ()
    function setVertexBuffer(self, slot: number, buffer: GPUBuffer): ()
    function setIndexBuffer(self, buffer: GPUBuffer, indexFormat: ("uint16" | "uint32")?): ()
    function setBindGroup(self, index: number, group: GPUBindGroup, dynamicOffsets: { number }?): ()
    function setViewport(self, x: number, y: number, width: number, height: number): ()
    function setScissorRect(self, x: number, y: number, width: number, height: number): ()
    function setStencilReference(self, reference: number): ()
    function setBlendColor(self, r: number, g: number, b: number, a: number): ()
    function draw(self, vertexCount: number, instanceCount: number?, firstVertex: number?, firstInstance: number?): ()
    function drawIndexed(self, indexCount: number, instanceCount: number?, firstIndex: number?, baseVertex: number?, firstInstance: number?): ()
    function finish(self): ()
end

--- GPU-backed offscreen canvas for custom render passes.
declare extern type GPUCanvas with
    --- The rendered GPU canvas output as a normal Rive image.
    --- Composite this in `draw()` with `renderer:drawImage(gpuCanvas.image, sampler, "srcOver", opacity)`.
    --- Nil while a deferred canvas has not been sized.
    image: Image?
    width: number
    height: number
    format: ColorFormat
    function beginRenderPass(self, descriptor: RenderPassDesc): GPURenderPass
    function colorView(self): GPUTextureView
    function resize(self, width: number, height: number): ()
end

--- An ORE host render target. Unlike GPUCanvas it does not promise sampling
--- or retained contents. Target views are frame-scoped and may be nil.
declare extern type GPUTarget with
    width: number
    height: number
    format: ColorFormat
    sampleCount: number
    view: GPUTextureView?
    --- Call during draw and finish the pass. All attachments must have
    --- compatible formats/sample counts; a resized view must be reacquired.
    function beginRenderPass(self, descriptor: RenderPassDesc): GPURenderPass
end

--- An artboard property value. Own-file bindings have no independent data.
declare extern type BindableArtboard with
    name: string
    data: ViewModel?
end

--- Embedded file decoded on a ScriptNet build. Omit the name for the default artboard.
declare extern type RiveFile with
    artboardNames: { string }
    --- Get a new instance with its own optional ViewModel in .data.
    function artboard(self, name: string?): Artboard<ViewModel?>?
    --- Get a handle suitable for ViewModel:getArtboard() properties.
    function bindableArtboard(self, name: string?): BindableArtboard?
end

--- Optional ScriptNet request settings. Host policy controls allowed requests.
export type FetchOptions = {
    method: string?,
    headers: { [string]: string }?,
    body: (string | buffer)?,
    --- Non-negative timeout in milliseconds.
    timeout: number?,
}

declare extern type ReadableStreamReader with
    --- Read another chunk. Once done, value is absent.
    function read(self): Promise<{ done: boolean, value: buffer? }>
    function cancel(self): ()
end

declare extern type ReadableStream with
    locked: boolean
    --- A body has only one reader. A whole-body read also prevents streaming.
    function getReader(self): ReadableStreamReader
end

--- ScriptNet response. Choose one of text(), arrayBuffer() or a body reader.
declare extern type Response with
    status: number
    statusText: string
    ok: boolean
    url: string
    headers: { [string]: string }
    body: ReadableStream
    function header(self, name: string): string?
    function text(self): Promise<string>
    function arrayBuffer(self): Promise<buffer>
end

--- Requires a ScriptNet build and explicit host opt-in for network requests.
--- Web 2.61.0 WebGL2 exposed this global in a Chromium probe. Canvas did not.
declare function fetch(url: string, options: FetchOptions?): Promise<Response>

--- Runtime context passed to `init()`. Your bridge to the Rive editor.
---
--- Provides access to:
--- - **ViewModels** — data binding to editor properties
--- - **Assets** — images, blobs, audio files embedded in the .riv
--- - **Updates** — request re-evaluation with markNeedsUpdate()
---
--- **Example:**
--- ```lua
--- function init(self, context)
---     self.context = context
---     self.vm = context:viewModel()
---     self.logo = context:image("logo")
---     self.sound = context:audio("click")
---     return true  -- return false to disable this script
--- end
--- ```
declare extern type Context with
    --- The script's hosting artboard, if it belongs to a component.
    function artboard(self): ArtboardView?
    --- The script's transform node, when available.
    function node(self): NodeData?
    --- A binding from the script's own file. Omit the name for its default artboard.
    function bindableArtboard(self, name: string?): BindableArtboard?
    --- Requires a ScriptNet build. Decodes a nonempty buffer locally even with fetch disabled.
    --- The current implementation settles the promise on the calling thread.
    function decodeFile(self, data: buffer): Promise<RiveFile>
    --- Decode encoded image bytes to a drawable image using the host factory.
    function loadImage(self, data: buffer): Promise<Image>
    --- Log through the current Editor host. Use dot-call syntax:
    --- `context.log("message")`. The installed Editor reference exposes this
    --- on both script backends; released Web 2.61.0 source does not make
    --- a standalone Luau runtime claim for it.
    log: (message: string) -> ()
    --- Get the ViewModel bound to the artboard this script is on.
    --- Returns nil if no ViewModel is bound.
    function viewModel(self): ViewModel?
    --- Get the root ViewModel of the entire file. Useful for global settings.
    function rootViewModel(self): ViewModel?
    --- Get a named file-global ViewModel. Returns nil for unknown or non-global names.
    function globalViewModel(self, name: string): ViewModel?
    --- Return the names of all file-global ViewModels as a 1-indexed array.
    function globalViewModelNames(self): { string }
    --- Get the DataContext for hierarchy traversal.
    function dataContext(self): DataContext?
    --- Load an image asset by name. Returns nil if not found.
    --- ```lua
    --- local img = context:image("background")
    --- ```
    function image(self, name: string): Image?
    --- Get a font asset by name. Unknown or unavailable assets return nil.
    function font(self, name: string): Font?
    --- Load a blob (binary data) asset by name. Returns nil if not found.
    --- In an imported library, bare names resolve in library scope first;
    --- use `lib:LibraryLabel/path` to select a labeled library asset.
    function blob(self, name: string): Blob?
    --- Load an audio asset by name. Returns nil if not found.
    --- ```lua
    --- local snd = context:audio("click")
    --- Audio.play(snd)
    --- ```
    function audio(self, name: string): AudioSource?
    --- Create an offscreen Rive canvas for normal vector drawing.
    --- Omit the descriptor when a Layout script will size it later.
    function canvas(self, options: CanvasOptions?): Canvas
    --- Create a GPU canvas for custom shader render passes.
    --- Omit the descriptor when the canvas should be resized later in layout.
    function gpuCanvas(self, options: GPUCanvasOptions?): GPUCanvas
    --- Nil unless a recording ORE host exposes a target. This does not prove
    --- availability in every Editor build or Web renderer.
    function gpuTarget(self): GPUTarget?
    --- Return GPU feature limits. A recording context with an unknown replay
    --- device can raise an error here. Without ORE the fallback reports depthSlice false.
    function features(self): GPUFeatures
    --- Load a shader asset by name, without the `.wgsl` extension.
    --- In an imported library, bare names resolve in library scope first;
    --- use `lib:LibraryLabel/path` to select a labeled library asset.
    --- Returns nil if the shader is missing, not packaged, or unavailable in the current runtime channel.
    function shader(self, name: string): Shader?
    --- Asynchronously decode encoded image bytes into premultiplied RGBA pixels.
    function decodeImage(self, data: buffer): Promise<DecodedImage>
    --- Request that the runtime re-evaluate this script on the next frame.
    --- Call this when you change data that requires visual updates outside of advance().
    function markNeedsUpdate(self): ()
end

-- =============================================================================
-- ASSETS
-- =============================================================================

--- Variable font axis; OpenType tags are four-character strings.
export type FontAxis = {
    tag: string,
    min: number,
    default: number,
    max: number,
}

--- Font asset with metrics at one-point size. Context:font and Font.decode
--- may return nil. Decode/outlines and raw Text require WITH_RIVE_TEXT.
declare extern type Font with
    ascent: number
    descent: number
    capHeight: number
    xHeight: number
    weight: number
    isItalic: boolean
    axes: { FontAxis }
    features: { string }
    function lineHeight(self, size: number): number
    function hasGlyph(self, codepoint: number): boolean
    function axisValue(self, tag: string): number
    function withOptions(self, axes: { [string]: number }?, features: { [string]: number }?): Font
    function glyphPath(self, glyphId: number): Path
end

declare Font: {
    --- Decode TrueType/OpenType bytes; invalid data returns nil.
    decode: (bytes: buffer) -> Font?,
}

export type TextSizing = "autoWidth" | "autoHeight" | "fixed"
export type TextOverflow = "visible" | "hidden" | "clipped" | "ellipsis"
export type TextAlign = "left" | "right" | "center" | "start" | "end" | "justify"
export type TextWrap = "wrap" | "noWrap"
export type TextWordBreak = "breakWord" | "normal" | "breakAll"
export type TextOrigin = "top" | "baseline"
export type TextDirection = "auto" | "ltr" | "rtl"

export type TextRunStyle = {
    font: Font,
    size: number?,
    lineHeight: number?,
    letterSpacing: number?,
    paint: Paint?,
    foregroundColor: Color?,
    highlight: Paint?,
    underline: Paint?,
    strikethrough: Paint?,
}

--- One placed glyph. Reacquire glyph/line handles after changing the Text.
declare extern type Glyph with
    id: number
    font: Font
    size: number
    x: number
    y: number
    advance: number
    textIndex: number
    direction: "ltr" | "rtl"
    isColor: boolean
    transform: Mat2D
    function path(self): Path
end

--- A shaped line. Line/glyph indices and text positions are 1-based
--- codepoint indices, not bytes. Layout handles go stale when Text changes.
declare extern type TextLine with
    index: number
    x: number
    top: number
    baseline: number
    bottom: number
    width: number
    direction: "ltr" | "rtl"
    firstIndex: number
    lastIndex: number
    glyphCount: number
    function glyph(self, index: number): Glyph
    function glyphs(self): { Glyph }
    function __iter(self): ((TextLine, number) -> (number?, Glyph), TextLine, number)
end

--- Styled raw text with the runtime shaper (WITH_RIVE_TEXT). Source-confirmed
--- in Web 2.61.0; shaping, drawing and editor rollout require host execution.
declare extern type Text with
    sizing: TextSizing
    overflow: TextOverflow
    align: TextAlign
    wrap: TextWrap
    wordBreak: TextWordBreak
    origin: TextOrigin
    direction: TextDirection
    maxWidth: number
    maxHeight: number
    paragraphSpacing: number
    --- Runtime read-only values.
    length: number
    isEmpty: boolean
    lineCount: number
    function append(self, text: string, style: TextRunStyle): ()
    function clear(self): ()
    function draw(self, renderer: Renderer, paint: Paint?): ()
    --- Draw an inclusive range of 1-based lines, clamped to the available lines.
    function drawLines(self, renderer: Renderer, first: number, last: number, paint: Paint?): ()
    function bounds(self): (Vector, Vector)
    --- Out-of-range indices raise an error.
    function line(self, index: number): TextLine
    function lines(self): { TextLine }
    function hitTest(self, position: Vector): number
    --- The Web 2.61.0 wrapper returns no values when no visual caret exists. Public
    --- reference prose mentions nil but its non-null tuple is too narrow.
    function caret(self, index: number): (number?, number?, number?)
    function selectionRects(self, from: number, to: number): { { min: Vector, max: Vector } }
end

declare Text: {
    new: () -> Text,
}

declare Image: {
    --- Copy width * height * 4 premultiplied RGBA8 bytes. Creation can fail.
    fromPixels: (width: number, height: number, data: buffer) -> Image?,
}

--- Image asset or decoded image. Asset dimensions can be zero before decode.
---
--- Draw with `renderer:drawImage()` or `renderer:drawImageMesh()`.
---
--- **Example:**
--- ```lua
--- local img = context:image("logo")
--- local sampler = ImageSampler("clamp", "clamp", "bilinear")
--- if img then renderer:drawImage(img, sampler, "srcOver", 1.0) end
--- ```
declare extern type Image with
    --- Width of the image in pixels.
    width: number
    --- Height of the image in pixels.
    height: number
    --- Return a GPU texture view for sampling this image in a shader.
    --- Use it in `GPUBindGroup.new({ textures = {{ slot = N, view = image:view() }} })`.
    function view(self): GPUTextureView
end

--- **What happens when sampling outside the image bounds.**
---
--- - `"clamp"` — Stretches the edge pixels outward (most common).
--- - `"repeat"` — Tiles the image infinitely, like a pattern.
--- - `"mirror"` — Tiles the image but flips every other copy.
export type ImageWrap = "clamp" | "repeat" | "mirror"

--- **Image quality setting** — smooth or pixelated.
---
--- - `"bilinear"` — Smooth blending between pixels (best for photos and gradients).
--- - `"nearest"` — No blending, sharp pixels visible (best for pixel art).
export type ImageFilter = "bilinear" | "nearest"

--- Controls how images are sampled: wrapping behavior and filter quality.
---
--- **Example:**
--- ```lua
--- -- Smooth clamped sampling (most common):
--- local sampler = ImageSampler("clamp", "clamp", "bilinear")
--- -- Pixel-art tiling:
--- local tiled = ImageSampler("repeat", "repeat", "nearest")
--- ```
declare extern type ImageSampler with
end

--- **Create an ImageSampler** — controls image quality and tiling behavior.
---
--- ```lua
--- -- Most common: smooth, no tiling
--- local sampler = ImageSampler("clamp", "clamp", "bilinear")
---
--- -- Pixel art: sharp edges, tiled
--- local tiled = ImageSampler("repeat", "repeat", "nearest")
--- ```
declare ImageSampler: ((wrapX: ImageWrap, wrapY: ImageWrap, filter: ImageFilter) -> ImageSampler) & {
    --- **Create an ImageSampler** with wrapping and filtering settings.
    --- - `wrapX` / `wrapY` — What happens at edges: `"clamp"`, `"repeat"`, or `"mirror"`
    --- - `filter` — Quality: `"bilinear"` (smooth) or `"nearest"` (pixelated)
    new: (wrapX: ImageWrap, wrapY: ImageWrap, filter: ImageFilter) -> ImageSampler,
}

--- Binary data asset (fonts, JSON, custom data). Obtain via `context:blob(name)`.
---
--- **Example:**
--- ```lua
--- local b = context:blob("config")
--- if b then
---     print(b.name, b.size, "bytes")
---     -- Empty blobs have nil data in Web 2.61.0.
---     if b.data then
---         print(buffer.len(b.data))
---     end
--- end
--- ```
declare extern type Blob with
    --- Asset name.
    name: string
    --- Size in bytes.
    size: number
    --- Raw binary data as a Luau buffer. The accepted runtime returns nil for
    --- an empty payload; there is no `Blob:asString()` conversion helper.
    data: buffer?
end

--- **A sound file embedded in your .riv.** Load it with `context:audio("name")`,
--- then play it with `Audio.play(source)`.
---
--- AudioSource is just a reference to the audio data — it doesn't play by itself.
--- Think of it as a CD: you need a player (`Audio.play`) to hear it.
---
--- ```lua
--- function init(self, context)
---     self.clickSound = context:audio("click")
---     return true
--- end
---
--- function pointerDown(self, event)
---     event:hit()
---     Audio.play(self.clickSound)  -- play the sound!
--- end
--- ```
declare extern type AudioSource with
    --- Duration of the source in seconds. Confirmed by the released
    --- runtime-v0.1.344 Lua wrapper and retained at the selected boundary.
    duration: number
end

--- Playing audio instance. Control playback with stop(), seek(), volume.
---
--- **Example:**
--- ```lua
--- local sound = Audio.play(source)
--- sound.volume = 0.5
--- -- Later:
--- if sound:completed() then print("Done!") end
--- ```
declare extern type AudioSound with
    --- Playback volume (0.0 = silent, 1.0 = full volume). Read/write.
    volume: number
    --- Stop playback. Optional fade-out time in seconds.
    --- ```lua
    --- sound:stop(0.5)  -- fade out over 0.5 seconds
    --- ```
    function stop(self, fadeToStopTime: number?): ()
    --- Jump to a specific time in seconds.
    function seek(self, seconds: number): ()
    --- Jump to a specific sample frame.
    function seekFrame(self, frame: number): ()
    --- Returns true if playback has finished.
    function completed(self): boolean
    --- Current playback position in seconds.
    function time(self): number
    --- Current playback position in sample frames.
    function timeFrame(self): number
    --- Pause playback at the current position.
    function pause(self): ()
    --- Resume playback from the current position.
    function resume(self): ()
    --- Start or restart playback.
    function play(self): ()
end

-- =============================================================================
-- SCENE
-- =============================================================================

--- Timeline animation from the Rive editor. Get via `artboard:animation(name)`.
---
--- **Example:**
--- ```lua
--- local anim = artboard:animation("idle")
--- function advance(self, seconds)
---     anim:advance(seconds)  -- returns false when non-looping anim ends
---     return true
--- end
--- ```
declare extern type Animation with
    --- Total duration of the animation in seconds.
    duration: number
    --- Advance the animation by `deltaTime` seconds.
    --- Returns false when a non-looping animation reaches the end.
    function advance(self, deltaTime: number): boolean
    --- Jump to a specific time in seconds.
    function setTime(self, seconds: number): ()
    --- Jump to a specific frame number.
    function setTimeFrames(self, frames: number): ()
    --- Jump to a percentage of the animation (0.0 = start, 1.0 = end).
    function setTimePercentage(self, percent: number): ()
end

--- Rive artboard instance. The root container for all Rive content.
---
--- **Drawing:** Call `advance(dt)` then `draw(renderer)` each frame.
--- **Hierarchy:** Access nodes by name with `node(name)`.
--- **Pointer events:** Forward events for interactive state machines.
---
--- **Example:**
--- ```lua
--- type Parent = {
---     child: Input<Artboard<nil>>,
--- }
---
--- function init(self: Parent, context: Context)
---     return true
--- end
---
--- function advance(self: Parent, seconds: number)
---     self.child:advance(seconds)
---     return true
--- end
---
--- function draw(self: Parent, renderer: Renderer)
---     self.child:draw(renderer)
--- end
--- ```
--- Resolved once from an artboard's custom-property name table.
export type PropertyKey = number
--- Enumeration records exist only in WITH_RIVE_TOOLS hosts; the portable
--- Drawable below deliberately omits the tools-only properties() method.
export type DrawablePropertyKind = "number" | "boolean" | "string" | "color" | "enum" | "trigger"
export type DrawableProperty = { name: string, kind: DrawablePropertyKind }

--- Callback-scoped draw visitor handle. Do not retain it outside the visitor.
export type Drawable = {
    number: (self: Drawable, key: PropertyKey) -> number?,
    boolean: (self: Drawable, key: PropertyKey) -> boolean?,
    color: (self: Drawable, key: PropertyKey) -> Color?,
    string: (self: Drawable, key: PropertyKey) -> string?,
    draw: (self: Drawable, renderer: Renderer) -> (),
}

export type Artboard<T = nil> = {
    --- Artboard width in pixels (read/write).
    width: number,
    --- Artboard height in pixels (read/write).
    height: number,
    --- Whether the frame origin is used for rendering.
    frameOrigin: boolean,
    --- Associated ViewModel data (typed). Read-only.
    data: T,
    --- Draw the artboard's current state to the renderer.
    draw: (self: Artboard<T>, renderer: Renderer, visitor: ((context: any, drawable: Drawable, renderer: Renderer) -> ())?, context: any?) -> (),
    --- Return the artboard's active pass numbers in ascending order, including nested content.
    --- A scoped child draws its own passes inside the host's slot.
    drawingPasses: (self: Artboard<T>) -> { number },
    --- Draw one pass using the normal transforms and clips. The runtime checks -16 through 15.
    drawPass: (self: Artboard<T>, renderer: Renderer, pass: number) -> (),
    --- Draw with the file-scoped modulation key obtained from propertyKey.
    drawModulated: (self: Artboard<T>, renderer: Renderer, key: PropertyKey) -> (),
    propertyKey: (self: Artboard<T>, name: string) -> PropertyKey,
    --- Advance by seconds. A hosted artboard inherits the presenting artboard's display scale.
    --- True requests another advance.
    advance: (self: Artboard<T>, deltaTime: number) -> boolean,
    --- Create an independent copy of this artboard, optionally with a different ViewModel.
    --- ```lua
    --- local copy = artboard:instance()
    --- ```
    instance: (self: Artboard<T>, viewModel: ViewModel?) -> Artboard<T>,
    --- Get a named animation. Returns nil if not found.
    --- ```lua
    --- local anim = artboard:animation("bounce")
    --- ```
    animation: (self: Artboard<T>, name: string) -> Animation?,
    --- Get the bounding box as (min, max) Vectors.
    --- ```lua
    --- local min, max = artboard:bounds()
    --- local width = max.x - min.x
    --- ```
    bounds: (self: Artboard<T>) -> (Vector, Vector),
    --- Get a named node for reading/writing properties. Returns nil if not found.
    --- ```lua
    --- local shape = artboard:node("MyShape")
    --- if shape then shape.x = 100 end
    --- ```
    node: (self: Artboard<T>, name: string) -> NodeData?,
    --- Add this artboard's outline to a path, optionally transformed.
    addToPath: (self: Artboard<T>, path: Path, transform: Mat2D?) -> (),
    --- Handle a pointer-down event. Returns a hit result (0 = no hit).
    pointerDown: (self: Artboard<T>, event: PointerEvent) -> number,
    --- Handle a pointer-up event. Returns a hit result (0 = no hit).
    pointerUp: (self: Artboard<T>, event: PointerEvent) -> number,
    --- Handle a pointer-move event. Returns a hit result (0 = no hit).
    pointerMove: (self: Artboard<T>, event: PointerEvent) -> number,
    --- Handle a pointer-exit event. Returns a hit result (0 = no hit).
    pointerExit: (self: Artboard<T>, event: PointerEvent) -> number,
    --- Forward a wheel or trackpad event. A nonzero result means it was hit.
    pointerScroll: (self: Artboard<T>, event: ScrollEvent) -> number,
    --- Forward to the focused control. Unhandled Tab can move focus in the hosted artboard.
    keyboardEvent: (self: Artboard<T>, event: KeyboardEvent) -> boolean,
    --- Return true when a focused control accepted this input.
    textEvent: (self: Artboard<T>, event: TextInput) -> boolean,
    --- Forward a gamepad-connected event into this artboard's state machine.
    gamepadConnected: (self: Artboard<T>, event: GamepadConnected) -> number,
    --- Forward a gamepad state-change event into this artboard's state machine.
    gamepadEvent: (self: Artboard<T>, event: GamepadEvent) -> number,
    --- Forward a gamepad-disconnected event into this artboard's state machine.
    gamepadDisconnected: (self: Artboard<T>, event: GamepadDisconnected) -> number,
}

-- =============================================================================
-- AUDIO SYSTEM
-- =============================================================================

--- Global audio playback system. Play sounds, schedule playback, query timing.
---
--- **Example:**
--- ```lua
--- function init(self, context)
---     self.clickSound = context:audio("click")
---     return true
--- end
---
--- function pointerDown(self, event)
---     event:hit()
---     Audio.play(self.clickSound)
--- end
--- ```
declare Audio: {
    --- Current audio system time in seconds.
    time: () -> number,
    --- Audio sample rate (e.g. 44100, 48000).
    sampleRate: () -> number,
    --- Current audio system time in sample frames.
    timeFrame: () -> number,
    --- Play a sound immediately. Returns the AudioSound for volume/seek control.
    --- ```lua
    --- local sound = Audio.play(source)
    --- sound.volume = 0.5
    --- ```
    play: (source: AudioSource) -> AudioSound?,
    --- Play a sound at an absolute audio time (seconds).
    playAtTime: (source: AudioSource, time: number) -> AudioSound?,
    --- Play a sound after a delay (seconds from now).
    playInTime: (source: AudioSource, delay: number) -> AudioSound?,
    --- Play a sound at an absolute frame number.
    playAtFrame: (source: AudioSource, frame: number) -> AudioSound?,
    --- Play a sound after a delay in frames.
    playInFrame: (source: AudioSource, frames: number) -> AudioSound?,
}

-- =============================================================================
-- DATA VALUES (for Converters)
-- =============================================================================

--- **A value that can hold different types** — used in Converter scripts.
---
--- When you write a Converter, the input arrives as a DataValue. Since it could
--- be a number, string, boolean, or color, you check which type it is first:
---
--- ```lua
--- function convert(self, input)
---     if input:isNumber() then
---         return input.value * 2       -- it's a number, double it
---     elseif input:isString() then
---         return string.upper(input.value)  -- it's text, capitalize it
---     end
--- end
--- ```
declare extern type DataValue with
    --- **Is this a number?** Returns true if `.value` is a number type.
    function isNumber(self): boolean
    --- **Is this a string?** Returns true if `.value` is a text type.
    function isString(self): boolean
    --- **Is this a boolean?** Returns true if `.value` is true/false.
    function isBoolean(self): boolean
    --- **Is this a color?** Returns true if `.value` is a Color.
    function isColor(self): boolean
end

--- **A DataValue holding a number.** Read or write via `.value`.
---
--- ```lua
--- local dv = DataValue.number()
--- dv.value = 42
--- print(dv.value)  -- 42
--- ```
declare extern type DataValueNumber with
    --- **The number** stored in this DataValue (read/write).
    value: number
    --- Returns true (this IS a number DataValue).
    function isNumber(self): boolean
    --- Returns false (this is not a string).
    function isString(self): boolean
    --- Returns false (this is not a boolean).
    function isBoolean(self): boolean
    --- Returns false (this is not a color).
    function isColor(self): boolean
end

--- **A DataValue holding a string (text).** Read or write via `.value`.
---
--- ```lua
--- local dv = DataValue.string()
--- dv.value = "Hello"
--- ```
declare extern type DataValueString with
    --- **The text** stored in this DataValue (read/write).
    value: string
    --- Returns false (this is not a number).
    function isNumber(self): boolean
    --- Returns true (this IS a string DataValue).
    function isString(self): boolean
    --- Returns false (this is not a boolean).
    function isBoolean(self): boolean
    --- Returns false (this is not a color).
    function isColor(self): boolean
end

--- **A DataValue holding a boolean (true/false).** Read or write via `.value`.
---
--- ```lua
--- local dv = DataValue.boolean()
--- dv.value = true
--- ```
declare extern type DataValueBoolean with
    --- **The true/false value** stored in this DataValue (read/write).
    value: boolean
    --- Returns false (this is not a number).
    function isNumber(self): boolean
    --- Returns false (this is not a string).
    function isString(self): boolean
    --- Returns true (this IS a boolean DataValue).
    function isBoolean(self): boolean
    --- Returns false (this is not a color).
    function isColor(self): boolean
end

--- **A DataValue holding a Color.** Access the full color or individual channels.
---
--- ```lua
--- local dv = DataValue.color()
--- dv.value = Color.rgb(255, 0, 0)  -- set to red
--- dv.red = 128                      -- change just the red channel
--- print(dv.alpha)                   -- read the alpha channel
--- ```
declare extern type DataValueColor with
    --- **The full Color** stored in this DataValue (read/write).
    value: Color
    --- **Red channel** (0-255, read/write). 0 = no red, 255 = full red.
    red: number
    --- **Green channel** (0-255, read/write). 0 = no green, 255 = full green.
    green: number
    --- **Blue channel** (0-255, read/write). 0 = no blue, 255 = full blue.
    blue: number
    --- **Alpha (transparency) channel** (0-255, read/write). 0 = invisible, 255 = solid.
    alpha: number
    --- Returns false (this is not a number).
    function isNumber(self): boolean
    --- Returns false (this is not a string).
    function isString(self): boolean
    --- Returns false (this is not a boolean).
    function isBoolean(self): boolean
    --- Returns true (this IS a color DataValue).
    function isColor(self): boolean
end

--- **Create typed DataValues** for use in Converter scripts.
---
--- ```lua
--- local numVal = DataValue.number()   -- holds a number (starts at 0)
--- local strVal = DataValue.string()   -- holds text (starts at "")
--- local boolVal = DataValue.boolean() -- holds true/false (starts at false)
--- local colVal = DataValue.color()    -- holds a Color
--- ```
declare DataValue: {
    --- **Create a number DataValue** (starts at 0).
    number: () -> DataValueNumber,
    --- **Create a string DataValue** (starts at "").
    string: () -> DataValueString,
    --- **Create a boolean DataValue** (starts at false).
    boolean: () -> DataValueBoolean,
    --- **Create a color DataValue.**
    color: () -> DataValueColor,
}

-- =============================================================================
-- SCRIPT FRAMEWORK — Protocol Types
-- =============================================================================

-- These generic types define the script protocols available in Rive.
-- Each protocol specifies lifecycle methods that the Rive runtime calls.
-- Your script returns a factory function that creates instances of these protocols.

--- **A value controlled by the Rive editor** that your script can READ but not write.
---
--- Inputs are bound in the Rive editor UI — you drag a property to your script's input.
--- At runtime, the value appears directly on `self` (no `.value` needed).
---
--- **Supported types:** `Input<number>`, `Input<boolean>`, `Input<string>`, `Input<Color>`
---
--- **Example:**
--- ```lua
--- type MyNode = {
---     speed: Input<number>,    -- bound in Rive editor
---     label: Input<string>,    -- bound in Rive editor
--- }
---
--- function advance(self: MyNode, seconds: number): boolean
---     local s = self.speed     -- read the value directly (NOT .value)
---     print("Speed is:", s)
---     return true
--- end
--- ```
export type Input<T> = T

--- **A value your script provides** that the Editor can type-check.
---
--- The current Editor reference marks Output Coming soon, and
--- Web 2.61.0 has no distinct Output binding. Keep it as an annotation
--- surface without treating analyzer-clean output as execution evidence.
---
--- **Example:**
--- ```lua
--- type PlannedBindings = {
---     -- Type-only placeholder; Web 2.61.0 does not bind this field.
---     result: Output<number>,
--- }
--- ```
export type Output<T> = T

--- Node script protocol — the most common script type.
---
--- **Lifecycle:** `init` → `update` → `advance` → `draw` (each frame)
---
--- **Required:** none of the methods are strictly required — `draw` is only
--- needed to render content. Editor-validated: a draw-less Node script
--- compiles, appears in the add-to-scene menu, places, and runs init/advance
--- (omit `draw` for logic-only scripts to skip a per-repaint call).
---
--- **Lifecycle methods:**
--- - `init(self, context)` — called once on creation. Return false to disable.
--- - `update(self)` — called when inputs change.
--- - `advance(self, seconds)` — during playback: called every frame with real
---   delta time; return `true` to keep receiving advance calls, `false` to
---   unsubscribe from the advance loop (`draw` keeps firing independently).
---   At design time (not playing): fires only as event-driven settle passes
---   with `seconds = 0`, and the return value is ignored. Never divide by
---   `seconds` or assume it is non-zero.
--- - `draw(self, renderer)` — called on every repaint to render, independent
---   of advance (can fire before the first advance). It may record Canvas or
---   GPUCanvas work and rebuild transient geometry before that geometry's
---   first draw; never mutate and redraw the same path in one frame.
---
--- **Pointer methods (optional):**
--- - `pointerDown(self, event)`, `pointerMove(self, event)`
--- - `pointerUp(self, event)`, `pointerExit(self, event)`
--- - `pointerScroll(self, event)` for wheel and trackpad input
---
--- **Keyboard/text methods (optional):**
--- - `keyboardEvent(self, event)` returns true to stop propagation
--- - `textEvent(self, event)` returns true to stop propagation
---
--- **Example:**
--- ```lua
--- type MyCircle = {
---     radius: Input<number>,
---     path: Path,
---     paint: Paint,
---     context: Context,
--- }
---
--- function init(self: MyCircle, context: Context): boolean
---     self.context = context
---     self.path = Path.new()
---     self.paint = Paint.with({ color = Color.rgb(255, 0, 0) })
---     return true
--- end
---
--- function draw(self: MyCircle, renderer: Renderer)
---     renderer:drawPath(self.path, self.paint)
--- end
---
--- return function(): Node<MyCircle>
---     return { init = init, draw = draw, context = late() }
--- end
--- ```
export type Node<T> = T & {
    init: ((self: T, context: Context) -> boolean)?,
    update: ((self: T) -> ())?,
    advance: ((self: T, seconds: number) -> boolean)?,
    draw: ((self: T, renderer: Renderer) -> ())?,
    pointerDown: ((self: T, event: PointerEvent) -> ())?,
    pointerMove: ((self: T, event: PointerEvent) -> ())?,
    pointerUp: ((self: T, event: PointerEvent) -> ())?,
    pointerExit: ((self: T, event: PointerEvent) -> ())?,
    pointerScroll: ((self: T, event: ScrollEvent) -> ())?,
    --- Compatible legacy callbacks retained with the Editor's current event
    --- type names. They are not listed on the current Node reference surface.
    keyboardEvent: ((self: T, event: KeyboardEvent) -> boolean?)?,
    textEvent: ((self: T, event: TextInput) -> boolean?)?,
    --- Current source/reference gamepad callbacks. Declaration coverage does
    --- not establish actual hardware delivery in the target host.
    gamepadConnected: ((self: T, event: GamepadConnected) -> ())?,
    gamepadEvent: ((self: T, event: GamepadEvent) -> ())?,
    gamepadDisconnected: ((self: T, event: GamepadDisconnected) -> ())?,
}

--- Layout script — extends Node with size measurement and resize handling.
---
--- Use when your script needs to participate in Rive's layout system (e.g., custom widgets).
---
--- **Additional methods:**
--- - `measure(self)` — return ideal size (Vector) for "Hug" fit type
--- - `resize(self, size, displayScale)` — optional; called when the layout
---   size or presenting-surface scale changes
---
--- Released Web 2.61.0 passes device pixels per layout point as
--- `displayScale`. Existing two-parameter Luau callbacks remain compatible:
--- Luau ignores the additional argument when the function does not declare it.
---
--- **Example:**
--- ```lua
--- return function(): Layout<MyWidget>
---     return { init = init, draw = draw, resize = resize, measure = measure }
--- end
--- ```
export type Layout<T> = Node<T> & {
    measure: ((self: T) -> Vector)?,
    resize: ((self: T, size: Vector, displayScale: number) -> ())?,
}

--- Converter script — transforms data between ViewModel bindings.
---
--- Use when you need to convert between types in data bindings
--- (e.g., number → string, percentage → color, etc.).
---
--- **Required methods:**
--- - `convert(self, input: I) -> O` — forward conversion
--- - `reverseConvert(self, output: O) -> I` — reverse conversion
---
--- **Example:**
--- ```lua
--- type TempConverter = {}
---
--- function convert(self: TempConverter, celsius: number): string
---     return string.format("%.1f°F", celsius * 9/5 + 32)
--- end
---
--- function reverseConvert(self: TempConverter, fahrenheit: string): number
---     return (tonumber(fahrenheit) - 32) * 5/9
--- end
---
--- return function(): Converter<TempConverter, number, string>
---     return { convert = convert, reverseConvert = reverseConvert }
--- end
--- ```
export type Converter<T, I, O> = T & {
    init: ((self: T, context: Context) -> boolean)?,
    convert: (self: T, input: I) -> O,
    reverseConvert: (self: T, input: O) -> I,
    advance: ((self: T, seconds: number) -> boolean)?,
}

--- Path effect script — modifies path geometry in real-time.
---
--- Receives the original path data and node transform, returns modified geometry.
--- Use for procedural effects like dashes, waves, distortion, etc.
---
--- **Required:** `update(self, pathData, node)` — must return PathData or a new Path.
---
--- **Example:**
--- ```lua
--- type WaveEffect = {
---     time: number,
---     context: Context,
--- }
---
--- function update(self: WaveEffect, pathData: PathData, node: NodeReadData): Path
---     local out = Path.new()
---     local m = pathData:measure()
---     for d = 0, m.length, 2 do
---         local offset = math.sin(d * 0.1 + self.time) * 10
---         local p = m:warp(Vector.xy(d, offset))
---         if d == 0 then out:moveTo(p) else out:lineTo(p) end
---     end
---     return out
--- end
---
--- return function(): PathEffect<WaveEffect>
---     return { update = update, advance = advance, context = late() }
--- end
--- ```
export type PathEffect<T> = T & {
    init: ((self: T, context: Context) -> boolean)?,
    update: (self: T, pathData: PathData, node: NodeReadData) -> (PathData | Path),
    advance: ((self: T, seconds: number) -> boolean)?,
}

--- Listener action script — responds to state machine listener events.
---
--- **Preferred:** `performAction(self, listenerContext)` — called when a state machine listener fires.
---
--- **Legacy:** `perform(self, pointerEvent)` — older pointer-event-only callback shape.
---
--- **Example:**
--- ```lua
--- type ClickAction = { context: Context }
---
--- function performAction(self: ClickAction, listenerContext: ListenerContext)
---     local event = listenerContext:asPointerEvent()
---     if event then
---         print("Listener fired at:", event.position.x, event.position.y)
---     end
--- end
---
--- return function(): ListenerAction<ClickAction>
---     return { performAction = performAction, context = late() }
--- end
--- ```
export type ListenerAction<T> = T & {
    init: ((self: T, context: Context) -> boolean)?,
    performAction: ((self: T, listenerContext: ListenerContext) -> ())?,
    perform: ((self: T, pointerEvent: PointerEvent) -> ())?,
}

--- Callback-scoped Transition child. It is valid only during changed/draw.
declare extern type TransitionChild with
    --- Obtain during changed or draw. The borrowed view can outlive the callback
    --- until the transition ends or the child is replaced.
    artboard: ArtboardView?
    width: number
    height: number
    function draw(self, renderer: Renderer): ()
end

--- Composites outgoing/incoming children; this is not TransitionCondition.
--- Source and reference-confirmed in Web 2.61.0. Runtime interruption/lifetime and
--- target Editor availability must be checked with an actual authored file.
export type Transition<T> = T & {
    init: ((self: T, context: Context) -> boolean)?,
    changed: ((self: T, from: TransitionChild?, to: TransitionChild?, direction: number) -> ())?,
    advance: (self: T, seconds: number) -> boolean,
    draw: (self: T, renderer: Renderer, from: TransitionChild?, to: TransitionChild?) -> (),
    --- Defaults to true.
    managesTo: boolean?,
}

--- Transition condition script — custom logic for state machine transitions.
---
--- **Required:** `evaluate(self)` — return true to allow the transition, false to block it.
--- Called every frame while the transition is being considered.
---
--- **Example:**
--- ```lua
--- type ScoreCheck = {
---     score: Property<number>?,
---     threshold: Input<number>,
--- }
---
--- function evaluate(self: ScoreCheck): boolean
---     return self.score and self.score.value >= self.threshold
--- end
---
--- return function(): TransitionCondition<ScoreCheck>
---     return { init = init, evaluate = evaluate, context = late() }
--- end
--- ```
export type TransitionCondition<T> = T & {
    init: ((self: T, context: Context) -> boolean)?,
    evaluate: (self: T) -> boolean,
}

--- Scripted interpolator — custom easing for animation keyframes.
---
--- `transform()` remaps the normalized factor before interpolation. Use
--- `transformValue()` when the interpolation itself needs custom behavior.
--- If either method is omitted, Web 2.61.0 falls back to linear
--- interpolation. The current Editor reference lists both methods as required;
--- this declaration follows the released runtime's callable fallback behavior.
export type Interpolator<T> = T & {
    init: ((self: T, context: Context) -> boolean)?,
    transform: ((self: T, factor: number) -> number)?,
    transformValue: ((self: T, valueFrom: number, valueTo: number, factor: number) -> number)?,
}

-- =============================================================================
-- EDITOR FILE FORMATS
-- =============================================================================

--- Current stable Editor-only file-format protocols. These callbacks analyze
--- or preview imported documents; they do not imply runtime playback support.
--- A document being edited, handed to every FileFormat callback. Exactly one
--- of `text` (text documents) or `bytes` (binary documents) is set. Positions
--- reported back to Rive are 0-based byte offsets into `text`.
export type FormatDocument = {

    --- Display name of the document, e.g. "readme".
    read name: string,

    --- File extension of the document without the dot, e.g. "md".
    read extension: string,

    --- Full document text, nil for binary documents.
    read text: string?,

    --- Document bytes, nil for text documents.
    read bytes: buffer?,
}

--- Highlight scope for a token. Scopes map onto the same theme colors used by
--- the Luau and WGSL editors.
---
--- * `none`
--- * `keyword`
--- * `type`
--- * `literal`
--- * `number`
--- * `operator`
--- * `punctuation`
--- * `property`
--- * `string`
--- * `comment`
--- * `boolean`
--- * `nil`
--- * `interp`
--- * `function`
export type FormatScope = 'none' | 'keyword' | 'type' | 'literal' | 'number'
    | 'operator' | 'punctuation' | 'property' | 'string' | 'comment'
    | 'boolean' | 'nil' | 'interp' | 'function'

--- One highlight run. When `length` is omitted the run extends to the next
--- token on the same line, or the end of the line.
export type FormatToken = {
    line: number,
    column: number,
    scope: FormatScope,
    length: number?,
}

--- A problem to show in the document's gutter and problems panel.
export type FormatDiagnostic = {
    startLine: number,
    startColumn: number,
    endLine: number,
    endColumn: number,
    message: string,

    --- Defaults to 'error' when omitted.
    severity: ('error' | 'warning')?,
}

--- An autocomplete entry. When the range is omitted the completion inserts at
--- the cursor position.
export type FormatCompletion = {
    text: string,
    startLine: number?,
    startColumn: number?,
    endLine: number?,
    endColumn: number?,
}

--- Documentation shown when hovering the given range.
export type FormatHover = {
    startLine: number,
    startColumn: number,
    endLine: number,
    endColumn: number,

    --- Short single line preview, e.g. a signature.
    preview: string?,

    --- Markdown body.
    documentation: string?,
}

--- Style for one highlight scope, plain values so they can feed paints,
--- view models, or anything else.
export type EditorThemeStyle = {
    read color: Color,
    read weight: number?,
}

--- The editor's resolved code theme (defaults, the user's Luau config, and
--- overrides already merged). Values refresh live when the user's config
--- changes; read inside draw/measure rather than caching across frames.
export type EditorTheme = {

    --- Per-scope styles, the same palette the editor uses for this
    --- document's highlight tokens.
    read scopes: { [FormatScope]: EditorThemeStyle },
    read background: Color,
    read divider: Color,
    read dividerHighlight: Color,
    read error: Color,
    read warning: Color,
    read lineNumber: Color,
    read fontSize: number,
    read lineHeight: number,
}

--- Scroll position of the text editor pane showing this document. `line` is
--- the fractional 0-based line at the top of the viewport: 10.5 means the
--- viewport top sits halfway through line 10. `percent` runs 0 to 1 across
--- the editor's scrollable range.
export type EditorScroll = {
    read percent: number,
    read line: number,
    --- Scrollable range in line units (the top line when fully scrolled).
    read maxLine: number,
    --- The primary cursor's line, and where it sits in the viewport
    --- (0 top to 1 bottom, outside that range when off screen). Nil when
    --- the editor has no cursor.
    read cursorLine: number?,
    read cursorFraction: number?,
}

--- Edit time context handed to FileFormat views. Everything it returns is
--- either immutable or a private instance; nothing reaches back into the
--- open file's live state.
---
--- **Editor rollout note:** public Editor documentation also lists `shader`,
--- `canvas`, `gpuCanvas`, `features`, and `decodeImage` here. They remain
--- intentionally undeclared until target-Editor or shipped-source evidence
--- verifies that file-format views can call them. Runtime `Context` members
--- with the same names do not establish Editor availability.
declare extern type EditorContext with

    --- Looks up an image asset by name, or nil when missing.
    function image(self, name: string): Image?

    --- Looks up a blob asset by name, or nil when missing.
    function blob(self, name: string): Blob?

    --- A fresh instance of a named artboard, private to this view. The
    --- artboard's default view model instance is bound and reachable through
    --- `data`, nil when the artboard has no view model.
    ---
    --- Names resolve against this script's own file, so a format shipped in a
    --- library reaches that library's artboards. Prefix a name with a
    --- library's namespace (`markdown@0/Document`) to name one explicitly,
    --- and use `hostArtboard` for the file being edited.
    function artboard(self, name: string): Artboard<ViewModel?>?

    --- Like `artboard`, but always resolves in the file being edited. When
    --- this script is authored in that same file the two are identical, so a
    --- library developed in place behaves as it does once shipped.
    function hostArtboard(self, name: string): Artboard<ViewModel?>?

    --- The editor's current theme.
    function theme(self): EditorTheme

    --- Opens a url in the user's browser.
    function openUrl(self, url: string)

    --- The font the code editor renders with, for previews that want to
    --- match its typography. Assign to a view model font property.
    function themeFont(self): Font?

    --- The editor's default UI font, for preview prose. Assign to a view
    --- model font property.
    function defaultFont(self): Font?

    --- The editor's built-in code font, for preview code regions. Assign to
    --- a view model font property.
    function codeFont(self): Font?

    --- The text editor's scroll position, refreshed each draw while the user
    --- scrolls, or nil on surfaces without an attached editor (inspector,
    --- viewer tab). Use with `scrollTo` to keep the preview in sync.
    function editorScroll(self): EditorScroll?

    --- Scrolls the pane hosting this view to a content offset, clamped to
    --- the measured content. Only meaningful for pane views with `measure`;
    --- elsewhere it is ignored.
    function scrollTo(self, x: number, y: number): ()

    --- Scrolls the attached text editor to a fractional line factor (the
    --- same unit `editorScroll` reports), clamped to the editor's range.
    --- Ignored without an attached editor. Guard against ping-pong when
    --- combining with `editorScroll` driven syncing.
    function scrollEditorTo(self, line: number): ()

    --- Asks the host to repaint the view outside the advance loop, e.g. when
    --- an async decode completes.
    function requestDraw(self): ()

end

--- Where a FileFormat view is hosted: 'pane' for the editor split or full
--- viewer tab, 'inspector' for the selected asset strip.
export type FormatSurface = {
    read kind: 'pane' | 'inspector',
}

--- A live preview of one document on one surface. Created by
--- `FileFormat.view`; disposed when its surface closes.
export type FormatView = {

    --- Draws the current frame into a viewport of width by height.
    draw: (self: FormatView, renderer: Renderer,
        width: number, height: number) -> (),

    --- Pane surfaces only: the content's intrinsic size for the given
    --- viewport, driving the pane's scrollbars. Called when the view is
    --- created, the document changes, the viewport resizes, or requestDraw
    --- fires. Omit for fit-to-viewport views; the inspector never measures.
    measure: ((self: FormatView, viewportWidth: number,
        viewportHeight: number) -> (number, number))?,

    --- Advances animation state. Return true to keep receiving frames.
    advance: ((self: FormatView, seconds: number) -> boolean)?,

    --- The user scrolled the text editor. x/y are scroll percentages and
    --- line is the fractional top visible line. Never fired for scrolls the
    --- host performed on the view's behalf (scrollEditorTo), so handlers can
    --- follow without echo bookkeeping.
    textScrolled: ((self: FormatView, x: number, y: number,
        line: number, maxLine: number) -> ())?,

    --- The user scrolled the preview pane (measured views only). x/y are the
    --- new offsets in content coordinates. Never fired for scrolls the host
    --- applied from `editor:scrollTo`.
    paneScrolled: ((self: FormatView, x: number, y: number) -> ())?,

    --- Raw wheel/trackpad input over an unmeasured (self-scrolling) preview,
    --- in pixels with positive y scrolling down. Implement to route pane
    --- input into the view's own scrolling; without it the host falls back
    --- to scrolling the paired text editor.
    paneWheel: ((self: FormatView, dx: number, dy: number) -> ())?,

    --- Pointer input over the preview surface, in the same coordinate space
    --- draw receives. Signatures match the Layout protocol so live artboards
    --- can forward events directly (board:pointerDown(event), ...).
    pointerDown: ((self: FormatView, event: PointerEvent) -> ())?,
    pointerMove: ((self: FormatView, event: PointerEvent) -> ())?,
    pointerUp: ((self: FormatView, event: PointerEvent) -> ())?,

    --- Text documents only: the document changed; refresh derived state.
    documentChanged: ((self: FormatView, doc: FormatDocument,
        parsed: buffer?) -> ())?,

    --- Text documents only: the primary cursor moved. line and column are
    --- zero based code point coordinates.
    selectionChanged: ((self: FormatView, line: number,
        column: number) -> ())?,

    --- The surface is closing; release resources.
    dispose: ((self: FormatView) -> ())?,
}

--- Implement this protocol to add editor support for a custom binary file
--- format. Files with a claimed extension import as blobs, keeping their raw
--- bytes, and get previews from `view`. For text formats that should be
--- editable in the editor, implement TextFileFormat instead.
--- ```lua
--- local format: FileFormat = {
---     name = 'Model',
---     extensions = { 'glb' },
--- }
---
--- return function(): FileFormat
---     return format
--- end
--- ```
export type FileFormat = {

    --- Display name of the format, e.g. "Markdown".
    name: string,

    --- File extensions handled, without dots, e.g. `{"md", "markdown"}`.
    extensions: {string},

    --- Optional. Called once per document version; the returned buffer is
    --- cached by Rive, keyed to the document's content, and passed back into
    --- every other callback. Within one VM the same buffer object is reused;
    --- across VMs the bytes are copied once.
    parse: ((self: FileFormat, doc: FormatDocument) -> buffer?)?,

    --- Creates the preview for a document on a surface. Each surface gets
    --- its own view; a document can be visible on several at once.
    view: ((self: FileFormat,
        doc: FormatDocument,
        editor: EditorContext,
        surface: FormatSurface,
        parsed: buffer?) -> FormatView?)?,

}

--- A FileFormat for text. Files with a claimed extension import as in-band
--- text documents, editable in the editor and synced across collaborators,
--- and the callbacks below drive the text editor's intelligence. Documents
--- export as plain blobs, so scripts read them via `context:blob(name)` at
--- both edit time and runtime.
---
--- Analysis callbacks are pure functions of `(doc, parsed)`; state lives
--- only in views. `parsed` carries the cached result of `parse`, or nil when
--- `parse` is not implemented.
--- ```lua
--- local format: TextFileFormat = {
---     name = 'Markdown',
---     extensions = { 'md' },
--- }
---
--- return function(): TextFileFormat
---     return format
--- end
--- ```
export type TextFileFormat = {

    --- Display name of the format, e.g. "Markdown".
    name: string,

    --- File extensions handled, without dots, e.g. `{"md", "markdown"}`.
    extensions: {string},

    --- Optional. Called once per document version; the returned buffer is
    --- cached by Rive, keyed to the document's content, and passed back into
    --- every other callback. Within one VM the same buffer object is reused;
    --- across VMs the bytes are copied once.
    parse: ((self: TextFileFormat, doc: FormatDocument) -> buffer?)?,

    --- Creates the preview for a document on a surface. Each surface gets
    --- its own view; a document can be visible on several at once.
    view: ((self: TextFileFormat,
        doc: FormatDocument,
        editor: EditorContext,
        surface: FormatSurface,
        parsed: buffer?) -> FormatView?)?,

    --- Returns highlight tokens for the document.
    highlight: ((self: TextFileFormat, doc: FormatDocument,
        parsed: buffer?) -> {FormatToken})?,

    --- Returns problems for the document.
    diagnostics: ((self: TextFileFormat, doc: FormatDocument,
        parsed: buffer?) -> {FormatDiagnostic})?,

    --- Returns completions at the given position.
    completions: ((self: TextFileFormat,
        doc: FormatDocument,
        line: number,
        column: number,
        parsed: buffer?) -> {FormatCompletion})?,

    --- Returns hover documentation at the given position, or nil.
    hover: ((self: TextFileFormat,
        doc: FormatDocument,
        line: number,
        column: number,
        parsed: buffer?) -> FormatHover?)?,

    --- Returns the fully formatted text, or nil to leave the document
    --- unchanged. Rive diffs the result against the current text and applies
    --- minimal edits.
    format: ((self: TextFileFormat, doc: FormatDocument,
        parsed: buffer?) -> string?)?,
}

-- =============================================================================
-- TESTING FRAMEWORK
-- =============================================================================

--- **Test assertion object.** Call the `expect` parameter your test case
--- receives to create one, then chain with a matcher (dot-call, not colon).
---
--- ```lua
--- expect(2 + 2).is(4)              -- passes: 4 equals 4
--- expect(score).greaterThan(0)      -- passes if score > 0
--- expect(name).never.is(nil)        -- passes if name is NOT nil
--- ```
export type Expectation = {
    --- **Check equality.** Passes if the value equals `expected`.
    --- ```lua
    --- expect(result).is(42)
    --- expect(color).is(Color.rgb(255, 0, 0))
    --- ```
    is: (expected: any) -> (),
    --- **Check greater than.** Passes if value > `n`.
    greaterThan: (n: number) -> (),
    --- **Check greater than or equal.** Passes if value >= `n`.
    greaterThanOrEqual: (n: number) -> (),
    --- **Check less than.** Passes if value < `n`.
    lessThan: (n: number) -> (),
    --- **Check less than or equal.** Passes if value <= `n`.
    lessThanOrEqual: (n: number) -> (),
    --- **Flip the check.** Makes any following matcher check the OPPOSITE.
    --- ```lua
    --- expect(value).never.is(nil)        -- passes if value is NOT nil
    --- expect(score).never.lessThan(0)    -- passes if score >= 0
    --- ```
    never: Expectation,
}

--- **Expectation factory** — the parameter passed to every test case callback.
export type Expect = (value: any) -> Expectation

--- **Test runner** — use to organize tests into groups and individual cases.
---
--- Received in the `setup()` function of Test scripts. Matches the Rive
--- editor's canonical convention (runtime-validated 2026-06-11): extract
--- `group`/`case` with dot access and receive `expect` as the case-callback
--- parameter — these are plain functions, not colon-call methods, and there
--- is no global `expect`.
---
--- ```lua
--- function setup(test: Tester)
---     local group = test.group
---     local case = test.case
---     group("Math helpers", function()
---         case("clamp works", function(expect)
---             expect(math.clamp(5, 0, 10)).is(5)
---             expect(math.clamp(-1, 0, 10)).is(0)
---         end)
---     end)
--- end
---
--- return function(): Tests
---     return setup
--- end
--- ```
export type Tester = {
    --- **Create a test group** — a named category that contains test cases.
    --- Groups help organize related tests together. Groups can nest.
    group: (name: string, fn: () -> ()) -> (),
    --- **Define a single test** with a name and a callback that receives the
    --- `expect` factory. If any expectation inside fails, the test fails.
    case: (name: string, fn: (expect: Expect) -> ()) -> (),
    --- Look up a blob fixture by name. Returns nil when it is missing.
    blob: (name: string) -> Blob?,
}

--- **Test script module type.** A Test script returns a factory producing the
--- setup function: `return function(): Tests return setup end`.
export type Tests = (test: Tester) -> ()

-- =============================================================================
-- GLOBAL FUNCTIONS
-- =============================================================================

--- Deferred initialization marker. Use in factory return tables for fields
--- that will be assigned later (e.g., in `init()`).
---
--- **Why:** Luau's type checker needs to see all fields at construction time.
--- `late()` tells it "this field exists but will be set up during init()."
---
--- **Example:**
--- ```lua
--- return function(): Node<MyNode>
---     return {
---         init = init,
---         draw = draw,
---         context = late(),   -- assigned in init()
---         path = late(),      -- assigned in init()
---     }
--- end
--- ```
declare function late(): any

-- ==========================================================================
-- Data namespace
--
-- The Rive editor auto-generates a `Data` global from ViewModel definitions
-- in the .riv file. Each Data.X entry serves two roles:
--   Value:  Data.DinoVm.new()          → creates a ViewModel instance
--   Type:   Input<Data.DinoVm>         → typed ViewModel input binding
--
-- Because ViewModel schemas are per-file, the LSP cannot enumerate them.
-- __RiveDataViewModel is registered as the namespace fallback for Data.*
-- via TYPE_NAMESPACE_FALLBACKS metadata, resolved in lookupImportedType.
-- ==========================================================================

--- Fallback instance type for `Input<Data.X>` annotations.
--- Provides typed ViewModel accessor methods plus dynamic property access.
export type __RiveDataViewModel = ViewModel & {
    [string]: any,
}

--- Constructor shape for `Data.X.new()` value calls.
type __RiveDataConstructor = {
    new: () -> __RiveDataViewModel,
}

declare Data: { [string]: __RiveDataConstructor }
