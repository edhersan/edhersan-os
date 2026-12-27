# EdhersanOS — Dreamland

Sistema operativo personal **inmutable (`bootc`)** construido con [**Universal Blue Project**](https://universal-blue.org/) sobre [**Aurora DX (`aurora-dx-nvidia-open`)**](https://getaurora.dev/) con **Fedora 45 Atomic** y **KDE Plasma 6**.

Diseñado como entorno diario con identidad visual propia estilo JRPG 16-bit oscuro (**DEV-WORLD**), pensado para tres pilares: **programación**, **estudio** y **gaming**.

---

## ¿Para qué está diseñado EdhersanOS?

### 💻 Programación y desarrollo
- Entorno **Aurora DX** con contenedores, `podman` y soporte NVIDIA Open preconfigurado.
- Terminal moderna por defecto con **Fish**, **Starship**, **Fastfetch** (con avatar del sistema), **tmux** y **JetBrainsMono Nerd Font**.
- Gestión de utilidades CLI mediante **Homebrew** (`/usr/share/edhersanos/Brewfile`) y herramientas GUI opcionales desde el instalador **Apps útiles** (`VS Code`, `OpenCode`, `Google Antigravity`, `GitHub CLI`, `Docker`, `psql`, `Vagrant`, `KVM/libvirt`, `DBeaver`, `Postman`, `GitKraken`, `Remmina`, `Fortinet VPN`, `TigerVNC`).
- Navegador **Brave** preinstalado de forma inmutable (`/usr/lib/opt/brave.com`).

### 📚 Estudio y productividad
- **Obsidian** (Flatpak) para notas y base de conocimiento.
- Tienda de aplicaciones **Bazaar** (Flathub) para instalar y mantener apps aisladas del sistema base.
- Escritorio limpio y sin distracciones con **KDE Plasma 6**: barra superior fija y dock inferior flotante con auto-ocultamiento (`Dolphin`, `Bazaar`, `Brave`).
- Soporte de **Multiboot** con Windows y otras distribuciones Linux (`os-prober`, `efibootmgr`, `ntfs-3g` y menú GRUB visible).

### 🎮 Gaming
- Paquetes nativos para juego en Wayland: **GameMode**, **Gamescope** y **MangoHud**.
- Drivers **NVIDIA Open** integrados desde la base `aurora-dx-nvidia-open:stable`.
- Aprovisionamiento opcional desde el instalador gráfico **Apps Gaming**: launchers (**Steam**, **Lutris**, **Heroic Games Launcher**, **Bottles**), **ProtonUp-Qt**, **Protontricks**, **MangoHud** (Flatpak), emuladores (**RetroArch**, **PPSSPP**, **DuckStation**, **PCSX2**, **Dolphin**, **RPCS3**), **OBS Studio**, **EasyEffects**, **AntiMicroX** y reglas udev de mandos.

---

## Identidad visual y personalización

- **Global Theme de KDE Plasma 6** (`org.edhersanos.desktop`): paleta oscura personalizada, `KSplash`, pantalla de bloqueo y layout oficial (barra superior + dock flotante centrado).
- **Login (`plasmalogin`)**, **Plymouth** (animación de arranque con barra de progreso en `#B52B50` / `#A3C6E8`) y tema **GRUB2** propios.
- **Branding limpio:** `/usr/lib/os-release` (`NAME="EdhersanOS"`, `VERSION_CODENAME="Dreamland"`, `ID=edhersanos`), Centro de Información de KDE (`kcm-about-distrorc`), `plasma-welcome`, y recompilación multi-stage de `kcm_ublue` como **EdhersanOS Preferences**.
- **Instalador Anaconda personalizado (`updates.img`):** panel lateral oscuro con arte de EdhersanOS y progreso detallado en vivo durante el despliegue de capas OSTree.

---

## Instaladores gráficos opcionales

EdhersanOS incluye dos lanzadores nativos en el menú de aplicaciones (basados en `kdialog` + `konsole`) con todo **100% opcional y desmarcado por defecto**, para mantener el sistema base limpio:

- **Apps útiles** (`ujust apps-utiles`): shell (`Fish`), editores e IA (`VS Code`, `OpenCode`, `Google Antigravity`), navegadores (`Brave`, `Microsoft Edge`), red y escritorio remoto (`Remmina`, `Fortinet VPN`, `TigerVNC`), desarrollo y contenedores (`Git`, `gh`, `Docker`, `psql`, `Vagrant`, `KVM/libvirt`), y apps gráficas (`Discord`, `DBeaver`, `Postman`, `Obsidian`, `GitKraken`).
- **Apps Gaming** (`ujust apps-gaming`): launchers (`Steam`, `Lutris`, `Heroic`, `Bottles`), Proton y rendimiento (`ProtonUp-Qt`, `Protontricks`, `MangoHud` Flatpak, `GameMode`), emulación (`RetroArch`, `PPSSPP`, `DuckStation`, `PCSX2`, `Dolphin`, `RPCS3`), streaming/audio (`OBS Studio`, `EasyEffects`) y mandos (`AntiMicroX`, reglas udev).

---

## Recetas `ujust` incluidas

| Comando | Descripción |
| --- | --- |
| `ujust apps-utiles` | Abre el instalador gráfico opcional de herramientas para desarrollo, red y productividad |
| `ujust apps-gaming` | Abre el instalador gráfico opcional de launchers, Proton, emuladores y extras gaming |
| `ujust setup-edhersan` | Instala utilidades CLI (Homebrew), Bazaar y apps de estudio/gaming desde Flathub, y aplica el tema |
| `ujust apply-edhersan-theme` | Aplica la identidad visual (Fish, Starship, Fastfetch, Konsole, avatar, Look & Feel y wallpaper) |
| `ujust apply-edhersan-grub` | Instala el tema GRUB de EdhersanOS y habilita detección multiboot (`os-prober`) |
| `ujust update-multiboot` | Re-escanea Windows y otras distros Linux para actualizar las entradas de GRUB |
| `ujust fix-dualboot-clock [local\|utc]` | Sincroniza el reloj RTC para dual-boot con Windows (`local` por defecto) o revierte a `utc` |
| `ujust install-bazaar` | Instala o repara la tienda Flatpak **Bazaar** desde Flathub |

---

## Créditos

Construido sobre el trabajo de:
- [**Universal Blue Project**](https://universal-blue.org/) y su imagen [**Aurora DX**](https://getaurora.dev/)
- [**Fedora Project**](https://fedoraproject.org/) (Fedora 45 Atomic / `bootc`)
- [**KDE Plasma 6**](https://kde.org/)
- [**`kcm_ublue`**](https://github.com/ledif/kcm_ublue) por `ledif`
