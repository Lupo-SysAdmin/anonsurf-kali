# Validación · versión estable 6.0.1

[English](FINAL-VALIDATION.md) · [Proyecto](../README.es.md)

**Jan Herrera** · 17 de diciembre de 2026 · Kali Rolling amd64

## Identidad de la compilación

Versión Debian: `6.0.1+parrot2+kali1`, sin sufijo de candidato. Commit de compilación: `6c0f30a8ec1d3e905ab648df379df8dfda1d04c6`. CI 50128699886 superado.

Los paquetes probados proceden de esa ejecución de CI. El código de ejecución y el empaquetado de servicios no cambiaron respecto a la base RC2; sí cambiaron la versión compilada y la documentación. Los informes y capturas posteriores son evidencia complementaria, separada de las fuentes exactas incluidas en la descarga.

## Pruebas nuevas con los paquetes finales

| Comprobación | Resultado |
| --- | --- |
| Compilación Kali limpia, Go tests/vet, lint QML, 5 regresiones Python | Superadas |
| Lintian y clics About/Donate | Superados; incluye rechazo de apertura y reintento |
| Actualizar RC2 a versión final | Superado; reglas de red y configuración permanecieron iguales |
| Versión CLI y paquetes | `6.0.1+parrot2+kali1`, sin `rc` |
| Ventana instalada en Xfce/X11 | Tamaño correcto de 840×437 |
| UFW desactivado y activado | Inicio, reinicio, parada, HTTPS por Tor sin proxy, DNS e IPv6 superados |
| Restauración | Reglas/políticas, DNS, IPv6, Tor y UFW coincidieron con el estado previo |
| Inicialización interrumpida | Recuperación superada |
| Purga e instalación limpia | Superadas; recuperación habilitada, enrutamiento al arrancar desactivado, red intacta |
| Reinicio normal con Tor activo | Nuevo arranque, recuperación activa, red restaurada, enrutamiento inactivo |
| Reset QMP brusco con Tor activo | Mismas comprobaciones superadas con respaldos sincronizados previamente |
| Descarga desde GitHub | Archivo descargado, manifiesto externo y hashes internos verificados |

Una conexión Tor necesitó reintento durante la creación de circuitos; el registro conserva ese timeout. La herramienta de reinicio permite reintentos limitados de su comprobación HTTPS. No se afirma conectividad instantánea ni anonimato de todas las aplicaciones. El reset probado no simula pérdida de almacenamiento durante escrituras incompletas.

## Alcance de escritorio y capturas

La matriz completa GNOME/Wayland, KDE/Wayland y Xfce/X11 corresponde al informe anterior. Se conserva como evidencia histórica del mismo código de integración; no se atribuye como una nueva campaña completa sobre los binarios finales. La versión final repitió el tamaño de ventana instalado en Xfce y los controles QML en CI.

Las capturas de documentación proceden del mismo código QML con versión final. El panel y la sesión activa se renderizaron en la VM mediante una compilación de captura; Acerca de se renderizó en la prueba QML sin pantalla. La instrumentación de captura no forma parte de los paquetes de producción. Las capturas ilustran el programa; los resultados de red corresponden a las pruebas separadas de los paquetes instalados.

![Interfaz de AnonSurf](images/dashboard.png)

<p align="center"><img src="images/about.png" width="460" alt="Acerca de — versión final"></p>

## Integridad

```text
f7440509fd6321214ee49120c5d25b28551fa0eb5dae05336550470671888184  anonsurf-gui_6.0.1+parrot2+kali1_amd64.deb
051e55758bbe7c57f24e27648c328eb8420af802f9cc91260852c991bf8b4ae5  anonsurf-cli_6.0.1+parrot2+kali1_amd64.deb
1b11e6ff0d5f16e29e0b6af3e55cf789c5e4fc3b2dd5700d5bbbacf30831a747  anonsurf_6.0.1+parrot2+kali1_amd64.deb
```

La descarga principal contiene los tres `.deb`, instrucciones bilingües y su manifiesto. La release también ofrece las fuentes exactas y el manifiesto de descargas. GitHub añade sus dos archivos de fuentes automáticamente. La evidencia técnica completa se conserva por separado; no es necesaria para instalar.

La VM usó una capa desechable, sin modificar el disco original. Las pruebas de enrutamiento se limitaron al invitado. Se conservan créditos originales y avisos de dependencias. [Corrección de licencia de ParrotSec](LICENSE-PROVENANCE.md).
