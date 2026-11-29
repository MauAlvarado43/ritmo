# Ritmo · Entrenamiento y pulso en Galaxy Watch 6

Companion Kotlin + Jetpack Compose for Wear OS, Health Services, Room y Data Layer. El APK está preparado para instalar y probar después: el usuario pidió no conectar/probar el reloj físico durante esta sesión. No afirmar precisión, conectividad o compatibilidad de sensores hasta verificar en su Watch 6.

## Compilar e instalar

```sh
bin/build.sh
bin/build-watch.sh
```

Los scripts generan release por defecto. Dos APK distintos con **el mismo application ID y clave local de desarrollo** para que Data Layer los vincule:

- Teléfono: `dist/ritmo-phone-release.apk`.
- Reloj: `dist/ritmo-watch-release.apk`.

En el reloj activa opciones de desarrollador y depuración inalámbrica; la conexión por ADB utiliza el IP/puerto que muestra el dispositivo. Si pide emparejar, usa `adb pair <IP:PUERTO_DE_EMPAREJAMIENTO>` y luego `adb connect <IP:PUERTO_DE_DEPURACION>`. Nunca asumir que ambos puertos coinciden. Comprueba IDs con `adb devices -l`; teléfono y Watch deben permanecer emparejados mediante Galaxy Wearable para Data Layer.

```sh
adb -s <ID_TELEFONO> install -r dist/ritmo-phone-release.apk
adb -s <ID_RELOJ> install -r dist/ritmo-watch-release.apk
```

## Medir

1. Crea una rutina en el teléfono y abre Ritmo para enviar el catálogo. En Watch elige Entrenar y la rutina, o Correr. Autoriza sensores/actividad y, para ubicación, el permiso GPS opcional. Health Services valida capacidades reales.
2. El reloj inicia el cronómetro y guarda las series localmente. Pausa/Finalizar controlan la sesión y la medición. No necesitas crear otra sesión en el teléfono.
3. Para continuar una sesión existente en otro dispositivo, usa su botón de transferencia y espera la confirmación. Conserva los mismos UUID, series, tiempo y distancia. Si una sesión del teléfono está reflejada en Watch y ya hay permiso de sensores, su app visible puede medir pulso sin crear otro entrenamiento.
4. El detalle del teléfono presenta medias por minuto, media/máximo y asociaciones por ejercicio cuando existen intervalos de selección registrados. Las muestras simuladas se excluyen; datos faltantes permanecen vacíos.
5. Si Samsung Health registra otro ejercicio, Ritmo informa el conflicto y no lo sustituye. El sensor no bloquea guardar series ni tiempo. El GPS/distancia del reloj requiere capacidades y permisos; no inventa recorrido.
6. La importación se recupera al abrir/mantener activa Ritmo en el teléfono. Room conserva pendientes aunque el teléfono no esté cerca. No hay sincronización manual obligatoria.

Permisos BODY_SENSORS hasta API 35 y READ_HEART_RATE desde API 36; sensores se inician desde la app visible. [Restricciones de los servicios de salud Android](https://developer.android.com/develop/background-work/services/fgs/service-types#health).

## Contrato de pulso y recuperación

Muestra JSON versionada: `version`, `id` UUID, `deviceId` UUID persistente, `bpmMilli`, `measuredAtMs` UTC y `simulated`. SHA-256 de sus bytes UTF-8 exactos. Room almacena la muestra **antes** de publicar `/fitness/v1/pulse/<id>` en Data Layer. Aproximadamente una muestra guardada cada cinco segundos; Health Services puede entregar actualizaciones a otra frecuencia.

El teléfono valida esquema/rangos/hash y guarda el lote en una transacción SQLite. UUID/hash idénticos son duplicados inocuos; mismo UUID con otro hash produce conflicto y no se confirma. Después del commit publica `/fitness/v1/pulse-ack/<id>` con el hash. Watch verifica el ACK, lo guarda en Room y limpia los DataItems de operación/ACK; la muestra histórica queda en Room. Abrir/sincronizar relee ACK persistidos y reenvía pendientes para recuperar callbacks o transferencias interrumpidas. La falta de conexión no descarta muestras.

Los datos pendientes del reloj requieren sincronizar antes de borrar su instalación. Las muestras de pulso usan este protocolo; sesiones, series, registros diarios y transferencias usan [watch-training.md](watch-training.md).

Referencias: [ExerciseClient y permisos/capacidades](https://developer.android.com/health-and-fitness/health-services/active-data), [Room](https://developer.android.com/jetpack/androidx/releases/room) y [Wear OS Data Layer](https://developer.android.com/training/wearables/data/overview).

Entrenamiento offline, contratos y límites: [flujo del reloj](watch-training.md). La medición empieza con la sesión del reloj y termina al pausarla, finalizarla o descartarla.
