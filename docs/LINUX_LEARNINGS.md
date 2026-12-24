# Linux setup learnings

- **Terminal zoom printed junk** (e.g. `[27;5;61~`) in full-screen apps: xfce4-terminal only bound Ctrl+plus, so Ctrl+= went to the app. Fix is in `~/.config/xfce4/terminal/accels.scm`.
- **xfce4-terminal reads accels only at startup.** Close every terminal window and reopen, or test with `xfce4-terminal --disable-server`.
- **Two zoom-in slots only**, so numpad plus is left unbound.
- **Test shortcuts for real.** Writing the config file is not proof. Synthetic key presses (libXtst) plus `xwininfo` window size showed what worked.
- **apt lock:** Update Manager may hold it. Wait with `apt-get -o DPkg::Lock::Timeout=540`; don't kill it.
- **First sudo change with no password rule yet:** `pkexec` shows a desktop password box, which works from a session with no terminal input.
- **Claude Code installer** puts `claude` in `~/.local/bin`; `.profile` adds it to PATH.
- **Dotfile deploy** needs this repo at `~/GitHubRepos/LinuxFiles`. Originals are moved to `~/originalDotFiles`.
