# arch-setup

> ⚠️ **Todavía no está probado.** El script está escrito completo, pero aún no se ha ejecutado de principio a fin en una instalación limpia. No lo uses en un equipo que te importe hasta que este aviso desaparezca.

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
| NvChad | Instala NvChad con sus plugins | ✍️ Escrita, sin probar |
| Fondo propio | Aplica una imagen de `wallpaper/` como fondo del escritorio | ✍️ Escrita, sin probar |
| SDDM | Tema *forest* de [qylock](https://github.com/Darkkal44/qylock) con el fondo actual en lugar del vídeo | ✍️ Escrita, sin probar |
| GRUB (tema y ajustes) | Tema [crossgrub](https://github.com/krypciak/crossgrub), resolución detectada y 10 s de espera | ✍️ Escrita, probada a mano en un equipo, sin probar en el script |
| **GRUB (menú limpio)** | Dejar solo Arch Linux, Windows y ajustes UEFI | ❌ **Manual, no lo hace el script** |
| **Pruebas** | Ejecutar el script completo en una máquina virtual con Arch limpio | ❌ **Pendiente** |

## Qué instala

- **Sistema:** herramientas de compilación (`base-devel`), `git`, GRUB y `efibootmgr`, zram, NetworkManager, Timeshift, cronie, PipeWire (ALSA y JACK) y el microcódigo de la CPU (AMD o Intel, según el equipo).
- **Inicio de sesión:** SDDM, los módulos de Qt 6 que necesita el tema y los plugins de GStreamer.
- **Desarrollo:** Python (con pip), Java (OpenJDK), Docker (con Compose y Buildx) y la CLI de GitHub.
- **Editor:** Neovim con las herramientas que usa NvChad (ripgrep, fd, Node.js, tree-sitter, `wl-clipboard`).
- **Apps y utilidades:** Obsidian, Spotify, `bat`, la fuente Hack Nerd y, desde AUR, Brave y Visual Studio Code.
- **Escritorio:** Hyprland y el resto de paquetes que instala 43PR.

## Antes de ejecutarlo

El script **no** instala Arch ni deja limpio el menú de GRUB. Antes tiene que estar hecho lo siguiente:

1. Arch Linux instalado y arrancando en modo UEFI: particiones, `pacstrap`, `fstab`, idioma, zona horaria, nombre del equipo y GRUB instalado.
2. **Menú de GRUB limpio, a mano**: dejar solo tres entradas escribiéndolas en `/etc/grub.d/40_custom` y quitando el permiso de ejecución (`chmod -x`) a las entradas automáticas (`10_linux`, `30_os-prober`, `30_uefi-firmware`, `31_efi_bootnext`). El script aplica después el tema, pero no cambia qué entradas salen.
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
7. Una imagen para el fondo de pantalla en la carpeta `wallpaper/` del repositorio (jpg, png o webp). Si hay varias, el script elige una al azar. Si la carpeta está vacía, se queda el fondo por defecto de 43PR.

## Cómo ejecutarlo

```bash
git clone https://github.com/TU_USUARIO/arch-setup ~/arch-setup
cd ~/arch-setup
chmod +x setup.sh
./setup.sh
```

El script pide la contraseña de `sudo` al principio y después no hace preguntas. Al terminar hay que reiniciar para aplicar el grupo `docker` y el cambio de shell.

Para probarlo y ver dónde falla, ejecútalo con trazas y guarda el registro:

```bash
bash -x ./setup.sh 2>&1 | tee prueba.log
```

## Después de ejecutarlo

- Abrir `nvim` y ejecutar `:MasonInstallAll`.
- Configurar Timeshift desde la propia aplicación.
- Iniciar sesión en GitHub desde la terminal con `gh auth login`.

## Avisos

- Instala paquetes sin pedir confirmación (`--noconfirm`), y los de AUR sin mostrar su código. Si llevas tiempo sin actualizar el sistema, revisa antes las noticias de [archlinux.org](https://archlinux.org/news/).
- **Depende de repositorios de terceros** (43PR, qylock y crossgrub). Si cambian su estructura, el script puede fallar. El tema de SDDM se parchea con código del propio script, y es lo más frágil.
- **crossgrub no tiene licencia**, por eso el script lo descarga al ejecutarse en lugar de incluirlo en este repositorio.
- El tema de GRUB está pensado para pantallas de 1080p y 1440p. Con otras resoluciones puede verse mal.
- La copia del fondo en la pantalla de inicio de sesión queda fija: si cambias el fondo después, hay que repetir esa parte.
- Si un paso falla, el script se detiene. Se puede volver a ejecutar: cada paso comprueba si ya está hecho.
- Está pensado solo para Arch Linux y se para si detecta otra distribución, si no hay internet o si se ejecuta como root.
- El repositorio es público: no subas contraseñas, tokens ni claves.

## Pendiente

- Probar el script en una máquina virtual con Arch limpio.
- Decidir si se automatiza también el menú limpio de GRUB.
- Tema GTK/Qt con iconos y cursor, y personalización de la terminal.
- LSP de Python y Java en NvChad.
- Resolver el conflicto del atajo Super+V entre VS Code y el portapapeles de 43PR.