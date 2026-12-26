--!strict
local function inspect(context: Context, ref: Input<NodeRef>, snapshot: NodeReadData)
    local view: ArtboardView? = context:artboard()
    if view then
        local lo, hi = view:bounds()
        print(view.width, view.height, lo.x, hi.y)
        for _, child in view.children do print(child.name) end
        local selected: NodeData? = view:node("Panel")
        if selected then selected.rotation = 0 end
    end
    local node: NodeData? = ref:get() or context:node()
    if node then
        local lo, hi = node:bounds()
        local worldLo, worldHi = node:worldBounds()
        node.x = 5
        print(node.name, lo.x, hi.x, worldLo.y, worldHi.y)
    end
    local lo, hi = snapshot:bounds()
    local worldLo, worldHi = snapshot:worldBounds()
    print(lo, hi, worldLo, worldHi)
end

local function forward(artboard: Artboard<nil>, key: KeyboardEvent, input: TextInput)
    local handled: boolean = artboard:keyboardEvent(key)
    if handled then key:hit() else key:hit(true) end
    if artboard:textEvent(input) then input:hit() else input:hit(true) end
end

return { inspect = inspect, forward = forward }
