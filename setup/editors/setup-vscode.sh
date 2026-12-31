#!/usr/bin/env bash
set -e

SETTINGS_JSON="$HOME/.vscode-remote/data/Machine/settings.json"

# If settings.json does not exist, exit early (not an error)
if [ ! -f "$SETTINGS_JSON" ]; then
  exit 0
fi

jq '
  del(
    .["chat.agent.maxRequests"],
    .["chat.edits2.enabled"],
    .["chat.math.enabled"],
    .["chat.mcp.autoStart"],
    .["chat.tools.terminal.enableAutoApprove"],
    .["chat.useClaudeSkills"],
    .["chat.useNestedAgentsMdFiles"],
    .["github.copilot.chat.agent.autoFix"],
    .["github.copilot.chat.agent.thinkingTool"],
    .["github.copilot.chat.codesearch.enabled"],
    .["github.copilot.chat.editor.temporalContext.enabled"],
    .["github.copilot.chat.generateTests.codeLens"],
    .["inlineChat.enableV2"],
    .["inlineChat.lineEmptyHint"],
    .["inlineChat.lineNaturalLanguageHint"],
    .["search.searchView.semanticSearchBehavior"],
    .["github.copilot.chat.responsesApiReasoningEffort"]
  ) | . + {
    "terminal.integrated.tabs.title": "${sequence}"
  }
' "$SETTINGS_JSON" >tmp.json
mv tmp.json "$SETTINGS_JSON"
