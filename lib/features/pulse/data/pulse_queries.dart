/// Use with heart_samples aliased as h. Keep UUIDs for late-transfer deduplication
/// while hiding readings assigned to activities that the user deleted.
const visiblePulseSql = '''NOT EXISTS (
  SELECT 1 FROM pulse_windows pw
  LEFT JOIN workout_sessions ws ON pw.activity_kind = 'workout' AND ws.id = pw.activity_id
  LEFT JOIN run_sessions rs ON pw.activity_kind = 'run' AND rs.id = pw.activity_id
  WHERE h.measured_at_ms >= pw.start_at_ms
    AND (pw.end_at_ms IS NULL OR h.measured_at_ms < pw.end_at_ms)
    AND (ws.deleted_at_ms IS NOT NULL OR rs.deleted_at_ms IS NOT NULL)
)''';
