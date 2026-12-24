# How I like my Linux system (Mint XFCE)

`bash Scripts/MINT_XFCE_SETUP.sh` applies everything marked (script).

## Passwords
- The login screen is the only place I type a password. No prompts for sudo, updates or admin dialogs (script).
- No screen lock after sleep, lid close or screensaver (script).
- I want to see my password at the login screen: click the password box and an eye appears on the left, or press Alt+F8. Built into slick-greeter, nothing to install.
- Trade-off accepted: any program running as me can get root, and an unlocked machine is open to anyone.

## Keys
- Win+Shift+S takes a region screenshot straight to the clipboard, as on Windows (script).
- Ctrl+= / Ctrl+Shift+= zoom in, Ctrl+minus zoom out, Ctrl+0 reset in the terminal (script).
- Win+D shows the desktop, Win+Left/Right tiles, Win+Up maximises, Win+Down minimises, a lone Win tap opens the menu (script). Check with `bash Scripts/CHECK_XFCE_HOTKEYS.sh`.

## Look
- Dark theme, taller taskbar with larger icons and labels, readable tray icons, clock as `6:35 PM` over `Thu 24/12/2026` (script).
- A terminal window title follows the running program (the Claude session name), never a fixed title (script).

## Claude Code
- `start_claude` alias (dotfiles) and a "Claude" desktop shortcut that opens a terminal with it (script).

## Machine
- Stays awake on AC power, including with the lid closed (script).
- git and Node 24 installed (script).
- Optional key-only SSH and static wired address, set in `~/.linux_setup.env`, never committed (script).

## How setup work should be done
- Every change to a machine goes into a script in `Scripts/`, safe to re-run, so the next machine is set up automatically.
- Just do the fix, then show it working. Don't only explain it.
- **GitHub:** `gh` installed, and the script offers `gh auth login` when you are not logged in (script). GitHub Desktop Plus is installed from its APT repo for reviewing and pushing commits (script). It has a desktop and a taskbar shortcut (script).
- **Browser:** Google Chrome is the default, with desktop and taskbar shortcuts (script).
- **Claude Code:** starts in auto mode, set in user settings; a project `defaultMode` would override it (script).
- Sunshine host: `Scripts/sunshine/sunshine.sh <peer-ip> <iface>` installs it, restarts it after a quit or crash and firewalls it to one peer; `sunshine-cert.sh` and `sunshine-origin.sh` add a LAN name.
