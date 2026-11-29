const { test } = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");

const context = vm.createContext({});
vm.runInContext(
  fs.readFileSync(path.join(__dirname, "../sleep.js"), "utf8"),
  context,
);
const summary = (rows) =>
  JSON.parse(JSON.stringify(context.sleepSummary(rows)));
const minute = 60000;
const stage = (start, end, type) => ({
  start: start * minute,
  end: end * minute,
  type,
});
const night = {
  start: 0,
  end: 10 * minute,
  stages: [
    stage(0, 1, "awake"),
    stage(1, 3, "light"),
    stage(3, 5, "deep"),
    stage(5, 6, "awake"),
    stage(6, 9, "rem"),
    stage(9, 10, "awake"),
  ],
};

test("time asleep excludes wake intervals; only intermediate awakenings count", () => {
  const r = summary([night]);
  assert.equal(r.asleepMs, 7 * minute);
  assert.equal(r.totals.awake, 3 * minute);
  assert.equal(r.totalMs, 10 * minute);
  assert.equal(r.asleepPercent, 70);
  assert.equal(r.awakenings, 1);
  assert.equal(r.sleepStart, minute);
  assert.equal(r.sleepEnd, 9 * minute);
  assert.equal(
    Object.values(r.totals).reduce((a, b) => a + b, 0),
    r.totalMs,
  );
});

test("duplicate and overlapping records never double count a night", () => {
  assert.deepEqual(summary([night, night]), summary([night]));
  const old = [
    { start: 0, end: 5 * minute },
    { start: 3 * minute, end: 10 * minute },
  ];
  assert.equal(summary(old).totalMs, 10 * minute);
  assert.equal(summary(old).totals.unknown, 10 * minute);
});

test("a legacy record preserves its duration without inventing sleep stages", () => {
  const r = summary([{ start: 0, end: 10 * minute }]);
  assert.equal(r.durationMs, 10 * minute);
  assert.equal(r.asleepMs, 0);
  assert.equal(r.hasStages, false);
  assert.equal(r.awakenings, null);
  assert.equal(r.asleepPercent, null);
  assert.equal(context.sleepPhaseDuration(r, "rem"), null);
});

test("missing phases remain unknown and suppress incomplete derived metrics", () => {
  const r = summary([{ ...night, stages: night.stages.slice(0, 2) }]);
  assert.equal(r.totals.unknown, 7 * minute);
  assert.equal(r.asleepMs, 2 * minute);
  assert.equal(r.awakenings, null);
  assert.equal(r.asleepPercent, null);
  assert.equal(context.sleepPhaseDuration(r, "deep"), null);
});

test("contradictory phases stay unknown regardless of record order", () => {
  const conflict = { ...night, stages: [stage(3, 6, "rem")] };
  const r = summary([night, conflict]);
  assert.equal(r.totals.unknown, 3 * minute);
  assert.deepEqual(r, summary([conflict, night]));
});

test("generic asleep data confirms duration without claiming REM or deep times", () => {
  const generic = { ...night, stages: [stage(0, 10, "sleeping")] };
  const r = summary([generic]);
  assert.equal(r.asleepMs, 10 * minute);
  assert.equal(context.sleepPhaseDuration(r, "rem"), null);
  assert.equal(context.sleepPhaseDuration(r, "deep"), null);
  const specific = summary([
    generic,
    { ...night, stages: [stage(3, 5, "deep")] },
  ]);
  assert.equal(specific.totals.deep, 2 * minute);
  assert.equal(specific.totals.sleeping, 8 * minute);
});

test("invalid intervals are ignored and provider stages are clipped to the session", () => {
  const r = summary([
    null,
    { start: Infinity, end: NaN },
    { start: 3, end: 2 },
    {
      start: 0,
      end: 5 * minute,
      stages: [null, stage(-2, 8, 5), stage(8, 9, "rem")],
    },
  ]);
  assert.equal(r.totalMs, 5 * minute);
  assert.equal(r.totals.deep, 5 * minute);
  for (const [code, type] of [
    [0, "unknown"],
    [1, "awake"],
    [2, "sleeping"],
    [3, "awake"],
    [4, "light"],
    [5, "deep"],
    [6, "rem"],
    [7, "awake"],
    [99, "unknown"],
  ])
    assert.equal(context.sleepPhase(code), type);
});

test("separate sleep sessions do not count the gap between them as recorded time", () => {
  const r = summary([
    { start: 0, end: minute, stages: [stage(0, 1, "light")] },
    { start: 2 * minute, end: 3 * minute, stages: [stage(2, 3, "rem")] },
  ]);
  assert.equal(r.totalMs, 2 * minute);
  assert.equal(r.asleepMs, 2 * minute);
  assert.equal(r.awakenings, 0);
});
