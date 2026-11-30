"use strict";

const graphColors = {
  activity: "#c3a0ff",
  running: "#a8dcc4",
  sleep: "#96b4ff",
  weight: "#d4a5ff",
  waist: "#84d8c0",
  food: "#efb78d",
  water: "#8acfe8",
  pulse: "#ee9fbe",
};
function pointChart(title, series, unit, kind = "line", format = fmt) {
  const width = 320,
    height = 160,
    left = 34,
    right = 12,
    top = 18,
    bottom = 28;
  const valid = series
    .flatMap((s) => s.points.map((p) => p.value))
    .filter((v) => v != null && Number.isFinite(v));
  if (!valid.length)
    return `<section class="chart-card"><div class="chart-title"><h3>${escapeHtml(title)}</h3><span>${escapeHtml(unit)}</span></div><p class="empty-state">Sin registros en este período.</p></section>`;
  const minimum = kind === "bar" ? 0 : Math.floor(Math.min(...valid) * 0.9),
    maximum = Math.max(minimum + 1, Math.ceil(Math.max(...valid) * 1.08));
  const length = Math.max(...series.map((s) => s.points.length)),
    x = (i) =>
      left +
      (length === 1
        ? (width - left - right) / 2
        : (i * (width - left - right)) / (length - 1)),
    y = (v) =>
      top + ((maximum - v) / (maximum - minimum)) * (height - top - bottom);
  let svg = "";
  for (let i = 0; i < 3; i++) {
    const v = minimum + ((maximum - minimum) * i) / 2;
    svg += `<path class="chart-grid" d="M${left} ${y(v)}H${width - right}"/><text class="chart-axis" x="${left - 7}" y="${y(v) + 3}" text-anchor="end">${escapeHtml(fmt(v))}</text>`;
  }
  series.forEach((s) => {
    if (kind === "line") {
      let d = "",
        open = false;
      s.points.forEach((p, i) => {
        if (p.value == null) {
          open = false;
          return;
        }
        d += `${open ? "L" : "M"}${x(i)} ${y(p.value)} `;
        open = true;
      });
      svg += `<path d="${d}" fill="none" stroke="${s.color}" stroke-width="2.5"/>`;
    }
    s.points.forEach((p, i) => {
      if (p.value == null) return;
      const extra = `role="button" tabindex="0" data-action="chart-point" data-label="${escapeHtml(p.label)}" data-value="${escapeHtml(format(p.value))}" data-unit="${escapeHtml(unit)}" data-series="${escapeHtml(s.name)}" aria-label="${escapeHtml(s.name + ", " + p.label + ": " + format(p.value) + " " + unit)}"`;
      if (kind === "bar") {
        const barWidth = Math.max(
          3,
          Math.min(16, ((width - left - right) / length) * 0.6),
        );
        svg += `<rect class="chart-mark" x="${x(i) - barWidth / 2}" y="${y(p.value)}" width="${barWidth}" height="${height - bottom - y(p.value)}" rx="3" fill="${s.color}" ${extra}/>`;
      } else
        svg += `<circle class="chart-mark" cx="${x(i)}" cy="${y(p.value)}" r="4" fill="${s.color}" ${extra}/>`;
    });
  });
  const first = series[0].points;
  [
    ...new Set([0, Math.floor((first.length - 1) / 2), first.length - 1]),
  ].forEach(
    (i) =>
      (svg += `<text class="chart-axis" x="${x(i)}" y="${height - 6}" text-anchor="middle">${escapeHtml(first[i]?.tick ?? first[i]?.label ?? "")}</text>`),
  );
  return `<section class="chart-card"><div class="chart-title"><h3>${escapeHtml(title)}</h3><span>${escapeHtml(unit)}</span></div><svg class="data-chart" viewBox="0 0 ${width} ${height}" aria-label="${escapeHtml(title)}">${svg}</svg><div class="chart-legend">${series.map((s) => `<span><i style="background:${s.color}"></i>${escapeHtml(s.name)}</span>`).join("")}</div><p class="chart-readout" role="status">Toca un punto para ver el dato.</p></section>`;
}
function statsDays() {
  return Array.from({ length: ui.statsPeriod }, (_, i) =>
    demoDay(ui.statsPeriod - 1 - i),
  );
}
function dailyPoints(days, value) {
  return days.map((day) => ({
    label: new Date(`${day}T12:00`).toLocaleDateString("es-MX", {
      day: "numeric",
      month: "short",
    }),
    tick: new Date(`${day}T12:00`).toLocaleDateString("es-MX", {
      day: "numeric",
      month: "short",
    }),
    day,
    value: value(day),
  }));
}
function statsGraphs(m, category = ui.statsCategory, days = statsDays()) {
  const records = (c, day) =>
    (m.daily[c] ?? []).filter((r) => localDay(r.at) === day);
  const activities = (day) =>
    m.history.filter((s) => localDay(s.finishedAtMs) === day);
  const makeSeries = (name, color, values) => ({
    name,
    color,
    points: dailyPoints(days, values),
  });
  const chart = (title, name, color, unit, fn, kind) =>
    pointChart(title, [makeSeries(name, color, fn)], unit, kind);
  if (category === "activity")
    return (
      chart(
        "Tiempo de ejercicio",
        "Actividad",
        graphColors.activity,
        "min",
        (day) => {
          const ss = activities(day);
          return ss.length
            ? ss.reduce((n, s) => n + s.elapsedMs / 60000, 0)
            : null;
        },
        "bar",
      ) +
      chart(
        "Volumen de fuerza",
        "Carga × repeticiones",
        graphColors.activity,
        "lb·repetición",
        (day) => {
          const ss = activities(day).filter((s) => s.kind === "workout");
          return ss.length
            ? ss
                .flatMap((s) => s.exercises)
                .flatMap((e) => e.sets)
                .reduce((n, r) => n + (r.reps * r.milliLb) / 1000, 0)
            : null;
        },
      )
    );
  if (category === "running")
    return (
      chart(
        "Distancia por día",
        "Carrera",
        graphColors.running,
        "km",
        (day) => {
          const ss = activities(day).filter((s) => s.kind === "run");
          return ss.length
            ? ss.reduce((n, s) => n + (s.distanceMm ?? 0) / 1000000, 0)
            : null;
        },
        "bar",
      ) +
      chart(
        "Tiempo corriendo",
        "Carrera",
        graphColors.running,
        "min",
        (day) => {
          const ss = activities(day).filter((s) => s.kind === "run");
          return ss.length
            ? ss.reduce((n, s) => n + s.elapsedMs / 60000, 0)
            : null;
        },
      )
    );
  if (category === "sleep")
    return (
      pointChart(
        "Duración de sueño",
        [
          makeSeries("Dormido confirmado", graphColors.sleep, (day) => {
            const summary = sleepSummary(records("sleep", day));
            return summary.hasStages ? summary.asleepMs / 3600000 : null;
          }),
          makeSeries(
            "Solo horario · sin fases",
            sleepPhases.unknown.color,
            (day) => {
              const summary = sleepSummary(records("sleep", day));
              return !summary.hasStages && summary.totalMs
                ? summary.totalMs / 3600000
                : null;
            },
          ),
        ],
        "h",
      ) +
      pointChart(
        "Tiempo por fase",
        ["awake", "rem", "light", "deep"].map((type) =>
          makeSeries(sleepPhases[type].label, sleepPhases[type].color, (day) => {
            const summary = sleepSummary(records("sleep", day));
            const ms = sleepPhaseDuration(summary, type);
            return ms == null ? null : ms / 60000;
          }),
        ),
        "min",
      )
    );
  if (category === "measures")
    return (
      chart("Peso registrado", "Peso", graphColors.weight, "kg", (day) => {
        const rows = records("measures", day)
          .filter((r) => r.weightKg != null)
          .sort((a, b) => b.at - a.at);
        return rows[0]?.weightKg ?? null;
      }) +
      chart("Cintura registrada", "Cintura", graphColors.waist, "cm", (day) => {
        const rows = records("measures", day)
          .filter((r) => r.waistCm != null)
          .sort((a, b) => b.at - a.at);
        return rows[0]?.waistCm ?? null;
      })
    );
  if (category === "food")
    return (
      chart(
        "Energía por día",
        "Comida",
        graphColors.food,
        "kcal",
        (day) => {
          const rows = records("meals", day);
          return rows.length ? rows.reduce((n, r) => n + r.kcal, 0) : null;
        },
        "bar",
      ) +
      pointChart(
        "Macros registrados",
        [
          ["protein", "Proteína", graphColors.activity],
          ["carbs", "Carbos", graphColors.food],
          ["fat", "Grasa", graphColors.waist],
        ].map(([key, name, color]) =>
          makeSeries(name, color, (day) => {
            const rows = records("meals", day);
            return rows.length ? rows.reduce((n, r) => n + r[key], 0) : null;
          }),
        ),
        "g",
      )
    );
  if (category === "water")
    return chart(
      "Agua registrada",
      "Agua",
      graphColors.water,
      "ml",
      (day) => {
        const rows = records("water", day);
        return rows.length ? rows.reduce((n, r) => n + r.ml, 0) : null;
      },
      "bar",
    );
  return chart(
    "Pulso durante actividad",
    "Pulso",
    graphColors.pulse,
    "lpm",
    (day) => {
      const samples = activities(day).flatMap((s) => s.heartRateSamples ?? []);
      return samples.length
        ? samples.reduce((n, r) => n + r.bpm, 0) / samples.length
        : null;
    },
  );
}
const statsTypes = [
  ["activity", "Ejercicio"],
  ["running", "Carrera"],
  ["sleep", "Sueño"],
  ["measures", "Medidas"],
  ["food", "Comida"],
  ["water", "Agua"],
  ["pulse", "Pulso"],
];
function statsPhone(m) {
  return (
    phoneHead("Tus estadísticas", "PROGRESO") +
    `<div class="screen-scroll"><div class="stats-top"><span class="pill">Registros locales · ejemplo</span><button class="text-link" data-action="calendar-open">${icon("calendar")} Calendario</button></div><nav class="section-tabs" aria-label="Período">${[7, 30, 90].map((n) => `<button class="${n === ui.statsPeriod ? "selected" : ""}" data-action="stats-period" data-value="${n}">${n} días</button>`).join("")}</nav><div class="stats-types" role="group" aria-label="Tipo de dato">${statsTypes.map(([key, name]) => `<button class="${key === ui.statsCategory ? "selected" : ""}" data-action="stats-type" data-category="${key}">${name}</button>`).join("")}</div>${statsGraphs(m)}<p class="source-note">Cada punto corresponde a registros de ejemplo. Los días sin registros quedan vacíos.</p></div>` +
    nav()
  );
}
function activityCard(s) {
  const samples = s.heartRateSamples ?? [],
    avg = samples.length
      ? Math.round(samples.reduce((n, p) => n + p.bpm, 0) / samples.length)
      : null;
  return `<button class="row-card activity-card" data-action="activity-open" data-id="${s.id}"><span class="row-symbol">${icon(s.kind === "run" ? "run" : "dumbbell")}</span><div class="row-body"><h3>${escapeHtml(s.name)}</h3><p>${localTime(s.createdAtMs)} · ${clock(s.elapsedMs)}${s.kind === "run" && s.distanceMm ? " · " + fmt(s.distanceMm / 1000000) + " km" : ""}</p><div class="activity-badges"><span class="data-badge series">${s.kind === "run" ? "Carrera" : setsCount(s) + " series"}</span><span class="data-badge pulse">${avg ? avg + " lpm" : "Sin pulso"}</span></div></div>${icon("chevron")}</button>`;
}
function activityDayPhone(m) {
  const day = ui.activityDay,
    sessions = m.history.filter((s) => localDay(s.finishedAtMs) === day);
  return (
    phoneHead("Tu actividad", "DETALLE DEL DÍA", true) +
    `<div class="screen-scroll"><label class="daily-date">${icon("calendar")}<input id="activity-date" type="date" value="${day}" aria-label="Día de actividad"></label>${m.session && localDay(m.session.createdAtMs) === day ? `<button class="resume-card" data-action="resume">${icon("play")}<div><strong>${escapeHtml(m.session.name)}</strong><span>Sesión en curso</span></div>${icon("chevron")}</button>` : ""}${sessions.map(activityCard).join("") || '<p class="empty-state">Sin actividades guardadas en esta fecha.</p>'}</div>` +
    nav()
  );
}
function minutePulse(s, exerciseId) {
  const bins = new Map();
  for (const sample of s.heartRateSamples ?? []) {
    if (exerciseId && sample.exerciseId !== exerciseId) continue;
    const minute = Math.floor(sample.offsetMs / 60000);
    const list = bins.get(minute) ?? [];
    list.push(sample.bpm);
    bins.set(minute, list);
  }
  return Array.from(
    { length: Math.max(1, Math.ceil(s.elapsedMs / 60000)) },
    (_, i) => ({
      label: `Minuto ${i + 1}`,
      tick: String(i + 1),
      value: bins.has(i)
        ? bins.get(i).reduce((n, v) => n + v, 0) / bins.get(i).length
        : null,
    }),
  );
}
function activityDetailPhone(s) {
  const points = minutePulse(s, ui.activityExercise),
    samples = (s.heartRateSamples ?? []).filter(
      (p) => !ui.activityExercise || p.exerciseId === ui.activityExercise,
    ),
    avg = samples.length
      ? samples.reduce((n, p) => n + p.bpm, 0) / samples.length
      : null;
  const exerciseOptions = s.exercises
    .map(
      (e) =>
        `<option value="${e.id}" ${ui.activityExercise === e.id ? "selected" : ""}>${escapeHtml(e.name)}</option>`,
    )
    .join("");
  return (
    phoneHead(
      "Detalle de actividad",
      s.kind === "run" ? "CARRERA" : "ENTRENAMIENTO",
      true,
    ) +
    `<div class="screen-scroll"><div class="activity-detail-title"><h2>${escapeHtml(s.name)}</h2><p>${dateLabel(s.finishedAtMs)} · ${localTime(s.createdAtMs)}${s.source === "demo" ? " · <span>Ejemplo</span>" : ""}</p></div><div class="metrics-grid"><div class="metric"><span>Tiempo activo</span><strong style="font-size:24px">${clock(s.elapsedMs)}</strong></div><div class="metric"><span>${s.kind === "run" ? "Distancia" : "Series"}</span><strong>${s.kind === "run" ? (s.distanceMm ? fmt(s.distanceMm / 1000000) : "—") : setsCount(s)}</strong><small>${s.kind === "run" ? "km" : "realizadas"}</small></div><div class="metric"><span>Pulso medio</span><strong>${avg ? fmt(avg) : "—"}</strong><small>lpm · muestras registradas</small></div><div class="metric"><span>${s.kind === "run" ? "Ritmo medio" : "Pulso máximo"}</span><strong>${s.kind === "run" ? (s.distanceMm ? pace(s) : "—") : samples.length ? Math.max(...samples.map((p) => p.bpm)) : "—"}</strong><small>${s.kind === "run" ? "min / km" : "lpm"}</small></div></div>${s.kind === "workout" ? `<label class="exercise-filter">Pulso por ejercicio<select id="activity-exercise"><option value="">Todos los ejercicios</option>${exerciseOptions}</select></label>` : ""}${pointChart("Frecuencia por minuto", [{ name: ui.activityExercise ? (s.exercises.find((e) => e.id === ui.activityExercise)?.name ?? "Pulso") : "Pulso", color: graphColors.pulse, points }], "lpm")}${!samples.length ? '<p class="source-note">Esta actividad no tiene lecturas de frecuencia cardiaca. No se calculan valores estimados.</p>' : `<p class="source-note">Media de las muestras de cada minuto.${s.source === "demo" ? " Datos de pulso de ejemplo." : ""}</p>`}${
      s.kind === "workout"
        ? `<div class="section-row"><h2>Por ejercicio</h2></div>${s.exercises
            .filter((e) => e.sets.length)
            .map((e) => {
              const hr = (s.heartRateSamples ?? []).filter(
                (p) => p.exerciseId === e.id,
              );
              return `<article class="exercise-detail-card"><h3>${escapeHtml(e.name)}</h3><div class="prescription"><span class="data-badge series">${e.sets.length} series</span><span class="data-badge reps">${e.sets.reduce((n, r) => n + r.reps, 0)} repeticiones</span><span class="data-badge pulse">${hr.length ? fmt(hr.reduce((n, p) => n + p.bpm, 0) / hr.length) + " lpm" : "Sin pulso"}</span></div><details><summary>Ver series</summary><div class="completed-sets">${setRows(e, false)}</div></details></article>`;
            })
            .join("")}`
        : ""
    }</div>` +
    nav()
  );
}
function dayHasData(m, day) {
  return (
    m.history.some((s) => localDay(s.finishedAtMs) === day) ||
    Object.values(m.daily).some((rows) =>
      rows.some((r) => localDay(r.at) === day),
    )
  );
}
function calendarPhone(m) {
  const base = new Date(`${ui.calendarMonth}T12:00`),
    year = base.getFullYear(),
    month = base.getMonth(),
    offset = (new Date(year, month, 1).getDay() + 6) % 7,
    days = new Date(year, month + 1, 0).getDate(),
    label = base.toLocaleDateString("es-MX", {
      month: "long",
      year: "numeric",
    });
  const date = ui.calendarDay,
    activities = m.history.filter((s) => localDay(s.finishedAtMs) === date),
    meals = dailyRecords("meals", m, date),
    sleep = dailyRecords("sleep", m, date),
    water = dailyRecords("water", m, date),
    measures = dailyRecords("measures", m, date);
  return (
    phoneHead("Tu calendario", "PROGRESO", true) +
    `<div class="screen-scroll"><div class="month-navigation"><button class="icon-button" data-action="calendar-month" data-delta="-1" aria-label="Mes anterior">${icon("arrow")}</button><h2>${label}</h2><button class="icon-button" data-action="calendar-month" data-delta="1" aria-label="Mes siguiente">${icon("chevron")}</button></div><div class="calendar calendar-v3">${["Lu", "Ma", "Mi", "Ju", "Vi", "Sá", "Do"].map((d) => `<span class="week-day">${d}</span>`).join("")}${Array.from({ length: offset }, () => '<span aria-hidden="true"></span>').join("")}${Array.from(
      { length: days },
      (_, i) => {
        const day = `${year}-${String(month + 1).padStart(2, "0")}-${String(i + 1).padStart(2, "0")}`;
        return `<button class="${day === date ? "selected" : ""} ${day === localDay() ? "today" : ""}" data-action="calendar-day" data-day="${day}" aria-label="${i + 1} de ${label}"><span>${i + 1}</span>${dayHasData(m, day) ? '<i class="calendar-dot"></i>' : ""}</button>`;
      },
    ).join(
      "",
    )}</div><p class="calendar-key"><i></i> Día con registros</p><div class="section-row"><h2>${dateLabel(new Date(date + "T12:00").getTime())}</h2></div>${activities.map(activityCard).join("")}<div class="day-summary-grid"><div><span>Sueño</span><strong>${sleep.length ? sleepValueLabel(sleep) : "—"}</strong></div><div><span>Comida</span><strong>${meals.length ? fmt(meals.reduce((n, r) => n + r.kcal, 0)) + " kcal" : "—"}</strong></div><div><span>Agua</span><strong>${water.length ? fmt(water.reduce((n, r) => n + r.ml, 0)) + " ml" : "—"}</strong></div><div><span>Medidas</span><strong>${measures[0] ? `${measures[0].weightKg ?? "—"} kg · ${measures[0].waistCm ?? "—"} cm` : "—"}</strong></div></div>${button("Ver registros del día", "calendar-records", "phone", "secondary")}</div>` +
    nav()
  );
}
function handleAnalyticsAction(action, target) {
  switch (action) {
    case "stats-type":
      ui.statsCategory = target.dataset.category;
      renderPhone();
      return true;
    case "stats-period":
      ui.statsPeriod = Number(target.dataset.value);
      renderPhone();
      return true;
    case "chart-point": {
      const chart = target.closest(".chart-card");
      chart.querySelector(".chart-readout").textContent =
        `${target.dataset.label} · ${target.dataset.series}: ${target.dataset.value} ${target.dataset.unit}`;
      return true;
    }
    case "activity-day":
      ui.activityDay = localDay();
      ui.activityDayOrigin = "today";
      ui.phoneTab = "activity-day";
      renderPhone();
      return true;
    case "activity-open":
    case "history-detail":
      ui.activityOrigin = ui.phoneTab;
      ui.historyId = target.dataset.id;
      ui.activityExercise = "";
      ui.phoneTab = "activity-detail";
      renderPhone();
      return true;
    case "calendar-open":
      ui.calendarMonth = localDay().slice(0, 8) + "01";
      ui.calendarDay = localDay();
      ui.phoneTab = "calendar";
      renderPhone();
      return true;
    case "calendar-month": {
      const d = new Date(`${ui.calendarMonth}T12:00`);
      d.setMonth(d.getMonth() + Number(target.dataset.delta));
      ui.calendarMonth = localDay(d.getTime());
      ui.calendarDay =
        ui.calendarMonth.slice(0, 7) === localDay().slice(0, 7)
          ? localDay()
          : ui.calendarMonth;
      renderPhone();
      return true;
    }
    case "calendar-day":
      ui.calendarDay = target.dataset.day;
      renderPhone();
      return true;
    case "calendar-records":
      ui.activityDay = ui.calendarDay;
      ui.activityDayOrigin = "calendar";
      ui.phoneTab = "activity-day";
      renderPhone();
      return true;
    default:
      return false;
  }
}
document.addEventListener("change", (event) => {
  if (event.target.id === "activity-exercise") {
    ui.activityExercise = event.target.value;
    renderPhone();
  }
  if (event.target.id === "activity-date") {
    ui.activityDay = event.target.value;
    renderPhone();
  }
});
document.addEventListener("keydown", (event) => {
  if (
    event.target.matches(".chart-mark") &&
    ["Enter", " "].includes(event.key)
  ) {
    event.preventDefault();
    event.target.dispatchEvent(new MouseEvent("click", { bubbles: true }));
  }
});
