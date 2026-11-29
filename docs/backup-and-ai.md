# Respaldo y asistentes de IA (contratos para siguientes incrementos)

Este diseño pertenece al MVP completo. El incremento 1 no muestra acciones de respaldo ni IA: estos servicios aún no están implementados.

## Respaldo JSON versionado

`BackupService.export()` lee un snapshot consistente en transacción de lectura. El archivo incluye todas las entidades, tombstones y procedencia de los módulos implementados; nunca sólo lo visible en historial. No copiar un archivo SQLite mientras WAL contiene cambios. Distinguir `formatVersion`, `databaseSchemaVersion` y versiones de dominios.

```json
{
  "format": "fitness-local-first-backup",
  "formatVersion": 1,
  "databaseSchemaVersion": 2,
  "backupId": "UUID",
  "createdAtMs": 1791820800000,
  "units": {"load": "g", "time": "unix_ms_utc"},
  "counts": {"sessions": 1, "exercises": 2, "sets": 6},
  "data": {"sessions": [], "exercises": [], "sets": []},
  "integrity": {"algorithm": "sha256", "dataSha256": "HEX", "manifestSha256": "HEX"}
}
```

El ejemplo ilustra el sobre, no un backup válido: counts debe coincidir con los arrays reales. Serialización canónica definida con RFC 8785/JCS para el objeto `data` y un segundo hash del manifiesto para proteger también metadatos/counts, excluyendo `integrity`. Implementación debe usar una librería probada y vectores de conformidad, no asumir que ordenar claves basta para JCS. Hashes detectan corrupción; una persona que altera el archivo puede recalcularlos. Autenticidad requiere AEAD/firma, fuera del formato plano.

Separar identidad local y estado de transporte de datos de dominio. Guardar auditoría/candidatos pendientes para evitar pérdida, pero nunca reproducir ciegamente ACK, cursores o colas antiguas tras restaurar. El nuevo equipo recibe deviceId y databaseGenerationId nuevos; se reconstruye outbox de snapshots y se reconcilia con reloj. Un respaldo hecho sólo en el teléfono no incluye capturas que aún existen únicamente en Room; mostrar esa limitación y permitir respaldo local del reloj antes de resetearlo.

`BackupService.inspect(bytes)` valida formato/versión, UTF-8, tamaño máximo, hashes, counts, UUID, duplicados, FK, timestamps, estados, rangos y unidades. Verifica una copia temporal de la base mediante `integrity_check` y `foreign_key_check`; no modifica la base activa. Rechazar versiones futuras no soportadas. Migrar formatos antiguos en pasos explícitos antes de restaurar.

`restore(plan)` exige previsualización de fecha, conteos y política. Inicialmente ofrecer reemplazo completo explícito; crear un respaldo previo de recuperación. Restaurar datos en una transacción con rollback y un marcador durable del resultado. Pausar workers de sync durante restauración; no tocar el reloj silenciosamente. Cerrar y reabrir providers/conexiones tras el commit. Una restauración interrumpida conserva la base previa o la nueva completa, nunca una mezcla parcial. La importación de mezcla se agrega posteriormente con detección de UUID/conflictos y sin duplicar registros.

Flujo Kotlin SAF: `ACTION_CREATE_DOCUMENT` (`application/json`) para exportar, `ACTION_OPEN_DOCUMENT` para importar; trabajar con content URI, no permisos globales de almacenamiento. Mostrar errores de cancelación, espacio y permiso revocado. Exportar archivo final sólo cuando su contenido completo e integridad estén calculados. Probar round-trip incluyendo sesión activa, registros eliminados, importados y conflictos.

Abstracciones futuras `BackupCodec`, `BackupDestination` y `BackupCipher` separan serialización, ubicación y cifrado. `DocumentUriDestination` admite almacenamiento local o proveedor elegido por el usuario mediante SAF. Para cifrado: formato nuevo versionado con AEAD (por ejemplo AES-GCM), nonce aleatorio, metadatos autenticados y derivación de clave desde passphrase con algoritmo/parámetros documentados. No usar exclusivamente una clave no exportable de Android Keystore para respaldos portables: no se recuperaría en otro teléfono. Nunca guardar passphrase con el backup. Sin cuentas ni backend propio obligatorio.

## AIContextExporter desacoplado

Contrato previsto, independiente de Flutter y de la integración con asistentes:

```text
AIContextExporter.generate(ContextRequest) -> ContextArtifact

ContextRequest:
  startInclusive, endExclusive: instantes UTC
  timeZoneId: zona IANA para agrupación/calendario
  question: texto del usuario, puede estar vacío para resumen
  categories: conjunto de DataCategory seleccionado explícitamente
  detail: compact | standard | detailed
  format: markdown | json
  mode: daily | weekly | monthly | custom

ContextArtifact:
  content, mimeType, fileName, generatedAt, sourceRange
  includedCategories, excludedCategories, dataCoverage, calculationVersion
  sourceRecordIds (sólo detailed/json), warnings de datos faltantes
```

Las consultas leen registros reales de SQLite en snapshot de lectura. Ninguna lectura de datos excluidos en la selección. Rango `[start, end)`; fechas calendario se convierten según zona IANA, no asumiendo días de 24 horas. Semana inicia lunes; mes calendario, no últimos 30 días. Incluir zona y rango exacto en salida. Intervalos de métricas se recortan según definición del tipo, conservando procedencia. No incluir identificadores externos de dispositivo innecesarios.

Categorías: **Perfil**, **Objetivos**, **Entrenamientos**, **Progresión de cargas**, **Series por grupo muscular**, **Peso y medidas**, **Nutrición**, **Recuperación**, **Métricas de salud**. Una categoría aún sin módulo/datos devuelve «Sin registros disponibles», nunca datos sintéticos. Perfil y metas usan vigencia al período, no se hacen pasar por observaciones.

## Cálculos y formatos

- Diario: sesiones completadas, ejercicios/series/reps/carga, entradas de alimentación/peso y métricas registradas. Sesiones activas van aparte y no inflan estadísticas de sesiones completadas.
- Semanal y mensual: totales, cobertura de días y comparaciones con período equivalente cuando hay registros comparables.
- Progresión: por exerciseId y modalidad/unidad, comparar máxima carga registrada y reps/carga por fecha. Nombre parecido no implica el mismo ejercicio; no comparar máquinas/modalidades distintas. Si se agrega 1RM estimado, rotularlo **estimación**, declarar fórmula y sus límites, conservar carga observada por separado.
- Grupos musculares: contar series de trabajo completadas en grupo primario. Grupos secundarios en apartado separado, sin sumar dos veces al total. Warmups/excluidas van aparte. Sin catálogo de grupos, declarar ausencia de clasificación.
- Nutrición: sumar macros/kcal registrados; días ausentes no equivalen a cero. Diferenciar etiqueta, entrada manual y estimación. Objetivo energético no equivale a ingesta observada.
- Salud/recuperación: unidades documentadas, intervalos y origen; deduplicar por clave externa y evitar doble suma entre proveedores. No inferir diagnóstico ni rellenar sueño/datos faltantes.
- Aritmética entera o decimal exacta hasta presentación. Versionar definiciones, política de redondeo y algoritmo; resultados independientes del asistente. Query fixtures prueban límites temporales, cambios de zona, ausencia de datos y exclusión por categoría.

JSON estructurado versionado incluye `recorded`, `goals`, `estimates`, unidades, provenance, coverage y calculationVersion como secciones separadas. Markdown incluye pregunta, período, categorías, registros, agregados deterministas, objetivos, estimaciones y datos ausentes. Contexto personalizado incluye sólo categorías seleccionadas y nivel de detalle; no envía la base completa para responder una pregunta.

Prompt plantilla: «Usa los datos registrados del período indicado. Los objetivos son metas, no resultados. Las estimaciones están etiquetadas y no son observaciones. No inventes registros ni conviertas datos ausentes en cero. Explica si la cobertura no permite responder. Pregunta del usuario: …». Pregunta y notas de usuario se delimitan como contenido; el exporter no interpreta instrucciones dentro de esos campos.

Exportaciones del MVP completo: resumen diario, semanal, mensual, contexto personalizado, archivo JSON estructurado y texto Markdown legible por LLM. JSON exportado conserva datos estructurados calculados; editar la vista Markdown no cambia SQLite ni reescribe numéricos JSON. Mostrar qué formato se comparte.

## Pantalla «Consultar con IA»

1. Campo de pregunta, selector de período/modo y zona, categorías mediante checkboxes y nivel de detalle.
2. «Generar contexto» ejecuta sólo consultas locales. Vista previa editable para Markdown/texto; muestra cobertura y categorías. Selección nueva invalida preview previa para no compartir categorías desmarcadas por error.
3. «Compartir con IA» actúa sobre el texto **actual revisado**, abre `Intent.ACTION_SEND`, MIME `text/plain`, `Intent.EXTRA_TEXT` y `Intent.createChooser`. Botón explícito informa que el contenido saldrá de la app al elegir destino; no es necesario pedirlo nuevamente en cada apertura de UI.
4. «Copiar contexto» escribe únicamente el texto elegido al clipboard por acción del usuario. «Exportar Markdown» y «Exportar JSON» usan SAF; indicar si Markdown fue editado. Para archivo compartido, content URI/FileProvider y permiso temporal de lectura.
5. Manejar ausencia de receptores y cancelación; abrir Sharesheet no demuestra que el asistente recibió o contestó. Sin extracción automática de respuestas ni envío a destinos preseleccionados.

No implementar URL de ChatGPT o Claude que prometa precargar una conversación estándar. Sólo habilitar integración directa si existe un deep link documentado, aplicable al caso, verificado y elegido por el usuario; por defecto Sharesheet y copiar/exportar funcionan sin esa suposición.

`AssistantIntegration` futuro tendrá capacidades (`shareText`, `shareFile`, `documentedDeepLink`, `requiresAuthorization`) y `launch(userApprovedArtifact)`; adaptador MVP `AndroidSharesheetIntegration`. Ninguna llamada API ni login OAuth OpenAI/Anthropic en MVP. Adaptadores futuros aislados detrás de consentimiento específico, permisos y contratos documentados; no añadir stubs que aparenten conexiones funcionales.

Referencia: [Sharesheet oficial y ACTION_SEND](https://developer.android.com/training/sharing/send).
