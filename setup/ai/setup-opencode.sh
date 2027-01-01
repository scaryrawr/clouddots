#!/usr/bin/env bash
set -e

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config_dir="$script_dir/../config/opencode"

mkdir -p "$HOME/.config/opencode"
cp -f "$config_dir/cli.json" "$HOME/.config/opencode/cli.json"
cp -f "$config_dir/opencode.json" "$HOME/.config/opencode/opencode.json"

# Ensure brew is on PATH for the rest of this script
if [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
elif [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

opencode plugin add @scaryrawr/opencode-local-llm
opencode plugin add @scaryrawr/opencode-anti-slop
opencode plugin add @scaryrawr/opencode-lint
