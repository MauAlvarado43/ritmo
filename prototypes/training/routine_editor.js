"use strict";

// Drafts remain separate from reusable templates and active session snapshots.
let routineDraft = null;
let exerciseDraft = null;
function beginRoutineEditor(id) {
  const template = state.templates.find((t) => t.id === id);
  routineDraft = template
    ? clone(template)
    : { id: uid(), name: "", groups: "", exercises: [] };
  ui.phoneTab = "routine-editor";
  renderPhone();
}
function captureRoutineName() {
  const field = $("#routine-name");
  if (field) routineDraft.name = field.value;
}
function routineEditorPhone() {
  return (
    phoneHead("Editar rutina", "MIS RUTINAS", true) +
    `<div class="screen-scroll form-screen"><label>Nombre de la rutina<input id="routine-name" value="${escapeHtml(routineDraft.name)}" placeholder="Ej. Pecho, espalda y hombros" maxlength="60"></label><p class="subheading">Deja listas las series, repeticiones y cargas sugeridas. Al entrenar solo confirmas lo que hiciste.</p><div class="section-row"><h2>Ejercicios</h2><span class="eyebrow">${routineDraft.exercises.length}</span></div>${routineDraft.exercises.map((e) => `<div class="editor-exercise-card"><div class="editor-card-head"><h3>${escapeHtml(e.name)}</h3><button class="icon-button" data-action="routine-exercise-edit" data-id="${e.id}" aria-label="Editar ${escapeHtml(e.name)}">${icon("edit")}</button><button class="icon-button" data-action="routine-exercise-remove" data-id="${e.id}" aria-label="Quitar ${escapeHtml(e.name)}">${icon("close")}</button></div><p>${escapeHtml(e.group)}</p><div class="prescription"><span class="data-badge series">${e.target} series</span><span class="data-badge reps">${e.reps} repeticiones</span><span class="data-badge lbs">${fmt(e.milliLb / 1000)} lb</span><span class="data-badge kg">≈ ${kg(e.milliLb)} kg</span></div></div>`).join("")}${button("Agregar ejercicio", "routine-exercise-add", "phone", "secondary", "", "plus")}<p id="routine-error" class="form-error" role="alert"></p></div><div class="screen-actions">${button("Guardar rutina", "routine-save", "phone", "primary", "", "check")}</div>`
  );
}
function beginExerciseEditor(id) {
  captureRoutineName();
  const e = routineDraft.exercises.find((e) => e.id === id);
  exerciseDraft = e
    ? clone(e)
    : { id: uid(), name: "", group: "Pecho", target: 4, reps: 12, milliLb: 0 };
  ui.phoneTab = "routine-exercise-editor";
  renderPhone();
}
function routineExerciseEditorPhone() {
  const e = exerciseDraft;
  return (
    phoneHead("Tu ejercicio", routineDraft.name || "RUTINA", true) +
    `<div class="screen-scroll form-screen"><label>Nombre del ejercicio<input id="exercise-name" value="${escapeHtml(e.name)}" placeholder="Ej. Press inclinado" maxlength="80"></label><label>Grupo muscular<select id="exercise-group">${[...new Set(["Pecho", "Espalda", "Hombros", "Bíceps", "Tríceps", "Piernas", "Glúteos", "Abdomen", "Otro", e.group])].map((g) => `<option ${g === e.group ? "selected" : ""}>${escapeHtml(g)}</option>`).join("")}</select></label><div class="number-grid"><label>Series esperadas<input id="exercise-sets" type="number" inputmode="numeric" min="1" max="30" value="${e.target}"></label><label>Repeticiones por serie<input id="exercise-reps" type="number" inputmode="numeric" min="1" max="1000" value="${e.reps}"></label></div><label>Carga sugerida (lb)<input id="exercise-load" inputmode="decimal" value="${e.milliLb / 1000}"></label><small id="exercise-kg">≈ ${kg(e.milliLb)} kg</small><p class="subheading">Son objetivos y valores iniciales. Ninguna serie se registra como realizada hasta que la guardas.</p><p id="routine-error" class="form-error" role="alert"></p></div><div class="screen-actions">${button("Guardar ejercicio", "routine-exercise-save", "phone", "primary", "", "check")}</div>`
  );
}
function handleRoutineAction(action, target) {
  const id = target.dataset.id;
  switch (action) {
    case "routine-new":
      beginRoutineEditor();
      return true;
    case "routine-edit":
      beginRoutineEditor(target.dataset.template);
      return true;
    case "routine-delete-prompt": {
      const template = state.templates.find(
        (t) => t.id === target.dataset.template,
      );
      if (!template) return true;
      openEditor(
        "¿Eliminar rutina?",
        `<p>Se eliminará <strong>${escapeHtml(template.name)}</strong> de tu biblioteca. Tus entrenamientos guardados y la sesión en curso se conservan.</p>`,
        button("Cancelar", "close-dialog", "phone", "secondary") +
          button(
            "Eliminar rutina",
            "routine-delete",
            "phone",
            "danger",
            `data-template="${template.id}"`,
            "trash",
          ),
      );
      return true;
    }
    case "routine-delete": {
      const templateId = target.dataset.template;
      state.templates = state.templates.filter((t) => t.id !== templateId);
      // A session owns its own snapshot; deleting a template never edits it.
      if (state.phoneShadow)
        state.phoneShadow.templates = clone(state.templates);
      if (routineDraft?.id === templateId) routineDraft = null;
      ui.phoneTab = "library";
      closeEditor();
      saveState();
      notify("Rutina eliminada. Tus entrenamientos se conservan.");
      return true;
    }
    case "routine-exercise-add":
      beginExerciseEditor();
      return true;
    case "routine-exercise-edit":
      beginExerciseEditor(id);
      return true;
    case "routine-exercise-remove":
      captureRoutineName();
      routineDraft.exercises = routineDraft.exercises.filter(
        (e) => e.id !== id,
      );
      renderPhone();
      return true;
    case "routine-exercise-save": {
      const name = $("#exercise-name").value.trim();
      if (!name) throw Error("Escribe el nombre del ejercicio.");
      const targetSets = number($("#exercise-sets").value, 30, 1),
        reps = number($("#exercise-reps").value, 1000, 1);
      if (!Number.isInteger(targetSets) || !Number.isInteger(reps))
        throw Error("Las series y repeticiones deben ser números enteros.");
      const e = {
        id: exerciseDraft.id,
        name,
        group: $("#exercise-group").value,
        target: targetSets,
        reps,
        milliLb: Math.round(number($("#exercise-load").value, 4400) * 1000),
      };
      const i = routineDraft.exercises.findIndex((old) => old.id === e.id);
      if (i < 0) routineDraft.exercises.push(e);
      else routineDraft.exercises[i] = e;
      exerciseDraft = null;
      ui.phoneTab = "routine-editor";
      renderPhone();
      return true;
    }
    case "routine-save": {
      captureRoutineName();
      routineDraft.name = routineDraft.name.trim();
      if (!routineDraft.name) throw Error("Dale un nombre a la rutina.");
      if (!routineDraft.exercises.length)
        throw Error("Agrega al menos un ejercicio.");
      routineDraft.groups = [
        ...new Set(routineDraft.exercises.map((e) => e.group)),
      ].join(" · ");
      const i = state.templates.findIndex((t) => t.id === routineDraft.id);
      if (i < 0) state.templates.push(clone(routineDraft));
      else state.templates[i] = clone(routineDraft);
      routineDraft = null;
      ui.phoneTab = "library";
      saveState();
      notify("Rutina lista para reutilizar.");
      return true;
    }
    default:
      return false;
  }
}

document.addEventListener("input", (event) => {
  if (event.target.id !== "exercise-load") return;
  const hint = $("#exercise-kg");
  try {
    hint.textContent =
      "≈ " + kg(Math.round(number(event.target.value, 4400) * 1000)) + " kg";
  } catch {
    hint.textContent = "Escribe una carga válida en lb.";
  }
});
