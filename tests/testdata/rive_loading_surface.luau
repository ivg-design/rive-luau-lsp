--!strict
-- Static signatures only. No requests are sent and no buffers decoded.
local function inspect(context: Context, vm: ViewModel, bytes: buffer)
    local image: Image? = Image.fromPixels(1, 1, buffer.create(4))
    local pending: Promise<Image> = context:loadImage(bytes)
    local binding: BindableArtboard? = context:bindableArtboard()
    local property = vm:getArtboard("content")
    if property then
        property.value = binding
        property.value = context:bindableArtboard("Content")
        property.value = nil
    end
    local nested = vm:getViewModel("details")
    local replacement = context:rootViewModel()
    if nested and replacement then nested.value = replacement end
    return image, pending
end

-- Requires a ScriptNet build. Decoding local bytes does not enable networking.
local function decode(context: Context, bytes: buffer)
    local pending: Promise<RiveFile> = context:decodeFile(bytes)
    local ok, file = await(pending)
    if not ok then return end
    local names: { string } = file.artboardNames
    local artboard: Artboard<ViewModel?>? = file:artboard(names[1])
    local binding = file:bindableArtboard()
    if binding then print(binding.name, binding.data) end
    if artboard then print(artboard.data) end
end

-- Requires permission from the host. A response body has a single consumer.
local function request(url: string, bytes: buffer)
    local pending: Promise<Response> = fetch(url, {
        method = "POST", headers = { ["Content-Type"] = "application/octet-stream" },
        body = bytes, timeout = 3000,
    })
    return pending
end

local function consume(response: Response, mode: string)
    local contentType: string? = response:header("content-type")
    print(response.status, response.statusText, response.ok, response.url, response.headers, contentType)
    if mode == "text" then
        local text: Promise<string> = response:text()
        print(text)
    elseif mode == "bytes" then
        local bytes: Promise<buffer> = response:arrayBuffer()
        print(bytes)
    elseif not response.body.locked then
        local reader: ReadableStreamReader = response.body:getReader()
        local ok, chunk = await(reader:read())
        if ok and not chunk.done and chunk.value then print(buffer.len(chunk.value)) end
        reader:cancel()
    end
end

return { inspect = inspect, decode = decode, request = request, consume = consume }
