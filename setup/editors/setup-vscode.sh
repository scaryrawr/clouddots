#!/usr/bin/env bash
set -e

SETTINGS_JSON="$HOME/.vscode-remote/data/Machine/settings.json"

# If settings.json does not exist, exit early (not an error)
if [ ! -f "$SETTINGS_JSON" ]; then
  exit 0
fi

jq '. + {
  "terminal.integrated.tabs.title": "${sequence}"
}' "$SETTINGS_JSON" >tmp.json
mv tmp.json "$SETTINGS_JSON"
