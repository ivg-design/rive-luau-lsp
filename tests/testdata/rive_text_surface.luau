--!strict
-- Exact Web 2.61.0 raw Text/Font signatures; no rendering or host availability claim.
local function inspect(context: Context, renderer: Renderer, vm: ViewModel)
    local font = context:font("Inter")
    local property = vm:getFont("font")
    if property then
        local optionalFont: Font? = property.value
        if optionalFont then print(optionalFont.weight) end
        if font then property.value = font end
    end

    local decoded = Font.decode(buffer.create(0))
    if decoded then print(decoded.ascent, decoded.descent, decoded.isItalic) end
    if not font then return end
    local axis: FontAxis? = font.axes[1]
    if axis then print(axis.tag, axis.min, axis.default, axis.max) end
    local face = font:withOptions({ wght = 700 }, { liga = 0 })
    print(face:lineHeight(24), face:hasGlyph(65), face:axisValue("wght"), face.capHeight, face.xHeight, face.features)

    local paint = Paint.with({ color = Color.rgb(255, 255, 255) })
    local style: TextRunStyle = { font = face, size = 24, lineHeight = 30, letterSpacing = 0, paint = paint, foregroundColor = 0xFFFFFFFF }
    local text = Text.new()
    text.sizing = "fixed"
    text.overflow = "ellipsis"
    text.align = "justify"
    text.wrap = "wrap"
    text.wordBreak = "breakWord"
    text.origin = "baseline"
    text.direction = "auto"
    text.maxWidth, text.maxHeight, text.paragraphSpacing = 240, 100, 4
    style.highlight, style.underline, style.strikethrough = paint, paint, paint
    text:append("Hello مرحبا", style)
    text:draw(renderer)
    text:draw(renderer, paint)
    text:drawLines(renderer, 1, 2)
    text:drawLines(renderer, 1, 1, paint)
    local low, high = text:bounds()
    print(low.x, high.y, text.length, text.isEmpty, text.lineCount)
    local index: number = text:hitTest(Vector.xy(1, 2))
    local x, top, bottom = text:caret(index)
    if x and top and bottom then print(x, bottom - top) end
    for _, rectangle in text:selectionRects(1, 3) do print(rectangle.min, rectangle.max) end
    for _, line in text:lines() do
        print(line.index, line.x, line.top, line.baseline, line.bottom, line.width, line.direction, line.firstIndex, line.lastIndex)
        if line.glyphCount > 0 then print(line:glyph(1).textIndex) end
        for _, glyph in line:glyphs() do
            local outline: Path = glyph:path()
            local base: Path = glyph.font:glyphPath(glyph.id)
            print(outline, base, glyph.size, glyph.x, glyph.y, glyph.advance, glyph.direction, glyph.isColor, glyph.transform)
        end
        for _, glyph in line do print(glyph.id) end
    end
    text:clear()
end

-- Known read/write modeling limit: nullable reads also permit nil assignment
-- statically, but the runtime's setter requires Font. Never execute this as guidance.
local function nullableReadWriteLimit(property: PropertyFont)
    local current: Font? = property.value
    property.value = nil
    return current
end

return { inspect = inspect, nullableReadWriteLimit = nullableReadWriteLimit }
