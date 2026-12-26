--!strict
-- Source/reference surface at released Web 2.61.0. Static fixture only;
-- callback handle lifetimes and authored transition dispatch need runtime proof.
type Crossfade = { progress: number }

local function init(self: Crossfade, context: Context): boolean
    self.progress = 0
    print(context)
    return true
end

local function changed(self: Crossfade, from: TransitionChild?, to: TransitionChild?, direction: number)
    self.progress = 0
    if from then print(from.width, from.height) end
    if to then
        local view: ArtboardView? = to.artboard
        if view then print(view:node("Title")) end
        print(to.width, to.height)
    end
    print(direction)
end

local function advance(self: Crossfade, seconds: number): boolean
    self.progress = math.min(1, self.progress + seconds)
    return self.progress < 1
end

local function draw(self: Crossfade, renderer: Renderer, from: TransitionChild?, to: TransitionChild?)
    if from then
        renderer:save()
        renderer:modulateOpacity(1 - self.progress)
        from:draw(renderer)
        renderer:restore()
    end
    if to then
        renderer:save()
        renderer:modulateOpacity(self.progress)
        to:draw(renderer)
        renderer:restore()
    end
end

return function(): Transition<Crossfade>
    return { progress = 0, init = init, changed = changed, advance = advance, draw = draw, managesTo = true }
end
