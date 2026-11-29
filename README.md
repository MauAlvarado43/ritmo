# Ritmo · Fitness Local-First

App personal para Galaxy S24 Ultra, con companion de entrenamiento para Galaxy Watch 6. Flutter, Riverpod, GoRouter, Drift/SQLite y puente Kotlin; Wear OS con Compose, Room y Health Services. Sin backend, cuenta, telemetría ni API comercial de IA.

## Lo que puedes registrar

- **Rutinas:** planes reutilizables con varios grupos, ejercicios, series/repeticiones previstas y carga inicial en lb. Toca la tarjeta para ver el detalle y play para empezar. Reordena con el asa o subiendo/bajando; se conservan los UUID y los valores. Los divisores respetan ese orden, incluso al alternar grupos. Elige cualquier ejercicio y confirma sus series desde un contador con cargas sugeridas. Los objetivos no inflan el historial.
- **Por día:** sesiones con enfoque y ejercicios agrupados por músculo; historial y calendario con fechas anteriores.
- **Varios grupos por sesión:** selecciona Pecho + Espalda + Hombros, u otra combinación, y agrega ejercicios desde cada grupo. Las series se cuentan por el grupo de cada ejercicio.
- **Perfil y ajustes:** nombre, objetivo, altura y metas opcionales de sesiones semanales, kcal y sueño. Enfoque sugerido y período inicial de gráficas guardados en SQLite.
- **Peso y cintura:** registros por fecha, edición, historial y gráficas; kg y cm. El peso importado de Samsung conserva su origen.
- **Sueño:** importación automática al abrir/reanudar, con permisos ya concedidos. Línea temporal y tiempos REM, profundo, ligero y despierto, horas de sueño, despertares y evolución. Las fases ausentes se indican como no disponibles; los registros locales anteriores siguen editables.
- **Fuerza:** repeticiones realizadas y carga en **lb**, último valor real como sugerencia, catálogo de tus ejercicios y corrección de series. Los registros previos en kg se conservan y muestran convertidos.
- **Tiempo:** cronómetro de sesión con play/pausa y persistencia. Descartar una sesión accidental libera el registro activo sin borrar su diario local.
- **Carrera:** registro manual de tiempo/distancia o play/pausa con GPS del teléfono, notificación de grabación, checkpoints y recuperación en pausa tras muerte del proceso. Distancia GPS aproximada; sin mapas cloud.
- **Comidas:** nombre, alimentos/porciones, tipo y kcal por fecha; menús reutilizables/editables. Las comidas planeadas se distinguen de las consumidas y no inflan el total.
- **Progreso:** gráficas interactivas de series, km y kcal por día, carga máxima por ejercicio, series por grupo muscular y promedio diario del pulso registrado; períodos de 7/30/90 días. Datos ausentes de alimentación no se toman como consumo cero y pulso simulado se excluye de las estadísticas.
- **Agua:** vasos rápidos de 250/500 ml, cantidad y hora editables, registro por fecha, historial y gráfica.
- **Recordatorios:** Ajustes → Recordatorios; avisos diarios locales para comida, agua, entrenamiento y pesaje, cada uno con hora y activación independientes. Incluye un aviso de prueba; tocar la notificación abre el registro de hoy.
- **Eliminar registros:** papeleras con confirmación en el detalle de entrenamiento, historial, calendario y registros manuales. Eliminar una sesión o carrera actualiza las estadísticas y conserva las plantillas reutilizables.
- **Alimentos y menús:** banco local de porciones, kcal y macros opcionales; menús reutilizables que copian sus valores a cada comida. Hora de comida editable y snapshots que conservan el pasado.
- **Reloj sin teléfono en el gimnasio:** rutinas guardadas en Room, cronómetro de entrenamiento/carrera, series reales con defaults y ACK automático.
- **IMC y unidades:** relación calculada con peso fechado y altura del perfil; cargas en lb con equivalencia en kg.
- **Pulso durante actividad:** APK Wear OS mide mediante Health Services y guarda en Room; teléfono recibe muestras por Data Layer con UUID, integridad, deduplicación y ACK después del commit. Cada sesión/carrera conserva sus intervalos de medición, gráfica y media/máximo de lecturas reales. La sesión del reloj inicia y detiene el sensor con permisos y capacidades disponibles.

- **Samsung Health:** importación por período/categorías mediante Health Connect, con permiso histórico opcional. Pasos, distancia, sesiones, peso, pulso, sueño y alimentación compartidos se conservan con su origen y tienen sus propias gráficas/historial. [Configuración y límites](docs/samsung-health.md).

Identidad visual propia: tema oscuro morado, lavanda/rosa e icono vectorial «Ritmo». Cuatro destinos: Inicio (resumen), Entrenar (rutinas/carrera), Progreso (gráficas/calendario) y Tú (perfil/ajustes). El entrenamiento separa elección, serie y descanso, mueve los ejercicios completos abajo y vuelve a Inicio al terminar. No se precargan datos ficticios. [Diseño aprobado e implementación](docs/approved-interface.md).

## Preparar, ejecutar y compilar

Los [scripts de bin/](bin/README.md) encuentran las herramientas y serializan comandos Flutter para evitar conflictos en archivos Android generados:

```sh
bin/setup.sh
bin/check.sh
bin/emulator.sh
bin/run.sh emulator-5554
```

La primera vez que falte el dispositivo virtual usa `bin/emulator-setup.sh`. Para el teléfono usa el ID de `adb devices -l`.

```sh
bin/build.sh
bin/build-watch.sh
bin/integration-test.sh emulator-5554
```

Los builds usan **release por defecto**. APK teléfono: `dist/ritmo-phone-release.apk`. APK reloj: `dist/ritmo-watch-release.apk`. Ambos usan la clave local de desarrollo: adecuados para esta entrega personal; conserva la clave para actualizar sin desinstalar. Para depurar, indica `debug` al script correspondiente. [Instalar en S24 Ultra](docs/run-on-galaxy.md) · [Instalar/medir en Watch 6](docs/watch-pulse.md).

`pubspec.lock`, código generado Drift y esquema Room se incluyen. SQLite 9 usa almacenamiento privado no incluido en backups automáticos Android. No desinstalar/borrar datos: exportación/restauración todavía pertenece a un incremento posterior.

## Arquitectura y alcance

[Decisión local-first](docs/architecture.md) · [Organización del código](docs/code-structure.md) · [Perfil, medidas, sueño y navegación](docs/personal-area.md) · [Incremento 2](docs/increment-2.md) · [Sincronización general prevista](docs/sync-protocol.md) · [IA y respaldos previstos](docs/backup-and-ai.md) · [Pruebas](docs/testing.md) · [Verificación](docs/verification.md).

El teléfono es la fuente principal de verdad. El reloj guarda rutinas y sesiones propias en Room, con cronómetro, elección libre de ejercicio y registro de reps/carga. Envía automáticamente las sesiones y el pulso; el teléfono importa al abrir o mantener abierta Ritmo. Puedes transferir el control de una sesión activa: el dispositivo espera la confirmación antes de registrar, conservando UUID, series y tiempo. [Contratos, conflictos y límites](docs/watch-training.md). Health Connect y Samsung deben verificarse en el teléfono real. Importación de descargas de Samsung, AIContextExporter y respaldos JSON/cifrados completos siguen para siguientes incrementos.

```text
lib/
  app.dart              # arranque de MaterialApp
  app/                  # rutas y tema
  application/          # día seleccionado compartido
  data/                 # conexión, tablas por área y migraciones SQLite 1–8 → 9
  domain/               # modelos, fechas, unidades, validación y contratos
  features/
    home/               # resumen del día y accesos rápidos
    settings/           # perfil, metas y preferencias locales
    reminders/          # horarios diarios y programación local Android
    body/               # peso y cintura por fecha
    sleep/              # fases reales e importación automática autorizada
    routines/           # plantillas de ejercicios, objetivos y cargas
    hydration/          # agua por fecha, hora e historial
    workouts/           # entrenamiento, registro rápido, series y cronómetro
    running/            # carreras manuales, GPS y recuperación
    nutrition/          # diario, banco de alimentos, macros y menús
    wear/               # catálogo, validación y recepción de sesiones del reloj
    pulse/              # importación y estado del pulso del Watch
    statistics/         # agregados y gráficas de registros propios
    health/             # Health Connect, histórico Samsung y gráficas
    calendar/           # calendario del diario
  platform/             # adaptadores Android: almacenamiento, GPS, salud y reloj
  ui/                   # componentes, paleta, marca, gráficas y errores compartidos
android/wear/           # companion Compose / Room / Health Services
assets/branding/        # SVG original del icono
bin/                    # scripts ejecutables
dist/                   # APK listos para instalar (generados, fuera de Git)
test/                   # SQLite, migraciones, cálculos y UI
integration_test/       # recorrido real Android sobre una base temporal
```

Los módulos con persistencia separan `data/`, `application/` y `presentation/`. Los formularios y tarjetas viven en `presentation/widgets/`; las pantallas conectan el estado con esos componentes. SQLite 9 conserva los registros anteriores y añade la hora nullable de las medidas. Room mantiene su esquema 2 y amplía los sobres versionados de transporte. [Flujos y detalles](docs/routines-and-daily-records.md) · [Recordatorios](docs/local-reminders.md).
