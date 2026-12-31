#!/bin/sh
# Turns the remote log on or off. The choice stays after a restart.
RUN="${RUN:-/tmp/remote-sleep}"
SAVED="${0%/*}/log-on"

mkdir -p "$RUN" || exit 1
if [ -e "$SAVED" ]; then
  rm -f "$SAVED" "$RUN/log-on" "$RUN/log.txt" "$RUN/summary.txt"
  sync
  echo "Log: OFF"
else
  : > "$SAVED" || { echo "Log: could not save the setting"; exit 0; }
  : > "$RUN/log-on"
  echo "$(date +%H:%M:%S) Log turned on" > "$RUN/log.txt"
  sync
  echo "Log: ON"
fi
