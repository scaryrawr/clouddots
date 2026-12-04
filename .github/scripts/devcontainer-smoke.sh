#!/usr/bin/env bash
set -euo pipefail

STRICT_MODE=true bash setup.sh

command -v node >/dev/null
command -v npm >/dev/null

# The expected config line must retain its variable references literally.
# shellcheck disable=SC2016
grep -Fxq '[[ -r "$HOME/.bashenv" ]] && source "$HOME/.bashenv"' "$HOME/.bashrc"
BASH_ENV="$HOME/.bashenv" bash -c '
  command -v node >/dev/null &&
    [[ "$(type -t cd)" == builtin ]]
'
grep -Fxq "set -q BASH_ENV; or set -gx BASH_ENV \"\$HOME/.bashenv\"" "$HOME/.config/fish/conf.d/bashenv.fish"
fish --command '
  command -q fisher &&
    command -q tide &&
    replay "true" &&
    not functions -q cd
'
