#!/bin/sh
# Turns "start Remote sleep at boot" on or off. Run again to flip it.
# Adds one small file and one link to the Kobo system. Changes no existing file.
ROOT="${ROOT:-}"
SCRIPT="${SCRIPT:-/mnt/onboard/.adds/remote-sleep/remote-sleep.sh}"
NAME=remote-sleep
HOOK="$ROOT/etc/init.d/$NAME"

stop() { echo "Sleep autostart: NOT CHANGED"; echo "$1"; exit 0; }
# exit 0 on purpose: NickelMenu hides the message after any other exit code
fail() { echo "Sleep autostart: ERROR"; echo "$1"; exit 0; }

if [ -e "$HOOK" ] || [ -L "$HOOK" ]; then
  [ -f "$HOOK" ] && [ ! -L "$HOOK" ] ||
    stop "A startup file already exists and was left untouched."
  grep -Fxq '# Added by Remote sleep. Safe to delete.' "$HOOK" ||
    stop "A startup file already exists and was left untouched."
  for LINK in "$ROOT"/etc/rc[0-9].d/S99$NAME; do
    [ -L "$LINK" ] || continue
    rm -f "$LINK" || fail "Could not remove the startup link."
  done
  rm -f "$HOOK" || fail "Could not remove the startup file."
  sync
  { [ -e "$HOOK" ] || [ -L "$HOOK" ]; } && fail "Could not remove the startup file."
  echo "Sleep autostart: OFF"
  exit 0
fi

# only go on if the system looks as expected
[ -d "$ROOT/run/systemd/system" ] && stop "This Kobo starts up in another way (systemd)."
[ -f "$ROOT/etc/inittab" ] || stop "No inittab found."
[ -d "$ROOT/etc/init.d" ] || stop "No init.d folder found."
L=$(sed -n 's/^[^#:]*:\([0-9]\):initdefault:.*/\1/p' "$ROOT/etc/inittab" | head -n 1)
[ -n "$L" ] || stop "No start level found."
RC="$ROOT/etc/rc$L.d"
[ -d "$RC" ] || stop "No rc$L.d folder found."
ls "$RC"/S* > /dev/null 2>&1 || stop "rc$L.d is empty."
[ -f "$SCRIPT" ] || stop "remote-sleep.sh not found."

# the wait runs in the background, so it cannot hold up the boot
cat 2>/dev/null > "$HOOK" <<EOF
#!/bin/sh
# Added by Remote sleep. Safe to delete.
[ "\$1" = start ] || exit 0
PATH=/usr/sbin:/usr/bin:/sbin:/bin:\$PATH
export PATH
(
  n=0
  while [ "\$n" -lt 60 ]; do
    if [ -f "$SCRIPT" ]; then
      [ -e "${SCRIPT%/*}/disabled" ] || sh "$SCRIPT" boot
      exit 0
    fi
    n=\$((n + 1))
    sleep 5
  done
) < /dev/null > /dev/null 2>&1 &
exit 0
EOF
if [ ! -s "$HOOK" ] || ! tail -n 1 "$HOOK" | grep -q '^exit 0$' || ! sh -n "$HOOK" 2>/dev/null; then
  rm -f "$HOOK" 2>/dev/null
  stop "Could not write the startup file."
fi
if ! chmod 755 "$HOOK"; then
  rm -f "$HOOK"
  fail "Could not prepare the startup file."
fi
[ -L "$RC/S99$NAME" ] && rm -f "$RC/S99$NAME"
if ! ln -s "../init.d/$NAME" "$RC/S99$NAME" 2>/dev/null; then
  rm -f "$HOOK"
  fail "Could not add the startup link."
fi
sync
echo "Sleep autostart: ON (level $L)"
echo "Restart the Kobo to test."
