"use strict";

// An isolated UI demo: no bridge, real database, sensors or network calls.
const $ = (selector, root = document) => root.querySelector(selector);
const clone = (value) => JSON.parse(JSON.stringify(value));
const escapeHtml = (value) =>
  String(value).replace(
    /[&<>"']/g,
    (char) =>
      ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[
        char
      ],
  );
const uid = () =>
  globalThis.crypto?.randomUUID?.() ??
  "demo-" + Date.now() + "-" + Math.random().toString(16).slice(2);
const fmt = (value) =>
  new Intl.NumberFormat("es-MX", { maximumFractionDigits: 2 }).format(value);
const kg = (milliLb) => fmt((milliLb / 1000) * 0.45359237);
const clock = (milliseconds) => {
  const s = Math.floor(Math.max(0, milliseconds) / 1000);
  return `${String(Math.floor(s / 3600)).padStart(2, "0")}:${String(Math.floor(s / 60) % 60).padStart(2, "0")}:${String(s % 60).padStart(2, "0")}`;
};
const dateLabel = (ms) =>
  new Date(ms).toLocaleDateString("es-MX", { day: "numeric", month: "long" });
const templates = [
  {
    id: "torso",
    name: "Torso A",
    groups: "Pecho · espalda · hombros",
    exercises: [
      {
        id: "press",
        name: "Press de banca",
        group: "Pecho",
        target: 4,
        reps: 12,
        milliLb: 90000,
      },
      {
        id: "row",
        name: "Remo con barra",
        group: "Espalda",
        target: 4,
        reps: 10,
        milliLb: 80000,
      },
      {
        id: "front",
        name: "Elevaciones frontales",
        group: "Hombros",
        target: 4,
        reps: 12,
        milliLb: 20000,
      },
      {
        id: "lateral",
        name: "Elevaciones laterales",
        group: "Hombros",
        target: 4,
        reps: 12,
        milliLb: 15000,
      },
    ],
  },
  {
    id: "legs",
    name: "Pierna A",
    groups: "Piernas · glúteos",
    exercises: [
      {
        id: "squat",
        name: "Sentadilla",
        group: "Piernas",
        target: 4,
        reps: 8,
        milliLb: 135000,
      },
      {
        id: "rdl",
        name: "Peso muerto rumano",
        group: "Glúteos",
        target: 3,
        reps: 10,
        milliLb: 90000,
      },
      {
        id: "calf",
        name: "Elevación de talones",
        group: "Piernas",
        target: 3,
        reps: 15,
        milliLb: 45000,
      },
    ],
  },
];
const fresh = () => ({
  version: 1,
  templates: clone(templates),
  session: null,
  history: [],
  daily: freshDaily(),
  menus: defaultMenus(),
  connected: true,
  phoneShadow: null,
  profile: { name: "Mau", heightCm: 178 },
  measureSuggestions: { weightKg: 80, waistCm: 90 },
});
let state;
try {
  state = JSON.parse(localStorage.getItem("ritmo-ui-prototype-v1")) ?? fresh();
  if (state.version !== 1) state = fresh();
} catch {
  state = fresh();
}
state.daily ??= freshDaily();
state.menus ??= defaultMenus();
if (state.phoneShadow) {
  state.phoneShadow.daily ??= clone(state.daily);
  state.phoneShadow.menus ??= clone(state.menus);
}
normalizePrototypeData();
const ui = {
  phoneTab: "today",
  watchOverlay: null,
  historyId: null,
  historyFilter: null,
  dailyCategory: "meals",
  dailyDay: localDay(),
  statsPeriod: 30,
  statsCategory: "activity",
  calendarMonth: localDay().slice(0, 8) + "01",
  calendarDay: localDay(),
  activityDay: localDay(),
  activityOrigin: "today",
  activityDayOrigin: "today",
  activityExercise: "",
  watchMeasureField: null,
  watchSetField: "reps",
  watchNotice: "",
};
let toastTimer;
let savedActionUntil = 0;
const persist = () => {
  try {
    localStorage.setItem("ritmo-ui-prototype-v1", JSON.stringify(state));
  } catch {
    /* File URLs can restrict storage; the demo still works in memory. */
  }
};
const model = (side) => {
  if (state.connected || !state.phoneShadow) return state;
  if (side === "watch" && !state.session && !state.phoneShadow.session)
    return state;
  if (
    state.session?.owner === side ||
    state.phoneShadow.session?.owner === side
  )
    return state;
  return state.phoneShadow;
};
const elapsed = (s, at = Date.now()) =>
  s ? s.elapsedMs + (s.running ? Math.max(0, at - s.startedAtMs) : 0) : 0;
const exercise = (s) => s?.exercises.find((e) => e.id === s.selected);
const setsCount = (s) =>
  s?.exercises.reduce((n, e) => n + e.sets.length, 0) ?? 0;
const restLeft = (s) =>
  Math.max(0, 60 - Math.floor((elapsed(s) - s.restElapsedMs) / 1000));
const writable = (side) => state.session?.owner === side;
const iconPaths = {
  chart: '<path d="M4 4v16h16M8 15l4-5 4 2 4-6"/>',
  stop: '<rect x="6" y="6" width="12" height="12" rx="2"/>',
  moon: '<path d="M20 14a9 9 0 0 1-10-11 9 9 0 1 0 10 11z"/>',
  food: '<path d="M5 3v7M8 3v7M11 3v7M5 10h6M8 10v11M19 3v18M19 3c-5 0-5 10 0 10"/>',
  water: '<path d="M12 3c-3 4-7 8-7 12a7 7 0 0 0 14 0c0-4-4-8-7-12z"/>',
  measure:
    '<rect x="3" y="6" width="18" height="12" rx="3"/><path d="M7 6v5M11 6v3M15 6v5M19 6v3"/>',
  arrow: '<path d="m14 6-6 6 6 6M8 12h12"/>',
  chevron: '<path d="m9 5 7 7-7 7"/>',
  play: '<path d="m9 5 10 7-10 7z"/>',
  pause: '<path d="M9 5v14M15 5v14"/>',
  check: '<path d="m5 12 4 4L19 6"/>',
  close: '<path d="m6 6 12 12M18 6 6 18"/>',
  more: '<circle cx="5" cy="12" r="1"/><circle cx="12" cy="12" r="1"/><circle cx="19" cy="12" r="1"/>',
  watch:
    '<rect x="6" y="6" width="12" height="12" rx="4"/><path d="M9 6V2h6v4M9 18v4h6v-4M18 11h2"/>',
  phone:
    '<rect x="6" y="2" width="12" height="20" rx="3"/><path d="M10 18h4"/>',
  home: '<path d="m3 11 9-8 9 8M5 9v11h14V9M10 20v-7h4v7"/>',
  dumbbell: '<path d="m7 17 10-10M3 14l7 7M2 17l5 5M14 3l7 7M17 2l5 5"/>',
  history: '<path d="M3 10a9 9 0 1 1 1 7M3 4v6h6M12 7v6l4 2"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21v-2a8 8 0 0 1 16 0v2"/>',
  heart:
    '<path d="M20 5a5 5 0 0 0-8 1 5 5 0 0 0-8-1c-4 4 1 9 8 15 7-6 12-11 8-15z"/>',
  edit: '<path d="m14 4 6 6-10 10H4v-6zM12 6l6 6"/>',
  trash: '<path d="M3 6h18M9 6V3h6v3M5 6l1 15h12l1-15M10 10v7M14 10v7"/>',
  calendar:
    '<rect x="3" y="5" width="18" height="16" rx="3"/><path d="M7 3v4M17 3v4M3 11h18M8 15h1M14 15h1"/>',
  run: '<circle cx="15" cy="4" r="2"/><path d="m8 9 5-3 3 5h4M13 6l-2 8 5 3-1 5M11 14l-5 6-4-2"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  settings:
    '<path d="M4 7h16M4 17h16"/><circle cx="8" cy="7" r="3"/><circle cx="16" cy="17" r="3"/>',
};
const icon = (name) =>
  `<svg viewBox="0 0 24 24" aria-hidden="true">${iconPaths[name] ?? iconPaths.dumbbell}</svg>`;
const button = (
  text,
  action,
  side = "phone",
  style = "primary",
  extra = "",
  symbol = "",
) =>
  `<button class="${style}" data-action="${action}" data-side="${side}" ${extra}>${symbol ? icon(symbol) : ""}<span>${escapeHtml(text)}</span></button>`;
const phoneHead = (
  title,
  subtitle = "RITMO",
  back = false,
  sessionMenu = false,
) =>
  `<div class="app-head">${back ? `<button class="icon-button clear" data-action="back" data-side="phone" aria-label="Volver">${icon("arrow")}</button>` : ""}<div class="head-copy"><p class="eyebrow">${escapeHtml(subtitle)}</p><h1>${escapeHtml(title)}</h1></div><button class="icon-button" data-action="${sessionMenu ? "menu" : "profile"}" data-side="phone" aria-label="${sessionMenu ? "Opciones del entrenamiento" : "Tu perfil"}">${icon(sessionMenu ? "more" : "user")}</button></div>`;
function navTab() {
  return ["stats", "calendar", "activity-detail"].includes(ui.phoneTab)
    ? "stats"
    : [
          "daily",
          "daily-editor",
          "menus",
          "menu-editor",
          "activity-day",
        ].includes(ui.phoneTab)
      ? "today"
      : [
            "library",
            "routine-editor",
            "routine-exercise-editor",
            "session",
            "run-home",
          ].includes(ui.phoneTab)
        ? "train"
        : ui.phoneTab;
}
const nav = () =>
  `<nav class="bottom-nav" aria-label="Navegación principal">${[
    ["today", "Inicio", "home"],
    ["train", "Entrenar", "dumbbell"],
    ["stats", "Progreso", "chart"],
    ["profile", "Tú", "user"],
  ]
    .map(
      ([key, title, symbol]) =>
        `<button class="${navTab() === key ? "active" : ""}" data-action="nav" data-tab="${key}" ${navTab() === key ? 'aria-current="page"' : ""}>${icon(symbol)}<span>${title}</span></button>`,
    )
    .join("")}</nav>`;
const progress = (e) =>
  `<div class="set-progress" aria-label="${e.sets.length} de ${e.target} series">${Array.from({ length: e.target }, (_, i) => `<span class="${i < e.sets.length ? "filled" : i === e.sets.length ? "current" : ""}"></span>`).join("")}</div>`;
const statusNotice = (m) =>
  !state.connected
    ? `<div class="notice">${icon("watch")}<span>Reloj sin enlace de demo. ${m.freezeAt ? "Aquí ves el último estado confirmado." : "Puedes seguir registrando aquí sin conexión."}</span></div>`
    : "";
const rowExercise = (e, side = "phone") =>
  `<button class="row-card ${e.sets.length >= e.target ? "done" : ""}" data-action="choose" data-id="${e.id}" data-side="${side}"><span class="row-symbol">${icon(e.sets.length >= e.target ? "check" : "dumbbell")}</span><div class="row-body"><h3>${escapeHtml(e.name)}</h3><p>${escapeHtml(e.group)} · ${e.reps} repeticiones sugeridas · ${fmt(e.milliLb / 1000)} lb</p></div><span class="progress-count">${e.sets.length}/${e.target}</span>${icon("chevron")}</button>`;
function sessionStrip(s, m) {
  const own = s.owner === "phone";
  return `<div class="session-strip"><span class="timer-inline" data-clock="phone">${clock(elapsed(s, m.freezeAt))}</span><span class="muted">${s.running ? "En curso" : "En pausa"}<br>${s.kind === "run" ? "Carrera" : setsCount(s) + " series guardadas"}</span>${own ? `<button class="icon-button" data-action="pause" data-side="phone" aria-label="${s.running ? "Pausar" : "Continuar"} cronómetro">${icon(s.running ? "pause" : "play")}</button><button class="icon-button stop-control" data-action="finish-prompt" data-side="phone" aria-label="Finalizar sesión">${icon("stop")}</button>` : `<span class="owner-badge">${icon("watch")} En tu reloj</span>`}</div>`;
}
function routineList() {
  return state.templates
    .map(
      (t) =>
        `<button class="row-card" data-action="start" data-side="phone" data-template="${t.id}"><span class="row-symbol">${icon("dumbbell")}</span><div class="row-body"><h3>${escapeHtml(t.name)}</h3><p>${escapeHtml(t.groups)}<br>${t.exercises.length} ejercicios</p></div>${icon("play")}</button>`,
    )
    .join("");
}
function trainHome(m) {
  const s = m.session,
    t = state.templates[0];
  return (
    phoneHead("Vamos a entrenar", "TU ESPACIO") +
    `<div class="screen-scroll">${statusNotice(m)}<div class="date-line">${icon("calendar")} ${dateLabel(Date.now())}</div><div class="hero-card"><span class="pill">${icon(s ? "watch" : "dumbbell")}${s ? "Tu sesión sigue aquí" : "Tu próxima sesión"}</span><h2 class="hero-title">${escapeHtml(s ? s.name : (t?.name ?? "Crea tu primera rutina"))}</h2><p>${s ? setsCount(s) + " series guardadas · continúa donde te quedaste" : t ? escapeHtml(t.groups) + "<br>Tu rutina y tus últimas cargas, listas." : "Agrega tus ejercicios, series y cargas para empezar."}</p>${button(s ? "Continuar sesión" : t ? "Entrenar con esta rutina" : "Crear rutina", s ? "resume" : t ? "start" : "routine-new", "phone", "primary", !s && t ? `data-template="${t.id}"` : "", s || t ? "play" : "plus")}</div><div class="section-row"><h2>Mis rutinas</h2><button class="text-link" data-action="routine-library">Ver biblioteca ${icon("chevron")}</button></div>${routineList()}${finishedSessions(m, "workout")}<div class="section-row"><h2>También puedes</h2></div><button class="row-card" data-action="start-run" data-side="phone"><span class="row-symbol">${icon("run")}</span><div class="row-body"><h3>Salir a correr</h3><p>Cronómetro y distancia registrada</p></div>${icon("chevron")}</button></div>` +
    nav()
  );
}
function picker(s, m) {
  return (
    phoneHead(s.name, "ENTRENAMIENTO", true, true) +
    sessionStrip(s, m) +
    `<div class="screen-scroll"><div class="section-row" style="margin-top:3px"><h2>¿Qué ejercicio sigue?</h2></div><p class="subheading">El orden lo eliges tú. Los terminados quedan abajo.</p>${completionSections(s)}</div><div class="screen-actions">${button("Terminar entrenamiento", "finish-prompt", "phone", "secondary", "", "check")}</div>`
  );
}
function activePhone(s, m) {
  const e = exercise(s),
    d = s.draft,
    last = e.sets.at(-1);
  return (
    phoneHead(s.name, "ENTRENAMIENTO", true, true) +
    sessionStrip(s, m) +
    `<div class="screen-scroll"><section class="active-exercise"><p class="exercise-group">${escapeHtml(e.group)}</p><h2>${escapeHtml(e.name)}</h2>${progress(e)}<p class="set-label">Serie ${e.sets.length + 1} de ${e.target}${s.extra ? " · Extra" : ""}</p><div class="reps-card"><p class="eyebrow">REPETICIONES HECHAS</p><div class="stepper"><button data-action="reps" data-delta="-1" data-side="phone" aria-label="Una repetición menos">−</button><input id="reps-phone" aria-label="Repeticiones hechas" type="number" inputmode="numeric" min="1" max="1000" value="${d.reps}" autocomplete="off"><button data-action="reps" data-delta="1" data-side="phone" aria-label="Una repetición más">+</button></div><small>${last ? "Sugerencia de tu última serie" : d.source === "last-workout" ? "Sugerencia de tu último entrenamiento" : "Sugerencia de la rutina"} · ajusta si cambió</small></div><button class="load-row" data-action="load" data-side="phone" aria-label="Cambiar carga"><div><strong>${fmt(d.milliLb / 1000)} lb</strong><span>≈ ${kg(d.milliLb)} kg · carga sugerida</span></div><span>Cambiar</span>${icon("edit")}</button>${last ? `<p class="last-set">${icon("check")} Última: ${last.reps} repeticiones × ${fmt(last.milliLb / 1000)} lb</p>` : ""}<button class="text-link" data-action="choose-screen" data-side="phone">${icon("dumbbell")} Cambiar ejercicio</button></section></div><div class="screen-actions"><p class="action-caption">Al guardar confirmas lo que hiciste en esta serie.</p>${button("Guardar serie " + (e.sets.length + 1), "save", "phone", "primary", "", "check")}</div>`
  );
}
const setRows = (e, editable = true) =>
  e.sets
    .map(
      (r, i) =>
        `<div class="set-row"><span class="set-number">${String(i + 1).padStart(2, "0")}</span><div class="set-data">${r.reps} repeticiones × ${fmt(r.milliLb / 1000)} lb<div class="kg">≈ ${kg(r.milliLb)} kg</div></div>${editable ? `<button class="icon-button" data-action="edit-set" data-id="${e.id}" data-set="${r.id}" aria-label="Editar serie ${i + 1} de ${escapeHtml(e.name)}">${icon("edit")}</button>` : icon("check")}</div>`,
    )
    .join("");
function completePhone(s, m) {
  const e = exercise(s);
  return (
    phoneHead(s.name, "ENTRENAMIENTO", true, true) +
    sessionStrip(s, m) +
    `<div class="screen-scroll"><section class="completion"><div class="completion-mark">${icon("check")}</div><h2>Ejercicio completo</h2><p>${escapeHtml(e.name)}<br>${e.sets.length} series guardadas de ${e.target} previstas</p><div class="completed-sets">${setRows(e)}</div><button class="complete-extra" data-action="extra" data-side="phone">${icon("plus")} Añadir una serie extra</button></section></div><div class="screen-actions">${button("Elegir siguiente ejercicio", "choose-screen", "phone", "primary", "", "dumbbell")}</div>`
  );
}
function restPhone(s, m) {
  const e = exercise(s),
    last = e.sets.at(-1);
  return (
    phoneHead(s.name, "ENTRENAMIENTO", true, true) +
    sessionStrip(s, m) +
    `<div class="screen-scroll"><section class="completion"><span class="pill">${icon("check")} Serie ${e.sets.length} guardada</span><h2 style="margin-top:24px">Tómate un respiro</h2><p>${escapeHtml(e.name)}<br>${last.reps} repeticiones × ${fmt(last.milliLb / 1000)} lb</p><div class="session-summary"><p class="eyebrow">DESCANSO SUGERIDO</p><strong data-rest="phone">${restLeft(s)} s</strong><p>Puedes continuar cuando estés listo.</p></div><button class="text-link" data-action="choose-screen" data-side="phone">Cambiar de ejercicio ${icon("chevron")}</button></section></div><div class="screen-actions">${button("Empezar serie " + (e.sets.length + 1), "next-set", "phone", "primary", "", "play")}</div>`
  );
}
function remotePhone(s, m) {
  if (s.kind === "run") return runningPhone(s, m);
  const e = exercise(s),
    last = e?.sets.at(-1);
  return (
    phoneHead(s.name, "SESIÓN COMPARTIDA", true, false) +
    sessionStrip(s, m) +
    `<div class="screen-scroll">${statusNotice(m)}<div class="read-only-card"><span class="pill">${icon("watch")} Registro desde el reloj</span><h2>${e ? escapeHtml(e.name) : "Eligiendo ejercicio"}</h2>${last ? `<div class="remote-value">${last.reps}<span> repeticiones × ${fmt(last.milliLb / 1000)} lb</span></div><p class="subheading" style="margin:6px 0 0">Última serie guardada</p>` : `<p class="subheading">Tu progreso aparecerá aquí al registrar las series.</p>`}</div><div class="section-row"><h2>Tu progreso</h2><span class="eyebrow">${setsCount(s)} SERIES</span></div>${completionSections(s, "phone", true)}</div><div class="screen-actions">${button("Continuar desde el celular", "take-control", "phone", "secondary", !state.connected ? "disabled" : "", "phone")}<p class="action-caption">${state.connected ? "Se conserva la misma sesión y el mismo tiempo." : "Conecta el enlace de demo para cambiar de dispositivo."}</p></div>`
  );
}
function runningPhone(s, m) {
  const remote = s.owner === "watch";
  const distance = `<div><strong>${s.distanceMm ? fmt(s.distanceMm / 1000000) + " km" : remote ? "Sin distancia registrada" : "Añadir distancia"}</strong><span>${remote ? "Registro desde el reloj" : "Registro manual para esta demo"}</span></div>${remote ? "" : icon("edit")}`;
  const actions = remote
    ? button(
        "Continuar desde el celular",
        "take-control",
        "phone",
        "secondary",
        !state.connected ? "disabled" : "",
        "phone",
      ) +
      '<p class="action-caption">Se conserva la misma carrera y el mismo tiempo.</p>'
    : button(
        s.running ? "Pausar carrera" : "Continuar carrera",
        "pause",
        "phone",
        "primary",
        "",
        s.running ? "pause" : "play",
      ) +
      '<button class="text-link" data-action="finish-prompt" data-side="phone">Terminar y guardar</button>';
  return (
    phoneHead("Tu carrera", "CARRERA", true, !remote) +
    sessionStrip(s, m) +
    `<div class="screen-scroll">${statusNotice(m)}<div class="run-face"><p class="eyebrow">TIEMPO EN MOVIMIENTO</p><div class="run-time" data-clock="phone">${clock(elapsed(s, m.freezeAt))}</div><div class="pulse-placeholder">${icon("heart")} — lpm · sin sensor en el prototipo</div></div>${remote ? '<div class="load-row">' + distance + "</div>" : '<button class="load-row" data-action="distance" data-side="phone">' + distance + "</button>"}<div class="metrics-grid"><div class="metric"><span>Ritmo medio</span><strong data-pace="phone">${pace(s, m.freezeAt)}</strong><small>min / km</small></div><div class="metric"><span>Estado</span><strong style="font-size:21px">${s.running ? "Corriendo" : "Pausada"}</strong><small>${remote ? "Registro desde tu reloj" : s.running ? "Cronómetro activo" : "Tiempo detenido"}</small></div></div></div><div class="screen-actions">${actions}</div>`
  );
}
function historyPhone(m) {
  return calendarPhone(m);
}
function summaryPhone(s) {
  return activityDetailPhone(s);
}
function profilePhone() {
  const p = state.profile,
    last = lastMeasures(),
    bmi = last.weightKg ? last.weightKg / (p.heightCm / 100) ** 2 : null;
  return (
    phoneHead("Tu espacio", "PERFIL Y AJUSTES") +
    `<div class="screen-scroll"><div class="profile-avatar">${escapeHtml(p.name.slice(0, 1))}</div><h2 style="margin-top:16px;font-size:25px">${escapeHtml(p.name)}</h2><div class="metrics-grid"><div class="metric"><span>Altura</span><strong>${fmt(p.heightCm)}</strong><small>cm · perfil</small></div><div class="metric"><span>IMC</span><strong>${bmi ? fmt(bmi) : "—"}</strong><small>Calculado con tu último pesaje</small></div></div><button class="row-card" data-action="profile-edit"><span class="row-symbol">${icon("user")}</span><div class="row-body"><h3>Editar perfil</h3><p>Nombre y altura</p></div>${icon("edit")}</button><button class="row-card" data-action="daily-page" data-category="measures"><span class="row-symbol">${icon("measure")}</span><div class="row-body"><h3>Peso y cintura</h3><p>Tus mediciones están aquí</p></div>${icon("chevron")}</button><div class="row-card"><span class="row-symbol">${icon("watch")}</span><div class="row-body"><h3>Enlace del prototipo</h3><p>Simulado · ${state.connected ? "conectado" : "desconectado"}</p></div></div></div>` +
    nav()
  );
}
function todayPhone(m) {
  return dashboardPhone(m);
}
function runHomePhone(m) {
  return (
    phoneHead("Salir a correr", "CARRERA", true) +
    `<div class="screen-scroll"><div class="hero-card"><h2 class="hero-title">A tu ritmo.</h2><p>Tiempo, distancia y ritmo de tu carrera.</p>${button("Iniciar carrera", "start-run", "phone", "primary", "", "play")}</div></div>` +
    nav()
  );
}
function libraryPhone() {
  return (
    phoneHead("Mis rutinas", "BIBLIOTECA", true) +
    `<div class="screen-scroll"><p class="subheading">Edita ejercicios, series, repeticiones y cargas. Tu rutina queda lista para reutilizar.</p><div class="library-new">${button("Crear rutina", "routine-new", "phone", "secondary", "", "plus")}</div>${state.templates.map((t) => `<div class="hero-card" style="margin-bottom:16px"><div class="routine-card-head"><h2>${escapeHtml(t.name)}</h2><button class="icon-button" data-action="routine-edit" data-template="${t.id}" aria-label="Editar rutina ${escapeHtml(t.name)}">${icon("edit")}</button><button class="icon-button delete-link" data-action="routine-delete-prompt" data-template="${t.id}" aria-label="Eliminar rutina ${escapeHtml(t.name)}">${icon("trash")}</button></div><p style="margin:12px 0 15px">${escapeHtml(t.groups)}<br>${t.exercises.length} ejercicios</p>${button("Usar rutina", "start", "phone", "primary", `data-template="${t.id}"`, "play")}</div>`).join("") || '<p class="empty-state">Aún no tienes rutinas. Crea una con tus ejercicios.</p>'}</div>`
  );
}
function renderPhone() {
  const m = model("phone"),
    s = m.session;
  let content;
  if (ui.phoneTab === "history" || ui.phoneTab === "calendar")
    content = calendarPhone(m);
  else if (ui.phoneTab === "stats") content = statsPhone(m);
  else if (ui.phoneTab === "activity-day") content = activityDayPhone(m);
  else if (ui.phoneTab === "activity-detail") {
    const selected = m.history.find((s) => s.id === ui.historyId);
    content = selected ? activityDetailPhone(selected) : activityDayPhone(m);
  } else if (ui.phoneTab === "menus") content = menusPhone(m);
  else if (ui.phoneTab === "menu-editor") content = menuEditorPhone();
  else if (ui.phoneTab === "profile") content = profilePhone();
  else if (ui.phoneTab === "today") content = todayPhone(m);
  else if (ui.phoneTab === "library") content = libraryPhone();
  else if (ui.phoneTab === "routine-editor") content = routineEditorPhone();
  else if (ui.phoneTab === "routine-exercise-editor")
    content = routineExerciseEditorPhone();
  else if (ui.phoneTab === "daily") content = dailyPagePhone(m);
  else if (ui.phoneTab === "daily-editor") content = dailyEditorPhone();
  else if (ui.phoneTab === "run-home") content = runHomePhone(m);
  else if (ui.phoneTab === "summary" && m.history.length)
    content = summaryPhone(m.history[0]);
  else if (!s || ui.phoneTab === "train") content = trainHome(m);
  else if (s.owner !== "phone") content = remotePhone(s, m);
  else if (s.kind === "run") content = runningPhone(s, m);
  else if (s.phase === "pick") content = picker(s, m);
  else if (s.phase === "done") content = completePhone(s, m);
  else if (s.phase === "rest") content = restPhone(s, m);
  else if (s.phase === "review") content = reviewPhone(s, m);
  else content = activePhone(s, m);
  $("#phone").innerHTML =
    `<div class="phone-status"><span>${new Date().toLocaleTimeString("es-MX", { hour: "2-digit", minute: "2-digit" })}</span><span>● ▰ 86%</span></div>${content}`;
}
function reviewPhone(s, m) {
  return (
    phoneHead("Series de la sesión", s.name, true, true) +
    sessionStrip(s, m) +
    `<div class="screen-scroll">${
      s.exercises
        .filter((e) => e.sets.length)
        .map(
          (e) =>
            `<div class="section-row"><h2>${escapeHtml(e.name)}</h2></div><div class="completed-sets">${setRows(e)}</div>`,
        )
        .join("") ||
      '<p class="empty-state">Todavía no has guardado series.</p>'
    }</div><div class="screen-actions">${button("Volver a entrenar", "return-record", "phone", "primary")}</div>`
  );
}
function render() {
  renderPhone();
  renderWatch();
  $("#connection-toggle").textContent =
    "Enlace de demo: " + (state.connected ? "conectado" : "desconectado");
  $("#connection-toggle").setAttribute("aria-pressed", String(state.connected));
}
function notify(text) {
  clearTimeout(toastTimer);
  $("#toast").textContent = text;
  $("#toast").classList.add("visible");
  toastTimer = setTimeout(() => $("#toast").classList.remove("visible"), 2500);
}
function saveState() {
  persist();
  render();
}
function start(templateId, side) {
  if (state.session) {
    ui.phoneTab = "session";
    ui.watchOverlay = null;
    render();
    notify("Ya hay una sesión. Puedes continuarla o terminarla.");
    return;
  }
  const t = templateId
    ? state.templates.find((t) => t.id === templateId)
    : state.templates[0];
  if (!t) {
    if (side === "phone") ui.phoneTab = "library";
    else ui.watchOverlay = "routines";
    render();
    notify("Elige una rutina disponible o crea una en el celular.");
    return;
  }
  state.session = {
    id: uid(),
    name: t.name,
    kind: "workout",
    owner: side,
    startedAtMs: Date.now(),
    createdAtMs: Date.now(),
    elapsedMs: 0,
    running: true,
    phase: "pick",
    selected: null,
    draft: null,
    extra: false,
    exercises: t.exercises.map((e) => ({ ...clone(e), sets: [] })),
  };
  ui.phoneTab = "session";
  ui.watchOverlay = null;
  saveState();
}
function choose(id, side) {
  if (!writable(side)) return;
  const s = state.session,
    e = s.exercises.find((e) => e.id === id);
  if (!e) return;
  const previousSet = e.sets.at(-1);
  const last =
    previousSet ??
    state.history
      .flatMap((h) => h.exercises)
      .filter((old) => old.id === e.id)
      .flatMap((old) => old.sets)
      .sort((a, b) => b.at - a.at)[0];
  s.selected = id;
  s.draft = {
    reps: last?.reps ?? e.reps,
    milliLb: last?.milliLb ?? e.milliLb,
    source: previousSet ? "previous-set" : last ? "last-workout" : "routine",
  };
  s.phase = e.sets.length >= e.target ? "done" : "record";
  s.extra = false;
  ui.watchOverlay = null;
  saveState();
}
function startRun(side) {
  if (state.session) {
    ui.phoneTab = "session";
    render();
    notify("Primero termina o continúa la sesión actual.");
    return;
  }
  state.session = {
    id: uid(),
    name: "Carrera",
    kind: "run",
    owner: side,
    startedAtMs: Date.now(),
    createdAtMs: Date.now(),
    elapsedMs: 0,
    running: true,
    phase: "running",
    distanceMm: 0,
    exercises: [],
  };
  ui.phoneTab = "session";
  ui.watchOverlay = null;
  saveState();
}
function pause(side) {
  if (!writable(side)) return;
  const s = state.session;
  s.elapsedMs = elapsed(s);
  s.startedAtMs = Date.now();
  s.running = !s.running;
  saveState();
}
function finish(side) {
  if (!writable(side)) return;
  const s = state.session;
  if (s.kind === "workout" && setsCount(s) === 0) {
    notify("Guarda una serie o descarta la sesión vacía.");
    return;
  }
  s.elapsedMs = elapsed(s);
  s.running = false;
  s.finishedAtMs = Date.now();
  state.history.unshift(clone(s));
  state.session = null;
  ui.phoneTab = "today";
  ui.historyId = null;
  ui.watchOverlay = "home";
  ui.watchNotice = "Actividad guardada";
  closeEditor();
  saveState();
  notify("Sesión guardada en esta demo.");
}
function pace(s, at = Date.now()) {
  if (!s.distanceMm) return "—";
  const seconds = Math.round(elapsed(s, at) / 1000 / (s.distanceMm / 1000000));
  return `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, "0")}`;
}
function tick() {
  const homeTime = $("[data-home-time]");
  if (homeTime) {
    const stats = activityToday(model("phone"));
    homeTime.textContent = clock(stats.timeMs);
    $("[data-home-score]").textContent = stats.score ?? "—";
    $(".score-ring").style.setProperty("--score", stats.score ?? 0);
  }
  document.querySelectorAll("[data-clock]").forEach((el) => {
    const side = el.dataset.clock,
      m = model(side);
    el.textContent = clock(elapsed(m.session, m.freezeAt));
  });
  document.querySelectorAll("[data-rest]").forEach((el) => {
    const s = model(el.dataset.rest).session;
    if (s?.phase === "rest") el.textContent = restLeft(s) + " s";
  });
  document.querySelectorAll("[data-pace]").forEach((el) => {
    const s = model(el.dataset.pace).session;
    if (s?.kind === "run")
      el.textContent = pace(s, model(el.dataset.pace).freezeAt);
  });
}
function closeEditor() {
  if ($("#editor").open) $("#editor").close();
}
function openEditor(title, body, actions) {
  const dialog = $("#editor");
  dialog.innerHTML = `<div class="editor-heading"><h2 id="editor-title">${escapeHtml(title)}</h2><button class="icon-button clear" data-action="close-dialog" aria-label="Cerrar diálogo">${icon("close")}</button></div><div class="editor-content">${body}<p class="error-text" id="editor-error" role="alert"></p></div><div class="editor-actions">${actions}</div>`;
  if (!dialog.open) dialog.showModal();
}
function menu(side) {
  const s = state.session;
  if (!s || !writable(side)) {
    notify("La sesión se registra desde el otro dispositivo.");
    return;
  }
  const actions =
    s.kind === "workout"
      ? button("Ver y corregir series", "review", side, "secondary", "", "edit")
      : button(
          "Añadir distancia manual",
          "distance",
          side,
          "secondary",
          "",
          "edit",
        );
  openEditor(
    "Opciones de la sesión",
    `<p>${escapeHtml(s.name)} · ${setsCount(s)} series guardadas</p>`,
    actions +
      button(
        side === "phone" ? "Continuar en el reloj" : "Continuar en el celular",
        "take-control",
        side === "phone" ? "watch" : "phone",
        "secondary",
        state.connected ? "" : "disabled",
        side === "phone" ? "watch" : "phone",
      ) +
      button(
        "Terminar y guardar",
        "finish-prompt",
        side,
        "secondary",
        "",
        "check",
      ) +
      button("Descartar sesión", "discard-prompt", side, "danger"),
  );
}
function showLoad(side) {
  if (!writable(side)) return;
  if (side === "watch") {
    ui.watchOverlay = "load";
    renderWatch();
    return;
  }
  const d = state.session.draft;
  openEditor(
    "Carga de esta serie",
    `<label>Peso en libras<input id="editor-load" inputmode="decimal" type="text" value="${d.milliLb / 1000}" autocomplete="off"></label><small id="load-equivalent">≈ ${kg(d.milliLb)} kg</small><p>Se usará para esta serie y como sugerencia para la siguiente. No modifica tu rutina.</p>`,
    button("Usar esta carga", "confirm-load", side, "primary"),
  );
}
function finishPrompt(side) {
  if (!writable(side)) return;
  const s = state.session;
  openEditor(
    "¿Terminamos por hoy?",
    `<p>${s.kind === "run" ? "Guardarás el tiempo de la carrera y la distancia que hayas indicado." : `Guardarás ${setsCount(s)} series realizadas. Los ejercicios pendientes no se registran como hechos.`}</p><p>Tu rutina queda lista para usarla otro día.</p>`,
    button(
      "Guardar y terminar",
      "finish",
      side,
      "primary",
      s.kind === "workout" && setsCount(s) === 0 ? "disabled" : "",
      "check",
    ) + button("Seguir entrenando", "close-dialog", side, "secondary"),
  );
}
function editSet(id, setId) {
  if (!writable("phone")) return;
  const e = state.session.exercises.find((e) => e.id === id),
    r = e?.sets.find((r) => r.id === setId);
  if (!r) return;
  openEditor(
    "Corregir serie",
    `<p>${escapeHtml(e.name)}</p><div class="number-grid"><label>Repeticiones hechas<input id="edit-reps" inputmode="numeric" type="number" value="${r.reps}" min="1" max="1000"></label><label>Carga (lb)<input id="edit-load" inputmode="decimal" value="${r.milliLb / 1000}"></label></div>`,
    button(
      "Guardar corrección",
      "confirm-edit",
      "phone",
      "primary",
      `data-id="${id}" data-set="${setId}"`,
    ) +
      button(
        "Eliminar esta serie",
        "delete-set-prompt",
        "phone",
        "secondary",
        `data-id="${id}" data-set="${setId}"`,
      ),
  );
}
function scenario(kind) {
  state = fresh();
  syncAutomaticSleep();
  ui.phoneTab = "session";
  ui.historyId = null;
  ui.watchOverlay = null;
  ui.watchNotice = "";
  if (kind === "home") {
    populateHomeExample();
    ui.phoneTab = "today";
    ui.watchOverlay = "home";
    saveState();
    return;
  }
  if (kind === "run") {
    startRun("watch");
    return;
  }
  start("torso", "phone");
  choose("press", "phone");
  if (kind === "complete") {
    const s = state.session,
      e = exercise(s);
    e.sets = Array.from({ length: 4 }, (_, i) => ({
      id: uid(),
      reps: 12,
      milliLb: 90000,
      at: Date.now() - (4 - i) * 90000,
    }));
    s.elapsedMs = 18 * 60000;
    s.phase = "done";
  }
  saveState();
}
function number(value, max, min = 0) {
  const raw = String(value).trim().replaceAll(",", ".");
  if (!/^\d+(\.\d{1,3})?$/.test(raw)) throw Error("Escribe un número válido.");
  const n = Number(raw);
  if (n < min || n > max) throw Error(`Usa un valor entre ${min} y ${max}.`);
  return n;
}
function draftFromLast(s) {
  const e = exercise(s),
    r = e.sets.at(-1);
  s.draft = {
    reps: r?.reps ?? e.reps,
    milliLb: r?.milliLb ?? e.milliLb,
    source: r ? "previous-set" : "routine",
  };
}
document.addEventListener("click", (event) => {
  const target = event.target.closest("[data-action]");
  if (!target || target.disabled) return;
  // A second tap at the same position must not activate the next step's button.
  if (
    target.matches(".screen-actions .primary, .watch-footer .primary") &&
    performance.now() < savedActionUntil
  )
    return;
  event.preventDefault();
  const { action, side = "phone", id, template } = target.dataset;
  try {
    if (
      handleRoutineAction(action, target) ||
      handleDailyAction(action, target, side) ||
      handleMenuAction(action, target) ||
      handleAnalyticsAction(action, target) ||
      handleWatchAction(action, target)
    )
      return;
    switch (action) {
      case "home":
        ui.phoneTab = "today";
        render();
        break;
      case "nav":
        ui.phoneTab = target.dataset.tab;
        ui.historyId = null;
        render();
        break;
      case "profile":
        ui.phoneTab = "profile";
        render();
        break;
      case "routine-library":
        ui.phoneTab = "library";
        render();
        break;
      case "back":
        if (ui.phoneTab === "activity-detail") {
          ui.phoneTab = ui.activityOrigin ?? "stats";
          ui.historyId = null;
          renderPhone();
          break;
        }
        if (ui.phoneTab === "activity-day") {
          ui.phoneTab =
            ui.activityDayOrigin === "calendar" ? "calendar" : "today";
          renderPhone();
          break;
        }
        if (ui.phoneTab === "calendar" || ui.phoneTab === "history") {
          ui.phoneTab = "stats";
          renderPhone();
          break;
        }
        if (ui.phoneTab === "menu-editor") {
          menuDraft = null;
          ui.phoneTab = "menus";
          renderPhone();
          break;
        }
        if (ui.phoneTab === "menus") {
          ui.dailyCategory = "meals";
          ui.phoneTab = "daily";
          renderPhone();
          break;
        }
        if (ui.phoneTab === "routine-exercise-editor") {
          ui.phoneTab = "routine-editor";
          renderPhone();
          break;
        }
        if (ui.phoneTab === "routine-editor") {
          routineDraft = null;
          ui.phoneTab = "library";
          renderPhone();
          break;
        }
        if (ui.phoneTab === "daily-editor") {
          ui.dailyCategory = dailyDraft.category;
          dailyDraft = null;
          ui.phoneTab = "daily";
          renderPhone();
          break;
        }
        if (["daily", "run-home"].includes(ui.phoneTab)) {
          ui.phoneTab = "today";
          renderPhone();
          break;
        }
        if (ui.historyId) {
          ui.historyId = null;
          render();
          break;
        }
        if (ui.phoneTab === "library") {
          ui.phoneTab = "train";
          render();
          break;
        }
        if (
          writable("phone") &&
          state.session?.kind === "workout" &&
          state.session.phase !== "pick"
        ) {
          state.session.phase = "pick";
          saveState();
          break;
        }
        ui.phoneTab = "train";
        render();
        break;
      case "resume":
        ui.phoneTab = "session";
        render();
        break;
      case "start":
        start(template, side);
        break;
      case "start-run":
        startRun(side);
        break;
      case "choose":
        choose(id, side);
        break;
      case "choose-screen":
        if (writable(side)) {
          state.session.phase = "pick";
          ui.watchOverlay = null;
          saveState();
        }
        break;
      case "reps":
        if (writable(side) && state.session?.phase === "record") {
          const current =
            side === "phone"
              ? Number($("#reps-phone")?.value ?? state.session.draft.reps)
              : state.session.draft.reps;
          state.session.draft.reps = Math.max(
            1,
            Math.min(1000, current + Number(target.dataset.delta)),
          );
          saveState();
        }
        break;
      case "load":
        showLoad(side);
        break;
      case "watch-load-step":
        if (writable("watch")) {
          state.session.draft.milliLb = Math.max(
            0,
            Math.min(
              4400000,
              state.session.draft.milliLb + Number(target.dataset.delta),
            ),
          );
          persist();
          renderWatch();
        }
        break;
      case "confirm-load":
        if (writable(side)) {
          state.session.draft.milliLb = Math.round(
            number($("#editor-load").value, 4400) * 1000,
          );
          closeEditor();
          saveState();
        }
        break;
      case "save": {
        if (!writable(side) || state.session.phase !== "record") break;
        const s = state.session,
          e = exercise(s);
        if (side === "phone") {
          const r = Number($("#reps-phone").value);
          if (!Number.isInteger(r) || r < 1 || r > 1000)
            throw Error("Registra entre 1 y 1000 repeticiones hechas.");
          s.draft.reps = r;
        }
        if (
          !Number.isInteger(s.draft.reps) ||
          s.draft.reps < 1 ||
          s.draft.reps > 1000
        )
          throw Error("Registra entre 1 y 1000 repeticiones enteras.");
        if (
          !Number.isInteger(s.draft.milliLb) ||
          s.draft.milliLb < 0 ||
          s.draft.milliLb > 4400000
        )
          throw Error("Revisa la carga de esta serie.");
        savedActionUntil = performance.now() + 400;
        e.sets.push({
          id: uid(),
          reps: s.draft.reps,
          milliLb: s.draft.milliLb,
          at: Date.now(),
        });
        s.phase = e.sets.length >= e.target ? "done" : "rest";
        s.restElapsedMs = elapsed(s);
        saveState();
        break;
      }
      case "next-set":
        if (writable(side) && state.session.phase === "rest") {
          draftFromLast(state.session);
          state.session.phase = "record";
          saveState();
        }
        break;
      case "extra":
        if (writable(side)) {
          draftFromLast(state.session);
          state.session.extra = true;
          ui.watchOverlay = null;
          state.session.phase = "record";
          saveState();
        }
        break;
      case "pause":
        pause(side);
        if (ui.watchOverlay === "menu") {
          ui.watchOverlay = null;
          renderWatch();
        }
        break;
      case "take-control":
        if (!state.connected) {
          notify("Conecta el enlace de demo para pasar la sesión.");
          break;
        }
        if (state.session) {
          state.session.owner = side;
          ui.watchOverlay = null;
          ui.phoneTab = "session";
          closeEditor();
          saveState();
          notify(
            "Registro ahora desde " +
              (side === "watch" ? "el reloj" : "el celular") +
              ".",
          );
        }
        break;
      case "menu":
        menu(side);
        break;
      case "watch-back":
        ui.watchOverlay = [
          "routines",
          "runs",
          "meals",
          "water",
          "measures",
        ].includes(ui.watchOverlay)
          ? "home"
          : null;
        watchEntry = null;
        ui.watchMeasureField = null;
        renderWatch();
        break;
      case "watch-home":
        ui.watchOverlay = "home";
        watchEntry = null;
        ui.watchMeasureField = null;
        renderWatch();
        break;
      case "watch-resume":
        ui.watchOverlay = null;
        renderWatch();
        break;
      case "watch-routines":
        ui.watchOverlay = "routines";
        renderWatch();
        break;
      case "watch-discard":
        ui.watchOverlay = "discard";
        renderWatch();
        break;
      case "watch-distance":
        if (writable("watch")) {
          ui.watchOverlay = "distance";
          renderWatch();
        }
        break;
      case "watch-distance-step":
        if (writable("watch")) {
          state.session.distanceMm = Math.max(
            0,
            Math.min(
              1000000000,
              state.session.distanceMm + Number(target.dataset.delta),
            ),
          );
          persist();
          renderWatch();
        }
        break;
      case "watch-finish":
        ui.watchOverlay = "finish";
        renderWatch();
        break;
      case "finish-prompt":
        finishPrompt(side);
        break;
      case "finish":
        finish(side);
        break;
      case "close-dialog":
        closeEditor();
        break;
      case "review":
        if (writable(side)) {
          closeEditor();
          state.session.phase = "review";
          ui.phoneTab = "session";
          saveState();
        }
        break;
      case "return-record":
        if (writable(side)) {
          const s = state.session,
            e = exercise(s);
          s.phase = !e ? "pick" : e.sets.length >= e.target ? "done" : "record";
          saveState();
        }
        break;
      case "edit-set":
        editSet(id, target.dataset.set);
        break;
      case "confirm-edit":
        if (writable(side)) {
          const e = state.session.exercises.find((e) => e.id === id),
            r = e.sets.find((r) => r.id === target.dataset.set),
            reps = number($("#edit-reps").value, 1000, 1);
          if (!Number.isInteger(reps)) throw Error("Usa repeticiones enteras.");
          r.reps = reps;
          r.milliLb = Math.round(number($("#edit-load").value, 4400) * 1000);
          closeEditor();
          saveState();
        }
        break;
      case "delete-set-prompt":
        openEditor(
          "¿Eliminar esta serie?",
          `<p>Se quitará únicamente esta serie de la sesión de demo.</p>`,
          button(
            "Eliminar serie",
            "delete-set",
            side,
            "danger",
            `data-id="${id}" data-set="${target.dataset.set}"`,
          ) + button("Conservar", "close-dialog", side, "secondary"),
        );
        break;
      case "delete-set":
        if (writable(side)) {
          const e = state.session.exercises.find((e) => e.id === id);
          e.sets = e.sets.filter((r) => r.id !== target.dataset.set);
          state.session.phase = "review";
          closeEditor();
          saveState();
        }
        break;
      case "discard-prompt":
        if (writable(side))
          openEditor(
            "¿Descartar esta sesión?",
            `<p>Se quitarán ${setsCount(state.session)} series de esta demo. La rutina se conserva.</p>`,
            button("Descartar sesión", "discard", side, "danger") +
              button("Conservar", "close-dialog", side, "secondary"),
          );
        break;
      case "discard":
        if (writable(side)) {
          state.session = null;
          ui.watchOverlay = null;
          ui.phoneTab = "train";
          closeEditor();
          saveState();
        }
        break;
      case "distance":
        if (writable(side))
          openEditor(
            "Distancia de tu carrera",
            `<label>Kilómetros recorridos<input id="editor-distance" inputmode="decimal" value="${state.session.distanceMm / 1000000}"></label><p>Esta demo no usa GPS. Puedes dejarlo en 0 si aún no conoces la distancia.</p>`,
            button("Guardar distancia", "confirm-distance", side, "primary"),
          );
        break;
      case "confirm-distance":
        if (writable(side)) {
          state.session.distanceMm = Math.round(
            number($("#editor-distance").value, 1000) * 1000000,
          );
          closeEditor();
          saveState();
        }
        break;
      case "history-detail":
        ui.historyId = id;
        ui.phoneTab = "history";
        render();
        break;
      case "history-day":
        ui.historyFilter = Number(target.dataset.day);
        render();
        break;
      case "history-all":
        ui.historyFilter = null;
        render();
        break;
      case "profile-edit":
        openEditor(
          "Tu perfil",
          `<label>Nombre<input id="profile-name" value="${escapeHtml(state.profile.name)}" maxlength="50"></label><label>Altura (cm)<input id="profile-height" inputmode="decimal" value="${state.profile.heightCm}"></label>`,
          button("Guardar perfil", "confirm-profile"),
        );
        break;
      case "confirm-profile":
        state.profile = {
          name: $("#profile-name").value.trim() || "Tu perfil",
          heightCm: number($("#profile-height").value, 250, 100),
        };
        closeEditor();
        saveState();
        break;
      case "connection":
        if (state.connected) {
          state.phoneShadow = clone(state);
          delete state.phoneShadow.phoneShadow;
          state.phoneShadow.freezeAt = Date.now();
        } else {
          state.phoneShadow = null;
          if (!state.session && ui.phoneTab === "session")
            ui.phoneTab = "today";
        }
        state.connected = !state.connected;
        saveState();
        break;
      case "reset":
        state = fresh();
        syncAutomaticSleep();
        ui.phoneTab = "today";
        ui.watchOverlay = "home";
        ui.watchNotice = "";
        watchEntry = null;
        dailyDraft = null;
        routineDraft = null;
        ui.historyId = null;
        ui.historyFilter = null;
        closeEditor();
        saveState();
        notify("Demo reiniciada.");
        break;
      case "scenario":
        closeEditor();
        scenario(target.dataset.scenario);
        break;
    }
  } catch (error) {
    const text = error.message || "Revisa el valor.";
    if ($("#editor").open) $("#editor-error").textContent = text;
    else if ($("#routine-error")) $("#routine-error").textContent = text;
    else if ($("#daily-error")) $("#daily-error").textContent = text;
    else if ($("#menu-error")) $("#menu-error").textContent = text;
    else notify(text);
  }
});
document.addEventListener("input", (event) => {
  if (event.target.id === "reps-phone" && writable("phone")) {
    state.session.draft.reps = Number(event.target.value);
    persist();
  }
  if (event.target.id === "editor-load") {
    try {
      $("#load-equivalent").textContent =
        "≈ " + kg(Math.round(number(event.target.value, 4400) * 1000)) + " kg";
    } catch {
      $("#load-equivalent").textContent = "Escribe una carga en lb.";
    }
  }
});
$("#editor").addEventListener("click", (event) => {
  if (event.target === $("#editor")) {
    const r = event.target.getBoundingClientRect();
    if (
      event.clientX < r.left ||
      event.clientX > r.right ||
      event.clientY < r.top ||
      event.clientY > r.bottom
    )
      closeEditor();
  }
});
window.visualViewport?.addEventListener("resize", () => {
  const inset = Math.max(
    0,
    window.innerHeight -
      window.visualViewport.height -
      window.visualViewport.offsetTop,
  );
  document.documentElement.style.setProperty("--keyboard-lift", inset + "px");
});
syncAutomaticSleep();
render();
window.ritmoPrototypeReady = true;
setInterval(tick, 500);
