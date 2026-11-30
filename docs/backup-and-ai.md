# Backup and AI assistants (contracts for upcoming increments)

This design belongs to the full MVP. Increment 1 shows no backup or AI actions: these services are not implemented yet.

## Versioned JSON backup

`BackupService.export()` reads a consistent snapshot inside a read transaction. The file includes all entities, tombstones and provenance of the implemented modules; never just what is visible in history. Don't copy a SQLite file while the WAL holds changes. Distinguish `formatVersion`, `databaseSchemaVersion` and domain versions.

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

The example illustrates the envelope, not a valid backup: counts must match the real arrays. Canonical serialization defined with RFC 8785/JCS for the `data` object, and a second manifest hash that also protects metadata/counts, excluding `integrity`. The implementation must use a proven library and conformance vectors, not assume that sorting keys is enough for JCS. Hashes detect corruption; someone who alters the file can recompute them. Authenticity requires AEAD/signatures, outside the plain format.

Keep local identity and transport state separate from domain data. Store audit/pending candidates to avoid loss, but never blindly replay old ACKs, cursors or queues after a restore. The new device gets a new deviceId and databaseGenerationId; the snapshot outbox is rebuilt and reconciled with the watch. A backup taken only on the phone doesn't include captures that still exist only in Room; show that limitation and allow a local watch backup before resetting it.

`BackupService.inspect(bytes)` validates format/version, UTF-8, maximum size, hashes, counts, UUIDs, duplicates, FKs, timestamps, states, ranges and units. It verifies a temporary copy of the database with `integrity_check` and `foreign_key_check`; it doesn't modify the active database. Reject unsupported future versions. Migrate old formats in explicit steps before restoring.

`restore(plan)` requires a preview of date, counts and policy. Initially offer explicit full replacement; create a prior recovery backup. Restore data in a transaction with rollback and a durable result marker. Pause sync workers during the restore; don't touch the watch silently. Close and reopen providers/connections after the commit. An interrupted restore keeps either the previous database or the complete new one, never a partial mix. Merge import is added later, with UUID/conflict detection and without duplicating records.

Kotlin SAF flow: `ACTION_CREATE_DOCUMENT` (`application/json`) to export, `ACTION_OPEN_DOCUMENT` to import; work with content URIs, not global storage permissions. Show cancellation, space and revoked-permission errors. Export the final file only once its full content and integrity have been computed. Test the round-trip including an active session, deleted records, imported records and conflicts.

Future `BackupCodec`, `BackupDestination` and `BackupCipher` abstractions separate serialization, location and encryption. `DocumentUriDestination` supports local storage or a user-chosen provider through SAF. For encryption: a new versioned format with AEAD (for example AES-GCM), random nonce, authenticated metadata and key derivation from a passphrase with documented algorithm/parameters. Don't rely solely on a non-exportable Android Keystore key for portable backups: it couldn't be recovered on another phone. Never store the passphrase with the backup. No accounts and no mandatory own backend.

## Decoupled AIContextExporter

Planned contract, independent of Flutter and of the assistant integration:

```text
AIContextExporter.generate(ContextRequest) -> ContextArtifact

ContextRequest:
  startInclusive, endExclusive: UTC instants
  timeZoneId: IANA zone for grouping/calendar
  question: user text, may be empty for a summary
  categories: explicitly selected set of DataCategory
  detail: compact | standard | detailed
  format: markdown | json
  mode: daily | weekly | monthly | custom

ContextArtifact:
  content, mimeType, fileName, generatedAt, sourceRange
  includedCategories, excludedCategories, dataCoverage, calculationVersion
  sourceRecordIds (detailed/json only), missing-data warnings
```

Queries read real SQLite records in a read snapshot. Excluded data is never read. Range `[start, end)`; calendar dates are converted according to the IANA zone, without assuming 24-hour days. Weeks start on Monday; a month is a calendar month, not the last 30 days. Include the zone and exact range in the output. Metric intervals are clipped according to the type's definition, keeping provenance. Don't include unnecessary external device identifiers.

Categories: **Profile**, **Goals**, **Workouts**, **Load progression**, **Sets per muscle group**, **Weight and measurements**, **Nutrition**, **Recovery**, **Health metrics**. A category without a module/data yet returns «Sin registros disponibles», never synthetic data. Profile and goals use what was in effect during the period and are not passed off as observations.

## Calculations and formats

- Daily: completed sessions, exercises/sets/reps/load, nutrition/weight entries and recorded metrics. Active sessions are listed separately and don't inflate completed-session statistics.
- Weekly and monthly: totals, day coverage and comparisons with the equivalent period when there are comparable records.
- Progression: per exerciseId and modality/unit, compare the maximum recorded load and reps/load by date. A similar name doesn't mean the same exercise; don't compare different machines/modalities. If an estimated 1RM is added, label it as an **estimate**, state the formula and its limits, and keep the observed load separately.
- Muscle groups: count completed working sets under the primary group. Secondary groups go in a separate section, without double-counting into the total. Warmups/excluded sets go separately. Without a group catalog, state that classification is missing.
- Nutrition: sum recorded macros/kcal; missing days are not zero. Distinguish label, manual entry and estimate. An energy goal is not observed intake.
- Health/recovery: documented units, intervals and origin; deduplicate by external key and avoid double-summing across providers. Don't infer diagnoses or fill in missing sleep/data.
- Integer or exact decimal arithmetic until presentation. Version definitions, rounding policy and algorithm; results are independent of the assistant. Query fixtures test time boundaries, zone changes, missing data and per-category exclusion.

Versioned structured JSON includes `recorded`, `goals`, `estimates`, units, provenance, coverage and calculationVersion as separate sections. Markdown includes the question, period, categories, records, deterministic aggregates, goals, estimates and missing data. Custom context includes only the selected categories and detail level; it doesn't send the whole database to answer a question.

Prompt template (exported in Spanish, like the rest of the app): «Usa los datos registrados del período indicado. Los objetivos son metas, no resultados. Las estimaciones están etiquetadas y no son observaciones. No inventes registros ni conviertas datos ausentes en cero. Explica si la cobertura no permite responder. Pregunta del usuario: …» — i.e. use the recorded data for the period; goals are targets, not results; estimates are labeled and are not observations; don't invent records or turn missing data into zero; explain when coverage doesn't allow an answer. The user's question and notes are delimited as content; the exporter doesn't interpret instructions inside those fields.

Full MVP exports: daily, weekly and monthly summaries, custom context, a structured JSON file and LLM-readable Markdown text. Exported JSON keeps the computed structured data; editing the Markdown view doesn't change SQLite or rewrite JSON numbers. Show which format is being shared.

## «Consultar con IA» screen

1. Question field, period/mode and zone selector, category checkboxes and detail level.
2. «Generar contexto» runs only local queries. Editable preview for Markdown/text; shows coverage and categories. A new selection invalidates the previous preview so unchecked categories aren't shared by mistake.
3. «Compartir con IA» acts on the **current reviewed** text, opening `Intent.ACTION_SEND`, MIME `text/plain`, `Intent.EXTRA_TEXT` and `Intent.createChooser`. The explicit button makes clear that the content leaves the app when a target is chosen; there's no need to ask again every time the UI opens.
4. «Copiar contexto» writes only the chosen text to the clipboard on user action. «Exportar Markdown» and «Exportar JSON» use SAF; indicate whether the Markdown was edited. For a shared file, a content URI/FileProvider and a temporary read permission.
5. Handle the absence of receivers and cancellation; opening the Sharesheet doesn't prove the assistant received or answered. No automatic extraction of answers and no sending to preselected targets.

Don't implement a ChatGPT or Claude URL that promises to prefill a standard conversation. Only enable direct integration if there is a documented deep link that applies to the case, has been verified and is chosen by the user; by default, Sharesheet and copy/export work without that assumption.

A future `AssistantIntegration` will have capabilities (`shareText`, `shareFile`, `documentedDeepLink`, `requiresAuthorization`) and `launch(userApprovedArtifact)`; the MVP adapter is `AndroidSharesheetIntegration`. No API calls and no OpenAI/Anthropic OAuth login in the MVP. Future adapters are isolated behind specific consent, permissions and documented contracts; don't add stubs that pretend to be working connections.

Reference: [official Sharesheet and ACTION_SEND](https://developer.android.com/training/sharing/send).
