# Reproducible Machine Environment Guide (macOS & Linux)

This guide reproduces the full minimal, correctness-first environment from scratch.
Commands below show **macOS (Apple Silicon / Homebrew)** first, with Linux equivalents where they differ.

## 1. Shell `PATH` Priority

On macOS Zsh, add to `~/.zshenv` (applies to non-login & non-interactive Zsh, deduplicated):
```zsh
typeset -U path PATH
path=("$HOME/.cargo/bin" "$HOME/.local/bin" "$HOME/go/bin" "/opt/homebrew/bin" "/opt/homebrew/sbin" $path)
export PATH
```

And in `~/.zprofile` (after `brew shellenv`, keeps priority above macOS `path_helper`):
```zsh
eval "$(/opt/homebrew/bin/brew shellenv zsh)"
typeset -U path PATH
path=("$HOME/.cargo/bin" "$HOME/.local/bin" "$HOME/go/bin" $path)
export PATH
```

On Linux (`~/.profile` / `~/.bashrc` / `~/.zshrc`), prepend `"$HOME/.cargo/bin:$HOME/.local/bin:$HOME/go/bin"` ahead of system paths.

## 2. Host Correctness Tools

### Core & Multi-Language

**macOS (Homebrew):**
```sh
brew install just pkgconf go uv node pnpm golangci-lint shellcheck shfmt biome rg jq gh
```

**Ubuntu 24.04 / Debian Linux:**
```sh
sudo apt-get update && sudo apt-get install -y --no-install-recommends \
  build-essential pkg-config libssl-dev shellcheck shfmt ripgrep jq
# Install just, go, uv, node (>= 22.18 / 24), pnpm, golangci-lint (v2+), and biome (v2+)
# via their official installers or see .github/workflows/ci.yml for exact pinned commands.
```

*(Requires Node >= 22.18, 23.6, or 24+ for flagless TypeScript `node --test` execution, plus `golangci-lint` >= v2 and `biome` >= v2.)*

### Rust (via `rustup` — do NOT install Homebrew `rust`)
```sh
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
  | sh -s -- -y --default-toolchain stable --component clippy,rustfmt,rust-src,rust-analyzer

rustup toolchain install nightly --component miri,rust-src

curl -L --proto '=https' --tlsv1.2 -sSf \
  https://raw.githubusercontent.com/cargo-bins/cargo-binstall/main/install-from-binstall-release.sh | bash

cargo binstall -y ohmyrust rust-anything cargo-nextest cargo-deny cargo-machete cargo-audit cargo-gc
```

### Go, Python, and TypeScript LSPs & Checkers
```sh
go install golang.org/x/tools/gopls@latest
go install golang.org/x/vuln/cmd/govulncheck@latest

uv tool install ruff
uv tool install pyright

npm install -g typescript typescript-language-server
```

## 3. Agent Plugins & Global Skills (Zero Extra Global MCP)

### Claude Code Official LSP Plugins (4 only, optional if using Claude Code)
```sh
for p in rust-analyzer-lsp gopls-lsp pyright-lsp typescript-lsp; do
  claude plugin install "${p}@claude-plugins-official"
done
```

### Global Skills (3 only, single source of truth in `~/.agents/skills/`)
Supported clients: **Claude Code**, **Antigravity CLI**, **Codex**, and **`pi`** (`pi` natively scans `~/.agents/skills/` — do **not** duplicate symlinks into `~/.pi/agent/skills/` or `pi` will emit name-collision warnings). Only symlink into the clients you have installed (`dev-doctor` skips uninstalled clients).

1. **`ohmyrust`** ([`agnogad/ohmyrust`](https://github.com/agnogad/ohmyrust)): run `ohmyrust install` (omit `--mcp` to keep global MCP clean), then ensure `~/.agents/skills/ohmyrust` is the canonical copy and symlink client directories to it.
2. **`rust-anything`** ([`erkamyaman/rust-anything`](https://github.com/erkamyaman/rust-anything)): install via `npx skills add erkamyaman/rust-anything` (or `rust-anything setup`) into `~/.agents/skills/rust-anything`, keeping its trigger description scoped to porting non-Rust code so it does not collide with `dev-bootstrap` on new Rust projects.
3. **`dev-bootstrap` + CLI symlinks** (from this repo):
   ```sh
   mkdir -p ~/.local/bin ~/.agents/skills
   ln -sfn "$PWD/bin/dev-init" ~/.local/bin/dev-init
   ln -sfn "$PWD/bin/dev-doctor" ~/.local/bin/dev-doctor
   ln -sfn "$PWD/bin/dev-upgrade" ~/.local/bin/dev-upgrade
   ln -sfn "$PWD/skills/dev-bootstrap" ~/.agents/skills/dev-bootstrap

   # Link into whichever agent clients you use (omit any you don't have installed)
   for d in ~/.claude/skills ~/.codex/skills ~/.gemini/config/skills; do
     mkdir -p "$d"
     for s in ohmyrust rust-anything dev-bootstrap; do
       rm -rf "$d/$s"
       ln -sfn "$HOME/.agents/skills/$s" "$d/$s"
     done
   done
   ```

## 4. Optional Remote `x86_64` Linux Host for `google/anneal`

On a native `x86_64` Ubuntu 24.04 Linux host (required because Anneal's capture residency
check intentionally rejects Apple Silicon Rosetta 2 mappings):

```sh
sudo apt-get update && sudo apt-get install -y --no-install-recommends bubblewrap build-essential pkg-config libssl-dev
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable
cargo install --locked cargo-anneal@0.2.0-alpha.17
cargo anneal setup --clear-old < /dev/null
```

Then from macOS (or another machine) inside any `rust-formal` project:
```sh
ANNEAL_SSH_HOST=user@x86-host just verify-formal-remote
```

## 5. Verify & Keep Up to Date

```sh
dev-doctor                   # Verify all tools, LSP plugins & global skills
dev-upgrade                  # One-command upgrade for skills, symlinks & host components
dev-upgrade --skills-only    # Fast upgrade for Agent DevKit + skills + symlinks only
dev-upgrade --dry-run        # Preview upgrade commands without changing anything
```
