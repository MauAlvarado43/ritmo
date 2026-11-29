"use strict";

// Sleep intervals retain provider stages; unknown intervals are never guessed.
const sleepPhases = {
  awake: { label: "Despierto", color: "#edb895" },
  rem: { label: "REM", color: "#d2a7f7" },
  light: { label: "Ligero", color: "#94b7ef" },
  deep: { label: "Profundo", color: "#8671d6" },
  sleeping: { label: "Dormido sin fase", color: "#9ecfc4" },
  unknown: { label: "Sin clasificar", color: "#827a90" },
};
function sleepPhase(type) {
  const codes = [
    "unknown",
    "awake",
    "sleeping",
    "awake",
    "light",
    "deep",
    "rem",
    "awake",
  ];
  if (Number.isInteger(type)) return codes[type] ?? "unknown";
  if (["out_of_bed", "awake_in_bed"].includes(type)) return "awake";
  return Object.hasOwn(sleepPhases, type) ? type : "unknown";
}
function sleepSummary(records) {
  const nights = records.filter(
    (r) =>
      r &&
      Number.isFinite(r.start) &&
      Number.isFinite(r.end) &&
      r.end > r.start,
  );
  const stages = nights.flatMap((r) =>
    (Array.isArray(r.stages) ? r.stages : [])
      .filter((s) => s && Number.isFinite(s.start) && Number.isFinite(s.end))
      .map((s) => ({
        start: Math.max(r.start, s.start),
        end: Math.min(r.end, s.end),
        type: sleepPhase(s.type),
      }))
      .filter((s) => s.end > s.start),
  );
  const boundaries = [
    ...new Set([...nights, ...stages].flatMap((r) => [r.start, r.end])),
  ].sort((a, b) => a - b);
  const segments = [];
  for (let i = 1; i < boundaries.length; i++) {
    const start = boundaries[i - 1],
      end = boundaries[i];
    if (!nights.some((r) => r.start <= start && r.end >= end)) continue;
    const types = new Set(
      stages.filter((s) => s.start <= start && s.end >= end).map((s) => s.type),
    );
    types.delete("unknown");
    // A generic asleep interval can coexist with a more specific sleep phase.
    if (["light", "deep", "rem"].some((t) => types.has(t)))
      types.delete("sleeping");
    // Conflicting phases remain explicitly unknown, regardless of input order.
    const type = types.size === 1 ? [...types][0] : "unknown";
    const previous = segments.at(-1);
    if (previous?.type === type && previous.end === start) previous.end = end;
    else segments.push({ start, end, type });
  }
  const totals = Object.fromEntries(
    Object.keys(sleepPhases).map((type) => [type, 0]),
  );
  for (const s of segments) totals[s.type] += s.end - s.start;
  const asleepTypes = ["rem", "light", "deep", "sleeping"];
  const asleepMs = asleepTypes.reduce((sum, t) => sum + totals[t], 0);
  const totalMs = Object.values(totals).reduce((sum, ms) => sum + ms, 0);
  const hasStages = stages.some((s) => s.type !== "unknown");
  const complete = totalMs > 0 && totals.unknown === 0;
  const asleep = segments.filter((s) => asleepTypes.includes(s.type));
  const awakenings = segments.filter(
    (s, i) =>
      s.type === "awake" &&
      asleepTypes.includes(segments[i - 1]?.type) &&
      asleepTypes.includes(segments[i + 1]?.type) &&
      segments[i - 1].end === s.start &&
      s.end === segments[i + 1].start,
  ).length;
  return {
    segments,
    totals,
    totalMs,
    asleepMs,
    hasStages,
    complete,
    durationMs: hasStages ? asleepMs : totalMs,
    start: segments[0]?.start,
    end: segments.at(-1)?.end,
    sleepStart: asleep[0]?.start,
    sleepEnd: asleep.at(-1)?.end,
    awakenings: complete ? awakenings : null,
    asleepPercent: complete ? Math.round((asleepMs / totalMs) * 100) : null,
  };
}
function sleepValueLabel(records) {
  const summary = sleepSummary(records);
  if (!summary.totalMs) return "Sin registro";
  if (summary.hasStages && !summary.asleepMs) return "Sin sueño clasificado";
  return `${summary.hasStages && !summary.complete ? "≥ " : ""}${hoursLabel(summary.durationMs)}`;
}
function sleepPhaseDuration(summary, type) {
  const specific = ["rem", "light", "deep"].includes(type);
  const unavailable =
    !summary.hasStages ||
    summary.totals.unknown > 0 ||
    (specific && summary.totals.sleeping > 0);
  return unavailable && summary.totals[type] === 0
    ? null
    : summary.totals[type];
}
function sleepTimeline(summary) {
  const types = [
    "awake",
    "rem",
    "light",
    "deep",
    ...["sleeping", "unknown"].filter((t) => summary.totals[t]),
  ];
  const x = (at) =>
    77 + ((at - summary.start) / (summary.end - summary.start)) * 231;
  const y = (type) => 21 + types.indexOf(type) * 27;
  const height = 36 + types.length * 27;
  let marks = types
    .map(
      (type) =>
        `<text x="0" y="${y(type) + 4}" class="sleep-axis">${sleepPhases[type].label}</text><path d="M77 ${y(type)}H308" class="chart-grid"/>`,
    )
    .join("");
  marks += summary.segments
    .map((s) => {
      const phase = sleepPhases[s.type];
      const label = `${localTime(s.start)}–${localTime(s.end)} · ${hoursLabel(s.end - s.start)}`;
      return `<rect x="${x(s.start)}" y="${y(s.type) - 5}" width="${Math.max(1, x(s.end) - x(s.start))}" height="10" rx="3" fill="${phase.color}" class="chart-mark" role="button" tabindex="0" data-action="chart-point" data-series="${phase.label}" data-label="${label}" data-value="" data-unit="" aria-label="${phase.label}: ${label}"/>`;
    })
    .join("");
  marks += `<text x="77" y="${height - 4}" class="sleep-axis">${localTime(summary.start)}</text><text x="308" y="${height - 4}" text-anchor="end" class="sleep-axis">${localTime(summary.end)}</text>`;
  return `<section class="chart-card sleep-timeline"><div class="chart-title"><h3>Así fue tu descanso</h3><span>Fases registradas</span></div><svg class="data-chart" viewBox="0 0 320 ${height}" role="group" aria-label="Fases del sueño durante la noche">${marks}</svg><p class="chart-readout" role="status">Toca un tramo para ver su horario y duración.</p></section>`;
}
function sleepDetailPhone(rows) {
  if (!rows.length)
    return '<p class="empty-state">Todavía no hay datos de sueño para esta fecha.</p>';
  const summary = sleepSummary(rows);
  if (!summary.totalMs)
    return '<p class="empty-state">El registro no contiene un intervalo de sueño válido.</p>';
  const phases = [
    "awake",
    "rem",
    "light",
    "deep",
    ...["sleeping", "unknown"].filter((t) => summary.totals[t]),
  ];
  const time = (at) => (at == null ? "—" : localTime(at));
  return `<div class="daily-big-value sleep-total"><span>${summary.hasStages ? "Tiempo dormido" : "Duración registrada"}</span><strong>${sleepValueLabel(rows)}</strong><small>${dateLabel(summary.start)} · ${localTime(summary.start)} → ${dateLabel(summary.end)} · ${localTime(summary.end)}<br>${hoursLabel(summary.totalMs)} de registro${summary.hasStages ? ` · ${hoursLabel(summary.totals.awake)} despierto` : ""}</small></div>
    ${summary.hasStages ? sleepTimeline(summary) : ""}
    <section class="sleep-breakdown"><div class="section-row"><h2>Tiempo por fase</h2></div>${phases
      .map((type) => {
        const phase = sleepPhases[type],
          ms = summary.totals[type];
        const missing =
          type !== "unknown" && sleepPhaseDuration(summary, type) == null;
        return `<div class="sleep-phase-row" style="--phase-color:${phase.color}"><div><span class="sleep-phase-name"><i></i>${phase.label}</span><strong>${missing ? "No disponible" : hoursLabel(ms)}</strong></div><div class="sleep-phase-track"><span style="width:${(ms / summary.totalMs) * 100}%"></span></div><small>${missing ? "El origen no proporcionó esta fase" : fmt((ms / summary.totalMs) * 100) + "% del tiempo registrado"}</small></div>`;
      })
      .join("")}</section>
    <div class="section-row"><h2>Más de tu noche</h2></div><div class="day-summary-grid sleep-metrics"><div><span>Inicio del sueño</span><strong>${time(summary.sleepStart)}</strong></div><div><span>Último despertar</span><strong>${time(summary.sleepEnd)}</strong></div><div><span>Despertares intermedios</span><strong>${summary.awakenings ?? "—"}</strong></div><div><span>Tiempo dormido / registro</span><strong>${summary.asleepPercent == null ? "—" : summary.asleepPercent + "%"}</strong></div></div>
    <p class="source-note">${summary.hasStages ? (summary.complete ? "Duraciones calculadas a partir de las fases registradas; el tiempo despierto se excluye del tiempo dormido." : "Hay tramos sin clasificar. El tiempo dormido muestra solo lo confirmado; los despertares y el porcentaje no están disponibles.") : "El origen solo entregó el horario del registro. Las fases y el tiempo dormido no se pueden deducir de esa duración."} ${rows.length > 1 ? `${rows.length} registros en esta fecha; los intervalos solapados se cuentan una sola vez.` : ""} Las fases del prototipo son ejemplos, no mediciones del reloj.</p>`;
}
function watchSleepView(m) {
  const rows = dailyRecords("sleep", m, localDay()),
    summary = sleepSummary(rows);
  return (
    watchHead(null, true) +
    `<div class="watch-body watch-menu-body"><h2>Tu última noche</h2><div class="watch-summary-metric"><span>${summary.hasStages ? "Tiempo dormido" : "Duración registrada"}</span><strong>${sleepValueLabel(rows)}</strong></div>${summary.hasStages ? ["awake", "rem", "light", "deep"].map((type) => `<div class="watch-summary-metric watch-sleep-phase" style="--phase-color:${sleepPhases[type].color}"><span class="sleep-phase-name"><i></i>${sleepPhases[type].label}</span><strong>${sleepPhaseDuration(summary, type) == null ? "—" : hoursLabel(summary.totals[type])}</strong></div>`).join("") : '<p class="watch-caption">Fases no disponibles.</p>'}<p class="watch-caption">${summary.complete ? summary.awakenings + " despertares intermedios · " : ""}Origen simulado</p></div>`
  );
}
