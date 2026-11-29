-- Incremento previo del esquema local; fixture ejecutada en migration_test.dart.
PRAGMA user_version = 1;
CREATE TABLE workout_sessions (
  id TEXT NOT NULL PRIMARY KEY,
  title TEXT NOT NULL,
  status TEXT NOT NULL,
  started_at_ms INTEGER NOT NULL,
  started_offset_minutes INTEGER NOT NULL,
  completed_at_ms INTEGER,
  created_at_ms INTEGER NOT NULL,
  updated_at_ms INTEGER NOT NULL,
  revision INTEGER NOT NULL,
  origin_device_id TEXT NOT NULL,
  CHECK(length(trim(title)) BETWEEN 1 AND 100),
  CHECK(status IN ('in_progress', 'completed')),
  CHECK((status = 'in_progress' AND completed_at_ms IS NULL) OR
    (status = 'completed' AND completed_at_ms IS NOT NULL AND completed_at_ms >= started_at_ms)),
  CHECK(revision > 0),
  CHECK(updated_at_ms >= created_at_ms),
  CHECK(started_offset_minutes BETWEEN -840 AND 840)
);
CREATE TABLE session_exercises (
  id TEXT NOT NULL PRIMARY KEY,
  session_id TEXT NOT NULL REFERENCES workout_sessions(id),
  name TEXT NOT NULL,
  position INTEGER NOT NULL,
  created_at_ms INTEGER NOT NULL,
  CHECK(length(trim(name)) BETWEEN 1 AND 100),
  CHECK(position >= 0),
  UNIQUE(session_id, position)
);
CREATE TABLE workout_sets (
  id TEXT NOT NULL PRIMARY KEY,
  exercise_id TEXT NOT NULL REFERENCES session_exercises(id),
  position INTEGER NOT NULL,
  repetitions INTEGER NOT NULL,
  weight_grams INTEGER NOT NULL,
  recorded_at_ms INTEGER NOT NULL,
  CHECK(position >= 0),
  CHECK(repetitions BETWEEN 1 AND 1000),
  CHECK(weight_grams BETWEEN 0 AND 2000000),
  UNIQUE(exercise_id, position)
);
CREATE TABLE local_metadata (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL);
CREATE UNIQUE INDEX one_active_session ON workout_sessions(status) WHERE status = 'in_progress';
CREATE INDEX history_started ON workout_sessions(status, started_at_ms DESC, id);
CREATE INDEX exercise_session ON session_exercises(session_id);
CREATE INDEX sets_exercise ON workout_sets(exercise_id);
