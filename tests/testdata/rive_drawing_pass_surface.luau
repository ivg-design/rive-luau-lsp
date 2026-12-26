--!strict
-- The runtime checks numeric limits, mip dimensions and device capabilities.
local function draw(artboard: Artboard<nil>, renderer: Renderer)
    local passes: { number } = artboard:drawingPasses()
    for _, pass in passes do
        renderer:save()
        if pass == -1 then renderer:modulateOpacity(0.5) end
        artboard:drawPass(renderer, pass)
        renderer:restore()
    end
end

local function slice(context: Context, canvas: GPUCanvas, view3D: GPUTextureView)
    local features: GPUFeatures = context:features()
    local supported: boolean = features.depthSlice
    local alignment: number = features.minUniformBufferOffsetAlignment
    local individualSamples: boolean = features.multisampledTextureRead
    print(alignment, individualSamples)
    if supported then
        local attachment: ColorAttachment = { view = view3D, depthSlice = 0, storeOp = "store" }
        local pass = canvas:beginRenderPass({ colorAttachments = { attachment } })
        pass:finish()
    end
end

return { draw = draw, slice = slice }
