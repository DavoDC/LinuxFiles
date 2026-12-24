# Linux setup learnings

- **Terminal zoom printed junk** (e.g. `[27;5;61~`) in full-screen apps: xfce4-terminal only bound Ctrl+plus, so Ctrl+= went to the app. Fix is in `~/.config/xfce4/terminal/accels.scm`.
- **xfce4-terminal reads accels only at startup.** Close every terminal window and reopen, or test with `xfce4-terminal --disable-server`.
- **Two zoom-in slots only**, so numpad plus is left unbound.
- **Test shortcuts for real.** Writing the config file is not proof. Synthetic key presses (libXtst) plus `xwininfo` window size showed what worked.
- **apt lock:** Update Manager may hold it. Wait with `apt-get -o DPkg::Lock::Timeout=540`; don't kill it.
- **First sudo change with no password rule yet:** `pkexec` shows a desktop password box, which works from a session with no terminal input.
- **Claude Code installer** puts `claude` in `~/.local/bin`; `.profile` adds it to PATH.
- **Dotfile deploy** needs this repo at `~/GitHubRepos/LinuxFiles`. Originals are moved to `~/originalDotFiles`.
- **A `Super_L` shortcut in XFCE grabs the keyboard** and breaks Win+key combos. Bind the menu to Ctrl+Esc and let `xcape` send that on a lone Win tap. Restart xfsettingsd and xfwm4 afterwards.
- **xfwm4 keeps one key per action.** Remove the stock binding (Ctrl+Alt+D) before adding Win+D.
- **Synthetic key tests type into the focused window** when the shortcut fails. Run `CHECK_XFCE_HOTKEYS.sh` only while nobody is typing.
- **A faint grey Bluetooth tray icon means the radio is off** (blueman draws it at 30% opacity). A user icon override in `~/.local/share/icons/hicolor` fixes it; systray `square-icons` centres it.
- **XFCE cannot draw an `.ico` that embeds a PNG.** Convert it to a plain PNG for desktop shortcuts.
- **`xfce4-terminal --title` pins the title** and hides the one the program sets. Never pass it; windows opened that way keep it until reopened.
