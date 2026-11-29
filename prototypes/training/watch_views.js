"use strict";

// Fixed logical face with generous touch targets; the preview scales as a whole.
function fitWatchPreview() {
  const frame = $(".watch-frame"),
    face = $("#watch");
  if (frame && face)
    face.style.setProperty("--watch-scale", (frame.clientWidth - 20) / 320);
}
window.addEventListener("resize", fitWatchPreview);
function watchHead(s, back = false) {
  const owner = s?.owner === "watch";
  const subtitle = s?.name;
  const backAction = ui.watchOverlay
    ? "watch-back"
    : s?.kind === "workout" && s.phase !== "pick"
      ? "choose-screen"
      : "watch-home";
  const special = ui.watchMeasureField ? "watch-measure-back" : null;
  return `<header class="watch-head watch-head-v3">${s || back ? `<button class="watch-back-large" data-action="${special ?? (owner ? backAction : "watch-home")}" data-side="watch" aria-label="${owner && backAction === "choose-screen" ? "Volver a elegir ejercicio" : "Volver en el reloj"}">${icon("arrow")}</button>` : ""}<div class="watch-clock-copy">${s ? `<span class="watch-subtitle">${escapeHtml(subtitle)}</span><span class="watch-time" data-clock="watch">${clock(elapsed(s, model("watch").freezeAt))}</span>` : '<span class="watch-brand">RITMO</span>'}</div></header>`;
}
function watchFooter(s, primary = "", controls = true) {
  const owner = s?.owner === "watch";
  return `<footer class="watch-footer watch-footer-v3 ${owner && controls ? "with-controls" : "single-action"}">${primary ? `<div class="watch-main-action">${primary}</div>` : ""}${owner && controls ? `<div class="watch-controls-large"><button data-action="pause" data-side="watch" aria-label="${s.running ? "Pausar" : "Continuar"} sesión">${icon(s.running ? "pause" : "play")}<span>${s.running ? "Pausa" : "Continuar"}</span></button><button class="stop-control" data-action="watch-finish" aria-label="Finalizar sesión">${icon("stop")}<span>Finalizar</span></button></div>` : ""}</footer>`;
}
function watchHome(m) {
  const s = m.session;
  return (
    watchHead(null) +
    `<div class="watch-body watch-menu-body"><button class="watch-summary-button" data-action="watch-summary"><strong>${Math.round(activityToday(m).timeMs / 60000)} min de actividad</strong><span>Ver resumen de hoy ${icon("chevron")}</span></button>${s ? `<button class="watch-choice resume-watch" data-action="watch-resume"><strong>Continuar ${escapeHtml(s.name)}</strong><span>${s.owner === "watch" ? "Sesión activa" : "Sesión del celular"}</span></button>` : ""}${[
      ["Entrenar", "dumbbell", "watch-routines", ""],
      ["Correr", "run", "start-run", ""],
      ["Medidas", "measure", "watch-daily", "measures"],
      ["Comida", "food", "watch-daily", "meals"],
      ["Agua", "water", "watch-daily", "water"],
    ]
      .map(
        ([title, symbol, action, category]) =>
          `<button class="watch-activity" data-action="${action}" data-category="${category}" data-side="watch">${icon(symbol)}<span>${title}</span>${icon("chevron")}</button>`,
      )
      .join(
        "",
      )}${!state.connected ? '<p class="watch-offline">Guardado local · sin enlace de demo</p>' : ""}</div>`
  );
}
function watchSummary(m) {
  const stats = activityToday(m),
    day = localDay(),
    sleep = dailyRecords("sleep", m, day),
    meals = dailyRecords("meals", m, day),
    water = dailyRecords("water", m, day);
  return (
    watchHead(null, true) +
    `<div class="watch-body watch-menu-body"><h2>Hoy, a tu ritmo</h2><div class="watch-summary-metric"><span>Actividad</span><strong>${Math.round(stats.timeMs / 60000)} min</strong></div><button class="watch-summary-metric watch-summary-sleep" data-action="watch-sleep"><span>Sueño</span><strong>${sleep.length ? sleepValueLabel(sleep) : "—"}</strong><small>Ver fases ${icon("chevron")}</small></button><div class="watch-summary-metric"><span>Comida</span><strong>${fmt(meals.reduce((n, r) => n + r.kcal, 0))} kcal</strong></div><div class="watch-summary-metric"><span>Agua</span><strong>${fmt(water.reduce((n, r) => n + r.ml, 0))} ml</strong></div></div>`
  );
}
function watchDailyView(m) {
  const category = ui.watchOverlay;
  if (category === "meals" && !watchEntry)
    return (
      watchHead(null, true) +
      `<div class="watch-body watch-menu-body"><h2>¿Qué comiste?</h2>${m.menus.map((menu) => `<button class="watch-choice" data-action="watch-meal-select" data-menu="${menu.id}"><strong>${escapeHtml(menu.name)}</strong><span>${menu.kcal} kcal por porción</span></button>`).join("") || '<p class="watch-caption">Crea un menú en el celular.</p>'}</div>`
    );
  if (category === "water" && !watchEntry)
    watchEntry = { category: "water", value: 250 };
  if (category === "measures" && !watchEntry) {
    const last = lastMeasures(m);
    watchEntry = {
      category: "measures",
      weightKg: last.weightKg ?? state.measureSuggestions.weightKg,
      waistCm: last.waistCm ?? state.measureSuggestions.waistCm,
    };
  }
  const d = watchEntry;
  if (!d) return "";
  if (d.category === "measures" && !ui.watchMeasureField)
    return (
      watchHead(null, true) +
      `<div class="watch-body"><h2>Peso y cintura</h2><div class="watch-paired-measures"><button data-action="watch-measure-field" data-field="weightKg"><span>Peso</span><strong>${fmt(d.weightKg)} kg</strong>${icon("edit")}</button><button data-action="watch-measure-field" data-field="waistCm"><span>Cintura</span><strong>${fmt(d.waistCm)} cm</strong>${icon("edit")}</button></div></div>` +
      watchFooter(
        null,
        button(
          "Guardar ambas",
          "watch-entry-save",
          "watch",
          "primary",
          "",
          "check",
        ),
      )
    );
  const field = ui.watchMeasureField,
    value =
      d.category === "meals"
        ? d.portions
        : d.category === "measures"
          ? d[field]
          : d.value,
    unit =
      d.category === "meals"
        ? "porciones"
        : d.category === "water"
          ? "ml"
          : field === "weightKg"
            ? "kg"
            : "cm";
  return (
    watchHead(null, true) +
    `<div class="watch-body watch-quick-entry"><h2>${escapeHtml(d.category === "meals" ? d.menu.name : d.category === "water" ? "Registrar agua" : field === "weightKg" ? "Tu peso" : "Tu cintura")}</h2><div class="watch-stepper"><button data-action="watch-entry-step" data-delta="-1" aria-label="Reducir cantidad">−</button><span class="watch-reps">${fmt(value)}<small>${unit}</small></span><button data-action="watch-entry-step" data-delta="1" aria-label="Aumentar cantidad">+</button></div><p class="watch-caption">${d.category === "meals" ? fmt(d.menu.kcal * d.portions) + " kcal · " : ""}Hoy · ${localTime()}</p></div>` +
    watchFooter(
      null,
      button(
        d.category === "measures" ? "Listo" : "Guardar",
        d.category === "measures" ? "watch-measure-back" : "watch-entry-save",
        "watch",
        "primary",
        "",
        "check",
      ),
    )
  );
}
function watchSetEditor(s) {
  const reps = ui.watchSetField !== "load",
    value = reps ? s.draft.reps : s.draft.milliLb / 1000;
  return (
    watchHead(s, true) +
    `<div class="watch-body"><div class="watch-edit-tabs"><button class="${reps ? "selected" : ""}" data-action="watch-set-field" data-field="reps">Repeticiones</button><button class="${reps ? "" : "selected"}" data-action="watch-set-field" data-field="load">Carga</button></div><div class="watch-stepper"><button data-action="${reps ? "repeticiones" : "watch-load-step"}" data-side="watch" data-delta="${reps ? -1 : -2500}" aria-label="Reducir ${reps ? "repeticiones" : "carga"}">−</button><span class="watch-reps">${fmt(value)}<small>${reps ? "repeticiones" : "lb"}</small></span><button data-action="${reps ? "repeticiones" : "watch-load-step"}" data-side="watch" data-delta="${reps ? 1 : 2500}" aria-label="Aumentar ${reps ? "repeticiones" : "carga"}">+</button></div></div>` +
    watchFooter(s, button("Listo", "watch-back", "watch"))
  );
}
function renderWatch() {
  const m = model("watch"),
    s = m.session,
    offline = !state.connected;
  let content;
  if (["meals", "water", "measures"].includes(ui.watchOverlay))
    content = watchDailyView(m);
  else if (ui.watchOverlay === "summary") content = watchSummary(m);
  else if (ui.watchOverlay === "sleep") content = watchSleepView(m);
  else if (ui.watchOverlay === "home" || (!s && ui.watchOverlay !== "routines"))
    content = watchHome(m);
  else if (ui.watchOverlay === "routines")
    content =
      watchHead(null, true) +
      `<div class="watch-body watch-menu-body"><h2>Elige rutina</h2>${m.templates.map((t) => `<button class="watch-choice" data-action="start" data-side="watch" data-template="${t.id}"><strong>${escapeHtml(t.name)}</strong><span>${t.exercises.length} ejercicios</span></button>`).join("") || '<p class="watch-caption">Crea una rutina en el celular.</p>'}</div>`;
  else if (s.owner !== "watch")
    content =
      watchHead(s) +
      `<div class="watch-body"><h2>Sesión del celular</h2><p class="watch-caption">${escapeHtml(s.name)}<br>Continúa con las mismas series y tiempo.</p></div>` +
      watchFooter(
        null,
        button(
          "Continuar aquí",
          "take-control",
          "watch",
          "primary",
          offline ? "disabled" : "",
        ),
      );
  else if (ui.watchOverlay === "finish")
    content =
      watchHead(s, true) +
      `<div class="watch-body"><h2>¿Terminamos?</h2><p class="watch-caption">${s.kind === "run" ? clock(elapsed(s)) + " de carrera" : setsCount(s) + " series realizadas"}<br>Después vuelves a Inicio.</p><button class="watch-secondary-wide" data-action="watch-discard">Descartar</button></div>` +
      watchFooter(
        null,
        button(
          "Guardar y terminar",
          "finish",
          "watch",
          "primary",
          s.kind === "workout" && setsCount(s) === 0 ? "disabled" : "",
          "check",
        ),
      );
  else if (ui.watchOverlay === "discard")
    content =
      watchHead(s, true) +
      `<div class="watch-body"><h2>¿Descartar?</h2><p class="watch-caption">Tu rutina se conserva.</p></div>` +
      watchFooter(
        null,
        button("Descartar sesión", "discard", "watch", "danger"),
      );
  else if (ui.watchOverlay === "set-editor" || ui.watchOverlay === "load")
    content = watchSetEditor(s);
  else if (ui.watchOverlay === "distance")
    content =
      watchHead(s, true) +
      `<div class="watch-body"><h2>Distancia</h2><div class="watch-stepper"><button data-action="watch-distance-step" data-delta="-100000" aria-label="Restar 0.1 km">−</button><span class="watch-reps">${fmt(s.distanceMm / 1000000)}<small>km</small></span><button data-action="watch-distance-step" data-delta="100000" aria-label="Sumar 0.1 km">+</button></div></div>` +
      watchFooter(s, button("Listo", "watch-back", "watch"));
  else if (s.kind === "run")
    content =
      watchHead(s) +
      `<div class="watch-body watch-run-v3"><h2>${s.running ? "Corriendo" : "En pausa"}</h2><button class="watch-distance-large" data-action="watch-distance"><strong>${s.distanceMm ? fmt(s.distanceMm / 1000000) + " km" : "Añadir distancia"}</strong>${icon("edit")}</button><p class="watch-caption">— lpm · sin sensor</p></div>` +
      watchFooter(s);
  else if (s.phase === "pick" || s.phase === "review")
    content =
      watchHead(s) +
      `<div class="watch-body watch-menu-body"><h2>Elige ejercicio</h2>${completionSections(s, "watch")}</div>` +
      watchFooter(s);
  else if (s.phase === "done")
    content =
      watchHead(s) +
      `<div class="watch-body"><h2>Ejercicio completo</h2><p class="watch-caption">${escapeHtml(exercise(s).name)} · ${exercise(s).sets.length}/${exercise(s).target}</p><button class="watch-secondary-wide" data-action="extra" data-side="watch">Serie extra</button></div>` +
      watchFooter(
        s,
        button(
          "Otro ejercicio",
          "choose-screen",
          "watch",
          "primary",
          "",
          "dumbbell",
        ),
      );
  else if (s.phase === "rest") {
    const e = exercise(s),
      last = e.sets.at(-1);
    content =
      watchHead(s) +
      `<div class="watch-body"><h2>Serie guardada</h2><p class="watch-caption">${last.reps} repeticiones · ${fmt(last.milliLb / 1000)} lb</p><strong class="watch-rest-large" data-rest="watch">${restLeft(s)} s</strong></div>` +
      watchFooter(
        s,
        button(
          "Empezar serie " + (e.sets.length + 1),
          "next-set",
          "watch",
          "primary",
          "",
          "play",
        ),
      );
  } else {
    const e = exercise(s);
    content =
      watchHead(s) +
      `<div class="watch-body watch-record"><div class="watch-exercise-heading"><h2 title="${escapeHtml(e.name)}">${escapeHtml(e.name)}</h2><span class="watch-series-count" aria-label="${s.extra ? "Serie extra" : `Serie ${e.sets.length + 1} de ${e.target}`}">${s.extra ? "Extra" : `${e.sets.length + 1}/${e.target}`}</span></div><div class="watch-reps-inline"><button data-action="reps" data-side="watch" data-delta="-1" aria-label="Reducir repeticiones">−</button><span class="watch-reps-number" aria-live="polite"><strong>${s.draft.reps}</strong><small>repeticiones</small></span><button data-action="reps" data-side="watch" data-delta="1" aria-label="Aumentar repeticiones">+</button></div><button class="watch-load-inline" data-action="watch-set-edit" data-field="load" aria-label="Editar carga"><span class="data-badge lbs">${fmt(s.draft.milliLb / 1000)} lb</span><span class="data-badge kg">${kg(s.draft.milliLb)} kg</span>${icon("edit")}</button></div>` +
      watchFooter(
        s,
        button("Guardar serie", "save", "watch", "primary", "", "check"),
      );
  }
  $("#watch").innerHTML = content;
  fitWatchPreview();
}
function handleWatchAction(action, target) {
  switch (action) {
    case "watch-sleep":
      ui.watchOverlay = "sleep";
      renderWatch();
      return true;
    case "watch-summary":
      ui.watchOverlay = "summary";
      renderWatch();
      return true;
    case "watch-set-edit":
      if (writable("watch")) {
        ui.watchSetField = target.dataset.field;
        ui.watchOverlay = "set-editor";
        renderWatch();
      }
      return true;
    case "watch-set-field":
      ui.watchSetField = target.dataset.field;
      renderWatch();
      return true;
    case "watch-daily":
      watchEntry = null;
      ui.watchMeasureField = null;
      ui.watchOverlay = target.dataset.category;
      renderWatch();
      return true;
    case "watch-meal-select": {
      const menu = model("watch").menus.find(
        (m) => m.id === target.dataset.menu,
      );
      watchEntry = { category: "meals", menu: clone(menu), portions: 1 };
      renderWatch();
      return true;
    }
    case "watch-measure-field":
      ui.watchMeasureField = target.dataset.field;
      renderWatch();
      return true;
    case "watch-measure-back":
      ui.watchMeasureField = null;
      renderWatch();
      return true;
    case "watch-entry-step": {
      const d = watchEntry,
        delta = Number(target.dataset.delta);
      if (d.category === "meals")
        d.portions = Math.max(0.5, Math.min(10, d.portions + delta * 0.5));
      else if (d.category === "water")
        d.value = Math.max(50, Math.min(10000, d.value + delta * 50));
      else {
        const field = ui.watchMeasureField;
        d[field] =
          Math.round(
            Math.max(
              1,
              Math.min(
                field === "weightKg" ? 500 : 300,
                d[field] + delta * 0.1,
              ),
            ) * 10,
          ) / 10;
      }
      renderWatch();
      return true;
    }
    case "watch-entry-save": {
      const d = watchEntry,
        r = { id: uid(), at: Date.now(), source: "watch" };
      if (d.category === "meals") {
        r.name = d.menu.name;
        r.menuId = d.menu.id;
        for (const key of ["kcal", "protein", "carbs", "fat"])
          r[key] = Math.round(d.menu[key] * d.portions * 10) / 10;
      } else if (d.category === "water") r.ml = d.value;
      else {
        r.weightKg = d.weightKg;
        r.waistCm = d.waistCm;
      }
      storeDaily(d.category, r, "watch");
      watchEntry = null;
      ui.watchMeasureField = null;
      ui.watchOverlay = "home";
      saveState();
      notify(
        state.connected
          ? "Registro guardado."
          : "Guardado local. Pendiente de enlace de demo.",
      );
      return true;
    }
    default:
      return false;
  }
}
