#!/bin/bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WRAPPER="${REPO_DIR}/bin/rive/rive-luau-analyze"
LSP_WRAPPER="${REPO_DIR}/bin/rive/rive-luau-lsp"
TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/rive-wrapper-test.XXXXXX")"

cleanup() {
    rm -rf -- "${TEST_DIR}"
}
trap cleanup EXIT

FAKE_ANALYZER="${TEST_DIR}/fake-luau-lsp"
CONFIG_FILE="${TEST_DIR}/project with spaces.luaurc"
printf '%s\n' '{"languageMode":"strict"}' >"${CONFIG_FILE}"
cat >"${FAKE_ANALYZER}" <<'SH'
#!/bin/bash
seen_formatter=false
seen_config=false
expect_config=false
for argument in "$@"; do
    if [ "${expect_config}" = true ]; then
        if [ "${argument}" != "${FAKE_CONFIG_PATH}" ]; then
            echo "configuration path was not preserved" >&2
            exit 8
        fi
        seen_config=true
        expect_config=false
        continue
    fi
    case "${argument}" in
        --formatter=plain)
            seen_formatter=true
            ;;
        --base-luaurc)
            expect_config=true
            ;;
        --base-luaurc=*)
            if [ "${argument#--base-luaurc=}" != "${FAKE_CONFIG_PATH}" ]; then
                echo "configuration path was not preserved" >&2
                exit 8
            fi
            seen_config=true
            ;;
        --luaurc*)
            echo "wrapper alias was not translated" >&2
            exit 8
            ;;
        fixture.luau)
            if [ "${seen_formatter}" != true ]; then
                echo "analyzer option was forwarded after the fixture path" >&2
                exit 8
            fi
            ;;
    esac
done

case "${FAKE_ANALYZER_MODE:-clean}" in
    config-*)
        if [ "${seen_config}" != true ]; then
            echo "configuration option was not forwarded" >&2
            exit 8
        fi
        ;;
esac

case "${FAKE_ANALYZER_MODE:-clean}" in
    clean)
        echo "[INFO] Loading definitions file: @rive - /tmp/rive-globals.d.luau"
        exit 0
        ;;
    diagnostics)
        echo "[INFO] Loading definitions file: @rive - /tmp/rive-globals.d.luau"
        echo "fixture.luau:1:1-5: TypeError: example diagnostic"
        exit 0
        ;;
    failure)
        echo "analyzer process failed" >&2
        exit 7
        ;;
    config-clean|config-diagnostics|config-failure|config-unexpected-info|config-error)
        echo "[INFO] Loading definitions file: @rive - /tmp/rive-globals.d.luau"
        echo "[INFO] Loading Luau configuration from ${FAKE_CONFIG_PATH}"
        case "${FAKE_ANALYZER_MODE}" in
            config-diagnostics) echo "fixture.luau:1:1-5: TypeError: example diagnostic" ;;
            config-failure) exit 7 ;;
            config-unexpected-info) echo "[INFO] Loading Luau configuration failed: example" ;;
            config-error) echo "[ERROR] Invalid Luau configuration: example" ;;
        esac
        exit 0
        ;;
    lsp)
        printf '%s\n' "$*"
        exit 5
        ;;
    *)
        echo "unknown fake analyzer mode" >&2
        exit 9
        ;;
esac
SH
chmod 755 "${FAKE_ANALYZER}"

run_wrapper() {
    local mode="$1"
    local expected_status="$2"
    local expected_output="$3"
    shift 3
    local output
    local wrapper_status

    set +e
    output="$(
        FAKE_ANALYZER_MODE="${mode}" \
        FAKE_CONFIG_PATH="${CONFIG_FILE}" \
        RIVE_LUAU_LSP_BIN="${FAKE_ANALYZER}" \
        RIVE_LUAU_DEFS_FILE="${REPO_DIR}/extension/definitions/rive-globals.d.luau" \
        "${WRAPPER}" --formatter=plain "$@" fixture.luau 2>&1
    )"
    wrapper_status=$?
    set -e

    if [ "${wrapper_status}" -ne "${expected_status}" ]; then
        echo "${mode}: expected status ${expected_status}, got ${wrapper_status}" >&2
        echo "${output}" >&2
        exit 1
    fi
    if [ "${output}" != "${expected_output}" ]; then
        echo "${mode}: unexpected output" >&2
        printf 'expected: %s\nactual: %s\n' "${expected_output}" "${output}" >&2
        exit 1
    fi
}

run_wrapper clean 0 ""
run_wrapper diagnostics 1 "fixture.luau:1:1-5: TypeError: example diagnostic"
run_wrapper failure 7 "analyzer process failed"
run_wrapper config-clean 0 "" --luaurc "${CONFIG_FILE}"
run_wrapper config-clean 0 "" "--luaurc=${CONFIG_FILE}"
run_wrapper config-clean 0 "" --base-luaurc "${CONFIG_FILE}"
run_wrapper config-diagnostics 1 "fixture.luau:1:1-5: TypeError: example diagnostic" --luaurc "${CONFIG_FILE}"
run_wrapper config-failure 7 "" --luaurc "${CONFIG_FILE}"
run_wrapper config-unexpected-info 1 "[INFO] Loading Luau configuration failed: example" --luaurc "${CONFIG_FILE}"
run_wrapper config-error 1 "[ERROR] Invalid Luau configuration: example" --luaurc "${CONFIG_FILE}"

set +e
lsp_output="$(
    FAKE_ANALYZER_MODE=lsp \
    RIVE_LUAU_LSP_BIN="${FAKE_ANALYZER}" \
    RIVE_LUAU_DEFS_FILE="${REPO_DIR}/extension/definitions/rive-globals.d.luau" \
    RIVE_LUAU_DOCS_FILE="${REPO_DIR}/extension/definitions/luau-api-docs.json" \
    "${LSP_WRAPPER}" --flag:RiveWrapperProbe=true 2>&1
)"
lsp_status=$?
set -e

if [ "${lsp_status}" -ne 5 ]; then
    echo "lsp: expected status 5, got ${lsp_status}" >&2
    echo "${lsp_output}" >&2
    exit 1
fi
case "${lsp_output}" in
    *"lsp --definitions=@rive="*" --docs="*" --flag:LuauSolverV2=true --force-strict-mode --flag:RiveWrapperProbe=true") ;;
    *)
        echo "lsp: wrapper did not forward the canonical arguments" >&2
        echo "${lsp_output}" >&2
        exit 1
        ;;
esac

ACTUAL_LSP="${REPO_DIR}/build/luau-lsp"
if [ -x "${ACTUAL_LSP}" ]; then
    actual_help="$(RIVE_LUAU_LSP_BIN="${ACTUAL_LSP}" "${LSP_WRAPPER}" --help 2>&1)"
    case "${actual_help}" in
        *"--force-strict-mode"*) ;;
        *)
            echo "lsp: built server did not accept the wrapper's strict-mode option" >&2
            echo "${actual_help}" >&2
            exit 1
            ;;
    esac

    # Exercise actual discovery logging and errors, not just mocked messages.
    cp "${CONFIG_FILE}" "${TEST_DIR}/.luaurc"
    printf '%s\n' 'local value: number = 1' 'print(value)' >"${TEST_DIR}/clean.luau"
    printf '%s\n' 'local value: number = "wrong"' 'print(value)' >"${TEST_DIR}/error.luau"
    printf '%s\n' '{"languageMode":123}' >"${TEST_DIR}/invalid.luaurc"
    clean_output="$(RIVE_LUAU_LSP_BIN="${ACTUAL_LSP}" "${WRAPPER}" --formatter=plain --luaurc "${CONFIG_FILE}" "${TEST_DIR}/clean.luau" 2>&1)"
    if [ -n "${clean_output}" ]; then
        echo "actual config: clean analysis should emit no actionable output" >&2
        echo "${clean_output}" >&2
        exit 1
    fi
    for input in error.luau invalid.luaurc invalid-auto; do
        config="${CONFIG_FILE}"
        script="${TEST_DIR}/error.luau"
        expected="TypeError"
        if [ "${input}" = invalid.luaurc ]; then
            config="${TEST_DIR}/invalid.luaurc"
            script="${TEST_DIR}/clean.luau"
            expected="Expected field value"
        elif [ "${input}" = invalid-auto ]; then
            mkdir "${TEST_DIR}/invalid-auto"
            cp "${TEST_DIR}/invalid.luaurc" "${TEST_DIR}/invalid-auto/.luaurc"
            cp "${TEST_DIR}/clean.luau" "${TEST_DIR}/invalid-auto/clean.luau"
            script="${TEST_DIR}/invalid-auto/clean.luau"
            expected="Expected field value"
        fi
        set +e
        actual_output="$(RIVE_LUAU_LSP_BIN="${ACTUAL_LSP}" "${WRAPPER}" --formatter=plain --luaurc "${config}" "${script}" 2>&1)"
        actual_status=$?
        set -e
        if [ "${actual_status}" -ne 1 ]; then
            echo "actual ${input}: expected status 1, got ${actual_status}" >&2
            echo "${actual_output}" >&2
            exit 1
        fi
        case "${actual_output}" in
            *"${expected}"*) ;;
            *) echo "actual ${input}: expected diagnostic was lost: ${actual_output}" >&2; exit 1 ;;
        esac
        case "${actual_output}" in
            *"[INFO] Loading Luau configuration from "*) echo "actual ${input}: routine load info leaked" >&2; exit 1 ;;
        esac
    done
fi

echo "rive-wrapper-tests: analyzer/LSP exits, explicit configuration aliases and actual config diagnostics passed"
