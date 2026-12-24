#!/bin/bash
# Presses the real keys and checks the result. Minimises windows briefly. Needs xdotool, xwininfo.
export DISPLAY="${DISPLAY:-:0}"
fail=0
ok() { if [ "$1" = "$2" ]; then echo "PASS $3"; else echo "FAIL $3 (got '$1', want '$2')"; fail=1; fi; }
win=$(xdotool getactivewindow) || { echo "No active window"; exit 1; }
state() { xwininfo -id "$win" | awk -F': ' '/Map State/{print $2}'; }
visible() { xdotool search --onlyvisible --name . 2>/dev/null | sort; }

xdotool key super+d; sleep 1.5; ok "$(state)" IsUnMapped "Win+D shows the desktop"
xdotool key super+d; sleep 1.5; ok "$(state)" IsViewable "Win+D again restores windows"

before=$(visible)
xdotool keydown Super_L; sleep 0.1; xdotool keyup Super_L; sleep 2
new=$(comm -13 <(echo "$before") <(visible) | wc -l)
[ "$new" -gt 0 ]; ok $? 0 "Win tap opens the menu"
xdotool key Escape; sleep 1

if pgrep -x xfce4-screensho >/dev/null; then echo "SKIP screenshot: one is already open"; else
  xdotool key super+shift+s; sleep 2
  pid=$(pgrep -x xfce4-screensho); [ -n "$pid" ]; ok $? 0 "Win+Shift+S starts the region screenshot"
  xdotool key Escape; sleep 1; [ -n "$pid" ] && kill $pid 2>/dev/null
fi
exit $fail
