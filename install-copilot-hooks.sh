#!/bin/bash
# Install adhbeep Copilot hooks into ~/.copilot/copilot-hooks.json

set -e

COPILOT_HOOKS_DIR="$HOME/.copilot"
COPILOT_HOOKS_FILE="$COPILOT_HOOKS_DIR/copilot-hooks.json"
PLUGIN_DIR="$HOME/.oh-my-zsh/custom/plugins/adhbeep"

# Ensure ~/.copilot directory exists
mkdir -p "$COPILOT_HOOKS_DIR"

# Define the adhbeep hooks
ADHBEEP_HOOKS=$(cat <<'EOF'
{
  "postToolUse": [
    {
      "type": "command",
      "bash": "./copilot-adhbeep-success.sh",
      "cwd": "$HOME/.oh-my-zsh/custom/plugins/adhbeep",
      "timeoutSec": 5,
      "comment": "adhbeep: Play success sound after write-effect tools complete"
    }
  ],
  "preToolUse": [
    {
      "type": "command",
      "bash": "./copilot-adhbeep-alert.sh",
      "cwd": "$HOME/.oh-my-zsh/custom/plugins/adhbeep",
      "timeoutSec": 5,
      "comment": "adhbeep: Play alert sound before asking for user input"
    }
  ]
}
EOF
)

# Check if hooks file exists
if [ ! -f "$COPILOT_HOOKS_FILE" ]; then
  # Create new hooks file
  echo '{"version": 1, "hooks": {}}' | jq --argjson adhbeep "$ADHBEEP_HOOKS" \
    '.hooks.postToolUse = $adhbeep.postToolUse | .hooks.preToolUse = $adhbeep.preToolUse' \
    > "$COPILOT_HOOKS_FILE"
  echo "✓ Created $COPILOT_HOOKS_FILE with adhbeep hooks"
else
  # Merge with existing hooks file
  EXISTING=$(cat "$COPILOT_HOOKS_FILE")
  
  # Check if adhbeep hooks already exist
  if echo "$EXISTING" | jq -e '.hooks.postToolUse[]? | select(.comment | contains("adhbeep"))' > /dev/null 2>&1; then
    echo "! adhbeep hooks already installed in $COPILOT_HOOKS_FILE"
    exit 0
  fi
  
  # Merge hooks
  echo "$EXISTING" | jq --argjson adhbeep "$ADHBEEP_HOOKS" '
    .hooks.postToolUse = (.hooks.postToolUse // []) + $adhbeep.postToolUse |
    .hooks.preToolUse = (.hooks.preToolUse // []) + $adhbeep.preToolUse
  ' > "$COPILOT_HOOKS_FILE.tmp"
  
  mv "$COPILOT_HOOKS_FILE.tmp" "$COPILOT_HOOKS_FILE"
  echo "✓ Merged adhbeep hooks into existing $COPILOT_HOOKS_FILE"
fi

echo ""
echo "adhbeep Copilot hooks installed successfully!"
echo "Restart your Copilot CLI session for changes to take effect."
