# EdhersanOS — Dreamland

Entorno de escritorio personal **mutable** basado en **Fedora 45 KDE Plasma (`dnf5`)**, diseñado con identidad visual propia estilo JRPG 16-bit oscuro (**DEV-WORLD**) para tres pilares: **programación**, **estudio** y **gaming**.

> La versión anterior basada en contenedor inmutable quedó respaldada en la rama local `archive/immutable-bootc`.

---

## Dos modos de uso compartiendo exactamente los mismos archivos

Todo el branding, temas, scripts y lanzadores viven en `system_files/` (estructura espejo de `/`) y se reutilizan sin duplicación en ambos modos:

### 1. Aplicar sobre una instalación existente de Fedora KDE Plasma (mutable)
```bash
sudo ./scripts/apply-edhersanos.sh
```
Opciones útiles:
- `--with-nvidia`: instala drivers NVIDIA desde RPM Fusion Nonfree (módulo `open` por defecto).
- `--nvidia-proprietary`: combinado con `--with-nvidia`, usa el módulo propietario.
- `--skip-brave`: omite la instalación del navegador Brave.
- `--skip-fonts`: omite la descarga de JetBrainsMono Nerd Font.
- `--skip-grub`: omite la ejecución inmediata de `configure-grub-multiboot.sh` (el servicio queda habilitado).
- `--skip-plymouth-initramfs`: establece el tema de Plymouth sin reconstruir initramfs.

El script es idempotente: habilita **RPM Fusion (Free + Nonfree)** y **Flathub**, instala dependencias base (`just`, `kdialog`, `konsole`, `fish`, `fastfetch`, `tmux`, `os-prober`, `grub2-tools`, `flatpak`, códecs multimedia, `gamemode`, `gamescope`, `mangohud`, `game-devices-udev`), copia `system_files/` con permisos correctos, habilita `edhersan-grub-multiboot.service` y refresca cachés de iconos y menú.

### 2. Compilar una ISO Live mutable (`edhersanOS-dreamland.iso`)
```bash
sudo ./scripts/build-live-iso.sh
```
Definida en [kickstart/edhersanos-dreamland.ks](kickstart/edhersanos-dreamland.ks) para `livemedia-creator --make-iso --no-virt` con `--releasever=45` por defecto (`lorax-lmc-novirt`, `pykickstart`, `squashfs-tools`, `xorriso`, `rsync`).
- Incluye repos oficiales de Fedora + RPM Fusion + Flathub.
- Instala en disco con **UEFI/GPT** y **Btrfs** estándar de Anaconda Live.
- No integra drivers NVIDIA dentro de la ISO Live para garantizar arranque limpio en máquinas virtuales (VMware/QEMU); pueden instalarse después con `edhersan install-nvidia`.
- Permite usar `sudo dnf upgrade` de forma nativa desde el primer arranque.

Para validar sin compilar:
```bash
./scripts/build-live-iso.sh --dry-run
```

---

## ¿Qué incluye EdhersanOS?

### Programación y desarrollo
- Terminal moderna con **Fish**, **Starship**, **Fastfetch** (con avatar del sistema), **tmux** y **JetBrainsMono Nerd Font**.
- Navegador **Brave** nativo (`/opt/brave.com`).
- Soporte para **Homebrew** (`/usr/share/edhersanos/Brewfile`) y herramientas opcionales desde **Apps útiles**.

### Estudio y productividad
- Escritorio limpio con **KDE Plasma 6**: barra superior fija y dock inferior flotante con auto-ocultamiento (`Dolphin`, `Bazaar`, `Brave`).
- Tienda **Bazaar** (Flathub) y apps opcionales como **Obsidian**, **DBeaver**, **Postman**, **Discord** y **Remmina**.
- Soporte **Multiboot UEFI** con Windows y otras distribuciones Linux (`os-prober`, `efibootmgr`, `ntfs-3g`, `GRUB_TIMEOUT=5`, `menu_auto_hide=0`).

### Gaming
- Paquetes nativos para Wayland: **GameMode**, **Gamescope**, **MangoHud** y reglas udev (`game-devices-udev`).
- Drivers NVIDIA opcionales desde RPM Fusion (`edhersan install-nvidia [open|proprietary]`).
- Instalador gráfico **Apps Gaming** con launchers (**Steam**, **Lutris**, **Heroic**, **Bottles**), **ProtonUp-Qt**, **Protontricks**, **MangoHud** (Flatpak + RPM), emuladores (**RetroArch**, **PPSSPP**, **DuckStation**, **PCSX2**, **Dolphin**, **RPCS3**), **OBS Studio**, **EasyEffects** y **AntiMicroX**.

---

## Identidad visual y personalización

- **Global Theme de KDE Plasma 6** (`org.edhersanos.desktop`): estética **Liquid Glass** con **Darkly** (estilo/decoración de ventanas), **kwin-effects-glass** (desenfoque alto, refracción y esquinas de 14px), **Panel Colorizer** (islas de cristal), paleta `EdhersanOS.colors`, `KSplash` y pantalla de bloqueo.
- **Barra Superior flotante:** isotipo EdhersanOS + **Andromeda Launcher**, Menú Global, reloj compacto, bandeja del sistema y **Plasma Control Centre** (Wi-Fi, Bluetooth, Luz nocturna, No molestar, volumen, brillo, control multimedia, botón único *EdhersanOS Preferences* y atajos de energía/bloqueo).
- **Dock Inferior flotante:** centrado con esquiva inteligente de ventanas (`dodgewindows`), Andromeda, Dolphin, Brave, Konsole, VS Code, Discord, Steam, App Manager, Preferencias y Papelera.
- **Login (SDDM y `plasmalogin`)**, **Plymouth** (animación de arranque) y tema **GRUB2** (`/boot/grub2/themes/edhersanos/`).
- **Branding limpio:** `/usr/lib/os-release` (`NAME="EdhersanOS"`, `VERSION_CODENAME="Dreamland"`, `ID=edhersanos`), Centro de Información de KDE (`kcm-about-distrorc`) y `plasma-welcome`.

---

## App Manager en PyQt6 (Liquid Glass)

Los antiguos scripts `kdialog` fueron reemplazados por el gestor unificado **`/usr/bin/edhersan-app-manager`** (Python 3 + PyQt6) con ventana translúcida Liquid Glass, búsqueda dinámica, iconos SVG a color en `/usr/share/edhersanos/icons/catalog/`, etiquetas de gestor (`Flatpak` / `DNF` / `Brew` / `CLI`) y badges de estado (`[Instalado]` / `[Pendiente]`). En Fedora mutable, todos los paquetes RPM se instalan al instante vía `sudo dnf5 install -y` **sin requerir reinicio**:

- **Apps útiles** (`edhersan apps-utiles`): Brave Browser, Microsoft Edge, VS Code, OpenCode, Google Antigravity, Fish Shell, Git, GitHub CLI (`gh`), Docker, `psql`, Vagrant + libvirt, KVM/libvirt, VirtualBox, Fortinet VPN, TigerVNC, Remmina, Discord, DBeaver, Postman, Obsidian y GitKraken.
- **Apps Gaming** (`edhersan apps-gaming`): Steam, Heroic Games Launcher, Lutris, Bottles, ProtonUp-Qt, Protontricks, MangoHud, GameMode, OBS Studio, Discord (Gaming), EasyEffects, RetroArch, PPSSPP, DuckStation, PCSX2, Dolphin, RPCS3, AntiMicroX y Steam Devices (`game-devices-udev`).

Los comandos heredados `/usr/bin/edhersan-apps-utiles` y `/usr/bin/edhersan-apps-gaming` funcionan como wrappers hacia `edhersan-app-manager --tab utiles` y `--tab gaming`.

---

## CLI `/usr/bin/edhersan`

Wrapper ligero sobre `just` que lee `/usr/share/edhersanos/justfile`:

| Comando | Descripción |
| --- | --- |
| `edhersan` | Lista todas las recetas disponibles |
| `edhersan apps-utiles` | Abre el App Manager Liquid Glass (PyQt6) en la pestaña **Apps útiles** |
| `edhersan apps-gaming` | Abre el App Manager Liquid Glass (PyQt6) en la pestaña **Apps Gaming** |
| `edhersan rebuild-ui` | Clona, compila e instala Darkly, `kwin-effects-glass`, Plasma Control Centre, Andromeda y Panel Colorizer |
| `edhersan theme [dark\|light\|toggle]` | Alterna entre los modos **Liquid Glass Dark** (`EdhersanOS`) y **Light** (`EdhersanOSLight`) |
| `edhersan apply-theme` | Aplica la identidad visual (Darkly, KWin Liquid Glass, Fish, Starship, Fastfetch, Konsole, avatar, Look & Feel y wallpaper) |
| `edhersan update-multiboot` | Instala/actualiza el tema GRUB y re-escanea Windows y otras distros Linux (`os-prober`) |
| `edhersan fix-dualboot-clock [local\|utc]` | Sincroniza el reloj RTC para dual-boot con Windows (`local` por defecto) o revierte a `utc` |
| `edhersan install-nvidia [open\|proprietary]` | Instala drivers NVIDIA desde RPM Fusion Nonfree (`open` por defecto) |
| `edhersan update` | Actualiza paquetes del sistema (`dnf5 upgrade`), Flatpaks y Homebrew (si está instalado) |
| `edhersan install-bazaar` | Instala o repara la tienda Flatpak **Bazaar** desde Flathub |
| `edhersan setup-edhersan` | Ejecuta Brewfile (si Homebrew está instalado), instala Bazaar + Flatpaks base y aplica el tema |

---

## Créditos

Construido sobre el trabajo de:
- [**Fedora Project**](https://fedoraproject.org/) (Fedora KDE Plasma / `dnf5` / Kickstart)
- [**RPM Fusion**](https://rpmfusion.org/)
- [**KDE Plasma 6**](https://kde.org/)
- [**Flathub**](https://flathub.org/)
