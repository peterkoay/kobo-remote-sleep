#!/bin/sh
# Shows the whole log as a short summary on one screen.
# Page turns in a row become one line. Oldest at the top, newest at the bottom.
RUN="${RUN:-/tmp/remote-sleep}"
LOG="$RUN/log.txt"
OUT="$RUN/summary.txt"
# NickelMenu cuts messages at 500 characters, so keep this small
MAX=11

if [ -f "$RUN/pid" ] && grep -q "$RUN/run.sh" "/proc/$(cat "$RUN/pid")/cmdline" 2>/dev/null; then
  state=ON
else
  state=OFF
fi
log=ON
[ ! -e "$RUN/log-on" ] && [ ! -e "${0%/*}/log-on" ] && log=OFF
echo "Log: $log"
echo "Sleep: $state"
[ "$log" = OFF ] && exit 0
echo "---"
[ -s "$LOG" ] || { echo "The log is empty."; exit 0; }

next=0; back=0; pt=""; home=0; ht=""
flush() {
  [ -n "$pt" ] && echo "$pt Pages: $next next, $back back"
  [ -n "$ht" ] && echo "$ht Home x$home"
  next=0; back=0; pt=""; home=0; ht=""
}

while read -r t msg; do
  case "$msg" in
    "key 105"|"key 104"|"key 106"|"key 109")
      [ -n "$ht" ] && flush
      [ -n "$pt" ] || pt=$t
      case "$msg" in
        "key 106"|"key 109") next=$((next + 1)) ;;
        *) back=$((back + 1)) ;;
      esac ;;
    "key 102")
      [ -n "$pt" ] && flush
      [ -n "$ht" ] || ht=$t
      home=$((home + 1)) ;;
    "key 1"|"key 116"|"long press seen") ;;
    "sleep signal sent") flush; echo "$t Long press, sleep sent" ;;
    "listening to "*) flush; echo "$t Remote ready" ;;
    "remote disconnected") flush; echo "$t Remote disconnected" ;;
    "turned on at boot") flush; echo "$t Sleep turned on at boot" ;;
    "turned on") flush; echo "$t Sleep turned on from menu" ;;
    "turned off") flush; echo "$t Sleep turned OFF" ;;
    "lines removed)") flush; echo "(older lines removed)" ;;
    *) flush; echo "$t $msg" ;;
  esac
done < "$LOG" > "$OUT"
flush >> "$OUT"

total=$(wc -l < "$OUT")
if [ "$total" -le "$MAX" ]; then
  cat "$OUT"
else
  head -n 1 "$OUT"
  echo "... $((total - MAX + 1)) older lines hidden ..."
  tail -n $((MAX - 1)) "$OUT"
fi
