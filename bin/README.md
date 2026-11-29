# Scripts del proyecto

Ejecutables Bash para Linux. Funcionan desde cualquier directorio: localizan la raíz del proyecto y Flutter automáticamente. Se necesitan `flock` y `setsid` de util-linux; los comandos Flutter se serializan porque comparten archivos Android generados. No ejecutar comandos Flutter manuales en paralelo con estos scripts. El emulador inicia en su propia sesión y permanece abierto al terminar el script.

| Comando | Acción |
| --- | --- |
| `bin/setup.sh` | dependencias + generación Drift |
| `bin/generate.sh` | regenerar Drift después de cambiar el esquema |
| `bin/check.sh` | verificar formato sin modificar archivos, analizar y ejecutar pruebas locales |
| `bin/check-android.sh` | pruebas Kotlin de recordatorios y sesiones del reloj |
| `bin/build.sh` / `bin/build.sh release` | APK release ARM64 para Galaxy S24 Ultra → `dist/ritmo-phone-release.apk` |
| `bin/build.sh debug` | APK debug universal para emulador/teléfono → `dist/ritmo-phone-debug.apk` |
| `bin/build-watch.sh` / `bin/build-watch.sh release` | APK release del companion Wear OS → `dist/ritmo-watch-release.apk` |
| `bin/build-watch.sh debug` | APK debug del companion → `dist/ritmo-watch-debug.apk` |
| `bin/icons.sh` | regenerar iconos launcher desde el SVG propio (Python + cairosvg) |
| `bin/run.sh [ID]` | compilar, instalar y ejecutar con hot reload |
| `bin/integration-test.sh [ID]` | perfil, flujos de datos, reutilización/borrado, detalle/play y reordenamiento de rutinas, grupos y formularios con teclado Android real |
| `bin/doctor.sh` | diagnóstico, dispositivos y AVD disponibles |
| `bin/emulator-setup.sh` | instalar emulador/imagen y crear AVD, conservando uno existente |
| `bin/emulator.sh` | iniciar AVD en ventana y esperar el arranque |
| `bin/emulator.sh --headless` | iniciar sin ventana para pruebas automatizadas |
| `bin/emulator-stop.sh [ID]` | cerrar emulador sin borrar datos |
| `bin/gps-demo.sh [ID_EMULADOR]` | ruta GPS simulada para comprobar la medición; sólo emuladores |
| `bin/prototype.sh [PUERTO]` | vista previa HTML interactiva de celular y reloj en `http://127.0.0.1:4173/` |

Todos aceptan `--help`. Un fallo detiene el script y devuelve exit code no cero. No se limpian SQLite ni datos del AVD automáticamente.

## APK para instalar

Ambos scripts de build usan **release por defecto** y reúnen los APK en `dist/`:

```sh
bin/build.sh
bin/build-watch.sh
```

```text
dist/
  ritmo-phone-release.apk
  ritmo-watch-release.apk
```

La carpeta se crea automáticamente y queda excluida de Git. Cada compilación exitosa copia y reemplaza únicamente el APK del dispositivo/modo elegido. Flutter y Gradle conservan sus salidas de trabajo en `build/`. Ambos release usan la clave local de desarrollo ya configurada para poder actualizar las instalaciones personales y conectar Data Layer.

Para depuración puedes indicar `debug` explícitamente; esos archivos tienen nombres distintos. `bin/run.sh` continúa usando debug para hot reload.

## Desarrollo en emulador

```sh
bin/setup.sh
bin/emulator-setup.sh       # sólo la primera vez; descarga la imagen Android
bin/emulator.sh
bin/run.sh emulator-5554
```

`bin/run.sh` mantiene la terminal abierta: `r` hace hot reload, `R` hot restart y `q` cierra la ejecución. Termina ese comando antes de ejecutar build/check/integration-test, pues conserva el lock del proyecto.

```sh
bin/integration-test.sh emulator-5554
bin/check.sh
bin/build.sh release
bin/emulator-stop.sh
```

El script de integración fija `--no-uninstall`: Flutter no desinstala la app ni su SQLite al terminar. Las pruebas usan bases temporales separadas y sustituyen el planificador de avisos para conservar su configuración personal; después ejecuta `bin/run.sh` para volver al entrypoint normal.

Sin ID, run/integration-test seleccionan el único dispositivo Android conectado. Si hay varios, piden un ID explícito, sin elegir arbitrariamente entre teléfono y emulador.

El AVD predeterminado es `fitness_local_api36`, Android API 36 con Google APIs y arquitectura compatible con el host. El nombre del AVD es distinto del ID ADB `emulator-5554`. El puerto debe ser par, entre 5554 y 5682. Conserva datos entre arranques; no usa `-wipe-data`. El log se guarda en `.local/emulator.log` y el lock en `.local/flutter.lock`, ambos excluidos de versionado.

## Rutas y opciones

Normalmente no hace falta exportar variables: se usa PATH o `android/local.properties`, con fallback a `/opt/flutter` y `$HOME/Android/Sdk` en esta máquina. Para otra instalación:

```sh
export FITNESS_FLUTTER=/ruta/flutter/bin/flutter
export FITNESS_ANDROID_SDK=/ruta/Android/Sdk
export FITNESS_JAVA_HOME=/ruta/jdk-17
```

Para un AVD/puerto distinto, usa las mismas variables al crearlo, arrancarlo y detenerlo:

```sh
FITNESS_AVD=fitness_otro bin/emulator-setup.sh
FITNESS_AVD=fitness_otro FITNESS_EMULATOR_PORT=5556 bin/emulator.sh
bin/run.sh emulator-5556
bin/emulator-stop.sh emulator-5556
```

`FITNESS_SYSTEM_IMAGE` permite una imagen distinta compatible con la máquina, por ejemplo `system-images;android-35;google_apis;x86_64`. La creación usa el perfil genérico `medium_phone`. La instalación descarga paquetes del SDK; no acepta licencias mediante un `yes` automático. Si SDK Manager pide una licencia nueva, hay que revisarla y aceptarla para continuar.

`FITNESS_AVD_DIRECTORY` permite cambiar el directorio de AVD. Los scripts fijan `ANDROID_AVD_HOME` para que avdmanager y emulator usen la misma ubicación, incluido el directorio XDG de esta máquina.

## Alcance de la emulación

El emulador permite comprobar UI, Kotlin, SQLite, reinicio y el flujo offline de la aplicación. No reproduce Samsung One UI ni garantiza el comportamiento de sensores, batería o integración con un Galaxy Watch físico. Estas comprobaciones permanecen en el [recorrido del S24 Ultra](../docs/run-on-galaxy.md). El companion de pulso del reloj ya compila; la prueba física está pendiente, como describe [la guía Watch](../docs/watch-pulse.md).

Referencias: [Android Emulator por CLI](https://developer.android.com/studio/run/emulator-commandline) y [aceleración del emulador](https://developer.android.com/studio/run/emulator-acceleration).

Para la integración GPS, concede ubicación precisa a Ritmo y usa `bin/integration-test.sh emulator-5554 --gps`. En otra terminal inicia `bin/gps-demo.sh emulator-5554`; el movimiento simulado dura 90 s. La prueba usa una base temporal y no agrega carreras a tu base normal. El comando sin `--gps` prueba fuerza, comidas, carrera manual y gráficas sin depender del sensor.
