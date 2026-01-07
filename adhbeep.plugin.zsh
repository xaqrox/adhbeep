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
  "jiratui ui"
  "zed"
  "man "
  "vim "
  "less "
)

adhbeep () {
  exit_code=$?

  if [[ -z $ADHBEEP_CMD_START ]] return

  now=$(date +%s);
  elapsed=$(( now - ADHBEEP_CMD_START ))
  unset ADHBEEP_CMD_START

  if (( $ADHBEEP_PATIENCE > $elapsed )) return

  IGNORE=($ADHBEEP_DEFAULT_IGNORE $ADHBEEP_IGNORE)
  for pattern in $IGNORE
  do
    if (echo $ADHBEEP_CMD_STRING | grep -q $pattern) return
    if (echo $(alias $ADHBEEP_CMD_STRING) | grep -q $pattern) return
  done

  if [[ $exit_code = 0 ]]
  then
    do_adhbeep $ADHBEEP_SUCCESS
  else
    do_adhbeep $ADHBEEP_FAILURE
  fi

  return $exit_code
}

do_adhbeep () {
  setopt local_options no_monitor
  afplay $1 &
  disown
}

adhbeep_timestamp () {
  export ADHBEEP_CMD_START=$(date +%s)
  export ADHBEEP_CMD_STRING=$1
}

precmd_functions+=(adhbeep)

preexec_functions+=(adhbeep_timestamp)
