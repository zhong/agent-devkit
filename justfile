# Agent DevKit — Root Task Entrypoint

default:
  @just --list

# Audit host full-stack correctness tools, LSP plugins, PATH priority, and active agent skills
doctor:
  ./bin/dev-doctor

# One-command upgrade for Agent DevKit skills, symlinks, and host toolchains
upgrade *args:
  ./bin/dev-upgrade {{args}}

# Format kit Python CLIs and shell template
fmt:
  ruff format bin/dev-init bin/dev-doctor bin/dev-upgrade
  shfmt -i 2 -ci -bn -w templates/bash/scripts/example.sh

# Strictly lint & typecheck kit CLIs (Python 3.9 strict) and shell template
lint:
  ruff format --check bin/dev-init bin/dev-doctor bin/dev-upgrade
  ruff check --target-version py39 --select E,F,W,I,B,UP,SIM,RUF bin/dev-init bin/dev-doctor bin/dev-upgrade
  pyright --pythonversion 3.9 bin/dev-init bin/dev-doctor bin/dev-upgrade
  shfmt -i 2 -ci -bn -d templates/bash/scripts/example.sh
  shellcheck -x templates/bash/scripts/example.sh

# End-to-end smoke & regression tests for all 6 templates and CLI guardrails
test-templates:
  #!/usr/bin/env bash
  set -euo pipefail
  tmp="$(mktemp -d)"
  trap 'rm -rf "${tmp}"' EXIT
  kit_root="$(pwd -P)"

  printf '\n=== [1/8] bash (recursive + extensionless shebang + empty scripts/ + fail-closed) ===\n'
  ./bin/dev-init bash "${tmp}/demo-sh"
  mkdir -p "${tmp}/demo-sh/scripts/sub"
  printf '#!/usr/bin/env bash\nset -euo pipefail\nprintf "ok\\n"\n' >"${tmp}/demo-sh/scripts/sub/helper.sh"
  (cd "${tmp}/demo-sh" && just gate)
  # Extensionless shebang script with unquoted expansion must be caught by shellcheck
  printf '#!/usr/bin/env bash\nset -euo pipefail\necho $UNQUOTED\n' >"${tmp}/demo-sh/scripts/deploy"
  if (cd "${tmp}/demo-sh" && just gate >/dev/null 2>&1); then
    printf 'FAIL: bash just gate missed shellcheck on extensionless scripts/deploy\n' >&2
    exit 1
  fi
  rm -f "${tmp}/demo-sh/scripts/deploy"
  # Empty scripts/ directory must fail closed
  rm -rf "${tmp}/demo-sh/scripts" && mkdir -p "${tmp}/demo-sh/scripts"
  if (cd "${tmp}/demo-sh" && just gate >/dev/null 2>&1); then
    printf 'FAIL: bash just gate returned 0 on empty scripts/\n' >&2
    exit 1
  fi
  # Restore a valid script, then verify missing shfmt/shellcheck fails closed even on Ubuntu CI
  printf '#!/usr/bin/env bash\nset -euo pipefail\nprintf "ok\\n"\n' >"${tmp}/demo-sh/scripts/ok.sh"
  mkdir -p "${tmp}/no-lint-bin"
  ln -s "$(command -v bash)" "${tmp}/no-lint-bin/bash"
  if (cd "${tmp}/demo-sh" && env PATH="${tmp}/no-lint-bin" "$(command -v just)" gate >/dev/null 2>&1); then
    printf 'FAIL: bash just gate returned 0 when shfmt/shellcheck were missing from PATH\n' >&2
    exit 1
  fi

  printf '\n=== [2/8] go (fmt + check + race + vuln) ===\n'
  ./bin/dev-init go "${tmp}/demo-go"
  (cd "${tmp}/demo-go" && just fmt && just gate)

  printf '\n=== [3/8] python (digit prefix + keyword + stdlib collision + pytest collision) ===\n'
  ./bin/dev-init python "${tmp}/2026-demo-py"
  test -d "${tmp}/2026-demo-py/src/pkg_2026_demo_py"
  (cd "${tmp}/2026-demo-py" && just gate)
  ./bin/dev-init python "${tmp}/async"
  test -d "${tmp}/async/src/async_"
  (cd "${tmp}/async" && just gate)
  ./bin/dev-init python "${tmp}/http"
  test -d "${tmp}/http/src/http_"
  (cd "${tmp}/http" && just gate)
  ./bin/dev-init python "${tmp}/pytest"
  test -d "${tmp}/pytest/src/pytest_app"
  (cd "${tmp}/pytest" && just gate)
  ./bin/dev-init python "${tmp}/tomllib"
  test -d "${tmp}/tomllib/src/tomllib_"
  (cd "${tmp}/tomllib" && just gate)
  ./bin/dev-init python "${tmp}/pluggy"
  test -d "${tmp}/pluggy/src/pluggy_app"
  (cd "${tmp}/pluggy" && just gate)

  printf '\n=== [4/8] typescript (nested test + negative Biome check) ===\n'
  ./bin/dev-init ts "${tmp}/demo-ts"
  mkdir -p "${tmp}/demo-ts/src/nested"
  cat >"${tmp}/demo-ts/src/nested/sub.test.ts" <<'EOF'
  import assert from "node:assert/strict";
  import test from "node:test";
  import { safeDiv } from "../index.ts";

  test("nested test runs via recursive glob", () => {
    assert.deepEqual(safeDiv(10, 2), { ok: true, value: 5 });
  });
  EOF
  (cd "${tmp}/demo-ts" && just gate)
  cat >"${tmp}/demo-ts/src/bad.ts" <<'EOF'
  async function work(): Promise<void> {}
  export function bad(x: any): void {
    work();
    console.log(x);
  }
  EOF
  if (cd "${tmp}/demo-ts" && biome check --error-on-warnings . >/dev/null 2>&1); then
    printf 'FAIL: biome failed to reject explicit any / floating promise\n' >&2
    exit 1
  fi
  rm -f "${tmp}/demo-ts/src/bad.ts"

  printf '\n=== [5/8] rust (custom --name + digit prefix + keyword + cargo audit) ===\n'
  ./bin/dev-init rust "${tmp}/demo-rs-dir" --name custom-cli
  (cd "${tmp}/demo-rs-dir" && grep -q '^name = "custom-cli"' Cargo.toml && just gate)
  ./bin/dev-init rust "${tmp}/2026-cli"
  (cd "${tmp}/2026-cli" && grep -q '^name = "app-2026-cli"' Cargo.toml && just gate)
  ./bin/dev-init rust "${tmp}/self"
  (cd "${tmp}/self" && grep -q '^name = "app-self"' Cargo.toml && just gate)

  printf '\n=== [6/8] rust-formal (custom --name + gate with audit + miri) ===\n'
  ./bin/dev-init rust-formal "${tmp}/demo-rs-formal" --name formal-app
  (cd "${tmp}/demo-rs-formal" && grep -q '^name = "formal-app"' crates/app/Cargo.toml && just gate && just miri)

  printf '\n=== [7/8] dev-init CLI guardrails (".", symlink name, empty, loop, kit-dir, bad args) ===\n'
  ./bin/dev-init list >/dev/null
  test "$(./bin/dev-init templates-path)" = "${kit_root}/templates"
  mkdir -p "${tmp}/inplace-go"
  (cd "${tmp}/inplace-go" && "${kit_root}/bin/dev-init" go . && just gate)
  # Symlinked directory keeps the symlink's basename, not the target's basename
  mkdir -p "${tmp}/vol_12345"
  ln -s "${tmp}/vol_12345" "${tmp}/my-nice-service"
  ./bin/dev-init go "${tmp}/my-nice-service"
  grep -q '^module my-nice-service$' "${tmp}/vol_12345/go.mod"
  # Reject non-empty directory, empty string target, symlink loop, kit repo target, bad template/flag
  if ./bin/dev-init go "${tmp}/inplace-go" 2>/dev/null; then
    printf 'FAIL: dev-init overwrote non-empty directory\n' >&2
    exit 1
  fi
  if ./bin/dev-init bash "" 2>/dev/null; then
    printf 'FAIL: dev-init accepted empty target string\n' >&2
    exit 1
  fi
  ln -s "${tmp}/loop-b" "${tmp}/loop-a"
  ln -s "${tmp}/loop-a" "${tmp}/loop-b"
  if ./bin/dev-init bash "${tmp}/loop-a" 2>/dev/null; then
    printf 'FAIL: dev-init accepted symlink loop\n' >&2
    exit 1
  fi
  if ./bin/dev-init bash "${kit_root}/templates/polluted" 2>/dev/null; then
    printf 'FAIL: dev-init allowed scaffolding inside kit repository\n' >&2
    exit 1
  fi
  test ! -e "${kit_root}/templates/polluted"
  if ./bin/dev-init nonexistent "${tmp}/never-created/sub" 2>/dev/null; then
    printf 'FAIL: unknown template should fail\n' >&2
    exit 1
  fi
  test ! -e "${tmp}/never-created"
  if ./bin/dev-init go "${tmp}/bad-flag" --unknown 2>/dev/null; then
    printf 'FAIL: unknown flag should fail\n' >&2
    exit 1
  fi
  test ! -e "${tmp}/bad-flag"

  printf '\n=== [8/8] dev-upgrade (dry-run, isolated HOME, parent-symlink safety, mock rust-anything) ===\n'
  ./bin/dev-upgrade --dry-run --skip-pull --no-doctor >/dev/null
  ./bin/dev-upgrade --skills-only --dry-run --skip-pull --no-doctor >/dev/null
  ./bin/dev-upgrade --tools-only --dry-run --no-doctor >/dev/null
  syn_home="${tmp}/upgrade-home"
  mkdir -p "${syn_home}/.claude"
  extra_path="${PATH}"
  if ! command -v rust-anything >/dev/null 2>&1; then
    mkdir -p "${tmp}/mock-bin"
    cat >"${tmp}/mock-bin/rust-anything" <<'EOF'
  #!/usr/bin/env bash
  set -euo pipefail
  mkdir -p "${HOME}/.claude/skills/rust-anything"
  printf -- '---\nname: rust-anything\ndescription: >-\n  Port non-Rust code to Rust.\n---\n# mock\n' >"${HOME}/.claude/skills/rust-anything/SKILL.md"
  EOF
    chmod +x "${tmp}/mock-bin/rust-anything"
    extra_path="${tmp}/mock-bin:${PATH}"
  fi
  PATH="${extra_path}" HOME="${syn_home}" CARGO_HOME="${CARGO_HOME:-${HOME}/.cargo}" RUSTUP_HOME="${RUSTUP_HOME:-${HOME}/.rustup}" \
    ./bin/dev-upgrade --skills-only --skip-pull --no-doctor
  test -L "${syn_home}/.local/bin/dev-init"
  test -L "${syn_home}/.local/bin/dev-doctor"
  test -L "${syn_home}/.local/bin/dev-upgrade"
  test -L "${syn_home}/.agents/skills/dev-bootstrap"
  test -r "${syn_home}/.agents/skills/ohmyrust/SKILL.md"
  test -r "${syn_home}/.agents/skills/rust-anything/SKILL.md"
  grep -q 'dev-bootstrap' "${syn_home}/.agents/skills/rust-anything/SKILL.md"
  test -L "${syn_home}/.claude/skills/dev-bootstrap"
  test -L "${syn_home}/.claude/skills/ohmyrust"
  test -L "${syn_home}/.claude/skills/rust-anything"
  # Verify rust-anything sandboxed extraction leaves real/synthetic ~/.claude.json untouched (zero MCP injection)
  test ! -e "${syn_home}/.claude.json"
  test ! -e "${syn_home}/.codex"
  test ! -e "${syn_home}/.gemini"
  # Verify parent-dir symlink (~/.claude/skills -> ~/.agents/skills) never destroys canonical skills or creates ELOOP
  alias_home="${tmp}/alias-home"
  mkdir -p "${alias_home}/.agents/skills" "${alias_home}/.claude"
  ln -s "${alias_home}/.agents/skills" "${alias_home}/.claude/skills"
  PATH="${extra_path}" HOME="${alias_home}" CARGO_HOME="${CARGO_HOME:-${HOME}/.cargo}" RUSTUP_HOME="${RUSTUP_HOME:-${HOME}/.rustup}" \
    ./bin/dev-upgrade --skills-only --skip-pull --no-doctor
  test -d "${alias_home}/.agents/skills/ohmyrust"
  test ! -L "${alias_home}/.agents/skills/ohmyrust"
  test -r "${alias_home}/.agents/skills/ohmyrust/SKILL.md"
  test -r "${alias_home}/.agents/skills/rust-anything/SKILL.md"
  test -r "${alias_home}/.claude/skills/dev-bootstrap/SKILL.md"

  printf '\nALL 8 TEMPLATE & CLI REGRESSION SUITES PASSED.\n'

# Full pre-completion gate for this repository
gate: doctor lint test-templates
