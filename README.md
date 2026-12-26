# Rive Luau LSP

<p align="center">
  <img src="https://raw.githubusercontent.com/ivg-design/rive-luau-lsp/main/extension/icon.png" alt="Rive Luau LSP" width="128" height="128">
</p>

<p align="center">
  <strong>A VS Code language server for Rive's Luau scripting environment.</strong><br>
  Rich tooltips, autocomplete, diagnostics, and IntelliSense — designed for artists and designers learning to code.
</p>

<p align="center">
  <a href="LICENSE">
    <img src="https://img.shields.io/github/license/ivg-design/rive-luau-lsp" alt="License">
  </a>

  <a href="https://marketplace.visualstudio.com/items?itemName=IVGDesign.rive-luau">
    <img src="https://vsmarketplacebadges.dev/version-short/IVGDesign.rive-luau.svg" alt="Marketplace Version">
  </a>

  <a href="https://marketplace.visualstudio.com/items?itemName=IVGDesign.rive-luau">
    <img src="https://vsmarketplacebadges.dev/installs-short/IVGDesign.rive-luau.svg" alt="Marketplace Installs">
  </a>

  <a href="https://marketplace.visualstudio.com/items?itemName=IVGDesign.rive-luau">
    <img src="https://vsmarketplacebadges.dev/rating-star/IVGDesign.rive-luau.svg" alt="Marketplace Rating">
  </a>

  <a href="https://github.com/ivg-design/rive-luau-lsp/stargazers">
    <img src="https://img.shields.io/github/stars/ivg-design/rive-luau-lsp" alt="GitHub Stars">
  </a>

  <a href="https://github.com/ivg-design/rive-luau-lsp/releases/latest">
    <img src="https://img.shields.io/github/v/release/ivg-design/rive-luau-lsp" alt="GitHub Release">
  </a>
</p>

---

## Features

- **Autocomplete** — context-aware suggestions for the supported Rive scripting API, standard Luau library, and your own code
- **Hover documentation** — plain-language tooltips for supported types and methods, with practical examples
- **Real-time diagnostics** — catches type errors, missing properties, and undefined variables as you type
- **Go-to-definition** — jump to where any symbol is defined
- **Syntax highlighting** — full Luau grammar support including Markdown code blocks
- **Custom file icons** — `.luau` files get a distinctive icon in the explorer

### Documentation Philosophy

Every tooltip is written for people who **do not code for a living**. The Rive Luau scripting audience is primarily artists and motion designers learning to script. Tooltips explain concepts in visual/conceptual terms, use analogies, show practical examples with context, and warn about common mistakes in plain language.

Examples:

```
drawPath — "Render a shape on screen. This is the core drawing call in Rive scripting.
You give it two things: path (what to draw) and paint (how it looks)."

clipPath — "Mask all future drawing to only appear inside this shape.
Like cutting a hole in paper — after clipPath(), only the area inside the clip path is visible."

BlendMode — "Controls how overlapping shapes blend together — like Photoshop layer blend modes.
multiply = darken, screen = lighten, overlay = contrast boost."
```

---

## CLI Usage (for agents and automation)

The supported default install is a prebuilt CLI archive from the [GitHub Releases](https://github.com/ivg-design/rive-luau-lsp/releases) page. Choose the matching `rive-luau-cli-*.zip`, extract it, and keep the binary, wrappers, definitions, and documentation in the same directory.

Release builds provide CLI archives for Windows x64 (`rive-luau-win64`), Linux x64 (`rive-luau-linux-x86_64`), and macOS Apple Silicon (`rive-luau-macos`). The extension release separately provides native VSIX packages for Windows x64/arm64, Linux x64, and macOS x64/arm64. Build from source when a prebuilt CLI archive does not match the host architecture.

### Release archive quick start

On macOS or Linux:

```bash
unzip rive-luau-cli-*.zip -d rive-luau-cli
cd rive-luau-cli
chmod 755 luau-lsp rive-luau-analyze rive-luau-lsp

./rive-luau-analyze --formatter=plain path/to/script.luau
./rive-luau-lsp
```

On Windows, run the binary directly from PowerShell. The extensionless wrappers can also be used from Git Bash.

```powershell
.\luau-lsp.exe analyze `
  --definitions=@rive=.\rive-globals.d.luau `
  --flag:LuauSolverV2=true `
  --force-strict-mode `
  path\to\script.luau
```

`rive-luau-analyze` returns 0 only when the analyzer emits no diagnostics, 1 when diagnostics are present, and the underlying process status when analysis fails. A clean result is static evidence only: it does not execute the script in the Rive editor or runtime and does not prove export, rendering, event, or playback behavior.

### Build a source checkout before using it

A fresh checkout contains source and shell wrappers, but no usable language-server binary. Initialize Luau, apply the tracked Rive patch, and build before running the repository paths:

```bash
git clone https://github.com/ivg-design/rive-luau-lsp.git
cd rive-luau-lsp
git submodule update --init luau
git -C luau apply ../patches/luau-rive-mods.patch

cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --target Luau.LanguageServer.CLI -j 4

./bin/rive/rive-luau-analyze --formatter=plain path/to/script.luau
./bin/rive/rive-luau-lsp
```

From another working directory, invoke either source wrapper by absolute path. Each wrapper resolves its binary, definitions, and documentation from its own checkout location rather than from the caller's current directory.

The analyzer accepts one or more files or directories and passes analyzer options to `luau-lsp analyze`. Put every option before the first path; arguments after a path are interpreted as more input paths:

```bash
./bin/rive/rive-luau-analyze effects/
./bin/rive/rive-luau-analyze --formatter=plain myScript.luau
```

The analyzer wrapper accepts `--luaurc path/to/.luaurc` as an alias for the native `--base-luaurc` option. Both forms preserve configuration errors and diagnostic exit codes.

### Direct language-server command

The `rive-luau-lsp` wrapper starts the language server over stdio with the bundled Rive definitions, Luau documentation, SolverV2, and forced strict mode. Configure the wrapper itself as the LSP client command; it adds the `lsp` subcommand. It does not print one-shot diagnostics. An LSP client can invoke the binary directly with the same settings:

```bash
./luau-lsp lsp \
  --definitions=@rive=./rive-globals.d.luau \
  --docs=./luau-api-docs.json \
  --flag:LuauSolverV2=true \
  --force-strict-mode
```

## AI Agent Skills

Ready-to-install skill packages for AI coding agents. Each skill gives the agent access to the Rive Luau type checker, API reference, script patterns, and a validation workflow.

### Claude Code

Install by copying into your personal or project skills directory:

```bash
# Personal (available in all projects)
cp -r skills/claude/rive-luau-lsp ~/.claude/skills/

# Project-level (available in one repo)
cp -r skills/claude/rive-luau-lsp .claude/skills/
```

Then invoke with `/rive-luau-lsp` or let Claude auto-trigger when working with `.luau` files.

See [`skills/claude/rive-luau-lsp/SKILL.md`](https://github.com/ivg-design/rive-luau-lsp/blob/main/skills/claude/rive-luau-lsp/SKILL.md)

### OpenAI Codex

Install by copying into your user or project skills directory:

```bash
# Personal
cp -r skills/codex/rive-luau-lsp ~/.agents/skills/

# Project-level
cp -r skills/codex/rive-luau-lsp .agents/skills/
```

Codex can auto-trigger the skill when working with Rive Luau scripts. You can also invoke it explicitly as `$rive-luau-lsp`. The skill uses the packaged `rive-luau-analyze` CLI; it does not depend on a separate type-check function tool.

See [`skills/codex/rive-luau-lsp/SKILL.md`](https://github.com/ivg-design/rive-luau-lsp/blob/main/skills/codex/rive-luau-lsp/SKILL.md) and [`skills/codex/rive-luau-lsp/agents/openai.yaml`](https://github.com/ivg-design/rive-luau-lsp/blob/main/skills/codex/rive-luau-lsp/agents/openai.yaml)

### Other LSP-Compatible Editors (Cursor, Windsurf, Neovim, etc.)

Point your editor's LSP configuration to the language server:

```json
{
  "luau": {
    "command": "/path/to/rive-luau-lsp/bin/rive/rive-luau-lsp",
    "filetypes": ["luau"]
  }
}
```

---

## VS Code Extension

### From VSIX (recommended)

1. Download the latest `.vsix` from the [Releases](https://github.com/ivg-design/rive-luau-lsp/releases) page
2. In VS Code, open the Command Palette (`Cmd+Shift+P` / `Ctrl+Shift+P`)
3. Run **"Extensions: Install from VSIX..."**
4. Select the downloaded `.vsix` file
5. Reload VS Code

### From Source

```bash
git clone https://github.com/ivg-design/rive-luau-lsp.git
cd rive-luau-lsp
git submodule update --init luau
git -C luau apply ../patches/luau-rive-mods.patch
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --target Luau.LanguageServer.CLI -j 4
mkdir -p extension/bin
cp build/luau-lsp extension/bin/luau-lsp
chmod 755 extension/bin/luau-lsp
npm ci --prefix extension
cd extension
npx @vscode/vsce package
code --install-extension rive-luau-*.vsix
```

On Windows, copy `build/Release/luau-lsp.exe` into `extension/bin/` before packaging.

---

## What's Included

### Language Server (`bin/rive/luau-lsp`)

A modified build of [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) by JohnnyMorganz with Rive-specific changes:

- **Ancestor-walk require resolution** — Rive resolves `require("lib/Module")` from the script root directory, not the file's directory. The LSP walks up parent directories to find the correct module, eliminating false "Module not found" errors.
- **Local-only documentation** — All hover tooltips render locally without "Learn More" links to external websites.
- **Data namespace type resolution** — `Input<Data.X>` resolves in type annotations via a namespace fallback system, matching Rive editor syntax. `Data.X.new()` returns a typed ViewModel instance with dynamic property access.

### Type Definitions (`extension/definitions/rive-globals.d.luau`)

The **1.3.0** declarations target Rive Web **2.61.0**, checked on **2026-12-26**.
Web source `69a11004b92922795d0a6b77473a451799b42e74` embeds the untagged
C++ revision `68fb9d79c2644da77e2742a48f54b334f23ac641` (file format 7.6).
The runtime uses `rive_0_734_break`. The language server uses engine 1.69.0
and Luau 0.736 for static analysis. Check feature availability in your host
and Editor before relying on a declaration.

| Category | Types |
|----------|-------|
| **Core** | `Vector`, `Color`, `Mat2D`, `Mat4`, `Promise`, runtime buffer half-float/stride/conversion helpers |
| **Drawing** | `Path`, `PathCommand`, `PathData`, `Paint`, `Renderer`, `Gradient`, `PathMeasure`, `ContourMeasure`, `ImageSampler`, `Canvas`, `GPUCanvas`, `MeshInstances` |
| **GPU Shaders** | `Shader`, `GPUBuffer`, `GPUTexture`, `GPUTextureView`, `GPUSampler`, `GPUPipeline`, `GPUBindGroupLayout`, `GPUBindGroup`, `GPURenderPass`, `GPUTarget` |
| **Scene** | `NodeData`, `NodeReadData`, `Artboard<T>`, `ArtboardView`, `NodeRef`, `Animation`, `Drawable`, `PropertyKey` |
| **Data Binding** | `ViewModel`, `Property<T>`, `PropertyImage`, `PropertyList`, `DataContext`, `Context`, `Data` namespace |
| **Assets** | `Image`, `Blob`, `Font`, `Text`, `TextLine`, `Glyph`, `FontAxis`, `TextRunStyle`, `AudioSource`, `AudioSound`, `Audio` |
| **Files and networking** | `BindableArtboard`, `RiveFile`, `fetch`, `Response`, `ReadableStream`, `ReadableStreamReader` |
| **Script Protocols** | `Node<T>`, `Layout<T>`, `Converter<T,I,O>`, `PathEffect<T>`, `ListenerAction<T>`, `Transition<T>`, `TransitionChild`, `TransitionCondition<T>`, `Interpolator<T>`, `FileFormat`, `TextFileFormat` |
| **Data Values** | `DataValue`, `DataValueNumber`, `DataValueString`, `DataValueBoolean`, `DataValueColor` |
| **Events** | `PointerEvent`, `ScrollEvent`, `ScrollPhase`, `KeyboardEvent`, `TextInput`, `FocusEvent`, `ReportedEvent`, `ViewModelChange`, `NoneEvent`, `GamepadConnected`, `GamepadEvent`, `GamepadDisconnected`, `ListenerContext` |
| **File-format support** | `FormatDocument`, `FormatView`, `FormatSurface`, scopes, tokens, diagnostics, completions, hover, editor theme/scroll/context callbacks |
| **Testing** | `Tests`, `Tester`, `Expect`, `Expectation` |

Rive Script Modules are ordinary Luau modules loaded with `require("name")`.
The standard-platform resolver walks ancestor directories for bare module paths,
matching Rive workspace behavior. Host-generated or serialized asset identifiers
belong to file metadata; they are not source-level module names or LSP symbols.

#### Drawing, input and host support

Call `artboard:drawingPasses()` to get the pass numbers in ascending order.
`artboard:draw(renderer)` already draws them all. For a separate effect on
one pass, draw the passes individually and balance each save with a restore.

```lua
local function drawByPass(artboard: Artboard<nil>, renderer: Renderer)
    for _, pass in artboard:drawingPasses() do
        renderer:save()
        if pass == 1 then renderer:modulateOpacity(0.5) end
        artboard:drawPass(renderer, pass)
        renderer:restore()
    end
end
return drawByPass
```

The runtime checks the pass range of −16 through 15. The checker accepts
a number and cannot predict final draw or hit order from a serialized file.

| Surface | What to check |
|---|---|
| GPU | Test `context:features().depthSlice` before setting `ColorAttachment.depthSlice`. Supply a zero-based whole slice within the selected 3D mip. The released wrapper supports both fields. The public GPU pages omit them. Only the target device can establish support. |
| Host targets | `Context:gpuTarget()` requires a recording ORE host. Check the target and its frame-scoped view for nil. Reacquire the view each frame. |
| Scene | `Context:artboard()` returns a borrowed `ArtboardView?`. Use `Context:node()` or `NodeRef:get()` for optional writable nodes. Node bounds return two vectors. `Layout.resize(self, size, displayScale)` receives the presenting artboard’s scale. Existing two-parameter callbacks ignore that extra argument. |
| Drawing | Use `MeshInstances` with zero-based indices, `additive` blending, `Paint.gradientTransform` and renderer modulation. Keep `Drawable` handles inside the draw visitor. `Drawable:properties()` requires a tools build. The Lua surface omits `Paint.strokePosition` and `Gradient.angular`. |
| Transitions | `Transition<T>` composites children. `TransitionCondition<T>` evaluates a state-machine condition. A `TransitionChild` belongs to the callback. A borrowed child artboard view can survive until the transition ends or its artboard changes. |
| Text | A text-enabled runtime supports `Font`, `Text`, run decorations and justified alignment. `drawLines` uses inclusive 1-based lines. Reacquire lines and glyphs after changing text. A missing caret yields optional results. |
| Properties | `PropertyFont` permits nullable reads. Assign a concrete Font even though nil also passes static checking. Remove listeners with the callback used to register them. Nested ViewModel assignments still undergo ownership and cycle checks at runtime. |
| Input | Forward `ScrollEvent` through `pointerScroll`. Use `KeyboardEvent:hit()` or `TextInput:hit()` to claim an event and pass true for a translucent hit. Hosted `keyboardEvent` and `textEvent` return booleans. `ReportedEvent.delaySeconds` is available through the legacy `ReportedEventInvocation` alias too. |
| Images and files | `Image.fromPixels` takes premultiplied RGBA8 bytes and may return nil. `Context:loadImage` accepts encoded bytes. Use `Context:bindableArtboard()` for an own-file binding. A decoded `RiveFile` exposes `artboardNames`, `artboard()` and `bindableArtboard()`. Get data through the returned handle. |
| ScriptNet | `fetch` and `Context:decodeFile` require a ScriptNet build. Network requests also require explicit host opt-in. Local decoding can work with requests disabled. Read a response as text, bytes or a stream, choosing one route per body. |
| Editor and backend | `FileFormat` and `TextFileFormat` are Editor protocols. `Output` and `ViewModel.name` remain reference-only. AnimaScript jobs, workers, shared arrays and audio processors are outside the Luau globals. Canary `runtime-v0.1.1055` adds no declarations here. |

Signed-script Chromium probes on **2026-12-26** exercised Web 2.61.0 Canvas
and WebGL2. Both rendered raw text, handled scroll and transition callbacks,
rejected a nil Font write and returned no GPU target. WebGL2 exposed `fetch`
and rejected an empty `decodeFile` buffer. Canvas lacked both entry points.
No network request was made. The Canvas offscreen color checks **failed**.
The expected green and half-opacity red appeared white and gray. WebGL2
produced both expected colors. Check tint effects on each intended renderer.

A focused native CPU test on the same runtime verified that drawing the
enumerated passes matched the full draw and that passing 16 raised an error.
GPU slice rendering, other builds, export and Editor rollout remain unverified.

#### EditorContext rollout errata

As of 2026-12-26, Rive's public [EditorContext documentation](https://rive.app/docs/scripting/api-reference/file-format/editor-context) lists `shader(name)`, `canvas(...)`, `gpuCanvas(...)`, `features()`, and `decodeImage(data)`. Rive Luau LSP 1.3.0 intentionally does not declare those five methods for file-format views because target-Editor or shipped-source verification has not yet established them as callable there. Their presence on runtime `Context` is separate evidence and does not establish Editor availability. Until that verification exists, use only the `EditorContext` members present in `extension/definitions/rive-globals.d.luau`.

### Standard Library Documentation (`extension/definitions/luau-api-docs.json`)

691 documentation records, including 198 symbol records and their parameter/return records, provide educational descriptions for the bundled Luau libraries:

- **math** — 37 functions + 7 constants (floor, ceil, clamp, lerp, sin, cos, noise, etc.)
- **string** — 17 functions (find, format, gsub, split, sub, etc.)
- **table** — 17 functions (insert, remove, sort, find, move, freeze, etc.)
- **bit32** — 15 functions (band, bor, bxor, lshift, rshift, etc.)
- **Global functions** — print, require, type, tostring, tonumber, assert, error, pcall, xpcall, pairs, ipairs, select, unpack, and more
- **coroutine, debug, os, utf8, buffer** — full coverage

---

## File Icon

The extension includes a custom icon for `.luau` files that appears automatically in the VS Code explorer (when your icon theme doesn't define its own `.luau` icon).

For a dedicated icon theme, open the Command Palette and select **"Preferences: File Icon Theme"** → **"Rive Luau Icons"**.

---

## Configuration

| Setting | Default | Description |
|---------|---------|-------------|
| `rive-luau.trace.server` | `"off"` | Traces communication between VS Code and the language server. Set to `"messages"` or `"verbose"` for debugging. |

---

## Project Structure

```
rive-luau-lsp/
├── README.md
├── CHANGELOG.md
├── LICENSE                        # MIT
├── ATTRIBUTION.md                 # Credits to upstream projects
├── bin/
│   └── rive/
│       ├── luau-lsp               # Language server binary (macOS)
│       ├── rive-luau-analyze      # CLI: static analysis & type checking
│       └── rive-luau-lsp          # CLI: start LSP server (stdio)
└── extension/                     # VS Code extension source
    ├── package.json               # Extension manifest
    ├── extension.js               # Extension entry point
    ├── icon.png                   # Extension marketplace icon
    ├── README.md                  # Marketplace page content
    ├── language-configuration.json
    ├── bin/
    │   └── luau-lsp               # Language server binary (bundled)
    ├── definitions/
    │   ├── rive-globals.d.luau    # Rive API type definitions (bundled)
    │   └── luau-api-docs.json     # Standard library docs (bundled)
    ├── icons/
    │   ├── luau.svg               # File icon for .luau files
    │   ├── file-icon-theme.json   # Icon theme definition
    │   └── ...                    # Generic fallback icons
    └── syntaxes/
        ├── Luau.tmLanguage.json   # Syntax highlighting grammar
        └── codeblock.json         # Markdown code block injection
```

---

## Building from Source

A source checkout must build the native language-server binary before the CLI wrappers or extension can run.

### Prerequisites

- CMake and a C++20 compiler
- Node.js 20 and npm for VSIX packaging
- VS Code 1.82+ for local extension installation

### Build and test the language server

```bash
git clone https://github.com/ivg-design/rive-luau-lsp.git
cd rive-luau-lsp
git submodule update --init luau
git -C luau apply ../patches/luau-rive-mods.patch

cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --target Luau.LanguageServer.CLI Luau.LanguageServer.Test -j 4
./build/Luau.LanguageServer.Test
```

The repository wrappers automatically fall back to `build/luau-lsp` after that build.

### Package a local VSIX

Copy the native binary for the host platform into the extension before packaging it:

```bash
mkdir -p extension/bin
cp build/luau-lsp extension/bin/luau-lsp
chmod 755 extension/bin/luau-lsp
npm ci --prefix extension
cd extension
npx @vscode/vsce package
```

On Windows, copy `build/Release/luau-lsp.exe` to `extension/bin/luau-lsp.exe` instead.

---

## Attribution

This project stands on the shoulders of open source software:

- **[Rive](https://github.com/rive-app/rive-runtime)** — Copyright (c) 2020 Rive. The scripting API and type definitions are based on Rive's official documentation and runtime (MIT License)
- **[luau-lsp](https://github.com/JohnnyMorganz/luau-lsp)** — Copyright (c) 2022 JohnnyMorganz. The language server that powers everything (MIT License)
- **[Luau](https://github.com/luau-lang/luau)** — Copyright (c) 2019-2025 Roblox Corporation; Copyright (c) 1994-2019 Lua.org, PUC-Rio. The scripting language itself (MIT License)
- **[Lua](https://www.lua.org)** — Copyright (c) 1994-2019 Lua.org, PUC-Rio. The language Luau is derived from (MIT License)

See [ATTRIBUTION.md](ATTRIBUTION.md) for full details.

---

## License

[MIT](LICENSE)
