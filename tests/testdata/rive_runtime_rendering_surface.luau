--!strict
-- Source-confirmed Web 2.61.0 surface; GPU/text presence remains host-dependent.
local function draw(context: Context, renderer: Renderer, artboard: Artboard<nil>, image: Image)
    local paint = Paint.with({ blendMode = "additive", gradientTransform = Mat2D.identity() })
    paint.gradientTransform = Mat2D.withTranslation(Vector.xy(1, 2))
    print(paint.gradientTransform)
    renderer:save()
    renderer:modulateOpacity(0.5)
    renderer:modulateColor(Color.rgb(255, 0, 0))
    renderer:setColorModulation(0xFFFFFFFF)
    local key: PropertyKey = artboard:propertyKey("tint")
    artboard:drawModulated(renderer, key)
    artboard:draw(renderer, function(state: any, drawable: Drawable, visitorRenderer: Renderer)
        local n: number? = drawable:number(key)
        local b: boolean? = drawable:boolean(key)
        local c: Color? = drawable:color(key)
        local s: string? = drawable:string(key)
        print(state, n, b, c, s)
        drawable:draw(visitorRenderer)
    end, {})
    renderer:restore()

    local vertices, uvs, triangles = VertexBuffer(), VertexBuffer(), TriangleBuffer()
    vertices:add(Vector.xy(0, 0), Vector.xy(10, 0), Vector.xy(0, 10))
    uvs:add(Vector.xy(0, 0), Vector.xy(1, 0), Vector.xy(0, 1))
    triangles:add(1, 2, 3)
    local sampler = ImageSampler("clamp", "clamp", "bilinear")
    renderer:drawImage(image, sampler, "additive", 1)
    renderer:drawImageMesh(image, sampler, vertices, uvs, triangles, "additive", 0.5)
    local instances = MeshInstances()
    instances:resize(2)
    instances:set(0, Mat2D.identity())
    instances:set(1, Mat2D.identity(), 0.5, 0, Vector.xy(0, 0), Vector.xy(1, 1))
    renderer:drawImageMeshInstanced(image, ImageSampler("clamp", "clamp", "bilinear"), vertices, uvs, triangles, instances)

    local target = context:gpuTarget()
    if target then
        print(target.width, target.height, target.format, target.sampleCount)
        local view = target.view
        if view then
            local pass = target:beginRenderPass({ colorAttachments = {{ view = view, storeOp = "store" }} })
            pass:finish()
        end
    end
end

local function propertyListeners(property: Property<number>)
    local state = { fired = false }
    local function bound(self: { fired: boolean }) self.fired = true end
    local function plain() end
    property:addListener(plain)
    property:removeListener(plain)
    property:addListener(state, bound)
    property:removeListener(state, bound)
end

return { draw = draw, propertyListeners = propertyListeners }
