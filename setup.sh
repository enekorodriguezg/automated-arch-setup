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

# ----------- clonar repositorio dotfiles
DOTFILES_DIR="$HOME/.dotfiles"
DOTFILES_URL="https://github.com/43PR/dotfiles"

[[ -d "$DOTFILES_DIR/.git" ]] git clone "$DOTFILES_URL" "$DOTFILES_DIR"

# ----------- teclado español
sed -i 's/kb_layout = "us"/kb_layout = "es"/' "$DOTFILES_DIR/.config/hypr/hyprland.lua"
grep -q 'kb_layout = "es"' "$DOTFILES_DIR/.config/hypr/hyprland.lua" || { echo "No se pudo cambiar el teclado."; exit 1; }

# ----------- instalar 43PR/dotfiles
(cd "$DOTFILES_DIR" && ./install.sh --no-reboot) || echo "El instalador de 43PR terminó con errores. Revisa los logs y vuelve a ejecutar el script de instalación si es necesario."

#----------- zram
sudo tee /etc/systemd/zram-generator.conf >/dev/null <<'EOF'
[zram0]
zram-size = min(ram/2, 8192)
compression-algorithm = zstd
EOF
sudo systemctl daemon-reload
sudo systemctl start systemd-zram-setup@zram0.service

#----------- teclado del sistema
sudo localectl set-keymap es
sudo localectl set-x11-keymap es

#----------- error de zsh al cambiar de directorio
mkdir -p "$HOME/.local/share/zsh"

#---------- spotify nativo en wayland (para que no se vea borroso)
mkdir -p "$HOME/.config
cat > "$HOME/.config/spotify-launcher.conf" <<'EOF'
[spotify]
extra-arguments = ["--enable-features=UseOzonePlatform", "--ozone-platform=wayland"]
EOF

#----------- apps siempre opacas
RULES="$HOME/.config/hypr/rules.lua"
if [[ -f "$RULES" ]] && ! grep -q "apps_opacas" "$RULES"; then
  cat >> "$RULES" <<'EOF'

  -- apps-opacas
hl.window_rule({ name = "vscode-opaco", match = { class = "^(code|code-url-handler|com\\.microsoft\\.VSCode)$" }, opacity = "1.0 override" })
hl.window_rule({ name = "spotify-opaco", match = { class = "^[Ss]potify$" }, opacity = "1.0 override" })
hl.window_rule({ name = "brave-opaco", match = { class = "^brave-browser$" }, opacity = "1.0 override" })
EOF
fi