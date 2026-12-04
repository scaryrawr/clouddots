# Copilot Instructions

## Architecture

Cloud Dots is a development-environment configuration repo for GitHub Codespaces, VS Code Devcontainers, and Copilot cloud sandboxes. The Codespaces and Devcontainer entry point is `setup.sh`, which orchestrates all other scripts in a fixed order:

1. `setup/core/system-deps.sh` — apt/dnf packages
2. `setup/core/homebrew.sh` — Homebrew + CLI tools
3. fnm + Node.js (inline in setup.sh)
4. Shell configs (bash → fish)
5. `setup/setup-editors.sh` → runs all `setup/editors/setup-*.sh`
6. `setup/setup-terminal.sh` → runs all `setup/terminal/setup-*.sh`
7. `setup/setup-ai.sh` → runs all `setup/ai/setup-*.sh`
8. `setup/setup-shims.sh` → symlinks `setup/shims/*` to `~/.local/bin/`

Category runners (`setup-editors.sh`, `setup-terminal.sh`, `setup-ai.sh`) auto-discover and run all `setup-*.sh` files in their subdirectory via glob. New tools are added by creating a `setup-<name>.sh` file in the appropriate subdirectory.

Shims in `setup/shims/` are wrapper scripts that get symlinked into `~/.local/bin/`. Do not add repo-managed package-manager auth shims; Codespaces handles authentication for supported tools.

Repo-owned configuration is kept as static files in `setup/config/`, organized to mirror each tool's destination path. Installer scripts copy these into place (clobbering with `cp -f`) rather than generating them with heredocs. This makes config content reviewable, diffable, and editable directly instead of buried inside shell strings.

## Testing

**Only run and test scripts inside devcontainers — never locally.** Open the repo in a devcontainer (`.devcontainer/devcontainer.json`) and run `bash setup.sh`. There is no test suite; validation is manual.

Set `STRICT_MODE=true` or `CI=true` to enable `set -e` in the top-level orchestrator.

## Code Style

- Shebang: `#!/usr/bin/env bash`
- Use `set -e` for error handling in individual scripts
- Variable names: `lowercase_with_underscores`
- Arrays: bash arrays with `"${array[@]}"` quoting
- Conditionals: `[[ ]]` for tests, `command -v` for existence checks
- Paths: `$HOME` not `~`, always quote paths
- Binaries install to `~/.local/bin`, configs to `~/.config/`

## Repository Structure

- `setup.sh` — Main orchestrator entry point
- `setup/core/` — Bootstrap: system packages, Homebrew
- `setup/config/` — Checked-in static config files, grouped by destination (`fish/conf.d/`, `copilot/`, `bat/`), copied into place by installers
- `setup/shells/` — Shell configs (bash, fish)
- `setup/editors/` — Editor setup (Neovim, VS Code)
- `setup/terminal/` — Terminal tools (git, bat)
- `setup/ai/` — AI tooling (Copilot)
- `setup/shims/` — Command compatibility wrappers symlinked to `~/.local/bin/`
- `setup/setup-*.sh` — Category runners that auto-discover scripts in subdirectories
- `.devcontainer/` — Devcontainer definitions for testing

## Validation

- Lint shell scripts with `shellcheck`: `shellcheck setup/**/*.sh setup.sh`
- There is no automated test suite. Validate by running `bash setup.sh` inside a devcontainer.

## Key Conventions

- **Idempotency**: Every script must be safe to run multiple times. Check if tools/configs exist before installing or writing. Use `grep -qxF` before appending lines to config files.
- **Clone-or-pull pattern**: Git-based plugins use a consistent pattern — clone if missing, `git pull` if present.
- **Static config files**: Repo-owned config content lives as checked-in static files under `setup/config/`, mirroring the destination layout (e.g. `setup/config/bat/config` → `~/.config/bat/config`, `setup/config/fish/conf.d/*.fish` → `~/.config/fish/conf.d/`). Installers resolve them via `config_dir="$script_dir/../config/<tool>"` and copy with `cp -f` for clobbered configs. Reserve heredocs for dynamic/generated values only. For user-seeded defaults (files users are expected to edit), copy only when the destination is missing.
- **Execution order matters**: Scripts depend on tools installed by earlier stages. Follow the established order in setup.sh.
- **Strict mode is opt-in**: Individual scripts use `set -e`, but setup.sh only enables it when `STRICT_MODE=true` or `CI=true`. Category runners propagate the flag by checking `[[ $- == *e* ]]`.
- **Never let Homebrew install `node`**: Codespaces ships its own global node install, and `brew remove node` fails when a brew formula depends on it. Do NOT add Homebrew formulae that depend on `node` (e.g. `prettier`, `yaml-language-server`, `markdownlint-cli2`) to `homebrew.sh`. Leave language servers, formatters, and linters to the container or project environment rather than installing them globally with npm. Before adding any formula to `homebrew.sh`, verify it doesn't pull in node (check `dependencies` at `formulae.brew.sh/api/formula/<name>.json`, or `brew deps <name>`).
- **Leave language toolchains to the devcontainer**: Do not add language runtimes, SDKs, compilers, or the LazyVim language-tooling bundle to `setup/core/homebrew.sh`; they can conflict with tooling supplied by the devcontainer. Enabling a LazyVim language extra is not a reason to install its toolchain globally.
- **AI capabilities: plugins vs. skills (two distinct sources)**: `setup/config/copilot/settings.json` enables Anti-Slop from `scaryrawr/scarypilot` for Codespaces/Devcontainers; the separate `.copilot/settings.json` cloud profile enables Anti-Slop and pstack. `setup/ai/setup-copilot.sh` merges managed settings without removing unrelated user settings or plugin entries. `setup/ai/setup-skills.sh` independently installs portable skills via `gh skill install ... --scope user --agent github-copilot`; do not remove these skills merely because a plugin is removed.
- **Remote-session detection (keep the full var set in sync)**: Remote browser forwarding (`BROWSER=$HOME/browser-opener.sh`) gates on the presence of any of `$SSH_CONNECTION $SSH_CLIENT $SSH_TTY $DEVPOD $REMOTE_CONTAINERS`. Devcontainers/DevPod sessions often have empty `SSH_*` but set `DEVPOD`/`REMOTE_CONTAINERS`, so checking only `SSH_*` misses them. This test is duplicated across `setup/shells/setup-bash.sh` and `setup/config/fish/conf.d/browser.fish` — update both together. (Codespaces-secrets gates that require SSH-into-a-codespace intentionally check only `SSH_*`.)
- **Diff tooling (hunk + delta coexist deliberately)**: hunk is git's `core.pager` and the native `git-difftool` choice (interactive review TUI). delta is kept on purpose for streaming/non-TTY consumers where hunk only echoes raw diff: git `interactive.diffFilter` (`git add -p`) and fish's `fzf_diff_highlighter`. Do not remove delta to "consolidate" on hunk. See `setup/terminal/setup-git.sh` and `setup/terminal/git-difftool.sh`.
