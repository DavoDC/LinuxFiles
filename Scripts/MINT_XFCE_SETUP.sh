#!/bin/bash
# Linux Mint XFCE machine setup. Run as your normal user inside the desktop session.
# Safe to re-run. Clone this repo to ~/GitHubRepos/LinuxFiles first.
# NOTE: gives your user root without a password and turns off the screen lock.
#
# Optional machine-specific values go in ~/.linux_setup.env (never commit it):
#   SSH_AUTHORIZED_KEY  public key line allowed to log in (turns on key-only SSH)
#   STATIC_IP STATIC_GW STATIC_DNS STATIC_IFACE  static wired address
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[ -f ~/.linux_setup.env ] && . ~/.linux_setup.env
ME=$(id -un)
[ "$ME" != root ] || { echo "Run as your normal user, not root."; exit 1; }

echo "== No password for admin actions once logged in"
tmp=$(mktemp -d)
echo "$ME ALL=(ALL:ALL) NOPASSWD: ALL" > "$tmp/sudoers"
cat > "$tmp/polkit" <<R
polkit.addRule(function(action, subject) {
    if (subject.user == "$ME" && subject.local && subject.active) {
        return polkit.Result.YES;
    }
});
R
sudo visudo -cf "$tmp/sudoers"
sudo install -m 440 "$tmp/sudoers" "/etc/sudoers.d/zz-$ME-nopasswd"
sudo install -m 644 "$tmp/polkit" "/etc/polkit-1/rules.d/49-$ME-nopasswd.rules"
trap 'rm -rf "$tmp"' EXIT  # later steps still download into it

echo "== No screen lock"
mkdir -p ~/.config/autostart
{ cat /etc/xdg/autostart/light-locker.desktop; echo "Hidden=true"; } > ~/.config/autostart/light-locker.desktop
xset_() { xfconf-query -c "$1" -p "$2" -n -t "$3" -s "$4"; }
xset_ xfce4-power-manager /xfce4-power-manager/lock-screen-suspend-hibernate bool false
xset_ xfce4-session /shutdown/LockScreen bool false
gsettings set apps.light-locker lock-on-suspend false
gsettings set apps.light-locker lock-on-lid false
gsettings set apps.light-locker lock-after-screensaver 0

echo "== Stay awake on AC power"
P=/xfce4-power-manager
xset_ xfce4-power-manager $P/inactivity-on-ac uint 14
xset_ xfce4-power-manager $P/lid-action-on-ac uint 0
xset_ xfce4-power-manager $P/logind-handle-lid-switch bool false

echo "== Windows shortcuts: Win+Shift+S, Win+D, Win+arrows; Ctrl +/- terminal zoom"
xset_ xfce4-keyboard-shortcuts '/commands/custom/<Super><Shift>s' string "xfce4-screenshooter -r -c"
xset_ xfce4-keyboard-shortcuts '/commands/custom/Print' string "xfce4-screenshooter -f -c"
xset_ xfce4-keyboard-shortcuts '/commands/custom/<Shift>Print' string "xfce4-screenshooter -r -c"
K=xfce4-keyboard-shortcuts
# xfwm4 keeps only one key per action: remove the stock one or Win+D never registers.
for k in '<Primary><Alt>d' '<Control><Alt>d'; do xfconf-query -c $K -p "/xfwm4/custom/$k" -r 2>/dev/null || true; done
for pair in '<Super>d=show_desktop_key' '<Super>Left=tile_left_key' '<Super>Right=tile_right_key' '<Super>Up=maximize_window_key' '<Super>Down=hide_window_key'; do
  xset_ $K "/xfwm4/custom/${pair%=*}" string "${pair#*=}"
done
# A plain Super_L binding grabs the keyboard and breaks Win+D etc. xcape sends Ctrl+Esc on a lone Win tap instead.
xfconf-query -c $K -p /commands/custom/Super_L -r 2>/dev/null || true
xset_ $K '/commands/custom/<Primary>Escape' string xfce4-popup-whiskermenu
printf '[Desktop Entry]\nType=Application\nName=Win key menu\nExec=xcape -e "Super_L=Control_L|Escape"\n' > ~/.config/autostart/xcape-winkey.desktop
xset_ xfce4-panel /panels/panel-1/size uint 48
xset_ xfce4-panel /panels/panel-1/icon-size uint 28
T=$(xfconf-query -c xfce4-panel -lv | awk '$2=="systray"{print $1; exit}')
xset_ xfce4-panel $T/icon-size uint 22
xset_ xfce4-panel $T/symbolic-icons bool true
xset_ xfce4-panel $T/square-icons bool true
xset_ xsettings /Net/ThemeName string Mint-Y-Dark-Aqua
xset_ xfwm4 /general/theme string Mint-Y-Dark-Aqua
C=$(xfconf-query -c xfce4-panel -lv | awk '$2=="clock"{print $1; exit}')
xset_ xfce4-panel $C/digital-time-font string 'Sans 11'
xset_ xfce4-panel $C/digital-date-font string 'Sans 11'
xset_ xfce4-panel $C/digital-time-format string '%-I:%M %p'
xset_ xfce4-panel $C/digital-date-format string '%a %d/%m/%Y'
mkdir -p ~/.config/gtk-3.0; grep -qF '.xfce4-panel {' ~/.config/gtk-3.0/gtk.css 2>/dev/null || echo '.xfce4-panel { font-size: 13pt; }' >> ~/.config/gtk-3.0/gtk.css
mkdir -p ~/.config/xfce4/terminal
A=~/.config/xfce4/terminal/accels.scm
touch "$A"
sed -i '/terminal-window\/zoom-/d' "$A"
cat >> "$A" <<'R'
(gtk_accel_path "<Actions>/terminal-window/zoom-in" "<Primary>plus")
(gtk_accel_path "<Actions>/terminal-window/zoom-in-alt" "<Primary>equal")
(gtk_accel_path "<Actions>/terminal-window/zoom-out" "<Primary>minus")
(gtk_accel_path "<Actions>/terminal-window/zoom-out-alt" "<Primary>KP_Subtract")
(gtk_accel_path "<Actions>/terminal-window/zoom-original" "<Primary>0")
R

echo "== Packages: git, openssh-server, Node 24 (NodeSource repo)"
sudo apt-get update
sudo apt-get -o DPkg::Lock::Timeout=540 install -y git curl gnupg openssh-server jq python-is-python3 python3-pytest python3-numpy python3-scipy python3-sklearn kitty xclip xdotool xcape gh
if [ -t 0 ] && ! gh auth status >/dev/null 2>&1; then
  echo "== GitHub login (needed to clone private repos and push)"
  gh auth login -h github.com -p https -w && gh auth setup-git
fi
if ! node -v 2>/dev/null | grep -q '^v24\.'; then
  curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | sudo gpg --dearmor --yes -o /usr/share/keyrings/nodesource.gpg
  echo "deb [signed-by=/usr/share/keyrings/nodesource.gpg] https://deb.nodesource.com/node_24.x nodistro main" | sudo tee /etc/apt/sources.list.d/nodesource.list >/dev/null
  printf 'Package: nodejs\nPin: origin deb.nodesource.com\nPin-Priority: 600\n' | sudo tee /etc/apt/preferences.d/nodejs >/dev/null
  sudo apt-get update
  sudo apt-get install -y nodejs
fi
[ -x ~/.local/bin/claude ] || curl -fsSL https://claude.ai/install.sh | bash

echo "== GitHub Desktop Plus"
if ! dpkg -s desktop-plus >/dev/null 2>&1; then
  curl -fsSL https://gpg.desktop-plus.org/public.key | sudo gpg --dearmor --yes -o /usr/share/keyrings/desktop-plus.gpg
  echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/desktop-plus.gpg] https://apt.desktop-plus.org/ stable main" | sudo tee /etc/apt/sources.list.d/desktop-plus.list >/dev/null
  sudo apt-get update
  sudo apt-get -o DPkg::Lock::Timeout=540 install -y desktop-plus
fi

echo "== Google Chrome"
if ! dpkg -s google-chrome-stable >/dev/null 2>&1; then
  curl -fsSL -o "$tmp/chrome.deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
  chmod 755 "$tmp"
  sudo apt-get -o DPkg::Lock::Timeout=540 install -y "$tmp/chrome.deb"
fi

echo "== Full speed: performance power profile, NVIDIA driver if the machine has an NVIDIA GPU"
if command -v powerprofilesctl >/dev/null; then
  powerprofilesctl set performance || echo "no performance profile on this machine"
fi
if lspci | grep -qiE '(vga|3d).*nvidia' && ! dpkg -l 'nvidia-driver-*' 2>/dev/null | grep -q '^ii'; then
  # ubuntu-drivers picks prebuilt signed modules, so Secure Boot needs no key enrolment.
  sudo ubuntu-drivers install
  echo "NVIDIA driver installed: reboot to use it."
fi

if [ -n "${SSH_AUTHORIZED_KEY:-}" ]; then
  echo "== SSH: keys only"
  install -d -m 700 ~/.ssh
  touch ~/.ssh/authorized_keys
  chmod 600 ~/.ssh/authorized_keys
  grep -qxF "$SSH_AUTHORIZED_KEY" ~/.ssh/authorized_keys || echo "$SSH_AUTHORIZED_KEY" >> ~/.ssh/authorized_keys
  printf 'PasswordAuthentication no\nKbdInteractiveAuthentication no\n' | sudo tee /etc/ssh/sshd_config.d/10-keyonly.conf >/dev/null
  sudo ssh-keygen -A
  sudo mkdir -p /run/sshd
  sudo sshd -t
  sudo systemctl disable --now ssh.socket 2>/dev/null || true
  sudo systemctl enable ssh
  sudo systemctl restart ssh
fi

if [ -n "${STATIC_IP:-}" ]; then
  echo "== Static wired address"
  nmcli -g NAME con show | grep -qx cable || sudo nmcli con add type ethernet ifname "$STATIC_IFACE" con-name cable
  sudo nmcli con mod cable ipv4.method manual ipv4.addresses "$STATIC_IP" \
    ipv4.gateway "$STATIC_GW" ipv4.dns "$STATIC_DNS" connection.autoconnect yes
fi

echo "== Dotfiles (includes start_claude)"
if [ ! -L ~/.bashrc ]; then
  (cd "$REPO/Dotfiles" && bash CONFIGURE_DOTFILES.sh --configure --yes)
fi

echo "== Claude Code starts in auto mode"
mkdir -p "$HOME/.claude"
[ -s "$HOME/.claude/settings.json" ] || echo '{}' > "$HOME/.claude/settings.json"
jq '.permissions.defaultMode = "auto"' "$HOME/.claude/settings.json" > "$tmp/claude-settings.json"
cat "$tmp/claude-settings.json" > "$HOME/.claude/settings.json"

echo "== Bluetooth tray icon: readable when Bluetooth is off"
S=$(find /usr/share/icons/Adwaita -name bluetooth-disabled-symbolic.svg | head -1)
H=~/.local/share/icons/hicolor/scalable/status; mkdir -p "$H"
for n in blueman-disabled blueman-disabled-symbolic; do
  sed -E "s/#(2e3436|222222|222)/#dfdfdf/g" "$S" > "$H/$n.svg"
done

echo "== Claude desktop shortcut"
D="$(xdg-user-dir DESKTOP)/Claude.desktop"
cat > "$D" <<'R'
[Desktop Entry]
Type=Application
Name=Claude
Comment=Open a terminal running Claude Code
Exec=xfce4-terminal -x bash -ic "start_claude; exec bash"
Icon=utilities-terminal
Terminal=false
R
I="$REPO/../claude-launchpad/assets/claude-icon.ico"
if [ -f "$I" ]; then
  mkdir -p ~/.local/share/icons; tail -c +23 "$I" > ~/.local/share/icons/claude.png
  sed -i "s#^Icon=.*#Icon=$HOME/.local/share/icons/claude.png#" "$D"
fi
chmod +x "$D"
gio set -t string "$D" metadata::xfce-exe-checksum "$(sha256sum "$D" | cut -d' ' -f1)"

echo "== Desktop and taskbar shortcuts: GitHub Desktop Plus, Chrome"
q() { xfconf-query -c xfce4-panel "$@"; }
for name in desktop-plus google-chrome; do
APP=/usr/share/applications/$name.desktop
D="$(xdg-user-dir DESKTOP)/$name.desktop"
cp "$APP" "$D"; chmod +x "$D"
gio set -t string "$D" metadata::xfce-exe-checksum "$(sha256sum "$D" | cut -d' ' -f1)"
if q -p /panels/panel-1/plugin-ids >/dev/null 2>&1 && ! ls "$HOME"/.config/xfce4/panel/launcher-*/$name.desktop >/dev/null 2>&1; then
  mapfile -t ids < <(q -p /panels/panel-1/plugin-ids | grep -E '^[0-9]+$')
  new=1; while q -p "/plugins/plugin-$new" >/dev/null 2>&1; do new=$((new+1)); done
  at=0
  for i in "${!ids[@]}"; do
    [ "$(q -p "/plugins/plugin-${ids[$i]}")" = launcher ] && at=$((i+1))
  done
  [ "$at" -gt 0 ] || at=${#ids[@]}
  ids=("${ids[@]:0:$at}" "$new" "${ids[@]:$at}")
  mkdir -p "$HOME/.config/xfce4/panel/launcher-$new"
  cp "$APP" "$HOME/.config/xfce4/panel/launcher-$new/"
  q -p "/plugins/plugin-$new" -n -t string -s launcher
  q -p "/plugins/plugin-$new/items" -n -a -t string -s $name.desktop
  args=(); for id in "${ids[@]}"; do args+=(-t int -s "$id"); done
  q -p /panels/panel-1/plugin-ids -a "${args[@]}"
fi
done

echo "== Chrome is the default browser"
xdg-settings set default-web-browser google-chrome.desktop
xdg-mime default google-chrome.desktop x-scheme-handler/http x-scheme-handler/https text/html
mkdir -p "$HOME/.config/xfce4"
H="$HOME/.config/xfce4/helpers.rc"; touch "$H"
sed -i '/^WebBrowser=/d' "$H"; echo "WebBrowser=google-chrome" >> "$H"

echo "== Reload the desktop so shortcuts take effect"
if [ -n "${DISPLAY:-}" ]; then
  setsid -f xfsettingsd --replace >/dev/null 2>&1; sleep 3
  pgrep -x xcape >/dev/null || setsid -f xcape -e "Super_L=Control_L|Escape"
  setsid -f xfwm4 --replace >/dev/null 2>&1
  xfce4-panel -r
fi
echo "== Done"
