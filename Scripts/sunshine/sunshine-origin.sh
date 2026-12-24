#!/usr/bin/env bash
# Allow the web UI to be used under a LAN name, then restart Sunshine.
set -euo pipefail
c="$HOME/.config/sunshine/sunshine.conf"
grep -q '^csrf_allowed_origins' "$c" || echo "csrf_allowed_origins = https://$1:47990" >> "$c"
pkill -x sunshine || true
sleep 2
DISPLAY=:0 XAUTHORITY="$HOME/.Xauthority" nohup setsid sunshine > ~/.config/sunshine/start.log 2>&1 &
sleep 5
pgrep -x sunshine
grep csrf "$c"
