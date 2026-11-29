"use strict";

// Explicit fixtures for visual review, never a substitute for a live sensor.
function demoDay(offset) {
  const d = new Date();
  d.setDate(d.getDate() - offset);
  d.setHours(12, 0, 0, 0);
  return localDay(d);
}
function sleepFeed(days = 1) {
  return Array.from({ length: days }, (_, i) => {
    const day = demoDay(i),
      end = new Date(`${day}T07:20`).getTime();
    const minutes = 440 + ((i * 17) % 75);
    const start = end - minutes * 60000;
    return {
      id: `demo-sleep-${day}`,
      at: end,
      start,
      end,
      stages: demoSleepStages(start, end, i),
      source: "demo-health-connect",
    };
  }).filter((r) => r.end <= Date.now());
}
function demoSleepStages(start, end, seed = 0) {
  // An explicit synthetic night for design review, never inferred sensor data.
  const pattern = [
    ["awake", 6],
    ["light", 25],
    ["deep", 32],
    ["light", 24],
    ["rem", 19],
    ["light", 30],
    ["deep", 24],
    ["light", 23],
    ["awake", 4],
    ["light", 28],
    ["rem", 30],
    ["light", 29],
    ["deep", 18],
    ["light", 22],
    ["rem", 36],
    ["light", 30],
    ["awake", 3],
    ["light", 26],
    ["rem", 32],
    ["light", 28],
    ["awake", 6],
  ];
  const weights = pattern.map(
    ([type, weight], i) => weight + (type === "awake" ? 0 : (seed + i) % 5),
  );
  const sum = weights.reduce((n, weight) => n + weight, 0);
  let cursor = start;
  return pattern.map(([type], i) => {
    const next =
      i === pattern.length - 1
        ? end
        : cursor +
          Math.floor((((end - start) / 60000) * weights[i]) / sum) * 60000;
    const stage = { start: cursor, end: next, type };
    cursor = next;
    return stage;
  });
}
function syncAutomaticSleep() {
  state.healthFeed ??= { sleep: sleepFeed(1) };
  // The demo source returns stable IDs: opening twice cannot duplicate a night.
  const today = sleepFeed(1)[0];
  if (today && !state.healthFeed.sleep.some((r) => r.id === today.id))
    state.healthFeed.sleep.push(today);
  for (const night of state.healthFeed.sleep) {
    if (
      !night.stages &&
      night.source === "demo-health-connect" &&
      night.id.startsWith("demo-sleep-")
    )
      night.stages = demoSleepStages(night.start, night.end);
    const index = state.daily.sleep.findIndex((r) => r.id === night.id);
    if (index < 0) state.daily.sleep.push(clone(night));
    else state.daily.sleep[index] = clone(night);
  }
  state.sleepCheckedAt = Date.now();
  persist();
}
function normalizePrototypeData() {
  state.measureSuggestions ??= {
    weightKg: state.profile.weightKg ?? 80,
    waistCm: 90,
  };
  delete state.profile.weightKg;
  const normalize = (rows) =>
    rows.map((r) =>
      r.kind
        ? {
            id: r.id,
            at: r.at,
            source: r.source,
            weightKg: r.kind === "weight" ? r.value : null,
            waistCm: r.kind === "waist" ? r.value : null,
          }
        : r,
    );
  state.daily.measures = normalize(state.daily.measures);
  for (const s of [...state.history, ...(state.session ? [state.session] : [])])
    delete s.goalMinutes;
  if (state.phoneShadow) {
    state.phoneShadow.daily.measures = normalize(
      state.phoneShadow.daily.measures,
    );
    state.phoneShadow.measureSuggestions ??= clone(state.measureSuggestions);
    delete state.phoneShadow.profile.weightKg;
  }
}
function lastMeasures(m = state) {
  const rows = [...(m.daily?.measures ?? [])]
    .filter((r) => r.at <= Date.now())
    .sort((a, b) => b.at - a.at);
  return {
    weightKg: rows.find((r) => r.weightKg != null)?.weightKg ?? null,
    waistCm: rows.find((r) => r.waistCm != null)?.waistCm ?? null,
  };
}
function makeDemoActivity(day, offset) {
  const run = offset % 3 === 1,
    routine = state.templates[offset % 2];
  const createdAtMs = new Date(`${day}T11:00`).getTime(),
    minutes = run ? 26 + (offset % 12) : 42 + (offset % 9);
  const s = {
    id: `demo-activity-${day}`,
    kind: run ? "run" : "workout",
    name: run ? "Carrera al aire libre" : routine.name,
    source: "demo",
    owner: "watch",
    createdAtMs,
    startedAtMs: createdAtMs,
    finishedAtMs: createdAtMs + minutes * 60000,
    elapsedMs: minutes * 60000,
    running: false,
    phase: "pick",
    selected: null,
    draft: null,
    exercises: [],
    heartRateSamples: [],
  };
  if (run) s.distanceMm = (4 + (offset % 5) * 0.35) * 1000000;
  else
    s.exercises = routine.exercises.map((e, i) => ({
      ...clone(e),
      sets: Array.from(
        {
          length: Math.max(
            1,
            e.target - (i === routine.exercises.length - 1 ? 1 : 0),
          ),
        },
        (_, j) => ({
          id: `${s.id}-${e.id}-${j}`,
          reps: e.reps - (offset % 5 === 0 && j === 0 ? 1 : 0),
          milliLb: e.milliLb + Math.floor((42 - offset) / 14) * 2500,
          at: createdAtMs + (i * 9 + j * 2 + 1) * 60000,
        }),
      ),
    }));
  for (let minute = 0; minute < minutes; minute++) {
    const exerciseId = run
      ? null
      : s.exercises[
          Math.min(
            s.exercises.length - 1,
            Math.floor(minute / (minutes / s.exercises.length)),
          )
        ].id;
    const base = run ? 137 : 104;
    s.heartRateSamples.push({
      offsetMs: minute * 60000,
      at: createdAtMs + minute * 60000,
      bpm:
        base +
        Math.round(11 * Math.sin(minute / 3) + Math.min(minute, 12) * 1.5),
      exerciseId,
      source: "demo",
    });
  }
  return s;
}
function populateHomeExample() {
  state.history = [];
  state.daily = { sleep: [], meals: [], water: [], measures: [] };
  state.healthFeed = { sleep: sleepFeed(42) };
  for (let i = 41; i >= 0; i--) {
    const day = demoDay(i),
      at = new Date(`${day}T12:00`).getTime();
    if (i % 7 !== 2) state.history.push(makeDemoActivity(day, i));
    state.menus.slice(0, 3).forEach((menu, j) =>
      state.daily.meals.push({
        ...clone(menu),
        id: `demo-meal-${day}-${j}`,
        menuId: menu.id,
        at: new Date(`${day}T${["09:00", "13:15", "19:00"][j]}`).getTime(),
        source: "demo",
      }),
    );
    [500, 250, 500, 250 + (i % 4) * 100].forEach((ml, j) =>
      state.daily.water.push({
        id: `demo-water-${day}-${j}`,
        ml,
        at: at + j * 3600000,
        source: "demo",
      }),
    );
    if (i % 3 === 0)
      state.daily.measures.push({
        id: `demo-measures-${day}`,
        at: new Date(`${day}T08:00`).getTime(),
        weightKg: Math.round((78.4 + i * 0.045) * 10) / 10,
        waistCm: Math.round((88.5 + i * 0.055) * 10) / 10,
        source: "demo",
      });
  }
  state.history.sort((a, b) => b.finishedAtMs - a.finishedAtMs);
  syncAutomaticSleep();
}
// Browser-only demonstration of the app-open/resume import contract.
document.addEventListener("visibilitychange", () => {
  if (document.visibilityState === "visible" && window.ritmoPrototypeReady) {
    syncAutomaticSleep();
    // Refresh summaries without replacing fields while the user is editing.
    if (
      ["today", "stats", "calendar", "activity-day"].includes(ui.phoneTab) ||
      (ui.phoneTab === "daily" && ui.dailyCategory === "sleep")
    )
      renderPhone();
  }
});
