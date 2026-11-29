# Especificación: Fitness App Local-First

Estado: diseño del MVP completo; implementación incremental. La entrega incluye [el incremento 2](increment-2.md), [la importación Samsung mediante Health Connect](samsung-health.md) y [perfil, medidas, sueño y nueva navegación](personal-area.md). SQLite usa versión 9. [Rutinas y registro con pocos toques](routines-and-daily-records.md) detalla el incremento actual. Las secciones «implementado versión 2» conservan la descripción del primer incremento; los campos y migraciones actuales se definen en `lib/data/app_database.dart` y en esos documentos.

Este documento sustituye las dependencias de backend de la especificación anterior, cuyo texto no se encontraba en el workspace.

## Decisión y límites

Uso inicial personal en Samsung Galaxy S24 Ultra y Galaxy Watch 6. El teléfono es la autoridad de datos canónicos; el reloj puede registrar sesiones y series desconectado. El MVP no necesita FastAPI, PostgreSQL, Redis, Docker, usuarios, autenticación, servicios cloud ni APIs comerciales de IA. No hay un servidor propio ni llamadas automáticas a asistentes externos.

| Capa | Stack | Responsabilidad |
| --- | --- | --- |
| Teléfono | Flutter, Riverpod, GoRouter | UI, navegación y estado reactivo |
| Persistencia teléfono | Drift + SQLite | fuente principal de verdad, consultas y migraciones |
| Android | Kotlin, canales Flutter | Health Connect, Sharesheet, SAF y Data Layer |
| Reloj | Kotlin, Jetpack Compose for Wear OS | registrar sesiones y series sin teléfono |
| Persistencia reloj | Room + SQLite | datos de trabajo, outbox e inbox durables |
| Sensores reloj | Wear OS Health Services | métricas disponibles y autorizadas en el dispositivo |
| Transporte | Wear OS Data Layer | transportar operaciones, ACK y snapshots; nunca sustituir SQLite/Room |
| Métricas externas | Health Connect | importar únicamente tipos soportados y autorizados |
| IA | exportación local + Android Sharesheet | preparar y compartir contexto elegido por el usuario |

La versión inicial compilable implementa sólo el flujo de entrenamiento del teléfono. El puente Kotlin obtiene `Context.noBackupFilesDir` para alojar SQLite fuera de backups/transferencias automáticas Android. Health Connect, Sharesheet y Data Layer se añadirán cuando exista el módulo que los use.

## Dependencias y flujo de datos

```mermaid
flowchart LR
    UI[Flutter / GoRouter] --> State[Riverpod]
    State --> Repo[WorkoutRepository]
    Repo --> DB[(Drift / SQLite teléfono)]
    DB --> Export[AIContextExporter futuro]
    Export --> Preview[Previsualización editable]
    Preview --> Share[Kotlin / ACTION_SEND]
    Watch[Compose Wear OS] --> Room[(Room reloj)]
    Room --> Sync[Catálogo y snapshots con ACK]
    Sync <--> Layer[Wear OS Data Layer]
    Layer <--> Bridge[Puente Kotlin teléfono]
    Bridge --> Repo
    HC[Health Connect] --> Import[Importador Kotlin futuro]
    Import --> DB
```

Repositorios encapsulan transacciones; la UI no conoce SQL. Los servicios de resúmenes, respaldos y sincronización dependerán de repositorios/consultas, no de widgets ni del ciclo de vida de una pantalla. Errores de almacenamiento se muestran sin declarar éxito; ningún cambio depende de conectividad.

## Esquema implementado (versión 2)

Timestamps: enteros, milisegundos Unix UTC. Conservar también el offset de inicio de sesión para documentar el tiempo local original. UUID v4 de sesión, ejercicio registrado, serie, operación y dispositivo. Una reinstalación/restauración genera una nueva identidad de instalación; preserva UUID de registros.

| Tabla | Columnas principales / restricciones |
| --- | --- |
| `workout_sessions` | `id` PK UUID; `title`; `status` (`in_progress`, `completed`); `started_at_ms`; `started_offset_minutes`; `completed_at_ms` nullable; `created_at_ms`; `updated_at_ms`; `revision` > 0; `origin_device_id` |
| `session_exercises` | `id` PK UUID; `session_id` FK; `name` (snapshot del nombre); `position` >= 0; `created_at_ms`; UNIQUE(session_id, position) |
| `workout_sets` | `id` PK UUID; `exercise_id` FK; `position` >= 0; `repetitions` 1..1000; `weight_grams` 0..2000000; `recorded_at_ms`; UNIQUE(exercise_id, position) |
| `local_metadata` | `key` PK; `value`; identidad de instalación |
| `pending_operations` | `id` PK UUID; `session_id` FK; `base_revision`; `revision`; `created_at_ms`; `payload_json`; `payload_sha256`; UNIQUE(session_id, revision) |

Índice parcial único: sólo una sesión `in_progress` en el teléfono. Índices para historial y las FK. CHECK de estado/fecha de finalización; FK activas en cada conexión. Cargas se almacenan como gramos enteros: 22,5 kg = 22500 g. Volumen = SUM(repeticiones × gramos) / 1000 en kg·repeticiones. No incluye peso corporal, no representa trabajo físico ni gasto energético. Los nombres son snapshots para que cambiar un futuro catálogo no altere el historial.

Cada cambio incrementa la revisión del agregado sesión y escribe su snapshot en `pending_operations` dentro de una única transacción. La eliminación de una serie queda representada por la revisión completa posterior. Este diario es preparación local, no un motor de sincronización. Sus registros no se purgan antes de contar con ACK y una política de retención implementados.

La versión 1 se define como el esquema base de las cuatro primeras tablas y se conserva como fixture SQL. La migración 1 → 2 agrega `pending_operations` y una operación inicial de snapshot para cada sesión existente, sin cambiar IDs ni borrar datos. La primera entrega crea directamente la versión 2. Esquema SQL base y pruebas de migración forman parte del repositorio; no se migró ningún backend anterior. Ninguna migración destructiva o downgrade automático está permitido.

## Esquema futuro, por incrementos

Estas tablas no existen todavía. Se añadirán mediante migraciones reales al implementar cada módulo; no se crean tablas vacías para aparentar funciones.

| Dominio | Tablas previstas y claves |
| --- | --- |
| Rutinas | `exercises` (UUID, nombre, tipo de carga, grupos); `muscle_groups`; `exercise_muscles` (grupo primario/secundario); `routines`; `routine_exercises` (orden, series/reps/carga objetivo). La sesión guarda una copia del plan y `routine_id` opcional. |
| Sincronización | `devices`; `sync_inbox` (operation_id PK, hash, resultado durable); `sync_outbox` (operación, intentos, next_attempt); `sync_conflicts` (candidatos, revisión base, resolución); `sync_transfers` y `sync_chunks` (transfer_id, secuencia, hash); `canonical_changes` (cursor monotónico teléfono); tombstones/cancelación. Migrar `pending_operations` al outbox sin cambiar operation_id. |
| Perfil / metas | `profile`; `goals` (tipo, unidad, período, objetivo, vigencia); todos los valores de metas separados de los registros observados. |
| Peso / medidas | `body_measurements` (tipo, unidad canónica, valor escalado, measured_at, fuente). |
| Nutrición | `food_entries` y `food_macros` (kcal, proteína/carbohidratos/grasa en unidades enteras escaladas, procedencia y si son estimados). Entrada manual en MVP; sin una API alimentaria obligatoria. |
| Recuperación | `recovery_entries` (sueño subjetivo, dolor/fatiga, escala documentada); métricas importadas en tabla de salud. |
| Salud | `health_records` (tipo, source_package, external_id, source_modified_at, intervalo, unidad, valor); UNIQUE(source_package, tipo, external_id); `health_import_cursors` y muestras hijas para frecuencia cardiaca. |

Registros sincronizables incorporarán UUID, revisión, created/updated/deleted timestamps, source/origin y provenance. Borrados sincronizados serán tombstones; no se borrará una entidad aún referenciada por operaciones sin ACK. Carga y unidad deben ser compatibles con el ejercicio: en futuras modalidades separar carga externa, asistencia y peso corporal. No comparar cargas de ejercicios distintos.

## Flujo offline del teléfono, implementado

1. Iniciar: validar título, generar UUID, guardar sesión y operación en SQLite. La navegación a registro ocurre después del commit.
2. Agregar ejercicio: persistir snapshot con UUID y orden dentro de una transacción.
3. Agregar/eliminar serie: validar repeticiones/carga, actualizar agregado y escribir operación atómicamente. UI observa streams de Drift; muestra únicamente datos confirmados por SQLite.
4. Cerrar/terminar proceso: sólo se pierde el texto aún no enviado del formulario. Sesión, ejercicios y series confirmados sobreviven. En inicio aparece «Continuar entrenamiento».
5. Finalizar: rechazar sesiones sin series, poner estado `completed`, fijar timestamp y escribir operación. La misma sesión aparece en historial; repetir finalizar devuelve la sesión sin una segunda operación.
6. Reabrir: lista y detalle se reconstruyen desde SQLite. No hay petición remota ni necesidad de cuenta.

No se usan preferencias ni estado de widgets como almacenamiento de series. El orden no depende sólo de timestamps: posiciones y UUID desempatan. En operaciones locales `updated_at_ms` nunca retrocede aunque cambie la hora del sistema; `revision` establece el orden, no el reloj.

## Reloj y sincronización

Room registra primero y en la misma transacción crea la operación. El reloj conserva sesiones y series pendientes mientras está desconectado. Health Services es una fuente opcional de métricas; la captura manual de series no depende de sensores ni permisos de salud. Consultar capacidades en runtime; no prometer medidas ausentes en Galaxy Watch 6.

El teléfono acepta operaciones idempotentes, genera revisiones canónicas y confirma sólo después del commit. Divergencias concurrentes producen un conflicto explícito; no se usa last-write-wins por timestamp. Ver [contrato y recuperación](sync-protocol.md).

## Health Connect

Implementado: importación manual y paginada por período/categorías, solo Samsung Health, con staging/transacción, UUID estables, actualizaciones idempotentes, conflictos explícitos, permiso histórico opcional, historial y gráficas. Ver [alcance y límites](samsung-health.md). Las bajas de la fuente conservan las copias locales; no se solicita lectura de fondo. Los párrafos siguientes describen la evolución prevista hacia reconciliación automática con cursores de cambios.

Puente Kotlin comprueba disponibilidad y solicita permisos sólo para tipos seleccionados. Importación paginada de intervalos, persistencia transaccional y cursor de cambios; reimportar no duplica registros. Procesar actualizaciones y eliminaciones de la fuente; si expira un cursor, ejecutar reconciliación paginada. Guardar procedencia para evitar sumar dos veces sesiones manuales y registros importados equivalentes. Los permisos para lectura histórica o de fondo se solicitan por separado sólo cuando la función realmente los necesite. Permisos denegados no bloquean entrenamientos.

La presencia de Samsung Health no garantiza que toda métrica del reloj llegue a Health Connect. Mostrar sólo datos compatibles disponibles y su origen. El primer APK no tenía esos permisos; Ritmo 0.3.0 declara lectura de las siete categorías implementadas e histórico opcional.

## IA, privacidad y respaldo

Ver [contratos y flujos de IA y respaldo](backup-and-ai.md). AIContextExporter calcula sobre registros SQLite, exporta JSON/Markdown y permite revisar/editar antes de compartir. Android Sharesheet ofrece destinos compatibles; el usuario elige. No se asumen URL para precargar ChatGPT/Claude, OAuth no autorizado ni disponibilidad de una app receptora. Sin APIs OpenAI/Anthropic en MVP.

SQLite está en almacenamiento privado; MVP sin telemetría ni red. La copia automática Android se desactiva: no se delega silenciosamente a una nube. Respaldos explícitos mediante Storage Access Framework; cifrado opcional y ubicación elegida por usuario en una etapa futura. SHA-256 detecta corrupción; no equivale a cifrado ni prueba de autenticidad.

## Secuencia del MVP y criterios de salida

1. **Entrega actual:** registrar sesión/ejercicios/series/cargas, persistencia offline, recuperación y historial. Flutter compilable, migración y pruebas.
2. Rutinas reutilizables y edición del catálogo; no cambiar snapshots históricos.
3. App Kotlin/Compose Wear OS + Room: iniciar, registrar y reanudar desconectado.
4. Sync: contrato común, inbox/outbox, ACK, duplicados, cortes y conflictos. Pruebas en teléfono/reloj con desconexión y reinicio de ambos.
5. Estadísticas/progresión por ejercicio y grupos musculares con definición explícita del cómputo de series.
6. Health Connect: importación autorizada y reconciliación idempotente.
7. Registro manual de alimentación, macros, peso y medidas.
8. AIContextExporter + «Consultar con IA», formatos y Sharesheet, sin llamadas remotas.
9. Respaldo/restauración JSON versionado de todos los módulos implementados; integridad, migración y restauración atómica. Cifrado y proveedor de ubicación posterior sin backend.

No lanzar el MVP completo hasta superar el round-trip de respaldo/restauración y las pruebas de sincronización; el APK del incremento 1 es una entrega de desarrollo. La prioridad del reloj precede al resto de integraciones después de completar el registro básico del teléfono.

## Referencias primarias consultadas

- [Drift: configuración](https://drift.simonbinder.eu/setup/), [base nativa](https://drift.simonbinder.eu/platforms/vm/) y [migraciones](https://drift.simonbinder.eu/migrations/).
- [Riverpod: consumers](https://riverpod.dev/docs/concepts2/consumers) y [GoRouter](https://pub.dev/packages/go_router).
- [Wear OS: tipos de clientes](https://developer.android.com/training/wearables/data/client-types) y [Data Layer](https://developer.android.com/training/wearables/data/overview).
- [Health Services](https://developer.android.com/health-and-fitness/health-services), [disponibilidad de Health Connect](https://developer.android.com/health-and-fitness/health-connect/availability) y [lectura](https://developer.android.com/health-and-fitness/health-connect/read-data).
- [Android Sharesheet y ACTION_SEND](https://developer.android.com/training/sharing/send).
- [Android: reglas de backup y transferencia](https://developer.android.com/identity/data/autobackup).

Incremento actual: SQLite 9/Room 2, interfaz guiada en ambos dispositivos, registros diarios offline y transferencia explícita del control con un solo escritor. [Interfaz aprobada](approved-interface.md) y [contratos implementados](watch-training.md).
