--!strict
-- Every REJECT line must produce a diagnostic in the focused C++ test.
-- Portable Luau surface: source-only/tools/AnimaScript APIs stay unavailable.
local function invalid(context: Context, renderer: Renderer, drawable: Drawable, text: Text)
    local paint = Paint.new()
    paint.strokePosition = "inside" -- REJECT
    local angular = Gradient.angular(Vector.xy(0, 0), {}) -- REJECT
    local properties = drawable:properties() -- REJECT
    local response = fetch("https://example.invalid", { body = true }) -- REJECT
    local file = context:decodeFile("file.riv") -- REJECT
    local width: number = context:gpuTarget().width -- REJECT
    local caret: number = text:caret(1) -- REJECT
    local font = context:font(123) -- REJECT
    local decoded = Font.decode("not a buffer") -- REJECT
    local event = ScrollEvent.new(0, Vector.xy(0, 0), Vector.xy(0, 0), "drag") -- REJECT
    local instances = MeshInstances(2)
    instances:set("first", Mat2D.identity()) -- REJECT
    renderer:modulateOpacity("opaque") -- REJECT
    text.wordBreak = "splitAnywhere" -- REJECT
    local transition: Transition<{}> = {} -- REJECT
    print(paint, angular, properties, response, file, width, caret, font, decoded, event, transition)
end

local function wrongDraw(artboard: Artboard<nil>, renderer: Renderer, features: GPUFeatures, view: GPUTextureView)
    artboard:drawPass(renderer, "front") -- REJECT
    artboard:drawPass(renderer) -- REJECT
    local list: { string } = artboard:drawingPasses() -- REJECT
    local flag: number = features.depthSlice -- REJECT
    local invalidSlice: ColorAttachment = { view = view, depthSlice = false, storeOp = "store" } -- REJECT
    print(list, flag, invalidSlice, features.colorBufferPackedFloat) -- REJECT
    print(artboard.drawingPass) -- REJECT
    artboard:pointerCancel() -- REJECT
end

local function wrongHost(ctx: Context, board: ArtboardView, ref: NodeRef, file: RiveFile, response: Response)
    local n: NodeData = ref:get() -- REJECT
    board:advance(1) -- REJECT
    file:viewModel() -- REJECT
    local pixel: Image = Image.fromPixels(1, 1, buffer.create(4)) -- REJECT
    ctx:loadImage("url") -- REJECT
    response:json() -- REJECT
    local chunk: buffer = response.body:getReader():read() -- REJECT
    ctx:requestPointerLock() -- REJECT
    print(n, pixel, chunk, NodeRef.new()) -- REJECT
end

local function wrongInput(key: KeyboardEvent, input: TextInput, artboard: Artboard<nil>, text: Text, renderer: Renderer)
    key:hit(1) -- REJECT
    input:hit("opaque") -- REJECT
    artboard:keyboardEvent(input) -- REJECT
    artboard:textEvent(key) -- REJECT
    text:drawLines(renderer, 1, "last") -- REJECT
    text.align = "justified" -- REJECT
end

print(wrongDraw, wrongHost, wrongInput)
print(ffi) -- REJECT
print(Jobs) -- REJECT
print(Worker) -- REJECT
print(Parallel) -- REJECT
print(SharedArray) -- REJECT
print(AudioProcessor) -- REJECT
return invalid
