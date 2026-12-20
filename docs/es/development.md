# Desarrollo y distribución

[English](../en/development.md) · [Proyecto](../../README.es.md)

## Compilar

Utiliza Kali Rolling amd64 con Qt >= 6.8, Go >= 1.24 y las dependencias de `debian/control`. La compilación automatizada usa un contenedor Kali limpio. No añadas repositorios APT de Parrot a Kali.

```bash
sudo apt update
sudo apt install build-essential debhelper cmake golang-go bash-completion \
  python3 systemd qt6-base-dev qt6-declarative-dev qml6-module-qtquick-shapes
./tools/build-debs.sh
```

El script compila como el usuario que lo ejecuta, guarda temporales en `/tmp`, ejecuta las comprobaciones originales y pruebas Go, y deja paquetes, fuentes correspondientes, información de compilación y sumas SHA256 en `dist/`. Necesita varios GB de espacio de trabajo. `ANONSURF_BUILD_ROOT` y `ANONSURF_OUTPUT` permiten elegir otros directorios. Instala paquetes de una misma compilación; las dependencias de la ABI privada de Qt pueden cambiar con Kali Rolling.

## Límites de las pruebas

`tests/guest-routing.sh` altera la red **dentro de una VM desechable**. Exige root, detección de VM y `ANONSURF_QA_DISPOSABLE=1`. Comprueba inicio, parada, reinicio, recuperación de una interrupción y restauración de UFW. No lo ejecutes en un anfitrión de trabajo ni en una VM ajena. `tools/qa_guest.py` es un adaptador local para un socket de agente QEMU dedicado, no un gestor general de VMs.

Solo para capturas documentales, configura `cmake -S gui -B build/capture -DANONSURF_QA_CAPTURE=ON`, compila y ejecuta con `ANONSURF_CAPTURE_PATH=/ruta/absoluta.png`. El paquete de distribución no incluye esa función. Las imágenes deben representar el estado real de la app y evitar IPs personales u otros datos privados.

## Mantener la relación con Parrot

Conserva el historial, el commit original y los avisos. Mantén pequeños los cambios de escritorio y empaquetado. Revisa antes de integrar cambios de Parrot; recompila y repite pruebas de VM tras cambios de ciclo de vida, DNS, IPv6, firewall o unidades systemd. Una prueba de IP del anfitrión no demuestra cobertura de VMs/contenedores.

## Distribución

Incluye las fuentes correspondientes, las sumas de verificación, los [avisos de licencia](../LICENSE-PROVENANCE.md) y los créditos en cada versión.

Puedes generar opcionalmente un directorio APT firmado con `tools/prepare-apt-repo.sh PAQUETES DIRECTORIO_NUEVO HUELLA`, `apt-utils`, GnuPG y una clave de firma dedicada existente. El script no publica un servidor ni modifica las fuentes APT de ningún equipo. Antes de anunciar un repositorio APT hay que establecer alojamiento, custodia/rotación de claves y política de actualizaciones.

## Entorno limpio independiente

`ANONSURF_QA_DISPOSABLE=1 tools/build-clean-chroot.sh` crea con mmdebstrap un entorno buildd de Kali verificado por firmas dentro de la VM desechable y compila como UID 1000. Necesita mmdebstrap instalado en esa VM. Monta `/proc` solo dentro de su chroot y lo desmonta al salir. Conserva los resultados en el directorio `/var/tmp/anonsurf-clean.*` indicado.

## Comprobaciones de recuperación tras reinicio

`tests/guest-reboot-state.sh prepare|check` está restringido a la VM desechable y requiere la misma aceptación explícita. Ejecuta `prepare` con el enrutamiento inactivo, inicia AnonSurf, provoca por separado un reinicio normal o un reset QMP controlado y ejecuta `check` cuando vuelva el agente del invitado. Comprueba un identificador de arranque nuevo, enrutamiento inactivo, recuperación activa, DNS, IPv6, configuración Tor/UFW, ausencia de redirecciones Tor y una solicitud HTTPS directa del usuario. El reset sincroniza primero los respaldos persistentes; no simula pérdida de almacenamiento durante escrituras incompletas. Conserva los fallos e identifica los hashes exactos de los paquetes instalados.
