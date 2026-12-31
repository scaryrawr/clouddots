# Cloud Dots

**Cloud Dots** provides development environment customizations for [GitHub Codespaces](https://docs.github.com/en/codespaces/setting-your-user-preferences/personalizing-github-codespaces-for-your-account) and [VS Code Devcontainers](https://code.visualstudio.com/docs/devcontainers/containers#_personalizing-with-dotfile-repositories).

## Script Organization

Scripts are organized by function for clarity and maintainability:

- **setup.sh**: Main orchestrator. Runs all other scripts in the correct order.
- **setup/**: Setup scripts and helpers.
  - **setup/core/**: Bootstrap + package managers.
    - **setup/core/system-deps.sh**: Installs system-level dependencies (apt/dnf).
    - **setup/core/homebrew.sh**: Installs Homebrew and development tools.
  - **setup/shells/**: Shell-specific config.
    - **setup/shells/setup-bash.sh**
    - **setup/shells/setup-fish.sh**
  - **setup/editors/**: Editor config.
    - **setup/editors/setup-neovim.sh**
    - **setup/editors/setup-vscode.sh**
  - **setup/terminal/**: Terminal tools config.
    - **setup/terminal/setup-git.sh** (no-op unless Codespaces/DevPod): Wires [hunk](https://github.com/modem-dev/hunk) as the git pager and difftool; delta stays for `git add -p` and fzf previews.
    - **setup/terminal/setup-bat.sh**: Configures bat theme.
  - **setup/ai/**: AI tooling config.
    - **setup/ai/setup-opencode.sh**: Configures OpenCode with sharing disabled.
  - **setup/shims/**: Command wrapper scripts symlinked to `~/.local/bin/`.
  - **setup/setup-editors.sh**, **setup/setup-terminal.sh**, **setup/setup-ai.sh**, **setup/setup-shims.sh**: Category runners.

### Order of Execution

1. setup/core/system-deps.sh
2. setup/core/homebrew.sh
3. fnm install (inline in setup.sh)
4. setup/shells/setup-bash.sh
5. setup/shells/setup-fish.sh
6. setup/setup-editors.sh
7. setup/setup-terminal.sh
8. setup/setup-ai.sh
9. setup/setup-shims.sh

## What it does in Codespaces & Devcontainers

- **Automatic system package management** (apt/dnf): Installs core CLI tools for cloud development (fish, file, jq, ncat, time).
- **Homebrew**: Installs development tools including ast-grep, fzf, eza, zoxide, ripgrep, bat, fd, git-delta, hunk, neovim, uv, OpenCode, and worktrunk.
- **fish shell**:
  - [fisher](https://github.com/jorgebucaran/fisher)
  - [tide](https://github.com/IlanCosman/tide) prompt
  - [fzf.fish](https://github.com/scaryrawr/fzf.fish)
  - [fish-eza](https://github.com/scaryrawr/fish-eza) (with icons)
  - [zoxide.fish](https://github.com/scaryrawr/zoxide.fish)
- **Language tooling**: Language servers, formatters, and linters are supplied by the container or project environment, not installed globally by these dotfiles.
- **AI tools**: OpenCode (via Homebrew).
