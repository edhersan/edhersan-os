# EdhersanOS — Reglas de Desarrollo y Build Local

## Regla obligatoria: NO usar GitHub Actions ni `git push` automático
- **NO** uses GitHub Actions ni ejecutes `git push` para compilar, validar o generar imágenes, salvo que el usuario lo solicite explícitamente.
- Todos los cambios deben dejarse verificados y en commit local.

## Entorno local (`podman-machine-default`)
- Host: Windows con `podman-machine-default` en modo **`rootful`** (`Rootless: false`, 8 GiB RAM, 60 GiB disco).

## Flujo local obligatorio
1. **Build OCI local:**
   ```bash
   podman build --tag localhost/edhersan-os:local .
   ```
2. **Validación local (0 warnings):**
   ```bash
   podman run --rm localhost/edhersan-os:local bootc container lint
   ```
3. **Imágenes de disco locales (cuando se soliciten):**
   - Usar `quay.io/centos-bootc/bootc-image-builder:latest` con `--local` apuntando a `localhost/edhersan-os:local`.
   - Montar `/var/lib/containers/storage:/var/lib/containers/storage` y `./output:/output`.
   - Mantener `output/` en `.gitignore`.
4. **Espacio en disco (60 GiB):**
   - Para liberar espacio entre builds, ejecutar `podman image prune -f` sin borrar la caché de la imagen base `ghcr.io/ublue-os/aurora-dx-nvidia-open:stable`.

## Notas técnicas
- Los archivos dentro de `build_files/` y `system_files/` (`.sh`, `.just`, `.js`, `.qml`, `.json`, `.script`, etc.) deben mantener terminaciones de línea **LF**.
- No modificar ni eliminar los activos originales dentro de `identidad_visual/`.
