#!/bin/sh
# Turns the remote log on or off. The choice stays after a restart.
# exit 0 on purpose: NickelMenu hides the message after any other exit code
RUN="${RUN:-/tmp/remote-sleep}"
SAVED="${0%/*}/log-on"

mkdir -p "$RUN" || { echo "Log: could not prepare temporary storage"; exit 0; }
if [ -e "$SAVED" ]; then
  rm -f "$SAVED" "$RUN/log-on" "$RUN/log.txt" "$RUN/summary.txt" ||
    { echo "Log: could not turn off"; exit 0; }
  sync
  echo "Log: OFF"
else
  : > "$SAVED" || { echo "Log: could not save the setting"; exit 0; }
  : > "$RUN/log-on" || {
    rm -f "$SAVED"
    echo "Log: could not enable temporary logging"
    exit 0
  }
  echo "$(date +%H:%M:%S) Log turned on" > "$RUN/log.txt" || {
    rm -f "$SAVED" "$RUN/log-on"
    echo "Log: could not initialize the log"
    exit 0
  }
  sync
  echo "Log: ON"
fi
