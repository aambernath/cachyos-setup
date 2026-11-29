#!/usr/bin/env bash
# Install packages/services from the old machine (configs were already applied).
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
HW='^(amd-ucode|intel-ucode|xf86-video-.*|vulkan-(radeon|intel|nouveau)|lib32-vulkan-.*|lib32-mesa|lib32-opencl-mesa|opencl-mesa|sof-firmware|fprintd|linux-cachyos.*|chwd)$'
grep -vE "$HW" "$HERE/pkgs-repo.txt" | sudo pacman -Syu --needed --noconfirm - || \
  while read -r p; do sudo pacman -S --needed --noconfirm "$p" || echo "SKIP $p"; done < <(grep -vE "$HW" "$HERE/pkgs-repo.txt")
grep -vx icaclient "$HERE/pkgs-aur.txt" | paru -S --needed --noconfirm - || true
paru -S --needed --noconfirm icaclient || echo "icaclient failed; see README for the fix"
command -v code >/dev/null && xargs -rn1 code --install-extension < "$HERE/vscode-extensions.txt"
while read -r u; do systemctl --user enable "$u" 2>/dev/null || echo "skip user $u"; done < "$HERE/user-services.txt"
while read -r u; do systemctl list-unit-files "$u" >/dev/null 2>&1 && sudo systemctl enable "$u" 2>/dev/null; done < "$HERE/system-services.txt"
echo "Done. Log out and back into Hyprland."
