#!/bin/bash
# Copilot CLI hook - play alert sound before asking for user input

# Read JSON input from stdin
INPUT=$(cat)

# Extract tool name
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')

# Play alert sound if asking user for input
if [[ "$TOOL_NAME" == "ask_user" ]]; then
  ALERT_SOUND="${ADHBEEP_FAILURE:-/System/Library/Sounds/Sosumi.aiff}"
  afplay "$ALERT_SOUND" &
fi

exit 0
