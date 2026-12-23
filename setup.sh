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

#----------- servicios
sudo systemctl enable NetworkManaker.service
sudo systemctl enable --now docker.socket
sudo systemctl enable --now cronie.service
sudo usermod -aG docker "$USER"

#---------- aliases
mkdir -p "$(dirname "$ALIASES_FILE")"
cat > "$ALIASES_FILE" <<'EOF'
alias ..='cd ..'
alias cat='/usr/bin/bat'
EOF

if ! grep -q "zsh/aliases.zsh" ."$HOME/.zshrc"; then
  echo '[[ -f ~/.config/zsh/aliases.zsh ]] && source ~/.config/zsh/aliases.zsh' >>"$HOME/.zshrc"
fi

#---------- NvChad
if [[ ! -d "$HOME/.config/nvim" ]]; then
  git clone --depth 1 https://github.com/NvChad/starter "$HOME/.config/nvim"
  rm -rf "$HOME/.config/nvim/.git"
  timeout 600 nvim --headless "+Lazy! sync" +qa || echo "Los plugins de NvChad no terminaron. Se completarán al abrir nvim."
fi

#---------- fondo propio
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_JSON="${XDG_STATE_HOME:-$HOME/.local/state}/43pr/state.json"

MY_WALL="$(find "SCRIPT_DIR/wallpaper" -maxdepth 1 -type f -iname '*.{jpg,jpeg,png,webp}' 2>/dev/null | shuf -n1 | sort | head -n1 || true)"
if [[ -n "$MY_WALL" ]]; then
  mkdir -p "$HOME/Pictures/Wallpapers"
  cp "$MY_WALL" "$HOME/Pictures/Wallpapers/"
  python3 "$HOME/.config/43pr/bin/theme.py" wallpaper "$HOME/Pictures/Wallpapers/$(basename "$MY_WALL")" </dev/null || echo "No se pudo aplicar tu fondo. Elígelo con Super+W"
fi


#---------- SDDM
THEME="forest"
tmp="$(mktemp -d)"
git clone --depth 1 https://github.com/Darkkal44/qylock "$tmp/qylock"
T="$tmp/qylock/themes/$THEME"

wall="$(python3 -c 'import json;sys; print(json.load(open(sys.argv[1])).get("wallpaper",""))' "$STATE_JSON" 2>/dev/null || true)"
if [[ -f "$wall" ]]; then
  magick "${wall}[0]" -quality 95 "$T/fondo.jpg"
  python3 - "$T/Main.qml" <<'EOF'
import sys
p = sys.argv[1]
s = open(p).read()
a = s.index("    MediaPlayer {")
b = s.index("\n", s.index("VideoOutput { id: bgVideo"))
s = s[:a] + "    Image { id: bgVideo; anchors.fill: parent; source: config.background; fillMode: Image.PreserveAspectCrop; smooth: true; z: -500 }" + s[b:]
open(p, "w").write(s)
EOF
    grep -q 'Image { id: bgVideo' "$T/Main.qml" || { echo "No pude parchear el tema."; exit 1; }
    sed -i 's/^background=.*/background=fondo.jpg/; s/^type=.*/type=image/' "$T/theme.conf"
    rm -f "$T/bg.mp4"
else
    echo "No encuentro el fondo actual; el tema se queda con su vídeo."
fi

sudo rm -rf "/usr/share/sddm/themes/$THEME"
sudo cp -r "$T" "/usr/share/sddm/themes/$THEME"
rm -rf "$tmp"

sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=%s\n' "$THEME" | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null
sudo systemctl enable sddm.service&



echo "Instalación completada. Reinicia el sistema para aplicar todos los cambios."