# LinuxFiles

Linux dotfiles, scripts, and install automation. Companion Google Doc for full Linux setup.

## THE RULE - never edit deployed dotfiles directly

**Never edit `~/.bash_profile` (Windows) or the deployed `~/.bashrc` (Linux) directly.** Those are generated copies - the next `CONFIGURE_DOTFILES.sh --configure` run silently overwrites any direct edit, and on Windows the deployed file itself is stamped "DO NOT EDIT" at the top.

Always edit `Dotfiles/Actual/.bashrc` in this repo, commit it, then redeploy:

```
cd Dotfiles && bash CONFIGURE_DOTFILES.sh --configure --yes
```

## Repo structure

- `Dotfiles/` - shell config, aliases, etc.
- `Files/` - misc config files
- `Scripts/` - install and utility scripts

## The deploy model

`Dotfiles/Actual/.bashrc` is the single source of truth for shell config. It gets deployed via `Dotfiles/CONFIGURE_DOTFILES.sh`, which detects the OS (`$OSTYPE`) and runs one of two deploy paths:

**Windows** - `configure_windows()` copies `Dotfiles/Actual/.bashrc` to `/c/Users/<user>/.bash_profile` (git-bash/mintty reads `.bash_profile` as a login shell, not `.bashrc`), then stamps `### THIS IS A COPY OF .BASHRC FOR GIT MINTTY BASH, DO NOT EDIT ###` at the top of the deployed copy. If `.bash_profile` already exists it is overwritten.

**Linux** - `configure_linux()` moves any existing regular `~/.bashrc` and `~/.profile` into a `originalDotFiles` backup folder (created if needed), then symlinks the repo's `Dotfiles/Actual/.bashrc` and `Dotfiles/Actual/.profile` into `~/.bashrc` and `~/.profile`. If symlinks already exist from a previous run, they're removed and recreated instead of re-backed-up. The relevant lines from the actual function:

```bash
elif [ -f $bashrc ] && [ -f $prof ]; then
    echo "Regular dotfiles found, moving them to a backup folder..."
    backup_original_dotfiles
...
# Make symlinks
run_and_check "ln --symbolic \"$dotfiles_path/$bashrc\" \"$bashrc\"" "create symlink to '$bashrc'"
run_and_check "ln --symbolic \"$dotfiles_path/$prof\" \"$prof\"" "create symlink to '$prof'"
```

`unconfigure_linux()` reverses this: removes the symlinks and moves the backed-up originals back from `originalDotFiles`.

**CLI flags** on `CONFIGURE_DOTFILES.sh`:
- `--configure` - run the configure action directly, skip the menu
- `--unconfigure` - run the unconfigure action directly, skip the menu
- `--yes` / `-y` - auto-answer "y" to any confirmation prompts
- `--help` - usage
- No flags - interactive 1/2 menu (unchanged default behavior)

## The claude_container alias

`Dotfiles/Actual/.bashrc` defines a `claude_container` alias that runs the real Claude Code launcher script. That script's path is NOT hardcoded here (this repo is public) - it comes from `$CLAUDE_CONTAINER_SCRIPT`, an env var exported in `~/.bashrc_local` (untracked, private, machine-specific, sourced at the end of `.bash_profile`/`.bashrc`). If the variable isn't set or the file doesn't exist, the alias prints a reminder to export it there instead of failing silently.

As of the latest edit, the alias passes `--source=bashrc` to the launcher script as a diagnostic tag, so the launcher's timing log can distinguish this entry point from the desktop-shortcut entry point.

## Cross-reference

The actual launcher menu script, its `--source=<bashrc|shortcut>` diagnostic flag, and its timing/logging behavior live in a separate private workspace repo, not in this repo. This repo only owns the alias definition and the deploy mechanism described above.

## Linux machine setup

Read `docs/LINUX_PREFERENCES.md` and `docs/LINUX_LEARNINGS.md` before changing a Linux machine. After any change, update the script in `Scripts/` and add what you learned to those docs.
