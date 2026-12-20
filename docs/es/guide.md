# Uso de AnonSurf para Kali

[English](../en/guide.md) · [Español](guide.md) · [Proyecto](../../README.es.md)

![Panel de AnonSurf](../images/dashboard.png)

## Primer inicio

Abre **AnonSurf para Kali** desde el menú o ejecuta `anonsurf-gui` sin sudo. La interfaz no usa privilegios de administrador. Las operaciones del servicio necesitan un agente de autenticación Polkit; GNOME lo incluye en la sesión.

1. Deja **Use SafeKill** desmarcado salvo que quieras expresamente limpiar aplicaciones.
2. Lee el aviso del firewall. Detén VMs/contenedores que necesiten red antes de activar el enrutamiento en el anfitrión, o utiliza un invitado aislado.
3. Pulsa **Start AnonSurf** y autentícate en el diálogo del sistema. Reconecta las aplicaciones con conexiones directas ya abiertas.
4. Espera a que Tor conecte y pulsa **Verify IP**. Comprueba esa solicitud, no todas las aplicaciones.
5. Pulsa **Stop AnonSurf** para restaurar la configuración. Cerrar la ventana no detiene el enrutamiento.

## Controles

| Control | Efecto |
| --- | --- |
| Start / Stop | Aplica el enrutamiento Tor / restaura el estado de red guardado. |
| Verify IP | Comprueba la dirección pública y el uso de Tor de una solicitud. |
| New Identity | Solicita circuitos nuevos para futuras conexiones; no garantiza otra IP de salida. |
| Tor Monitor | Abre Nyx en `/usr/bin/x-terminal-emulator`; puede pedir sudo en esa terminal. |
| System startup | Arranque automático opcional. No cubre tráfico anterior a su activación. |
| Use SafeKill | Cierra aplicaciones de su lista y usa BleachBit para borrar datos configurados. |
| Donate | Abre el PayPal público de Jan Herrera en el navegador. La app no realiza pagos. |

La interfaz está actualmente en inglés. Las guías y la descripción del acceso directo están disponibles en inglés y español.

## GNOME, Wayland y la bandeja

Qt elige el backend gráfico de la sesión; el paquete no cambia tu escritorio ni gestor de inicio. GNOME puede no ofrecer bandeja sin una extensión. La aplicación debe poder usarse como ventana normal; no necesitas una extensión para sus controles. La campaña RC2 incluye Xfce/X11, GNOME/Wayland y KDE/Wayland; consulta el [alcance exacto de validación](../FINAL-VALIDATION.es.md). Sin bandeja, cerrar la ventana termina la interfaz; con bandeja, la oculta. Ninguna de esas acciones detiene el enrutamiento.

## UFW y otros gestores del firewall

Conserva tu configuración habitual antes de iniciar. AnonSurf guarda `iptables` IPv4, sustituye las reglas de filtrado/NAT durante la sesión y las restaura al detenerse. Esta versión no combina tus reglas personalizadas de UFW con la política Tor. No recargues UFW, las redes de Docker ni otro gestor del firewall durante ese período: sus cambios pueden romper el enrutamiento y no se incorporan al estado guardado.

Para revisar el estado local:

```bash
anonsurf status --json
sudo ufw status verbose
```

Que UFW indique «activo» no demuestra que sus reglas IPv4 originales se estén aplicando durante AnonSurf.

## Desinstalación

Detén el enrutamiento y elimina únicamente los paquetes de este proyecto:

```bash
anonsurf stop
sudo apt purge anonsurf-gui anonsurf-cli anonsurf
```

Estas instrucciones no incluyen un autoremove general. Otras herramientas pueden utilizar las dependencias compartidas. Conserva un respaldo/snapshot verificado antes de experimentar con la red. Para revisar fallos, usa `journalctl -u anonsurfd.service -b`; comprueba los registros antes de compartirlos porque pueden incluir detalles de red.

## Enlaces de Acerca de y acceso desde el navegador

**Project** y **See license notes** abren el repositorio y la información de licencia. Inicia sesión en GitHub para enviar una incidencia. **Donate** abre PayPal.

La app usa el navegador predeterminado del escritorio. Si el escritorio rechaza
la solicitud de apertura, ahora muestra una dirección seleccionable para copiar.
Aceptar la solicitud no confirma que la página cargó ni que haya una sesión iniciada.

![About / Acerca de](../images/about.png)

Diálogo Acerca de renderizado desde el QML de la versión final 6.0.1 en una prueba sin pantalla; esta imagen no demuestra acceso al navegador ni a la red.

## Recuperación en el próximo arranque

El paquete habilita `anonsurf-recovery.service` mediante una regla preset para restaurar el estado de red guardado tras una sesión interrumpida. Es independiente del control opcional **System startup**: el enrutamiento Tor al arrancar permanece desactivado salvo que lo habilites. Las reglas administrativas anteriores y las máscaras explícitas tienen prioridad. No enmascares el servicio de recuperación si necesitas restauración automática.
