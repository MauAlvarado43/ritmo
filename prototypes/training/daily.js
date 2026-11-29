"use strict";

// Daily demo records and deterministic summaries. No import or sensor is simulated here.
const localDay = (at = Date.now()) => {
  const d = new Date(at);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
};
const localTime = (at = Date.now()) =>
  new Date(at).toLocaleTimeString("es-MX", {
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  });
function defaultMenus() {
  return [
    {
      id: "breakfast",
      name: "Avena, yogur y fruta",
      kcal: 510,
      protein: 28,
      carbs: 65,
      fat: 15,
    },
    {
      id: "lunch",
      name: "Pollo, arroz y verduras",
      kcal: 680,
      protein: 48,
      carbs: 80,
      fat: 18,
    },
    {
      id: "snack",
      name: "Sándwich de pavo",
      kcal: 360,
      protein: 25,
      carbs: 40,
      fat: 11,
    },
  ];
}
function freshDaily() {
  const today = localDay(),
    wake = new Date(`${today}T07:20`),
    bed = new Date(wake);
  bed.setDate(bed.getDate() - 1);
  bed.setHours(23, 40, 0, 0);
  return {
    sleep: [],
    meals: [
      {
        ...defaultMenus()[0],
        id: uid(),
        menuId: "breakfast",
        at: new Date(`${today}T09:00`).getTime(),
        source: "demo",
      },
    ],
    water: [
      {
        id: uid(),
        ml: 500,
        at: new Date(`${today}T10:00`).getTime(),
        source: "demo",
      },
    ],
    measures: [],
  };
}
let dailyDraft = null;
let watchEntry = null;
function dailyRecords(category, m = model("phone"), day = ui.dailyDay) {
  return (m.daily?.[category] ?? [])
    .filter((r) => localDay(r.at) === day)
    .sort((a, b) => b.at - a.at);
}
function activityToday(m) {
  const day = localDay();
  const sessions = m.history.filter((s) => localDay(s.finishedAtMs) === day);
  if (m.session && localDay(m.session.createdAtMs) === day)
    sessions.push(m.session);
  const timeMs = sessions.reduce((n, s) => n + elapsed(s, m.freezeAt), 0);
  const components = sessions
    .filter((s) => s.kind === "workout")
    .map((s) => {
      const planned = s.exercises.reduce((n, e) => n + e.target * e.reps, 0);
      const performed = s.exercises.reduce(
        (n, e) =>
          n +
          e.sets
            .slice(0, e.target)
            .reduce((sum, r) => sum + Math.min(r.reps, e.reps), 0),
        0,
      );
      return planned ? performed / planned : 0;
    });
  const score = components.length
    ? Math.round(
        (100 * components.reduce((n, r) => n + r, 0)) / components.length,
      )
    : null;
  return { timeMs, score, sessions };
}
function sleepDuration(records) {
  return sleepSummary(records).durationMs;
}
function hoursLabel(ms) {
  const minutes = Math.floor(ms / 60000);
  return `${Math.floor(minutes / 60)} h ${String(minutes % 60).padStart(2, "0")} min`;
}
function completionSections(s, side = "phone", readonly = false) {
  const pending = s.exercises.filter((e) => e.sets.length < e.target),
    done = s.exercises.filter((e) => e.sets.length >= e.target);
  const row = (e) =>
    readonly
      ? `<div class="row-card ${e.sets.length >= e.target ? "done" : ""}"><span class="row-symbol">${icon(e.sets.length >= e.target ? "check" : "dumbbell")}</span><div class="row-body"><h3>${escapeHtml(e.name)}</h3><p>${escapeHtml(e.group)}</p></div><span class="progress-count">${e.sets.length}/${e.target}</span></div>`
      : side === "watch"
        ? `<button class="watch-choice" data-action="choose" data-id="${e.id}" data-side="watch"><strong>${escapeHtml(e.name)}</strong><span>${escapeHtml(e.group)} · ${e.sets.length}/${e.target} series</span></button>`
        : rowExercise(e);
  const groups = [...new Set(pending.map((e) => e.group))];
  return (
    (side === "phone"
      ? groups
          .map(
            (g) =>
              `<p class="group-label">${escapeHtml(g)}</p>${pending
                .filter((e) => e.group === g)
                .map(row)
                .join("")}`,
          )
          .join("")
      : pending.map(row).join("")) +
    (pending.length
      ? ""
      : `<p class="${side === "watch" ? "watch-caption" : "subheading"}">Todos los ejercicios están completos.</p>`) +
    (done.length
      ? `<details class="finished-section"><summary>Terminados <span>${done.length}</span>${icon("chevron")}</summary><div>${done.map(row).join("")}</div></details>`
      : "")
  );
}
function finishedSessions(m, kind, side = "phone") {
  const completed = m.history.filter(
    (s) =>
      localDay(s.finishedAtMs) === localDay() && (!kind || s.kind === kind),
  );
  if (!completed.length) return "";
  const rows = completed
    .map((s) =>
      side === "phone"
        ? `<button class="row-card done" data-action="history-detail" data-id="${s.id}"><span class="row-symbol">${icon("check")}</span><div class="row-body"><h3>${escapeHtml(s.name)}</h3><p>${clock(s.elapsedMs)} · ${s.kind === "run" ? (s.distanceMm ? fmt(s.distanceMm / 1000000) + " km" : "Carrera guardada") : setsCount(s) + " series realizadas"}</p></div>${icon("chevron")}</button>`
        : `<div class="watch-choice completed"><strong>${escapeHtml(s.name)}</strong><span>${clock(s.elapsedMs)}${s.kind === "run" && s.distanceMm ? " · " + fmt(s.distanceMm / 1000000) + " km" : ""}</span></div>`,
    )
    .join("");
  return `<details class="finished-section"><summary>Terminados hoy <span>${completed.length}</span>${icon("chevron")}</summary><div>${rows}</div></details>`;
}
function dashboardPhone(m) {
  const stats = activityToday(m),
    day = localDay();
  const meals = dailyRecords("meals", m, day),
    sleep = dailyRecords("sleep", m, day),
    water = dailyRecords("water", m, day);
  const calories = meals.reduce((n, r) => n + r.kcal, 0),
    waterMl = water.reduce((n, r) => n + r.ml, 0);
  return (
    phoneHead("Tu día, a tu ritmo", "INICIO") +
    `<div class="screen-scroll">${statusNotice(m)}<div class="date-line">${icon("calendar")} ${dateLabel(Date.now())}</div><div class="daily-activity"><button class="daily-activity-main" data-action="activity-day"><p class="eyebrow">TIEMPO DE ACTIVIDAD</p><strong data-home-time>${clock(stats.timeMs)}</strong><span>${stats.sessions.length} ${stats.sessions.length === 1 ? "actividad" : "actividades"} hoy ${icon("chevron")}</span></button><button class="score-ring" data-action="score-info" style="--score:${stats.score ?? 0}" aria-label="Cómo se calcula el score de rendimiento"><strong data-home-score>${stats.score ?? "—"}</strong><span>Rendimiento</span></button></div>${m.session ? `<button class="resume-card" data-action="resume">${icon(m.session.kind === "run" ? "run" : "dumbbell")}<div><strong>Continuar ${escapeHtml(m.session.name)}</strong><span>${m.session.owner === "watch" ? "Registro desde el reloj" : "Tu sesión sigue activa"}</span></div>${icon("chevron")}</button>` : `<div class="home-train">${button("Vamos a entrenar", "nav", "phone", "primary", 'data-tab="train"', "play")}</div>`}<div class="section-row"><h2>Tu resumen</h2><span class="eyebrow">HOY</span></div><button class="summary-card sleep-card" data-action="daily-page" data-category="sleep">${icon("moon")}<div><span>Sueño</span><strong>${sleep.length ? sleepValueLabel(sleep) : "Sin registro"}</strong><small>${sleep.length ? "Última noche registrada" : "Esperando datos del reloj"}</small></div>${icon("chevron")}</button><button class="summary-card" data-action="daily-page" data-category="meals">${icon("food")}<div><span>Comida</span><strong>${fmt(calories)} <small>kcal</small></strong><small>${meals.length} ${meals.length === 1 ? "comida registrada" : "comidas registradas"}</small></div>${icon("chevron")}</button><button class="summary-card water-card" data-action="daily-page" data-category="water">${icon("water")}<div><span>Agua</span><strong>${fmt(waterMl)} <small>ml</small></strong><small>Meta de ejemplo: 2,000 ml</small></div>${icon("plus")}</button><div class="section-row"><h2>Más de tu día</h2></div><button class="row-card" data-action="daily-page" data-category="measures"><span class="row-symbol">${icon("measure")}</span><div class="row-body"><h3>Peso y medidas</h3><p>Registra peso y cintura por fecha</p></div>${icon("chevron")}</button></div>` +
    nav()
  );
}
function dailyPagePhone(m) {
  const category = ui.dailyCategory,
    titles = {
      sleep: "Tu sueño",
      meals: "Comida y agua",
      water: "Comida y agua",
      measures: "Peso y cintura",
    };
  const date = `<label class="daily-date">${icon("calendar")}<input type="date" id="daily-date" value="${ui.dailyDay}" aria-label="Fecha de los registros"></label>`;
  let content = "";
  if (category === "sleep") {
    const rows = dailyRecords("sleep", m);
    content = `<div class="automatic-source">${icon("check")}<div><strong>Actualizado automáticamente</strong><span>Al abrir y volver a la app · origen simulado</span></div></div>${sleepDetailPhone(rows)}${statsGraphs(
      m,
      "sleep",
      Array.from({ length: 7 }, (_, i) => demoDay(6 - i)),
    )}`;
  } else if (category === "measures") {
    const rows = dailyRecords("measures", m);
    content = `<p class="subheading">Peso y cintura en el mismo registro, con su fecha y hora.</p>${rows.map((r) => `<div class="daily-record"><div><h3>Tu medición</h3><div class="prescription"><span class="data-badge kg">${r.weightKg != null ? fmt(r.weightKg) : "—"} kg</span><span class="data-badge reps">${r.waistCm != null ? fmt(r.waistCm) : "—"} cm</span></div><p>${localTime(r.at)}</p></div><button class="icon-button" data-action="daily-edit" data-category="measures" data-id="${r.id}" aria-label="Editar peso y cintura">${icon("edit")}</button></div>`).join("") || '<p class="empty-state">Sin medidas en esta fecha.</p>'}${button("Registrar peso y cintura", "daily-add", "phone", "primary", 'data-category="measures"', "plus")}`;
  } else if (category === "water") {
    const rows = dailyRecords("water", m),
      total = rows.reduce((n, r) => n + r.ml, 0);
    content =
      nutritionTabs() +
      `<div class="daily-big-value"><span>Agua registrada</span><strong>${fmt(total)} <small>ml</small></strong></div><div class="water-presets">${[250, 500].map((ml) => button("+ " + ml + " ml", "water-quick", "phone", "secondary", `data-ml="${ml}"`)).join("")}${button("Otra cantidad", "daily-add", "phone", "secondary", 'data-category="water"')}</div>${rows.map((r) => `<div class="daily-record"><div><h3>${fmt(r.ml)} ml</h3><p>${localTime(r.at)}</p></div><button class="icon-button" data-action="daily-edit" data-category="water" data-id="${r.id}" aria-label="Editar agua">${icon("edit")}</button></div>`).join("")}`;
  } else {
    const rows = dailyRecords("meals", m),
      total = rows.reduce((n, r) => n + r.kcal, 0);
    content =
      nutritionTabs() +
      `<div class="daily-big-value"><span>Comida registrada</span><strong>${fmt(total)} <small>kcal</small></strong><small>${fmt(rows.reduce((n, r) => n + r.protein, 0))} g proteína · ${fmt(rows.reduce((n, r) => n + r.carbs, 0))} g carbos · ${fmt(rows.reduce((n, r) => n + r.fat, 0))} g grasa</small></div>${button("Registrar comida", "daily-add", "phone", "primary", 'data-category="meals"', "plus")}<div class="section-row"><h2>Tus comidas</h2></div>${rows.map((r) => `<div class="daily-record"><div><h3>${escapeHtml(r.name)}</h3><p>${localTime(r.at)} · ${fmt(r.kcal)} kcal<br>${fmt(r.protein)} P · ${fmt(r.carbs)} C · ${fmt(r.fat)} G</p></div><button class="icon-button" data-action="daily-edit" data-category="meals" data-id="${r.id}" aria-label="Editar comida ${escapeHtml(r.name)}">${icon("edit")}</button></div>`).join("") || '<p class="empty-state">Todavía no hay comidas.</p>'}`;
  }
  return (
    phoneHead(titles[category], "MI DÍA", true) +
    `<div class="screen-scroll">${date}${content}</div>` +
    nav()
  );
}
function dailyAt(day, time) {
  const at = new Date(`${day}T${time}`).getTime();
  if (!Number.isFinite(at) || localDay(at) !== day)
    throw Error("Revisa la fecha y la hora.");
  return at;
}
function beginDailyEditor(category, id, menuId) {
  const r = state.daily[category].find((r) => r.id === id);
  const menu = state.menus.find((m) => m.id === menuId);
  dailyDraft = r
    ? clone(r)
    : {
        id: uid(),
        at: dailyAt(ui.dailyDay, localTime()),
        source: "phone",
        ...(category === "meals"
          ? {
              name: menu?.name ?? "",
              kcal: menu?.kcal ?? 0,
              protein: menu?.protein ?? 0,
              carbs: menu?.carbs ?? 0,
              fat: menu?.fat ?? 0,
              menuId: menu?.id ?? null,
            }
          : category === "water"
            ? { ml: 250 }
            : category === "measures"
              ? {
                  weightKg:
                    lastMeasures().weightKg ??
                    state.measureSuggestions.weightKg,
                  waistCm:
                    lastMeasures().waistCm ?? state.measureSuggestions.waistCm,
                }
              : {}),
      };
  dailyDraft.category = category;
  dailyDraft.editing = !!r;
  ui.phoneTab = "daily-editor";
  renderPhone();
}
function dailyEditorPhone() {
  const d = dailyDraft,
    c = d.category,
    titles = {
      sleep: "Tu descanso",
      meals: "Tu comida",
      water: "Tu agua",
      measures: "Peso y cintura",
    };
  let fields = "";
  if (c === "sleep")
    fields = `<div class="number-grid"><label>Te dormiste<input id="sleep-start" type="time" value="${d.start ? localTime(d.start) : "23:00"}"></label><label>Despertaste<input id="sleep-end" type="time" value="${d.end ? localTime(d.end) : "07:00"}"></label></div><p class="subheading">La fecha corresponde al despertar. Si te dormiste más tarde que la hora de despertar, se usa la noche anterior.</p>`;
  if (c === "meals")
    fields = `<label>Usar un menú<select id="meal-menu"><option value="">Comida personalizada</option>${state.menus.map((menu) => `<option value="${menu.id}" ${d.menuId === menu.id ? "selected" : ""}>${escapeHtml(menu.name)}</option>`).join("")}</select></label><label>Nombre de la comida<input id="meal-name" value="${escapeHtml(d.name)}" placeholder="Ej. Pollo con arroz" maxlength="80"></label><label>Energía (kcal)<input id="meal-kcal" inputmode="decimal" value="${d.kcal}"></label><div class="macro-fields"><label>Proteína (g)<input id="meal-protein" inputmode="decimal" value="${d.protein}"></label><label>Carbos (g)<input id="meal-carbs" inputmode="decimal" value="${d.carbs}"></label><label>Grasa (g)<input id="meal-fat" inputmode="decimal" value="${d.fat}"></label></div>`;
  if (c === "water")
    fields = `<label>Cantidad (ml)<input id="water-ml" inputmode="numeric" value="${d.ml}"></label>`;
  if (c === "measures")
    fields = `<div class="number-grid"><label>Peso (kg)<input id="measure-weight" inputmode="decimal" value="${d.weightKg ?? ""}"></label><label>Cintura (cm)<input id="measure-waist" inputmode="decimal" value="${d.waistCm ?? ""}"></label></div><p class="subheading">Confirma ambos valores. Se guardan juntos en esta fecha.</p>`;
  return (
    phoneHead(titles[c], "REGISTRO", true) +
    `<div class="screen-scroll form-screen"><div class="number-grid"><label>Fecha<input id="entry-date" type="date" value="${localDay(d.at)}"></label>${c !== "sleep" ? `<label>Hora<input id="entry-time" type="time" value="${localTime(d.at)}"></label>` : ""}</div>${fields}${d.editing ? '<button class="text-link delete-link" data-action="daily-delete-prompt">Eliminar este registro</button>' : ""}<p id="daily-error" class="form-error" role="alert"></p></div><div class="screen-actions">${button("Guardar registro", "daily-save", "phone", "primary", "", "check")}</div>`
  );
}
function storeDaily(category, record, side) {
  const rows = state.daily[category],
    i = rows.findIndex((r) => r.id === record.id);
  if (i < 0) rows.push(record);
  else rows[i] = record;
  if (!state.connected && side === "phone" && state.phoneShadow)
    state.phoneShadow.daily = clone(state.daily);
  persist();
}
function saveDailyEditor() {
  const c = dailyDraft.category,
    day = $("#entry-date").value;
  const r = {
    id: dailyDraft.id,
    at: dailyAt(
      day,
      c === "sleep" ? $("#sleep-end").value : $("#entry-time").value,
    ),
    source: "phone",
  };
  if (c === "sleep") {
    r.end = r.at;
    r.start = dailyAt(day, $("#sleep-start").value);
    if (r.start >= r.end) {
      const previous = new Date(r.start);
      previous.setDate(previous.getDate() - 1);
      r.start = previous.getTime();
    }
    if (r.end - r.start < 60000) throw Error("Revisa el horario de sueño.");
  }
  if (c === "meals") {
    r.name = $("#meal-name").value.trim();
    if (!r.name) throw Error("Escribe el nombre de la comida.");
    for (const field of ["kcal", "protein", "carbs", "fat"])
      r[field] = number($("#meal-" + field).value, 10000);
    r.menuId = dailyDraft.menuId;
  }
  if (c === "water") r.ml = number($("#water-ml").value, 10000, 1);
  if (c === "measures") {
    r.weightKg = number($("#measure-weight").value, 500, 1);
    r.waistCm = number($("#measure-waist").value, 300, 1);
  }
  storeDaily(c, r, "phone");
  ui.dailyDay = day;
  ui.dailyCategory = c;
  ui.phoneTab = "daily";
  dailyDraft = null;
  saveState();
  notify("Registro guardado en la fecha elegida.");
}
function handleDailyAction(action, target, side) {
  switch (action) {
    case "daily-page":
      ui.dailyCategory = target.dataset.category;
      ui.dailyDay = localDay();
      ui.phoneTab = "daily";
      renderPhone();

      return true;
    case "daily-add":
      beginDailyEditor(target.dataset.category, undefined, target.dataset.menu);
      return true;
    case "daily-edit":
      beginDailyEditor(target.dataset.category, target.dataset.id);
      return true;
    case "daily-save":
      saveDailyEditor();
      return true;
    case "water-quick":
      storeDaily(
        "water",
        {
          id: uid(),
          ml: Number(target.dataset.ml),
          at: dailyAt(ui.dailyDay, localTime()),
          source: "phone",
        },
        "phone",
      );
      saveState();
      notify("Agua registrada.");
      return true;
    case "daily-delete-prompt":
      openEditor(
        "¿Eliminar este registro?",
        "<p>Se elimina únicamente este registro de la demo.</p>",
        button("Eliminar registro", "daily-delete", "phone", "danger") +
          button("Conservar", "close-dialog", "phone", "secondary"),
      );
      return true;
    case "daily-delete": {
      const c = dailyDraft.category;
      state.daily[c] = state.daily[c].filter((r) => r.id !== dailyDraft.id);
      if (!state.connected && state.phoneShadow)
        state.phoneShadow.daily = clone(state.daily);
      ui.dailyCategory = c;
      ui.phoneTab = "daily";
      dailyDraft = null;
      closeEditor();
      saveState();
      return true;
    }
    case "score-info":
      openEditor(
        "Rendimiento de rutinas",
        "<p>Score de 0 a 100 sobre las reps realizadas respecto a las previstas en tus rutinas de hoy.</p><p>Cada serie aporta hasta las reps previstas y se consideran las series planificadas. Las extras se conservan en tus registros.</p><p>Las carreras aportan tiempo y distancia al resumen. Su duración no determina el score. Sin rutinas registradas se muestra —.</p>",
        button("Entendido", "close-dialog"),
      );
      return true;
    default:
      return false;
  }
}
document.addEventListener("change", (event) => {
  if (event.target.id === "daily-date") {
    ui.dailyDay = event.target.value || localDay();
    renderPhone();
  }
});
