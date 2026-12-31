#!/bin/sh
# Makes long press on button 3 of the "Smart 1-E" remote put the Kobo to sleep.
# Run once to turn on, run again to turn off. With "boot" it only turns on.
REMOTE="${REMOTE:-Smart 1-E}"
PWR="${PWR:-bd71828-pwrkey}"
LIST="${LIST:-/proc/bus/input/devices}"
DEV="${DEV:-/dev/input}"
RUN="${RUN:-/tmp/remote-sleep}"
LOG="$RUN/log.txt"

# the log is written only while the file log-on exists
say() {
  [ -e "$RUN/log-on" ] || return 0
  echo "$(date +%H:%M:%S) $*" >> "$LOG"
}

# print the eventN name that belongs to a device name
find_event() {
  hit=0
  while read -r line; do
    case "$line" in
      "N: Name=\"$1\""*) hit=1 ;;
      "N: "*) hit=0 ;;
      "H: "*)
        if [ "$hit" = 1 ]; then
          for w in ${line#*=}; do
            case "$w" in event*) echo "$w"; return 0 ;; esac
          done
        fi ;;
    esac
  done < "$LIST"
  return 1
}

pause() { usleep 150000 2>/dev/null || sleep 1; }

# same signal as a short press of the Kobo's own power button
press_power() {
  p=$(find_event "$PWR") || { say "power button not found"; return 1; }
  cat "$RUN/down" > "$DEV/$p" || { say "could not send"; return 1; }
  pause
  cat "$RUN/up" > "$DEV/$p" || { say "could not send release"; return 1; }
  say "sleep signal sent"
}

# once past 200 lines, keep the first line and the newest 100
trim_log() {
  [ "$(wc -l < "$LOG")" -gt 200 ] || return 0
  { head -n 1 "$LOG"; echo "(older lines removed)"; tail -n 100 "$LOG"; } > "$LOG.new" &&
    mv "$LOG.new" "$LOG"
}

# write each key press to the log, to see what each button sends
note_key() {
  [ -e "$RUN/log-on" ] || return 0
  x=${1#*  }
  x=${x#*  }
  case "$x" in
    "01 00 "??" "??" 01 00 00 00"*)
      x=${x#01 00 }
      lo=${x%% *}
      x=${x#* }
      hi=${x%% *}
      noted=$((noted + 1))
      say "key $((0x$hi$lo))"
      if [ "$noted" -ge 50 ]; then noted=0; trim_log; fi ;;
  esac
}

watch_remote() {
  noted=0
  trap '' HUP
  while :; do
    if r=$(find_event "$REMOTE") && [ -r "$DEV/$r" ]; then
      say "listening to $r"
      while :; do
        ev=$(dd bs=16 count=1 2>/dev/null | hexdump -v -C)
        note_key "$ev"
        case "$ev" in
          "") say "remote disconnected"; break ;;
          # Esc (switch on up/down) or Power (switch on left/right)
          *"  01 00 01 00 01 00 00 00  |"* | *"  01 00 74 00 01 00 00 00  |"*)
            say "long press seen"
            press_power
            break ;;
        esac
      done < "$DEV/$r"
    fi
    sleep 5
  done
}

if [ "$1" = watch ]; then
  watch_remote
  exit
fi

# true only if the saved process number really is this script
running() {
  [ -f "$RUN/pid" ] || return 1
  grep -q "$RUN/run.sh" "/proc/$(cat "$RUN/pid")/cmdline" 2>/dev/null
}

# exit 0 on purpose: NickelMenu hides the message after any other exit code
mkdir -p "$RUN" || { echo "Sleep: could not prepare temporary storage"; exit 0; }
if running; then
  [ "$1" = boot ] && exit 0
  kill "$(cat "$RUN/pid")"
  rm -f "$RUN/pid"
  say "turned off"
  echo "Sleep: OFF"
  exit 0
fi

printf '\000\000\000\000\000\000\000\000\001\000\164\000\001\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000' > "$RUN/down"
printf '\000\000\000\000\000\000\000\000\001\000\164\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000' > "$RUN/up"
if [ "$(wc -c < "$RUN/down")" -ne 32 ] || [ "$(wc -c < "$RUN/up")" -ne 32 ]; then
  echo "Sleep: setup failed"
  exit 0
fi

# run from /tmp so the USB connection to a computer is not blocked
cp "$0" "$RUN/run.sh" || { echo "Sleep: could not start"; exit 0; }
# the saved log setting sits next to this script
rm -f "$LOG" "$RUN/log-on"
[ -e "${0%/*}/log-on" ] && : > "$RUN/log-on"
cd /
sh "$RUN/run.sh" watch < /dev/null > /dev/null 2>&1 &
echo $! > "$RUN/pid"
if [ "$1" = boot ]; then say "turned on at boot"; else say "turned on"; fi
echo "Sleep: ON"
