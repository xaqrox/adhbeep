# Configurable
ADHBEEP_PATIENCE=${ADHBEEP_PATIENCE:=3}
ADHBEEP_IGNORE=()
ADHBEEP_SUCCESS="${ADHBEEP_SUCCESS:=/System/Library/Sounds/Ping.aiff}"
ADHBEEP_FAILURE="${ADHBEEP_FAILURE:=/System/Library/Sounds/Sosumi.aiff}"

ADHBEEP_DEFAULT_IGNORE=(
  "gh dash"
  "git add"
  "git diff"
  "git log"
  "git show"
  "jiratui ui"
  "less "
  "man "
  "vim "
  "zed"
)

_adhbeepdebug() {
  [[ $ADHBEEP_DEBUG ]] && echo $@
}

adhbeep () {
  exit_code=$?
  last_cmd=$(fc -l -I -n -t %s -1 2>/dev/null)
  _adhbeepdebug $last_cmd

  if [[ -z $last_cmd ]] return $exit_code

  _adhbeepdebug $ADHBEEP_LAST
  if [[ $ADHBEEP_LAST == $last_cmd ]] return $exit_code

  now=$(date +%s)
  last_cmd_time=$(echo $last_cmd | awk '{ print $1 }')
  _adhbeepdebug $last_cmd_time
  elapsed=$(( now - last_cmd_time ))
  _adhbeepdebug $elapsed
  if (( $ADHBEEP_PATIENCE > $elapsed )) return $exit_code

  last_cmd_string=$(fc -l -I -n -1)
  _adhbeepdebug $last_cmd_string
  ignore=($ADHBEEP_DEFAULT_IGNORE $ADHBEEP_IGNORE)
  for pattern in $ignore
  do
    if (echo $last_cmd_string | grep -q $pattern) return $exit_code
    if (echo $(alias $last_cmd_string) | grep -q $pattern) return $exit_code
  done

  if [[ $exit_code = 0 ]]
  then
    do_adhbeep $ADHBEEP_SUCCESS
  else
    do_adhbeep $ADHBEEP_FAILURE
  fi

  export ADHBEEP_LAST=$last_cmd

  fc -l -I -nD -1

  return $exit_code
}

do_adhbeep () {
  setopt local_options no_monitor
  afplay $1 &
  disown
  export ADHBEEP_LAST=$(date +%s);
}

precmd_functions+=(adhbeep)
