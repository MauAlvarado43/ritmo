# Organización del código

Ritmo mantiene Flutter, Riverpod, GoRouter y Drift/SQLite. El refactor organizó las funciones existentes conservando SQLite 4. La entrega personal posterior añade perfil, medidas y sueño manual con SQLite 5 y migraciones desde las versiones 1/2/3/4. El incremento actual usa SQLite 9 y conserva rutinas, banco de alimentos, horas de comida, agua e intervalos de pulso; añade bajas de carreras y recordatorios locales con puente Kotlin. `ui/delete_record_button.dart` comparte confirmaciones; el selector e inicio de rutinas separan decisiones de UI y transacciones de repositorio.

## Responsabilidades

| Carpeta | Responsabilidad |
| --- | --- |
| `lib/app/` | Rutas y tema; `app.dart` compone la aplicación. |
| `lib/application/` | Estado compartido del día seleccionado. |
| `lib/data/` | Conexión SQLite, provider de su ciclo de vida, tablas y migraciones. |
| `lib/domain/` | Modelos, validación, fechas y unidades; contratos de acceso a GPS y salud. No depende de Flutter, Riverpod ni plugins. |
| `lib/features/<función>/data/` | Consultas, escrituras, transacciones, deduplicación y agregados de esa función. |
| `lib/features/<función>/application/` | Providers, estado y coordinación de operaciones. |
| `lib/features/<función>/presentation/` | Pantallas, flujos de diálogo y transformación de datos para mostrarlos. |
| `lib/features/<función>/presentation/widgets/` | Formularios y componentes de esa función. Las tarjetas reciben datos y callbacks. |
| `lib/platform/` | Implementaciones Android de los contratos y puentes Kotlin. |
| `lib/ui/` | Componentes reutilizables, paleta, marca, navegación visual, gráficos, cronómetro y errores de UI. |

El calendario compone registros de varios módulos y solo necesita presentación. Los tipos específicos del histórico importado, como `HealthDashboard` e `HealthImportSummary`, están en `features/health/domain/`.

## Módulos

| Función | Persistencia | Coordinación |
| --- | --- | --- |
| Entrenamientos | `WorkoutRepository` | Historial, sesión activa, ejercicios y series mediante providers. |
| Carreras | `RunningRepository` | `RunTracker`: permisos, fixes GPS, checkpoints, pausa y recuperación. |
| Alimentación | `NutritionRepository`, `FoodRepository` | Diario, horas, banco de alimentos, macros y snapshots de menús mediante providers. |
| Rutinas | `RoutineRepository` | Plantillas editables, inicio transaccional y copia de objetivos a sesiones. |
| Agua | `WaterRepository` | Registros por fecha/hora y totales reales. |
| Pulso | `PulseRepository` | `ActivityPulse` asocia intervalos del cronómetro; `PulseSync` recibe, valida, guarda y después confirma al Watch. |
| Estadísticas | `StatsRepository` | Período elegido e invalidación al cambiar registros. |
| Salud | `HealthRepository` | `HealthImporter`: permisos, paginación, staging y commit de la importación. |
| Perfil y ajustes | `SettingsRepository` | Perfil y preferencias mediante providers; valores iniciales para entrenamiento y gráficas. |
| Peso y medidas | `BodyRepository` | Registros por fecha y lectura separada de peso importado. |
| Sueño | `SleepRepository` | `SleepSync` revisa novedades al abrir/reanudar; intervalos manuales y copias importadas por origen/fecha. |

El antiguo `ActivityRepository` se dividió en carreras, alimentación y pulso. Cada módulo usa el mismo `databaseProvider`, pero conserva sus operaciones en su propio repositorio. Las consultas de estadísticas y sus streams de invalidación también pertenecen al repositorio.

`GpsSource` y `HealthSource` describen las capacidades requeridas. `PhoneGps` y `AndroidHealthSource` implementan esos contratos en `platform/`. Los providers permiten sustituirlos en pruebas. `WatchBridge` solo transporta mensajes nativos; `PulseSync` coordina la persistencia y el ACK.

## Recorrido de un entrenamiento

1. Inicio, Entrenar o calendario llama a `presentation/start_workout.dart`, que abre `StartWorkoutDialog` con el día seleccionado y un selector de varios grupos musculares.
2. El diálogo entrega los valores a `WorkoutRepository` a través de su provider.
3. El repositorio valida y persiste la sesión, sus revisiones y el diario de operaciones en una transacción SQLite.
4. `WorkoutScreen` observa `workoutProvider`; `ExerciseCard` muestra ejercicios y series y devuelve acciones mediante callbacks.
5. Al finalizar, los streams actualizan historial, calendario y estadísticas.

Los formularios mantienen su validación visual y el estado de guardado. Las reglas de persistencia siguen validándose en el repositorio. `AppFailure` representa errores esperados de cualquier módulo y `ui/async_action.dart` centraliza su presentación.

## Base de datos y componentes

Las declaraciones de tablas están agrupadas en `data/tables/`. `app_database.dart` registra esas tablas y abre el archivo privado; `database_migrations.dart` contiene las transiciones e índices en la misma biblioteca Dart. SQLite 5 conserva las tablas anteriores y añade `personal_preferences`, `body_measurements` y `sleep_entries`. `app_database.g.dart` continúa generado por `bin/generate.sh`.

`ui/design.dart` conserva una pequeña fachada de exports para paleta, marca, tarjetas y `AppFrame`. El tema vive en `app/theme.dart`. `RecordChart` recibe `ChartValue`, sin importar repositorios. El tile reutilizado por historial y calendario vive en el módulo de entrenamientos, sin depender de una pantalla.

En Salud, la pantalla mantiene período, categorías, permisos y acciones. El formulario de importación, el dashboard y los tiles son componentes separados. `HealthRecordDisplay` prepara textos, unidades y detalles del registro importado fuera del árbol de widgets.

## Verificación

`bin/check.sh` ejecuta formato, análisis y pruebas locales. `bin/integration-test.sh emulator-5554 --gps` recorre Android/SQLite con bases temporales y GPS simulado; requiere enviar posiciones con `bin/gps-demo.sh`. `bin/build.sh` genera el APK release ARM64 en `dist/ritmo-phone-release.apk`; `bin/build-watch.sh` deja el release del reloj en `dist/ritmo-watch-release.apk`. [Resultados y límites de hardware](verification.md).

`ui/form_page.dart` ofrece formularios amplios con acciones fijas y cuerpo desplazable. `TrainingGuideRepository` persiste elección/serie/descanso en metadatos locales. `QuickSetRecorder` muestra una sola acción principal y confirma solo series realizadas. `SleepNightSummary` calcula fases/intervalos; `WearControlRepository` administra generaciones y transferencias de control. `WearDailyRepository` aplica comidas, agua y medidas de Room con recibos idempotentes. [Detalles del esquema y flujos actuales](routines-and-daily-records.md).

El módulo `features/reminders` separa el modelo de horarios, SQLite, la coordinación Riverpod y los formularios. `platform/reminders.dart` adapta el canal Kotlin; `ReminderBridge`, `ReminderScheduler` y `ReminderReceiver` separan permiso/intents, programación y recepción Android.

`features/wear` separa contratos (`WearSnapshot`), transacciones (`WearRepository`), reintentos (`WearSync`) y presentación de conflictos. El puente Kotlin solo transporta. Room 2 agrega `training_records` sin borrar las muestras existentes. [Protocolo actual](watch-training.md).
