<p align="center"><img src="icons/anonsurf.png" width="88" alt="AnonSurf — ParrotSec"></p>
<h1 align="center">AnonSurf para Kali</h1>
<p align="center"><strong>Privacidad en tu escritorio. Paquetes nativos para Kali Linux.</strong></p>
<p align="center">Edición comunitaria de <a href="https://github.com/Lupo-SysAdmin"><strong>Jan Herrera</strong></a> · <a href="https://gitlab.com/parrotsec/packages/anonsurf">Basada en AnonSurf de ParrotSec</a></p>
<p align="center"><img src="docs/images/release-badges.svg" width="520" alt="6.0.1 · Kali · Stable release"></p>
<p align="center">
<a href="https://github.com/Lupo-SysAdmin/anonsurf-kali/releases/download/v6.0.1-kali.1/anonsurf-kali-6.0.1-amd64.tar.gz"><img src="docs/images/download-kali.es.svg" width="300" alt="Descargar para Kali"></a>
<a href="https://paypal.me/ascaniojan"><img src="docs/images/support-paypal.es.svg" width="300" alt="Apoyo voluntario con PayPal"></a>
</p>
<p align="center"><a href="README.md"><img src="docs/images/language-english.svg" width="132" height="34" alt="English"></a></p>
<p align="center"><a href="docs/es/guide.md">Guía de uso</a> · <a href="docs/es/development.md">Desarrollo</a> · <a href="docs/FINAL-VALIDATION.es.md">Validación</a></p>

> **Versión estable 6.0.1** · Edición comunitaria independiente · [GPL-3.0-o-posterior y avisos de terceros](docs/LICENSE-PROVENANCE.md)

<p align="center"><img src="docs/images/dashboard.png" width="840" alt="AnonSurf para Kali — interfaz real"></p>

## Diseñado para tu escritorio

| Componente | Aportes de esta edición |
| --- | --- |
| Escritorio | Usa la terminal alternativa de Debian; no exige instalar Konsole ni Plasma. |
| Firewall | Explica en la ventana la sustitución de reglas UFW y las limitaciones de VMs y contenedores. |
| Paquetes | `anonsurf`, `anonsurf-cli` y `anonsurf-gui` nativos, compilados con bibliotecas de Kali. |
| Mantenimiento | Procedencia del código, pruebas de regresión, CI en Kali limpio y archivos del código correspondiente. |
| Documentación | Guías en inglés y español, capturas reales y alcance explícito de las pruebas. |

## Instalar y abrir

Descarga **un solo archivo para Kali amd64** con el botón superior. Contiene los tres paquetes nativos `.deb`, sus sumas y las instrucciones. APT resuelve dependencias desde tus repositorios habituales de Kali.

```bash
tar -xzf anonsurf-kali-6.0.1-amd64.tar.gz
cd anonsurf-kali-6.0.1-amd64
sha256sum -c SHA256SUMS
sudo apt install ./*.deb
anonsurf-gui
```

Para compilar, consulta la [guía de desarrollo](docs/es/development.md). La interfaz se ejecuta como usuario normal; systemd/Polkit gestiona las acciones autorizadas del servicio. Instalar el paquete no activa el enrutamiento al arrancar.

## Qué tráfico cubre

AnonSurf redirige tráfico TCP compatible y DNS del anfitrión por Tor. Desactiva IPv6 mientras funciona. Las redes privadas y loopback son excepciones; Tor no transporta UDP arbitrario. Puede ser necesario reconectar aplicaciones. HTTPS sigue siendo necesario para el cifrado hasta el destino.

**UFW:** AnonSurf sustituye temporalmente las reglas IPv4 de filtrado y NAT y restaura las guardadas al detenerse. No recargues UFW mientras esté activo. Tus reglas personalizadas no permanecen aplicadas simultáneamente.

**Máquinas virtuales y contenedores:** el firewall original bloquea el reenvío. No lo actives en un anfitrión con VMs o contenedores que necesiten red. Haz las pruebas dentro de un invitado aislado. AnonSurf no cifra discos virtuales ni garantiza el anonimato del tráfico de los invitados.

**SafeKill:** cierre opcional de aplicaciones y limpieza con BleachBit. Puede borrar historial y sesiones y perder trabajo sin guardar. Está desmarcado por defecto.

## Sesión activa

![Servicios activos antes de comprobar la IP en la GUI](docs/images/routing-active.png)

La interfaz muestra **UNVERIFIED** hasta que su propia comprobación de IP tenga éxito. La imagen muestra servicios activos; no afirma que todas las aplicaciones estén protegidas.

## Créditos y apoyo

**Jan Herrera — desarrollo de la edición para Kali, integración de escritorio, empaquetado, validación y documentación bilingüe.** [Repositorio de GitHub](https://github.com/Lupo-SysAdmin/anonsurf-kali).

El motor, la interfaz y los recursos originales de AnonSurf mantienen la autoría de **ParrotSec y sus colaboradores**. Tor, Qt, Go, Nyx, BleachBit y los componentes incluidos conservan sus créditos y licencias. Consulta los [créditos](CREDITS.md) y la [procedencia de las licencias](docs/LICENSE-PROVENANCE.md).

Puedes contribuir al desarrollo, las pruebas y el mantenimiento. Los aportes son voluntarios y no desbloquean funciones.

[US$5](https://paypal.me/ascaniojan/5USD) · [US$10](https://paypal.me/ascaniojan/10USD) · [US$50](https://paypal.me/ascaniojan/50USD) · [Otro importe](https://paypal.me/ascaniojan)

<p align="center"><a href="https://paypal.me/ascaniojan"><img src="docs/images/support-paypal.es.svg" width="300" alt="PayPal"></a></p>
