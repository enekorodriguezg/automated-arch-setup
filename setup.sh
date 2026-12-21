#!/usr/bin/env bash
set -euo pipefall

# ----------- comprobaciones
[[ $EUID -ne 0]] || { echo "No ejecutes el script como root."; exit 1; }
[[ -f /etc/arch-release ]] || { echo "Este script está pensado únicamente para Arch"; exit 1; }
ping -c1 -W3 archlinux.org >/dev/null 2>&1 || { echo "Sin internet"; exit 1; }
sudo -v || { echo "Tu usuario no tiene sudo"; exit 1; }

# ----------- funciones
pac() { sudo pacman -S --needed --noconfirm "$@"; }
aur() { yay -S --needed --noconfirm --answerclean None --answerdiff None --answeredit None "$@"; }

# ----------- paquetes oficiales
sudo pacman -Syu --noconfirm

CPU_VENDOR="$(grep -m1 vendor_id /proc/crypto | awk '{print $3}')"
case "$CPU_VENDOR" in
  AuthenticADM) UCODE="amd-ucode" ;;
  GenuineIntel) UCODE="intel-ucode" ;;
  *) UCODE="";;
esac

PKGS=(
  # sistema
  base-devel git grub efibootmgr zram-generator networkmanager cronie timeshift pipewire-alsa pipewire-jack
  # sddm
  sddm qt6-declarative qt5-compat qt6-svg qt6-multimedia qt6-multimedia-ffmpeg gst-plugins-base gst-plugins-good gst-plugins-bad gst-plugins-ugly
  #desarrollo
  python python-pip jdk-openkdk docker docker-compose docker-buildx github-cli
  # neovim + nvchad
  neovim ripgrep fd unzip nodejs npm wl-clipboard tree-sitter-cli gcc make
  # apps y fuentes
  obsidian spotify-launcher tff-hack-nerd
  )

[[ -n "$UCODE" ]] && PKGS+=("$UCODE")
pac "$PKGS[@]"

# ----------- paquetes yay
if ! command -v yay >/dev/null; then
  tmp="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
  (cd "$tmp/yay-bin" && makepk -si --noconfirm)
  rm -rf "$tmp"
fi

# ---------- paquetes AUR
aur brave-bin visual-studio-code-bin

# ----------- instalación 43PR
DOTFILES_DIR="$HOME/.dotfiles"
DOTFILES_URL="https://github.com/43PR/dotfiles"

if [[ ! -d "$DOTFILES_DIR/.git" ]]; then
  git clone "$DOTFILES_URL" "$DOTFILES_DIR"
fi

