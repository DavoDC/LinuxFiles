#!/usr/bin/env bash
# Give Sunshine a certificate for a LAN name, so the peer can trust it. Leaf only (CA:FALSE): it cannot sign other sites.
set -euo pipefail
NAME="$1"
IP="$2"
d="$HOME/.config/sunshine/credentials"
[ -f "$d/cacert.pem.orig" ] || cp -p "$d/cacert.pem" "$d/cacert.pem.orig"
[ -f "$d/cakey.pem.orig" ] || cp -p "$d/cakey.pem" "$d/cakey.pem.orig"
openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -keyout "$d/cakey.pem" -out "$d/cacert.pem" \
  -subj "/CN=$NAME" -addext "subjectAltName=DNS:$NAME,IP:$IP" \
  -addext "basicConstraints=critical,CA:FALSE" -addext "extendedKeyUsage=serverAuth" 2>/dev/null
chmod 600 "$d/cakey.pem"
pkill -x sunshine || true
sleep 2
DISPLAY=:0 XAUTHORITY="$HOME/.Xauthority" nohup setsid sunshine > ~/.config/sunshine/start.log 2>&1 &
sleep 5
pgrep -x sunshine
