#include "doctest.h"
#include "Fixture.h"
#include "Platform/RobloxPlatform.hpp"
#include "LuauFileUtils.hpp"
#include "Luau/Parser.h"

#include <algorithm>

using namespace Luau::LanguageServer;

TEST_SUITE_BEGIN("Definitions");

static std::string readRequiredFile(const std::string& path)
{
    auto contents = Luau::FileUtils::readFile(path);
    REQUIRE_MESSAGE(contents, "Unable to read " << path);
    return *contents;
}

TEST_CASE("use_platform_metadata_from_first_registered_definitions_file")
{
    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri(), std::nullopt);

    client.definitionsFiles.emplace("@roblox", "./tests/testdata/standard_definitions.d.luau");
    client.definitionsFiles.emplace("@roblox1", "./tests/testdata/extra_definitions_relying_on_mutations.d.luau");

    workspace.setupWithConfiguration(defaultTestClientConfiguration());
    workspace.isReady = true;

    REQUIRE(workspace.definitionsFileMetadata);

    RobloxDefinitionsFileMetadata metadata = workspace.definitionsFileMetadata.value();
    REQUIRE(!metadata.SERVICES.empty());
    REQUIRE(!metadata.CREATABLE_INSTANCES.empty());
}

TEST_CASE("handles_definitions_files_relying_on_mutations")
{
    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri::file(*Luau::FileUtils::getCurrentWorkingDirectory()), std::nullopt);

    client.definitionsFiles.emplace("@roblox", "./tests/testdata/standard_definitions.d.luau");
    client.definitionsFiles.emplace("@roblox1", "./tests/testdata/extra_definitions_relying_on_mutations.d.luau");

    workspace.setupWithConfiguration(defaultTestClientConfiguration());
    workspace.isReady = true;

    auto document = newDocument(workspace, "foo.luau", R"(
        local x: ExtraDataRelyingOnMutations
        local y = x.RigType
    )");

    auto result = workspace.frontend.check(workspace.fileResolver.getModuleName(document));
    REQUIRE(result.errors.empty());
}

TEST_CASE("dont_crash_when_mutating_a_definitions_file_that_does_not_contain_expected_state")
{
    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri(), std::nullopt);

    client.definitionsFiles.emplace("@roblox", "./tests/testdata/bad_standard_definitions.d.luau");

    workspace.setupWithConfiguration(defaultTestClientConfiguration());

    REQUIRE(workspace.definitionsFileMetadata);
}

TEST_CASE("support_disabling_global_types")
{
    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri::file(*Luau::FileUtils::getCurrentWorkingDirectory()), std::nullopt);

    auto config = defaultTestClientConfiguration();
    config.types.disabledGlobals = {
        "table",
    };

    workspace.setupWithConfiguration(config);
    workspace.isReady = true;

    auto document = newDocument(workspace, "foo.luau", R"(
        --!strict
        local x = string.split("", "")
        local y = table.insert({}, 1)
    )");

    auto result = workspace.frontend.check(workspace.fileResolver.getModuleName(document));
    REQUIRE_EQ(result.errors.size(), 1);

    auto err = Luau::get<Luau::UnknownSymbol>(result.errors[0]);
    REQUIRE(err);
    CHECK_EQ(err->name, "table");
    CHECK_EQ(err->context, Luau::UnknownSymbol::Context::Binding);
}

TEST_CASE("support_disabling_methods_in_global_types")
{
    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri::file(*Luau::FileUtils::getCurrentWorkingDirectory()), std::nullopt);

    auto config = defaultTestClientConfiguration();
    config.types.disabledGlobals = {
        "table.insert",
    };

    workspace.setupWithConfiguration(config);
    workspace.isReady = true;

    auto document = newDocument(workspace, "foo.luau", R"(
        --!strict
        local x = table.find({}, "value")
        local y = table.insert({}, 1)
    )");

    auto result = workspace.frontend.check(workspace.fileResolver.getModuleName(document));
    REQUIRE_EQ(result.errors.size(), 1);

    auto err = Luau::get<Luau::UnknownProperty>(result.errors[0]);
    REQUIRE(err);
    CHECK_EQ(Luau::toString(err->table), "typeof(table)");
    CHECK_EQ(err->key, "insert");
}

TEST_CASE("package_name_is_recorded_onto_the_loaded_types")
{
    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri::file(*Luau::FileUtils::getCurrentWorkingDirectory()), std::nullopt);

    client.definitionsFiles.emplace("@example", "./tests/testdata/standard_definitions.d.luau");

    workspace.setupWithConfiguration(defaultTestClientConfiguration());
    workspace.isReady = true;

    auto document = newDocument(workspace, "foo.luau", R"(
        local x: Instance
    )");

    auto result = workspace.frontend.check(workspace.fileResolver.getModuleName(document));
    auto module = workspace.frontend.moduleResolver.getModule(workspace.fileResolver.getModuleName(document));
    REQUIRE(module);

    auto binding = module->getModuleScope()->linearSearchForBinding("x");
    REQUIRE(binding);

    auto ty = Luau::follow(binding->typeId);
    CHECK_EQ(ty->documentationSymbol, "@example/globaltype/Instance");

    auto ctv = Luau::get<Luau::ExternType>(ty);
    REQUIRE(ctv);
    CHECK_EQ(ctv->definitionModuleName, "@example");
}

TEST_CASE("support_disabling_methods_in_extern_types_globals")
{
    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri::file(*Luau::FileUtils::getCurrentWorkingDirectory()), std::nullopt);

    client.definitionsFiles.emplace("@roblox", "./tests/testdata/standard_definitions.d.luau");

    auto config = defaultTestClientConfiguration();
    config.types.disabledGlobals = {
        "game.BindToClose",
    };

    workspace.setupWithConfiguration(config);
    workspace.isReady = true;

    auto document = newDocument(workspace, "foo.luau", R"(
        --!strict
        game:BindToClose(function() end)
    )");

    auto result = workspace.frontend.check(workspace.fileResolver.getModuleName(document));
    REQUIRE_EQ(result.errors.size(), 1);

    auto err = Luau::get<Luau::UnknownProperty>(result.errors[0]);
    REQUIRE(err);
    CHECK_EQ(Luau::toString(err->table), "DataModel");
    CHECK_EQ(err->key, "BindToClose");
}

TEST_CASE_FIXTURE(Fixture, "type_functions_in_definition_files_work")
{
    ENABLE_NEW_SOLVER();

    loadDefinition("@test", R"(
        export type function foo(ty)
            return types.negationof(ty)
        end
    )");

    auto result = check(R"(
        local x: foo<number> = nil :: any
    )");
    REQUIRE(result.errors.empty());
}

static void checkRiveScriptFixture(const std::string& path)
{
    ScopedFastFlag sffNewSolver{FFlag::LuauSolverV2, true};

    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri::file(*Luau::FileUtils::getCurrentWorkingDirectory()), std::nullopt);
    client.definitionsFiles.emplace("@rive", "./extension/definitions/rive-globals.d.luau");

    workspace.frontend.setLuauSolverMode(Luau::SolverMode::New);
    workspace.setupWithConfiguration(defaultTestClientConfiguration());
    workspace.frontend.setLuauSolverMode(Luau::SolverMode::New);
    workspace.isReady = true;

    auto document = newDocument(workspace, "rive_test.luau", readRequiredFile(path));
    auto result = workspace.frontend.check(workspace.fileResolver.getModuleName(document));
    REQUIRE_MESSAGE(result.errors.empty(), "Rive test fixture failed: " << path);
}

TEST_CASE("rive_definitions_accept_confetti_node_script")
{
    checkRiveScriptFixture("tests/testdata/rive_confetti_node.luau");
}

TEST_CASE("rive_definitions_cover_current_runtime_scripting_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_runtime_surface.luau");
}

TEST_CASE("rive_definitions_cover_runtime_262_callable_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_runtime_new_api_surface.luau");
}

TEST_CASE("rive_definitions_cover_runtime_316_callable_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_runtime_316_surface.luau");
}

TEST_CASE("rive_definitions_cover_runtime_344_layout_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_runtime_344_surface.luau");
}

TEST_CASE("rive_definitions_cover_complete_protocol_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_protocol_surface.luau");
}

TEST_CASE("rive_definitions_cover_stable_editor_file_format_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_file_format_surface.luau");
}

TEST_CASE("rive_definitions_cover_live_editor_reference_parity_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_editor_reference_parity_surface.luau");
}

TEST_CASE("rive_definitions_cover_gpu_shader_scripting_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_gpu_shader_surface.luau");
}

TEST_CASE("rive_definitions_cover_test_protocol_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_test_protocol_surface.luau");
}

TEST_CASE("rive_definitions_cover_runtime_drawing_mesh_and_nullable_target")
{
    checkRiveScriptFixture("tests/testdata/rive_runtime_rendering_surface.luau");
}

TEST_CASE("rive_definitions_cover_transition_compositing_protocol")
{
    checkRiveScriptFixture("tests/testdata/rive_transition_surface.luau");
}

TEST_CASE("rive_definitions_cover_raw_text_font_and_nullable_caret")
{
    checkRiveScriptFixture("tests/testdata/rive_text_surface.luau");
}

TEST_CASE("rive_definitions_cover_wheel_and_trackpad_scroll_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_scroll_surface.luau");
}

TEST_CASE("rive_definitions_cover_current_reported_event_payload_and_legacy_alias")
{
    checkRiveScriptFixture("tests/testdata/rive_reported_event_surface.luau");
}

TEST_CASE("rive_definitions_cover_drawing_pass_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_drawing_pass_surface.luau");
}

TEST_CASE("rive_definitions_cover_scene_input_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_scene_input_surface.luau");
}

TEST_CASE("rive_definitions_cover_loading_surface")
{
    checkRiveScriptFixture("tests/testdata/rive_loading_surface.luau");
}

TEST_CASE("rive_definitions_reject_each_unsupported_runtime_use")
{
    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri::file(*Luau::FileUtils::getCurrentWorkingDirectory()), std::nullopt);
    client.definitionsFiles.emplace("@rive", "./extension/definitions/rive-globals.d.luau");
    ENABLE_NEW_SOLVER();
    workspace.setupWithConfiguration(defaultTestClientConfiguration());
    workspace.frontend.setLuauSolverMode(Luau::SolverMode::New);
    workspace.isReady = true;

    auto source = readRequiredFile("tests/testdata/rive_runtime_rendering_negative_surface.luau");
    auto document = newDocument(workspace, "rive_runtime_rendering_negative_surface.luau", source);
    auto result = workspace.frontend.check(workspace.fileResolver.getModuleName(document));

    size_t line = 0;
    size_t offset = 0;
    size_t rejectedLines = 0;
    while (offset < source.size())
    {
        auto end = source.find('\n', offset);
        auto text = source.substr(offset, end == std::string::npos ? std::string::npos : end - offset);
        if (text.find("-- REJECT") != std::string::npos)
        {
            bool rejected = std::any_of(result.errors.begin(), result.errors.end(), [line](const auto& error)
            {
                return error.location.begin.line == line;
            });
            CHECK_MESSAGE(rejected, "Unsupported use must be rejected at line " << line + 1 << ": " << text);
            ++rejectedLines;
        }
        if (end == std::string::npos)
            break;
        offset = end + 1;
        ++line;
    }
    CHECK(rejectedLines == 43);
}

TEST_CASE("rive_definitions_reject_removed_gpu_shader_api_names")
{
    ScopedFastFlag sffNewSolver{FFlag::LuauSolverV2, true};

    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri::file(*Luau::FileUtils::getCurrentWorkingDirectory()), std::nullopt);
    client.definitionsFiles.emplace("@rive", "./extension/definitions/rive-globals.d.luau");

    workspace.frontend.setLuauSolverMode(Luau::SolverMode::New);
    workspace.setupWithConfiguration(defaultTestClientConfiguration());
    workspace.frontend.setLuauSolverMode(Luau::SolverMode::New);
    workspace.isReady = true;

    auto document = newDocument(workspace, "rive_removed_gpu_api.luau", R"(
--!strict
function init(self, context: Context): boolean
    local _shader = context:loadShader("old_name")
    local _format = context:preferredCanvasFormat()
    return true
end
)");
    auto result = workspace.frontend.check(workspace.fileResolver.getModuleName(document));
    REQUIRE_MESSAGE(result.errors.size() >= 2, "Removed GPU shader API names should not type-check");
}

TEST_CASE("rive_definitions_reject_retired_stale_unsupported_and_host_only_surfaces")
{
    ScopedFastFlag sffNewSolver{FFlag::LuauSolverV2, true};

    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri::file(*Luau::FileUtils::getCurrentWorkingDirectory()), std::nullopt);
    client.definitionsFiles.emplace("@rive", "./extension/definitions/rive-globals.d.luau");

    workspace.frontend.setLuauSolverMode(Luau::SolverMode::New);
    workspace.setupWithConfiguration(defaultTestClientConfiguration());
    workspace.frontend.setLuauSolverMode(Luau::SolverMode::New);
    workspace.isReady = true;

    auto document = newDocument(
        workspace,
        "rive_removed_api_surface.luau",
        readRequiredFile("tests/testdata/rive_removed_api_surface.luau"));
    auto result = workspace.frontend.check(workspace.fileResolver.getModuleName(document));
    REQUIRE_MESSAGE(
        result.errors.size() >= 9,
        "Retired drawCanvas/Animation.play, stale aggregate gamepad access, "
        "Blob.asString, unsupported PropertyList helpers, "
        "and host-only asset classes must not type-check as Luau globals");
}

TEST_CASE("rive_definitions_cover_hover_and_completion_surface")
{
    ScopedFastFlag sffNewSolver{FFlag::LuauSolverV2, true};

    TestClient client;
    auto workspace = WorkspaceFolder(&client, "$TEST_WORKSPACE", Uri::file(*Luau::FileUtils::getCurrentWorkingDirectory()), std::nullopt);
    client.definitionsFiles.emplace("@rive", "./extension/definitions/rive-globals.d.luau");

    workspace.frontend.setLuauSolverMode(Luau::SolverMode::New);
    workspace.setupWithConfiguration(defaultTestClientConfiguration());
    workspace.frontend.setLuauSolverMode(Luau::SolverMode::New);
    workspace.isReady = true;

    auto [completionSource, completionPosition] = sourceWithMarker(R"(
local value = Vector.|
)");
    auto completionUri = newDocument(workspace, "rive_completion_surface.luau", completionSource);
    lsp::CompletionParams completionParams;
    completionParams.textDocument = lsp::TextDocumentIdentifier{completionUri};
    completionParams.position = completionPosition;
    auto completions = workspace.completion(completionParams, nullptr);

    auto xyz = std::find_if(completions.begin(), completions.end(), [](const lsp::CompletionItem& item) { return item.label == "xyz"; });
    REQUIRE(xyz != completions.end());
    REQUIRE(xyz->documentation);
    CHECK(xyz->documentation->value.find("3D") != std::string::npos);

    auto [hoverSource, hoverPosition] = sourceWithMarker(R"(
local value = Vector.|cross3(Vector.xyz(1, 0, 0), Vector.xyz(0, 1, 0))
)");
    auto hoverUri = newDocument(workspace, "rive_hover_surface.luau", hoverSource);
    lsp::HoverParams hoverParams;
    hoverParams.textDocument = lsp::TextDocumentIdentifier{hoverUri};
    hoverParams.position = hoverPosition;
    auto hover = workspace.hover(hoverParams, nullptr);

    REQUIRE(hover);
    CHECK(hover->contents.value.find("3D cross product") != std::string::npos);

    auto [formatCompletionSource, formatCompletionPosition] = sourceWithMarker(R"(
local format: TextFileFormat = { name = "Example", extensions = { "example" } }
local callback = format.|
)");
    auto formatCompletionUri = newDocument(workspace, "rive_file_format_completion.luau", formatCompletionSource);
    lsp::CompletionParams formatCompletionParams;
    formatCompletionParams.textDocument = lsp::TextDocumentIdentifier{formatCompletionUri};
    formatCompletionParams.position = formatCompletionPosition;
    auto formatCompletions = workspace.completion(formatCompletionParams, nullptr);

    auto highlight = std::find_if(formatCompletions.begin(), formatCompletions.end(), [](const lsp::CompletionItem& item) {
        return item.label == "highlight";
    });
    REQUIRE(highlight != formatCompletions.end());
    REQUIRE(highlight->documentation);
    CHECK(highlight->documentation->value.find("highlight tokens") != std::string::npos);

    auto [formatHoverSource, formatHoverPosition] = sourceWithMarker(R"(
local function readDocument(document: FormatDocument)
    local text = document.|text
    return text
end
)");
    auto formatHoverUri = newDocument(workspace, "rive_file_format_hover.luau", formatHoverSource);
    lsp::HoverParams formatHoverParams;
    formatHoverParams.textDocument = lsp::TextDocumentIdentifier{formatHoverUri};
    formatHoverParams.position = formatHoverPosition;
    auto formatHover = workspace.hover(formatHoverParams, nullptr);

    REQUIRE(formatHover);
    CHECK(formatHover->contents.value.find("Full document text") != std::string::npos);

    auto [bufferCompletionSource, bufferCompletionPosition] = sourceWithMarker(R"(
local operation = buffer.|
)");
    auto bufferCompletionUri = newDocument(workspace, "rive_buffer_completion.luau", bufferCompletionSource);
    lsp::CompletionParams bufferCompletionParams;
    bufferCompletionParams.textDocument = lsp::TextDocumentIdentifier{bufferCompletionUri};
    bufferCompletionParams.position = bufferCompletionPosition;
    auto bufferCompletions = workspace.completion(bufferCompletionParams, nullptr);

    auto convert = std::find_if(bufferCompletions.begin(), bufferCompletions.end(), [](const lsp::CompletionItem& item) {
        return item.label == "convert";
    });
    REQUIRE(convert != bufferCompletions.end());
    REQUIRE(convert->documentation);
    CHECK(convert->documentation->value.find("numeric elements") != std::string::npos);

    auto [bufferHoverSource, bufferHoverPosition] = sourceWithMarker(R"(
local value = buffer.|readf16(buffer.create(2), 0)
)");
    auto bufferHoverUri = newDocument(workspace, "rive_buffer_hover.luau", bufferHoverSource);
    lsp::HoverParams bufferHoverParams;
    bufferHoverParams.textDocument = lsp::TextDocumentIdentifier{bufferHoverUri};
    bufferHoverParams.position = bufferHoverPosition;
    auto bufferHover = workspace.hover(bufferHoverParams, nullptr);

    REQUIRE(bufferHover);
    CHECK(bufferHover->contents.value.find("half-precision") != std::string::npos);
}

TEST_SUITE_END();
