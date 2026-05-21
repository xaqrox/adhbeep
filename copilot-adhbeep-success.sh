#!/bin/bash
# Copilot CLI hook - play success sound after write-effect tools complete

# Read JSON input from stdin
INPUT=$(cat)

# Extract fields
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')
RESULT_TYPE=$(echo "$INPUT" | jq -r '.toolResult.resultType')

# Define write-effect tools
WRITE_TOOLS=("edit" "create" "bash")

# Check if tool is in write-tools list
IS_WRITE_TOOL=0
for tool in "${WRITE_TOOLS[@]}"; do
  if [[ "$TOOL_NAME" == "$tool" ]]; then
    IS_WRITE_TOOL=1
    break
  fi
done

# Play success sound if it's a write tool that succeeded
if [[ $IS_WRITE_TOOL -eq 1 && "$RESULT_TYPE" == "success" ]]; then
  SUCCESS_SOUND="${ADHBEEP_SUCCESS:-/System/Library/Sounds/Ping.aiff}"
  afplay "$SUCCESS_SOUND" &
fi

exit 0
