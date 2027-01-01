#!/usr/bin/env bash
set -e

# Homebrew refuses to update its download trust store when this directory is
# group-writable, which can be inherited from Codespaces' default umask.
mkdir -p "$HOME/.homebrew"
chmod go-w "$HOME/.homebrew"

NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Ensure brew is on PATH for the rest of this script
if [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
elif [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# Homebrew may use Ubuntu's system Git, which does not support the global
# `zdiff3` setting used by newer Git versions.
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0=merge.conflictstyle
export GIT_CONFIG_VALUE_0=diff3

# opencode-v2 conflicts with any formula that installs the `opencode` binary:
# the old v1 tap formula, or homebrew/core's opencode.
for formula in anomalyco/tap/opencode opencode; do
  if brew list --formula "$formula" >/dev/null 2>&1; then
    brew uninstall --formula "$formula"
  fi
done

brew install -y \
  ast-grep \
  fzf \
  eza \
  zoxide \
  ripgrep \
  bat \
  fd \
  git-delta \
  modem-dev/tap/hunk \
  neovim \
  uv \
  worktrunk \
  anomalyco/tap/opencode-v2
