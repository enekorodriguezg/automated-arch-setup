# arch-setup

> ⚠️ **En proceso.** El script se está escribiendo por fases y todavía no deja el sistema completo. Consulta el estado de cada fase más abajo.

## Objetivo

Automatizar mi personalización de Arch Linux para no tener que repetirla a mano en futuros equipos. Partiendo de una instalación base recién hecha, el script instala y configura todo lo necesario para dejar el entorno como el de mi equipo actual.

## Estado

| Fase | Qué hace | Estado |
|---|---|---|
| 1. Paquetes | Actualiza el sistema, instala los paquetes de los repositorios oficiales, instala yay y los paquetes de AUR | 🚧 En curso |
| 2. Configuraciones | zram, distribución de teclado española, Spotify en Wayland, reglas de opacidad de ventanas | ⏳ Pendiente |
| 3. Servicios | Docker (y grupo `docker` para el usuario), cronie para Timeshift, SDDM | ⏳ Pendiente |
| 4. Escritorio | Dotfiles de [43PR](https://github.com/43PR/dotfiles) con Hyprland y teclado español, y fondo de pantalla propio | ⏳ Pendiente |
| 5. Neovim | NvChad con sus plugins | ⏳ Pendiente |
| 6. Inicio de sesión | Tema *forest* de [qylock](https://github.com/Darkkal44/qylock) para SDDM, con mi fondo de pantalla en lugar del vídeo | ⏳ Pendiente |
| 7. GRUB | Menú limpio con solo tres entradas: Arch Linux, Windows y ajustes UEFI | ⏳ Pendiente |

## Qué instala (fase 1)

- **Sistema:** herramientas de compilación (`base-devel`), zram, Timeshift y cronie, PipeWire para JACK.
- **Inicio de sesión:** SDDM y los módulos de Qt 6 que necesita el tema.
- **Desarrollo:** Java (OpenJDK), Docker y Docker Compose.
- **Editor:** Neovim con las herramientas que usa NvChad (ripgrep, fd, Node.js, tree-sitter).
- **Apps:** Obsidian, Spotify y, desde AUR, Brave y Visual Studio Code.

## Antes de ejecutarlo

El script **no** instala Arch. Antes tiene que estar hecho lo siguiente:

1. Arch Linux instalado y arrancando en modo UEFI: particiones, `pacstrap`, `fstab`, idioma, zona horaria, nombre del equipo y GRUB instalado.
2. Un usuario normal con permisos de `sudo`.
3. Sesión iniciada con ese usuario, **no con root**.
4. Conexión a internet:
   ```bash
   nmcli device wifi connect "NOMBRE_RED" password "CONTRASEÑA"
   ```
5. `git` y `github-cli` instalados, con sesión iniciada en GitHub, porque el repositorio es privado:
   ```bash
   sudo pacman -S git github-cli
   gh auth login
   ```

## Cómo ejecutarlo

```bash
gh repo clone arch-setup ~/arch-setup
cd ~/arch-setup
chmod +x setup.sh
./setup.sh
```

El script pide la contraseña de `sudo` al principio y después no hace preguntas.

## Avisos

- Instala paquetes sin pedir confirmación (`--noconfirm`), y los de AUR sin mostrar su código. Si llevas tiempo sin actualizar el sistema, revisa antes las noticias de [archlinux.org](https://archlinux.org/news/).
- Se puede ejecutar más de una vez: los paquetes que ya están instalados se saltan.
- Está pensado solo para Arch Linux y se para si detecta otra distribución, si no hay internet o si se ejecuta como root.
