#!/usr/bin/env bash
# Snapshot this machine's setup (packages + configs, no app data) into this repo folder.
set -euo pipefail
OUT="$(cd "$(dirname "$0")" && pwd)"
cd "$HOME"

pacman -Qqen > "$OUT/pkgs-repo.txt"      # explicit, from repos
pacman -Qqem > "$OUT/pkgs-aur.txt"       # explicit, from AUR
code --list-extensions > "$OUT/vscode-extensions.txt" 2>/dev/null || true
systemctl --user list-unit-files --state=enabled --no-legend | awk '{print $1}' > "$OUT/user-services.txt"
systemctl list-unit-files --state=enabled --no-legend | awk '{print $1}' > "$OUT/system-services.txt"

# Config-only paths. Deliberately NOT included: browser profiles, Code cache,
# teams, mozilla, .claude/projects|history|sessions, ssh keys, Documents etc.
PATHS=(
  .config/hypr .config/noctalia .local/state/noctalia/settings.toml .config/uwsm .config/autostart .config/systemd
  .config/alacritty .config/kitty .config/ghostty .config/fish .config/btop
  .config/micro .config/cachyos .config/cachyos-hello.json
  .config/gtk-3.0 .config/gtk-4.0 .config/qt5ct .config/qt6ct .config/QtProject.conf
  .config/kdeglobals .config/dolphinrc .config/nwg-look .config/xsettingsd
  .config/mimeapps.list .config/user-dirs.dirs .config/user-dirs.locale .config/menus
  .config/himalaya .config/codexbar .config/swash .config/freerdp
  .config/Code/User/settings.json .config/Code/User/keybindings.json .config/Code/User/snippets
  ".config/Code - OSS/User/settings.json" ".config/Code - OSS/User/keybindings.json"
  .zshrc .bashrc .gitconfig .local/bin
  .icons .local/share/icons .local/share/applications .local/share/color-schemes .local/share/fonts
  .claude/settings.json .claude/keybindings.json .claude/skills .claude/plugins .claude/CLAUDE.md
  .codex/config.toml
)
EXIST=(); for p in "${PATHS[@]}"; do [ -e "$p" ] && EXIST+=("$p"); done
tar --exclude='*.bak' --exclude='*.bak-*' --exclude='**/cache' --exclude='**/node_modules' \
    -czf "$OUT/configs.tar.gz" "${EXIST[@]}"

# System-level files worth carrying (read-only copy; restore.sh prompts before applying)
mkdir -p "$OUT/etc"
for f in /etc/pacman.conf /etc/paru.conf /etc/environment /etc/default/ufw /etc/ufw/user.rules \
         /etc/snapper/configs/root /etc/sddm.conf /etc/greetd/config.toml; do
  [ -r "$f" ] && sudo cp --parents "$f" "$OUT/etc/" 2>/dev/null || true
done
echo "Done -> $OUT"; du -sh "$OUT/configs.tar.gz"
