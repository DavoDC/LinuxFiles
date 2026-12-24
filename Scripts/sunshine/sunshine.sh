#!/usr/bin/env bash
# Sunshine host for Moonlight, reachable only from one LAN peer. Usage: sunshine.sh <peer-ip> <iface>
set -euo pipefail
PEER="$1"
IFACE="$2"
tmp=$(mktemp -d)
url=$(curl -fsSL https://api.github.com/repos/LizardByte/Sunshine/releases/latest | jq -r '.assets[].browser_download_url' | grep 'ubuntu24.04_amd64.deb$')
curl -fsSL -o "$tmp/sunshine.deb" "$url"
chmod 755 "$tmp"
sudo apt-get update -qq
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "$tmp/sunshine.deb" intel-media-va-driver vainfo ufw
rm -r "$tmp"

mkdir -p ~/.config/sunshine ~/.config/autostart
cat > ~/.config/sunshine/sunshine.conf <<'CONF'
upnp = disabled
lan_encryption_mode = 2
wan_encryption_mode = 2
origin_web_ui_allowed = lan
capture = x11
CONF
sudo usermod -aG input "$USER"

cat > ~/.config/autostart/sunshine.desktop <<'DESK'
[Desktop Entry]
Type=Application
Name=Sunshine
Exec=sh -c 'systemctl --user import-environment DISPLAY XAUTHORITY; systemctl --user restart app-dev.lizardbyte.app.Sunshine'
DESK

# Come back after a quit or crash (the packaged unit only restarts on failure).
d=~/.config/systemd/user/app-dev.lizardbyte.app.Sunshine.service.d
mkdir -p "$d"
printf '[Service]\nRestart=always\n' > "$d/restart.conf"
systemctl --user daemon-reload

# SSH first, so enabling the firewall cannot lock the peer out.
sudo ufw allow in on "$IFACE" from "$PEER" to any port 22 proto tcp
sudo ufw allow in on "$IFACE" from "$PEER" to any port 47984,47989,47990,48010 proto tcp
sudo ufw allow in on "$IFACE" from "$PEER" to any port 47998:48000 proto udp
sudo ufw default deny incoming
sudo ufw --force enable

pkill -x sunshine || true
DISPLAY=:0 XAUTHORITY="$HOME/.Xauthority" nohup setsid sunshine > ~/.config/sunshine/start.log 2>&1 &
sleep 6
pgrep -af sunshine | head -2
grep -iE "encoder|error|fatal" ~/.config/sunshine/start.log | tail -15
sudo ufw status
