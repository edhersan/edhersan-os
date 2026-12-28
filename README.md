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

- **Global Theme de KDE Plasma 6** (`org.edhersanos.desktop`): paleta oscura personalizada, `KSplash`, pantalla de bloqueo y layout oficial (barra superior + dock flotante centrado).
- **Login (SDDM y `plasmalogin`)**, **Plymouth** (animación de arranque) y tema **GRUB2** (`/boot/grub2/themes/edhersanos/`).
- **Branding limpio:** `/usr/lib/os-release` (`NAME="EdhersanOS"`, `VERSION_CODENAME="Dreamland"`, `ID=edhersanos`), Centro de Información de KDE (`kcm-about-distrorc`) y `plasma-welcome`.

---

## Instaladores gráficos opcionales

Lanzadores nativos en el menú de aplicaciones (basados en `kdialog` + `konsole`) con todo **100% opcional y desmarcado por defecto**. En Fedora mutable, todos los paquetes RPM se instalan al instante vía `sudo dnf5 install -y` **sin requerir reinicio**:

- **Apps útiles** (`edhersan apps-utiles`): shell (`Fish`), editores e IA (`VS Code`, `OpenCode`, `Google Antigravity`), navegadores (`Brave`, `Microsoft Edge`), red y escritorio remoto (`Remmina`, `Fortinet VPN`, `TigerVNC`), desarrollo y contenedores (`Git`, `gh`, `Docker`, `psql`, `Vagrant`, `KVM/libvirt`), y apps gráficas (`Discord`, `DBeaver`, `Postman`, `Obsidian`, `GitKraken`).
- **Apps Gaming** (`edhersan apps-gaming`): launchers (`Steam`, `Lutris`, `Heroic`, `Bottles`), Proton y rendimiento (`ProtonUp-Qt`, `Protontricks`, `MangoHud`, `GameMode`), emulación (`RetroArch`, `PPSSPP`, `DuckStation`, `PCSX2`, `Dolphin`, `RPCS3`), streaming/audio (`OBS Studio`, `EasyEffects`) y mandos (`AntiMicroX`, `game-devices-udev`).

---

## CLI `/usr/bin/edhersan`

Wrapper ligero sobre `just` que lee `/usr/share/edhersanos/justfile`:

| Comando | Descripción |
| --- | --- |
| `edhersan` | Lista todas las recetas disponibles |
| `edhersan apps-utiles` | Abre el instalador gráfico opcional de desarrollo, red y productividad |
| `edhersan apps-gaming` | Abre el instalador gráfico opcional de launchers, Proton, emuladores y extras gaming |
| `edhersan apply-theme` | Aplica la identidad visual (Fish, Starship, Fastfetch, Konsole, avatar, Look & Feel y wallpaper) |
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
