# EdhersanOS — Reglas de Desarrollo y Validación Local

## Regla obligatoria: NO usar GitHub Actions ni `git push` automático
- **NO** uses GitHub Actions ni ejecutes `git push` para compilar, validar o generar imágenes, salvo que el usuario lo solicite explícitamente.
- Todos los cambios deben dejarse verificados y en commit local.

## Arquitectura actual: Fedora KDE Plasma mutable (`dnf5`)
- El historial de la etapa inmutable anterior permanece respaldado en la rama local `archive/immutable-bootc`.
- `system_files/` (estructura espejo de `/`) es la única fuente de verdad compartida entre:
  - `scripts/apply-edhersanos.sh` (instalador idempotente para Fedora KDE mutable).
  - `kickstart/edhersanos-dreamland.ks` + `scripts/build-live-iso.sh` (ISO Live mutable con `livemedia-creator --make-iso --no-virt`).
- No se deben compilar ISOs automáticamente ni commitear archivos en `output/` ni `*.iso` (mantenerlos en `.gitignore`).

## Flujo de validación local
1. **Sintaxis Bash:**
   ```bash
   bash -n scripts/*.sh system_files/usr/bin/edhersan system_files/usr/bin/edhersan-apps-utiles system_files/usr/bin/edhersan-apps-gaming system_files/usr/libexec/edhersanos/configure-grub-multiboot.sh
   ```
2. **Lanzadores `.desktop`:**
   ```bash
   desktop-file-validate system_files/usr/share/applications/*.desktop
   ```
3. **Recetas `justfile`:**
   ```bash
   just --justfile system_files/usr/share/edhersanos/justfile --list
   ```
4. **Kickstart (si `ksvalidator` está disponible):**
   ```bash
   ksvalidator kickstart/edhersanos-dreamland.ks
   ```

## Notas técnicas
- Todos los archivos de texto y scripts (`scripts/`, `kickstart/`, `system_files/` con extensiones `.sh`, `.ks`, `.desktop`, `.service`, `.conf`, `.js`, `.qml`, `.json`, `.toml`, `.md`, `justfile`, etc.) deben mantener terminaciones de línea **LF**.
- No modificar ni eliminar los activos originales dentro de `identidad_visual/`.
