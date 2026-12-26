--!strict
-- Web 2.61.0 wheel/trackpad surface. Static acceptance does not dispatch gestures.
type Scroller = { child: Artboard<nil>, delta: Vector }

local function pointerScroll(self: Scroller, event: ScrollEvent)
    self.delta = event.delta
    print(event.id, event.position, event.phase, event.precise, event.timeStamp)
    local forwarded = ScrollEvent.new(event.id, event.position, event.delta, event.phase, event.precise, event.timeStamp)
    self.child:pointerScroll(forwarded)
    event:hit()
end

local phase: ScrollPhase = "inertiaCancel"
local wheel = ScrollEvent.new(0, Vector.xy(0, 0), Vector.xy(0, -40))
local precise = ScrollEvent.new(0, Vector.xy(1, 2), Vector.xy(3, 4), phase, true, 1)
print(wheel, precise)

return function(): Node<Scroller>
    return { child = late(), delta = Vector.xy(0, 0), pointerScroll = pointerScroll }
end
