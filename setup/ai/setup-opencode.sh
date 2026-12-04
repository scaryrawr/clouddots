#!/usr/bin/env bash
set -e

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config_dir="$script_dir/../config/opencode"

mkdir -p "$HOME/.config/opencode"
cp -f "$config_dir/opencode.json" "$HOME/.config/opencode/opencode.json"
