# cachyos-setup

Snapshot of my CachyOS desktop (Hyprland + Noctalia edition): packages, dotfiles,
widgets, theming and tool settings. **No app data** — browser profiles, SSH keys,
mail, Claude/Codex sessions and documents are deliberately excluded.

## Contents

| File | What it is |
|------|------------|
| `pkgs-repo.txt` | Explicitly installed packages from the CachyOS/Arch repos |
| `pkgs-aur.txt` | Explicitly installed AUR packages (via `paru`) |
| `configs.tar.gz` | Dotfiles and `~/.config` entries (Hyprland Lua config, Noctalia, terminals, fish/zsh, GTK/Qt theme, Bibata cursor, Dolphin, micro, btop, VS Code settings, `~/.local/bin`, Claude Code settings/skills/plugins) |
| `vscode-extensions.txt` | VS Code extension IDs |
| `user-services.txt` / `system-services.txt` | Enabled systemd units |
| `backup.sh` | Re-snapshot this machine into this folder |
| `restore.sh` | Apply everything on a fresh install |

## Transfer without GitHub

If the new machine is on the same network, copy the folder directly instead of cloning:

```sh
rsync -av ~/cachyos-setup/ user@new-machine:~/cachyos-setup/
```

## Restore on a new machine

1. Install CachyOS and choose the **Hyprland + Noctalia** desktop in the installer.
2. Log in, open a terminal and clone this repo:

   ```sh
   git clone https://github.com/aambernath/cachyos-setup.git ~/cachyos-setup
   cd ~/cachyos-setup
   ./restore.sh
   ```

   The script installs the package lists (skipping hardware-specific ones such as
   microcode, GPU drivers and kernels so the installer's choices stay), extracts the
   configs into `$HOME`, installs VS Code extensions and re-enables services.
   Already-installed packages are skipped, so it is safe to re-run.

3. Displays are auto-detected: the laptop panel (`eDP-1`) anchors at 0x0 and any external monitor is placed above it at its preferred mode. Edit `~/.config/hypr/config/monitors.lua` only if you want a different arrangement.
4. Log out and back into Hyprland.

### Manual steps afterwards

- Sign in: Chrome, Teams, VS Code, Codex, `claude` login.
- Mail: put the Gmail app password into the keyring for Himalaya:
  `secret-tool store --label=himalaya service himalaya account quarkcs`
- Copy SSH keys; re-add ufw rules if needed.
- Remmina connection profiles and its encryption key are not included (they hold credentials); recreate connections by hand.
- `icaclient` (Citrix, AUR) often fails to build because its PKGBUILD scrapes the Citrix
  download page for an exact version. If `paru -S icaclient` fails:

  ```sh
  cd ~/.cache/paru/clone/icaclient
  # set pkgver to the version shown on the Citrix Workspace app for Linux download page,
  # and sha256sums_x86_64=('SKIP'), then:
  makepkg -f --nodeps && sudo pacman -U icaclient-*.pkg.tar.zst
  ```

## Refresh the snapshot

```sh
cd ~/cachyos-setup
./backup.sh            # add sudo to also capture /etc files (pacman.conf, ufw rules)
git add -A && git commit -m "update snapshot" && git push
```
