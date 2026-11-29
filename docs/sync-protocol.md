> Implementación actual de sesiones del reloj: [protocolo 2](watch-training.md). Este documento conserva el diseño futuro de operaciones generales; no todas sus entidades se sincronizan todavía.

# Contrato teléfono ↔ reloj (diseño, aún sin transporte)

## Autoridad e identidad

El teléfono mantiene las revisiones canónicas. Cada instalación tiene un UUID persistente `deviceId`, distinto del node ID de Data Layer. Misma applicationId y certificados de firma compatibles en APK teléfono/reloj son requisitos de Data Layer. Detectar disponibilidad y pairing antes de transportar. Sin conexión, Room sigue siendo capaz de registrar y consultar sesiones/series.

`protocolVersion = 1`, `schemaVersion` independiente, UUID v4 para entidades, operaciones y transferencias. UTF-8 JSON, timestamps Unix UTC ms, enteros para unidades escaladas. Desconocer una versión produce `unsupported_version`, sin borrar la cola. El cliente viejo queda en lectura para agregados de versión no soportada. Validar tamaño, tipos, límites, IDs, FK y dispositivo emisor vinculado antes de aplicar. Data Layer es transporte; no es una base de datos ni una confirmación de commit.

## Sobre de operación

```json
{
  "protocolVersion": 1,
  "operationId": "UUID",
  "deviceId": "UUID",
  "entityType": "workout_session",
  "entityId": "UUID",
  "kind": "session.snapshot",
  "baseRevision": 7,
  "deviceSequence": 19,
  "occurredAtMs": 1791820800000,
  "payloadSha256": "hex SHA-256 de los bytes UTF-8 exactos del payload",
  "payload": {
    "session": {},
    "exercises": [],
    "sets": []
  }
}
```

UUID es una representación canónica minúscula. `baseRevision` es la última revisión **canónica conocida** por el reloj, no una revisión provisional local. `deviceSequence` y operationId nunca cambian al reintentar. Sólo una operación por agregado puede estar en vuelo. Si se generaron muchas modificaciones offline, coalescer las operaciones no enviadas en un snapshot de la última versión, preservando el diario local. Nunca cambiar el payload de una operationId ya publicada. Una vez recibido ACK, rebasar las modificaciones aún no enviadas sobre la nueva revisión canónica y asignar una nueva operationId. No reusar una revisión local como autoridad remota.

El diario actual del teléfono incluye `localRevision`, `baseLocalRevision` y `kind=local.session.snapshot`. No es directamente el wire protocol: el futuro motor lo convertirá y distinguirá revisión local/canónica. No transportar una base local del reloj como si fuera canónica. Los snapshots contienen IDs estables de todas las series; omitir una serie en un snapshot aceptado representa su eliminación respecto a la base conocida. Guardar la base para detectar esa diferencia y producir tombstones.

## Aplicación y ACK

1. Room confirma registro + outbox en una transacción antes de mostrar «guardado».
2. Reconexion/capability anuncia UUID y versión. Emisor recupera outbox e intercambia último cursor canónico aplicado. Bluetooth/node ID no determina propiedad de registros.
3. Receptor valida bytes/hash, sobre y agregado. Busca `operationId` en inbox. Mismo ID + mismo hash devuelve el resultado durable anterior; mismo ID + diferente hash se rechaza como colisión/corrupción.
4. En una transacción del teléfono: insertar recibo inbox, aplicar agregado sólo si baseRevision coincide, incrementar revisión canónica y cursor de cambios; o guardar el conflicto. Commit primero, ACK después.
5. ACK: `{protocolVersion, operationId, result: applied|duplicate|conflict|rejected, canonicalRevision, changeCursor, payloadSha256, conflictId?, reason?}`. `duplicate` incluye el resultado original, incluso si fue conflicto/rechazo. ACK de transporte no equivale a ACK de aplicación.
6. Emisor marca ACK en Room dentro de transacción. Sólo purga operaciones tras aplicar snapshot canónico y retención; un `conflict` no se marca como aplicado. Rejected guarda motivo y conserva datos para corrección. Si ACK se pierde, reenviar la misma operación y recuperar el mismo resultado.
7. Teléfono publica snapshots/cambios canónicos desde cursor. Reloj confirma su aplicación durable. Persistir cursores por pareja y por generación de la base, no sólo memoria. Retener tombstones hasta confirmación de todos los dispositivos activos.

## Conflictos explícitos

- Una nueva sesión UUID desconocida puede aceptarse con base 0. Sus ejercicios y series deben pertenecer al agregado; ningún UUID puede estar asociado a otra sesión.
- Si `baseRevision != canonicalRevision`, conservar ambas versiones y la base en `sync_conflicts`; no reemplazar silenciosamente datos. Dos sesiones activas entre dispositivos también requieren decidir cuál continuar; guardar ambas capturas sin pérdida.
- UI teléfono ofrece conservar teléfono, conservar reloj o resolver por ejercicios/series. Mostrar diferencias de carga, repeticiones, eliminaciones, timestamps y origen. Por UUID se puede proponer unir adiciones independientes, pero el usuario revisa la resolución. Los timestamps son informativos; cambios de hora no eligen ganadores.
- Resolver crea nueva operación canónica referenciando conflictId y las revisiones candidatas. Comprobar nuevamente la revisión para impedir resolver sobre una versión desactualizada. Publicar resolución y ACK a ambos dispositivos. Capturas originales se conservan en auditoría.
- Finalización contra cambios tardíos del reloj, borrado contra edición y dos actualizaciones de la misma serie siempre pasan por conflicto. Cancelar/borrar usa tombstone versionado, nunca hace desaparecer capturas sin resolución.

## Transporte, cortes y recuperación

Usar `DataClient` con paths inmutables `/fitness/v1/op/<operationId>` y `/fitness/v1/ack/<operationId>` para payloads pequeños. `MessageClient` sólo como aviso de disponibilidad: no garantiza reintento offline. Filtrar por path, peer y versión. Listener Kotlin persiste entradas en almacenamiento durable aunque Flutter no esté activo; un worker posterior las entrega al repositorio. Eliminar DataItems sólo tras ACK y recuperación durable. Enumerar pendientes al reconectar: no depender exclusivamente de callbacks.

Límite de producto: chunks de 32 KiB, sobre pequeño, límite de transferencia de 10 MiB y cuota total configurable. DataItem tiene límite de payload de 100 KB según [documentación](https://developer.android.com/training/wearables/data/data-items). Para snapshots grandes, Asset o chunks con manifiesto `{transferId, operationId, chunkCount, byteLength, totalSha256, chunkHashes}`; cada chunk se identifica por `(transferId, index)` y se guarda en Room/SQLite antes del recibo. Validar límites para evitar agotar almacenamiento.

Reanudar consultando bitmap de chunks persistidos; enviar únicamente faltantes. Reordenamientos y duplicados son inocuos. Reensamblar en archivo temporal, validar length/hash completo y luego aplicar operación/inbox en transacción. No modificar entidades con una transferencia parcial. Si se usa ChannelClient, mantener el mismo esquema de checkpoint/retransmisión, pues el canal no es persistencia.

Backoff con jitter, 2 s inicial hasta 5 min; scheduler local respeta batería/conectividad y permite «Sincronizar ahora». Pausar si falta espacio, mostrar pendiente; no descartar sesiones. Un reinicio en cualquier paso lee los checkpoints. Tras reinstalar/restaurar el teléfono se usa un nuevo `databaseGenerationId`, un nuevo deviceId y un handshake de reconciliación; cursores antiguos no son válidos. Antes de resetear el reloj, subir o exportar sus capturas pendientes.

## Criterios de pruebas para el incremento sync

Duplicado idéntico y hash diferente; entrega fuera de orden; ACK perdido; corte antes/después del commit; reinicio de ambos; pérdida/reordenamiento de chunks; falta de espacio; sesión registrada días desconectado; cambio manual de hora; finalización concurrente; borrado/edición; restauración del teléfono con reloj pendiente; versión desconocida; peer inesperado; retención de tombstones. Todos deben preservar datos registrados y producir un estado observable sin doble cómputo.

Referencias: [clientes Data Layer](https://developer.android.com/training/wearables/data/client-types) y [requisitos de Data Layer](https://developer.android.com/training/wearables/data/overview).
