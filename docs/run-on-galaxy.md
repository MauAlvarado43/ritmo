# Ejecutar en Galaxy S24 Ultra

Los [scripts de `bin/`](../bin/README.md) ofrecen atajos para preparar, compilar, probar y ejecutar. Puedes usar `bin/run.sh <ID_DEL_TELEFONO>` con el S24 Ultra o crear un emulador Android mediante `bin/emulator-setup.sh` y `bin/emulator.sh`.

## Herramientas

Proyecto creado y verificado con Flutter **3.47.5**, Dart **3.13.4**, JDK **17**, Android SDK plataforma **36**, Build Tools **36.0.0** y NDK **28.2.13676358**. Usar el `pubspec.lock` incluido para reproducir las dependencias. Android mínimo API 28; la app funciona con la versión Android compatible instalada en el S24 Ultra.

En esta máquina Flutter está en `/opt/flutter` y el SDK en `/home/mau/Android/Sdk`. Para usar los comandos de la documentación en zsh:

```sh
export PATH="/opt/flutter/bin:/home/mau/Android/Sdk/platform-tools:$PATH"
flutter doctor -v
```

En otra máquina instala Flutter y Android SDK, configura JDK 17 y acepta las licencias SDK correspondientes si `flutter doctor` lo pide. `android/local.properties` es local, no debe compartirse. Si falta un componente, instalarlo desde Android Studio/SDK Manager. Descarga de dependencias y herramientas durante compilación requiere conexión; registrar entrenamientos en el APK no la requiere.

## Conectar

1. En el S24 Ultra abre Ajustes → Acerca del teléfono → Información de software. Pulsa «Número de compilación» siete veces y habilita las opciones de desarrollador.
2. Activa «Depuración USB» en Opciones de desarrollador, conecta por USB y acepta la clave de depuración de esta computadora.
3. Comprueba la conexión; si figura `unauthorized`, autoriza desde el teléfono. Usa el ID real mostrado, no el nombre del modelo.

```sh
adb devices -l
flutter devices
```

## Ejecutar desde código

Desde la raíz del proyecto:

```sh
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter run -d <ID_DEL_TELEFONO>
```

No hace falta regenerar Drift si no se cambia el esquema: `app_database.g.dart` está incluido. El modo debug tiene el permiso de Internet que Flutter usa para depuración; la aplicación no implementa peticiones de red.

## Instalar APK personal

Compilación local release optimizada para el procesador ARM64 del teléfono:

```sh
bin/build.sh
adb -s <ID_DEL_TELEFONO> install -r dist/ritmo-phone-release.apk
```

APK universal de depuración, cuando necesites debug:

```sh
bin/build.sh debug
adb -s <ID_DEL_TELEFONO> install -r dist/ritmo-phone-debug.apk
```

Application ID: `dev.localfirst.fitness_local_first`. La plantilla firma también la compilación release con la clave de desarrollo local; es adecuada para esta entrega personal, no para publicar en Play Store. Mantén la misma clave para actualizar con `install -r` conservando SQLite. Una firma distinta produce error de instalación: no desinstales para corregirlo si necesitas conservar datos. El manifest release no pide acceso a Internet. SQLite se guarda en `noBackupFilesDir` mediante un canal Kotlin y las reglas Android excluyen backup/transferencia automática.

## Recorrido de aceptación en el teléfono

1. Abre Inicio → Entrenar → Ver biblioteca. Crea una rutina Torso con Press y Remo; indica grupos, series, repeticiones y peso en lb. Edita un ejercicio y confirma que su equivalencia kg es inline. Mantén pulsado su asa para cambiar el orden, o tócala y elige Subir/Bajar. Guarda y vuelve a abrir: orden, cargas, series y repeticiones deben conservarse. Verifica los separadores y el grupo Antebrazo.
2. Toca la tarjeta para consultar el detalle sin empezar. Usa el botón de play para entrenar con la rutina. Elige Remo antes que Press. Ajusta lo necesario y guarda una serie; vuelve al selector cuando quieras. Los objetivos no aparecen como realizados. Los ejercicios completos se agrupan abajo.
3. Pausa/reanuda, cierra/reabre y comprueba que la sesión persiste. Finaliza mediante el botón coral y confirma: vuelve a Inicio. Si no registraste series, ofrece cerrar sin guardar y conserva la rutina. Toca tiempo de actividad para ver el detalle y pulso real disponible.
4. En Progreso consulta gráficas por tipo y Calendario. En Inicio → Comida usa Comidas/Menús/Agua; crea un alimento y un menú, reutilízalo y cambia la hora de una comida. Editar un menú no altera lo registrado antes.
5. Registra Peso y cintura con fecha y hora. El perfil solo conserva altura/objetivos. Autoriza Sueño en Health Connect y abre/reanuda para importar novedades; consulta REM/profundo/ligero/despierto cuando la fuente los comparta.
6. Abre ambas apps vinculadas, recibe la rutina en Watch y registra offline. Al reconectar se importa automáticamente. Prueba transferir una sesión usando el botón de continuar en el otro dispositivo; espera la confirmación. Eliminar registros pide confirmación y no elimina sus plantillas.


## Prueba de integración Android

```sh
flutter test integration_test/workout_flow_test.dart -d <ID_DEL_TELEFONO> --no-uninstall
```

Usa un archivo SQLite temporal separado; no sobrescribe `fitness.sqlite`. Recorre la UI, cierra/reabre la conexión y reconstruye los providers para reanudar y finalizar. Esto comprueba persistencia real en Android; la detención por el sistema y el reinicio físico se comprueban con el recorrido manual. No requiere Health Connect, permisos de sensores ni reloj.

## Diseño actual

[Interfaz aprobada e implementación](approved-interface.md) · [Contratos offline](watch-training.md) · [Resultados de pruebas](verification.md).
