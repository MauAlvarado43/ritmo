# Entrenamiento compartido · protocolo 2

El teléfono conserva el histórico canónico en SQLite 9. El reloj guarda rutinas, menús/alimentos, sesiones y registros diarios en Room 2, incluso sin teléfono. Data Layer transporta sobres y confirmaciones; no sustituye las bases de datos. [Interfaz aprobada](approved-interface.md).

## Contratos

- `/fitness/v2/catalog`: JSON versión 2 de rutinas, últimos valores reales, menús/alimentos, resumen diario, sesión activa, bajas y solicitud de devolver control. SHA-256 de los bytes exactos; solo publica el teléfono. Las sesiones y comidas mantienen su copia aunque cambie una plantilla.
- `/fitness/v2/session/<UUID>`: sesión acumulativa versión 2 (`workout`/`run`); origen, revisión creciente, UTC/offset, UUID estables para ejercicios/series, tramos del cronómetro, fase guiada e intervalos de elección de ejercicio. El escritor actual persiste antes de publicar.
- El mismo transporte admite sobres versión 1 `daily` (comida/agua/peso+cintura con fecha/hora) y `control` (solicitud `take-watch` para una sesión existente). UUID estable, hash y payload inmutables; se reintentan hasta recibir confirmación.
- `/fitness/v2/ack/<UUID>`: ID, revisión y hash exactos, después del commit SQLite. Room conserva registros tras el ACK y limpia los DataItems. Un reenvío no duplica ni resucita un registro eliminado.

## Un solo escritor y conflictos

`owner`, `ownerGeneration` y `writerDeviceId` identifican al escritor. La sesión del otro dispositivo se muestra reflejada, con «Continuar aquí» o «Continuar desde el celular».

Para pasar al reloj, se guarda una solicitud en Room. El teléfono valida la generación, conserva el tiempo y las series en una transacción, aumenta la generación y publica la concesión. Solo entonces el reloj registra. Para volver al teléfono, este publica una solicitud; Watch cierra su tramo, aumenta la generación y guarda el snapshot cedido en Room. El teléfono exige su solicitud pendiente y la identidad del escritor, aplica el snapshot y confirma. Hasta que llegue la confirmación no se considera transferido. La carrera recibida en el teléfono requiere GPS autorizado; si falla el permiso, permanece en pausa.

Las generaciones anteriores se ignoran sin sobrescribir; cambios de escritor/generación no autorizados y un hash distinto para la misma revisión se rechazan. Si existen sesiones activas distintas, se conserva el conflicto pendiente: finalizar la local permite aplicar la otra, o se puede descartar explícitamente. No se sustituye una sesión por otra silenciosamente. Los tombstones del teléfono se comunican al Watch y bloquean su resurrección.

## Recuperación y sensores

Cada cambio se confirma primero en Drift/Room. Los callbacks, WorkManager y la consulta periódica reenvían pendientes; la pantalla no exige un botón de sincronización. Con el proceso Flutter cerrado, Watch conserva la cola; el teléfono importa al abrir o mantener Ritmo activa. No se promete ejecución permanente de Flutter en segundo plano.

El cronómetro conserva acumulado y comienzo del tramo activo, también tras cambiar de control. Pausa excluye ese tiempo. Correr no pide un objetivo; Health Services aporta distancia real acumulada si la capacidad existe, y usa GPS si está autorizado. Distancia manual es un override explícito. Pulso y sensores son opcionales: su fallo no bloquea series/tiempo, y los datos del emulador se etiquetan como simulados.

## Validación

`bin/check.sh`: contratos, migraciones, datos y recorridos Flutter. `bin/check-android.sh`: Kotlin. `bin/test-watch.sh emulator-5556`: migración Room, reapertura/ACK y datos offline; solo admite emuladores Wear. La fixture desactiva el transporte de su emulador para no enviar datos de prueba.

[Resultados](verification.md) · [Instalación](watch-pulse.md). Referencias de las APIs: [Data Items](https://developer.android.com/training/wearables/data/data-items), [eventos Data Layer](https://developer.android.com/training/wearables/data/events), [Health Services](https://developer.android.com/health-and-fitness/health-services/active-data).
