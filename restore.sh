#!/usr/bin/env bash
# Run on the fresh CachyOS install (Hyprland/Noctalia edition) from inside ~/cachyos-setup.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; cd "$HOME"

# Hardware-specific packages: let the installer / chwd pick these for the new machine.
HW='^(amd-ucode|intel-ucode|xf86-video-.*|vulkan-(radeon|intel|nouveau)|lib32-vulkan-.*|lib32-mesa|lib32-opencl-mesa|opencl-mesa|sof-firmware|fprintd|linux-cachyos.*|chwd)$'
grep -vE "$HW" "$HERE/pkgs-repo.txt" > /tmp/pkgs-repo.txt

echo "== repo packages"; sudo pacman -Syu --needed --noconfirm - < /tmp/pkgs-repo.txt || \
  { echo "some repo packages failed; retrying one by one"; while read -r p; do sudo pacman -S --needed --noconfirm "$p" || echo "SKIP $p"; done < /tmp/pkgs-repo.txt; }

echo "== AUR packages"; command -v paru >/dev/null || sudo pacman -S --needed --noconfirm paru
grep -vx icaclient "$HERE/pkgs-aur.txt" | paru -S --needed --noconfirm - || true
paru -S --needed --noconfirm icaclient || echo "icaclient failed to build; see README for the version-bump fix"

echo "== configs"; tar -xzf "$HERE/configs.tar.gz" -C "$HOME"
echo "   Monitors auto-detect (eDP-1 + any external above it); tweak ~/.config/hypr/config/monitors.lua only for a different layout."

echo "== VS Code extensions"; command -v code >/dev/null && xargs -rn1 code --install-extension < "$HERE/vscode-extensions.txt"

echo "== user services"; while read -r u; do systemctl --user enable "$u" 2>/dev/null; done < "$HERE/user-services.txt"
echo "== system services (enabling what exists)"
while read -r u; do systemctl list-unit-files "$u" >/dev/null 2>&1 && sudo systemctl enable "$u" 2>/dev/null; done < "$HERE/system-services.txt"

echo
echo "Manual steps left: ufw rules (see $HERE/etc), himalaya/Gmail password into keyring, Chrome/Teams/VS Code sign-ins, 'claude' login, ssh keys."
echo "Then log out and back into Hyprland."
