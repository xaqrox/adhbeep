# adhbeep

Terminal beeps for distractible peeps.

`adhbeep` is a OhMyZsh plugin that plays a sound after long-running commands to
get you back on track.

## Install

```sh
cd $ZSH/plugins
git clone https://github.com/xaqrox/adhbeep.git
omz plugin enable adhbeep
sleep $ADHBEEP_PATIENCE # hear "success"
sleep $ADHBEEP_PATIENCE && return 1 # hear "failure"
```

## Configure

Set the following variables to customize the plugin's behavior.

```sh
# .zshrc

# Beep if a command lasts longer than this many seconds.
export ADHBEEP_PATIENCE=3
# No beeps if the long command contains any of these patterns.
export ADHBEEP_IGNORE=("less " "tail -f")
# The sound played after a successful command.
export ADHBEEP_SUCCESS="/System/Library/Sounds/Ping.aiff"
# The sound played after a failed command (non-zero exit).
export ADHBEEP_FAILURE="/System/Library/Sounds/Sosumi.aiff"
```

## Copilot CLI Hook

To enable sound notifications for GitHub Copilot CLI:

```sh
# Run the installer
$ZSH/custom/plugins/adhbeep/install-copilot-hooks.sh
```

This installs hooks into `~/.copilot/copilot-hooks.json`. The hooks play sounds to signal:
- **Success (Ping)**: After write operations complete (`edit`, `create`, `bash` commands)
- **Alert (Sosumi)**: Before Copilot asks for your input

Reuses the same `ADHBEEP_SUCCESS` and `ADHBEEP_FAILURE` environment variables as the zsh plugin.

To uninstall, manually remove the hooks with `"comment": "adhbeep: ..."` from `~/.copilot/copilot-hooks.json`.
