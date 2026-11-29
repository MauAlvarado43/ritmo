# Validación de Ritmo

```sh
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release --target-platform android-arm64
```

## Pruebas automatizadas

| Archivo | Qué verifica |
| --- | --- |
| `test/weight_test.dart` | conversión kg/gramos exacta, coma decimal y límites, rechazo de NaN/infinito/negativos |
| `test/activity_test.dart` | lb y defaults por grupo/ejercicio, cronómetro, descarte, filtros GPS, checkpoints, menús/comidas, agregados/gráficas, pulso idempotente con integridad, exclusión de muestras simuladas/fuera de período y migración v2 → v5 |
| `test/daily_widget_test.dart` | comidas desde formularios, actualización de gráficas, calendario por fecha y sugerencia real de reps/lb en UI |
| `test/health_test.dart` | migración 3 → 5, identidad, staging/recuperación, origen, idempotencia, actualizaciones/conflictos, permisos parciales, páginas repetidas, fechas de muestras y cálculos |
| `test/health_widget_test.dart` | entrada desde Progreso, importación, gráfica de peso y reimportación sin duplicados |
| `test/workout_repository_test.dart` | flujo de sesión, volúmenes sin duplicación por joins, UUID reintentado, colisiones, validación, rollback con fallo de diario, una sesión activa, eliminación, reloj del sistema atrasado, FK/CHECK y reapertura de archivo SQLite real |
| `test/migration_test.dart` | fixture SQL v1 → v5, preservación de IDs/fechas/estado/unidades/identidad, snapshots de sesiones previas, integridad, equivalencia estructural con creación nueva y rechazo de versiones futuras sin reset |
| `test/personal_data_test.dart` | persistencia de perfil/medidas/sueño en archivo, correcciones por fecha, validación, orígenes separados, intervalos solapados, múltiples grupos y migración 4 → 5 |
| `test/personal_widget_test.dart` | perfil y preferencias reales, pesaje/cintura en una fecha anterior con gráfica, sueño manual y selección de varios grupos |
| `test/widget_test.dart` | recorrido UI completo y detalle del historial, reanudación de captura existente, pantalla de 320 × 640 con texto al 200% |
| `integration_test/workout_flow_test.dart` | perfil, medidas por fecha, sueño, sesión con múltiples grupos y reapertura SQLite; entrenamiento/historial sobre Android y SQLite en archivo con cierre/reapertura; carrera manual, comida y gráficas; con `--gps`, play/pausa y persistencia usando posiciones nativas del emulador; disponibilidad Health Connect y control de permisos nativo |

Las pruebas de repositorio usan SQLite nativo real, no mocks del repositorio. El test que fuerza un trigger fallido prueba que no se guarda una serie si falla su operación pendiente. Las pruebas de widget sustituyen sólo la ubicación de la base por SQLite en memoria; mantienen Riverpod, GoRouter, formularios y el repositorio reales.

El estado de ejecución y los límites de la entrega se registran en [verification.md](verification.md). Para hardware, ver [Galaxy S24 Ultra](run-on-galaxy.md) y [Watch 6](watch-pulse.md). No se ha probado la medición física de Watch en esta sesión por petición del usuario. La sincronización de entrenamientos y sus conflictos/ACK tienen pruebas locales. AIContextExporter y respaldo completo siguen en incrementos propios. Health Connect ya tiene pruebas de importación local; Samsung/Health Connect con datos reales permanece para el teléfono.

## Evolucionar el esquema

1. Modificar tablas Drift, incrementar `schemaVersion` y agregar una ruta explícita en `MigrationStrategy`.
2. Conservar un fixture de cada versión anterior y datos que ejerciten FK, sesiones activas/completadas y unidades.
3. Probar cada ruta hasta la versión nueva sin pérdida de datos, y comparar con una base creada desde cero.
4. Regenerar `app_database.g.dart`; revisar y versionar ese archivo y el lockfile.
5. No borrar SQLite ni recrear tablas como sustituto de una migración. Rechazar versiones futuras/antiguas no soportadas, sin reset silencioso.

| Nuevas pruebas | Alcance |
| --- | --- |
| `test/effortless_data_test.dart` | snapshots e identidad de rutinas; historial sin series previstas; kcal y macros enteros por porción; reutilización de menús; horas antiguas desconocidas; agua editable; intervalos de pulso y recepción tardía; Sueño sin pedir permisos; migración 5 → 7 |
| `test/effortless_widget_test.dart` y `test/effortless_flow.dart` | creación de rutina, segundo ejercicio primero, contador rápido, banco de alimentos, porciones, menú reutilizado y hora editable; mismo recorrido compartido con la integración Android |

## Regresión del teclado (0.5.1)

`test/form_keyboard_test.dart` abre formularios de ejercicio, comida y rutina en una pantalla de 390 × 844 puntos. Simula teclados de 300/360 puntos y verifica espacio útil, campo enfocado visible, botones encima del teclado y recuperación de altura al cerrarlo. Estas pruebas fallaban con el formulario anterior: el área de edición se reducía a 28–84 puntos.

`integration_test/form_keyboard_test.dart` repite la escritura en Android con el teclado del sistema, incluyendo descripción multilínea y nombre de ejercicio dentro de una rutina. Exige insets distintos de cero para no pasar sin haber abierto realmente el teclado:

```sh
flutter test integration_test/form_keyboard_test.dart -d emulator-5554 --no-uninstall
```

## Reutilización, borrado y avisos (0.6.0)

`test/reuse_delete_data_test.dart` comprueba sesiones independientes, conflictos activos, sustitución exclusivamente de sesiones sin series, bajas idempotentes, diario íntegro, filtros de estadísticas/últimas cargas, lecturas tardías del Watch y cancelación del GPS. La fixture SQLite 6 prueba conservación y reapertura tras migrar a 7.

`test/reuse_delete_widget_test.dart` y `integration_test/reuse_delete_test.dart` comparten el recorrido Nuevo entrenamiento → rutina → serie → finalizar → reutilizar → eliminar activo/finalizado/carrera, incluidos cancelación y exclusión del agua de Salud. Usan bases separadas y un planificador de avisos sustituido en pruebas de datos; no cancelan los avisos personales del sistema.

`test/reminders_test.dart` y `test/reminders_widget_test.dart` cubren horas válidas, activación, permiso rechazado, ausencia de solicitud automática, guardado, reintentos y el aviso de prueba. `bin/check-android.sh` ejecuta seis casos Kotlin de hora local, cambio de año, DST, zona y reprogramación. La aceptación nativa interactiva se describe en [local-reminders.md](local-reminders.md).

Para el recorrido de reutilización/borrado en un emulador:

```sh
flutter test integration_test/reuse_delete_test.dart -d emulator-5554 --no-uninstall
```

La suite Android incluye `personal_flow_test.dart`, `workout_flow_test.dart`, `reuse_delete_test.dart` y `form_keyboard_test.dart`. `test_support.dart` espera a que el teclado nativo deje una geometría estable y un botón que pueda recibir el toque antes de guardar medidas/sueño. Cada suite se instala con `--no-uninstall`.

## Entrenamiento del reloj (0.7)

`bin/check-android.sh` incluye las transiciones del cronómetro y series de Wear. `bin/test-watch.sh emulator-5556` requiere un emulador Wear explícito: comprueba Room y prepara una rutina de ejemplo ahí. No se ejecuta contra un reloj personal. `test/wear_contract_test.dart` importa una sesión Kotlin real del emulador en SQLite de prueba; `test/wear_coordinator_test.dart` comprueba reconexión y pérdida de confirmación sin botones manuales. Las pruebas UI del teléfono usan un `FakeWatchBridge` para evitar envíos de sus fixtures a un reloj emparejado.

## Diseño aprobado 0.8.0

`approved_training_data_test.dart` cubre estados guiados, guardar dos veces, score limitado, diarios idempotentes, transferencias de control de entrenamiento/carrera y migración SQLite 8 → 9. `sleep_phases_test.dart` comprueba fases, duplicados, conflictos, huecos, intervalos y exclusión de tiempo despierto. Los recorridos de UI e integración se actualizaron al selector/serie/descanso, regreso a Inicio, edición de rutinas y Comidas/Menús/Agua.
