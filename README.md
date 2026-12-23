# arch-setup

> ⚠️ **Todavía no es utilizable.** Falta la parte de GRUB y el script completo aún no se ha probado en una instalación limpia. No lo ejecutes en un equipo que te importe hasta que este aviso desaparezca.

## Objetivo

Automatizar mi personalización de Arch Linux para no tener que repetirla a mano en futuros equipos. Partiendo de una instalación base recién hecha, el script instala y configura todo lo necesario para dejar el entorno como el de mi equipo actual.

## Estado

| Fase | Qué hace | Estado |
|---|---|---|
| Paquetes | Actualiza el sistema, instala los paquetes oficiales, yay y los paquetes de AUR | ✍️ Escrita, sin probar |
| 43PR | Clona los dotfiles de [43PR](https://github.com/43PR/dotfiles), cambia el teclado a español y ejecuta su instalador | ✍️ Escrita, sin probar |
| Configuraciones | zram, teclado del sistema, Spotify en Wayland, carpeta de zsh, reglas de opacidad de ventanas | ✍️ Escrita, sin probar |
| Servicios | NetworkManager, Docker (y grupo `docker`), cronie | ✍️ Escrita, sin probar |
| Alias | Alias propios en un archivo aparte, cargado desde `.zshrc` | ✍️ Escrita, sin probar |
| Fondo propio | Aplica la imagen de `wallpaper/` como fondo del escritorio | ✍️ Escrita, sin probar |
| SDDM | Tema *forest* de [qylock](https://github.com/Darkkal44/qylock) con mi fondo en lugar del vídeo | ✍️ Escrita, sin probar |
| NvChad | Instala NvChad con sus plugins | ✍️ Escrita, sin probar |
| **GRUB** | Menú limpio con solo Arch Linux, Windows y ajustes UEFI | ❌ **Pendiente** |
| **Pruebas** | Ejecutar el script completo en una máquina virtual con Arch limpio | ❌ **Pendiente** |

## Qué instala

- **Sistema:** herramientas de compilación (`base-devel`), zram, Timeshift, cronie, PipeWire para JACK y el microcódigo de la CPU (AMD o Intel, según el equipo).
- **Inicio de sesión:** SDDM y los módulos de Qt 6 que necesita el tema.
- **Desarrollo:** Python, Java (OpenJDK), Docker y Docker Compose.
- **Editor:** Neovim con las herramientas que usa NvChad (ripgrep, fd, Node.js, tree-sitter).
- **Apps y utilidades:** Obsidian, Spotify, `bat` y, desde AUR, Brave y Visual Studio Code.
- **Escritorio:** Hyprland y el resto de paquetes que instala 43PR.

## Antes de ejecutarlo

El script **no** instala Arch ni configura GRUB. Antes tiene que estar hecho lo siguiente:

1. Arch Linux instalado y arrancando en modo UEFI: particiones, `pacstrap`, `fstab`, idioma, zona horaria, nombre del equipo y GRUB instalado.
2. **GRUB a mano** (todavía no lo hace el script): dejar el menú con solo tres entradas, escribiéndolas en `/etc/grub.d/40_custom` y quitando el permiso de ejecución (`chmod -x`) a las entradas automáticas (`10_linux`, `30_os-prober`, `30_uefi-firmware`, `31_efi_bootnext`).
3. Un usuario normal con permisos de `sudo`.
4. Sesión iniciada con ese usuario, **no con root**.
5. Conexión a internet:
   ```bash
   nmcli device wifi connect "NOMBRE_RED" password "CONTRASEÑA"
   ```
6. `git` instalado:
   ```bash
   sudo pacman -S git
   ```
7. Una imagen para el fondo de pantalla en la carpeta `wallpaper/` del repositorio (jpg, png o webp). Si está vacía, se queda el fondo por defecto de 43PR.

## Cómo ejecutarlo

```bash
git clone https://github.com/enekorodriguezg/arch-setup ~/arch-setup
cd ~/arch-setup
chmod +x setup.sh
./setup.sh
```

El script pide la contraseña de `sudo` al principio y después no hace preguntas. Al terminar hay que reiniciar para aplicar el grupo `docker` y el cambio de shell.

## Después de ejecutarlo

- Abrir `nvim` y ejecutar `:MasonInstallAll`.
- Configurar Timeshift desde la propia aplicación.
- Iniciar sesión en GitHub desde la terminal con `gh auth login`, si se necesita (`github-cli` no se instala por defecto).

## Avisos

- Instala paquetes sin pedir confirmación (`--noconfirm`), y los de AUR sin mostrar su código. Si llevas tiempo sin actualizar el sistema, revisa antes las noticias de [archlinux.org](https://archlinux.org/news/).
- Depende de repositorios de terceros (43PR y qylock). Si cambian su estructura, el script puede fallar.
- Si un paso falla, el script se detiene. Se puede volver a ejecutar: cada paso comprueba si ya está hecho.
- Está pensado solo para Arch Linux y se para si detecta otra distribución, si no hay internet o si se ejecuta como root.
- El repositorio es público: no subas contraseñas, tokens ni claves.
