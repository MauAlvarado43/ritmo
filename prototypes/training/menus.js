"use strict";

let menuDraft = null;
function nutritionTabs() {
  return `<nav class="section-tabs" aria-label="Comida y agua">${[
    ["meals", "Comidas"],
    ["menus", "Menús"],
    ["water", "Agua"],
  ]
    .map(
      ([key, title]) =>
        `<button class="${(ui.phoneTab === "menus" ? "menus" : ui.dailyCategory) === key ? "selected" : ""}" data-action="nutrition-tab" data-tab="${key}">${title}</button>`,
    )
    .join("")}</nav>`;
}
function menusPhone(m) {
  return (
    phoneHead("Tus menús", "COMIDA", true) +
    `<div class="screen-scroll">${nutritionTabs()}<div class="section-row"><h2>Menús personalizados</h2></div><p class="subheading">Crea tu menú una vez y úsalo al registrar una comida. Editarlo conserva las comidas que ya registraste.</p>${button("Crear menú", "menu-new", "phone", "primary", "", "plus")}<div class="menu-list">${m.menus.map((menu) => `<article class="menu-card"><div class="editor-card-head"><h3>${escapeHtml(menu.name)}</h3><button class="icon-button" data-action="menu-edit" data-id="${menu.id}" aria-label="Editar menú ${escapeHtml(menu.name)}">${icon("edit")}</button><button class="icon-button" data-action="menu-delete-prompt" data-id="${menu.id}" aria-label="Eliminar menú ${escapeHtml(menu.name)}">${icon("close")}</button></div>${menu.ingredients ? `<p>${escapeHtml(menu.ingredients)}</p>` : ""}<div class="prescription"><span class="data-badge kcal">${fmt(menu.kcal)} kcal</span><span class="data-badge reps">${fmt(menu.protein)} g P</span><span class="data-badge lbs">${fmt(menu.carbs)} g C</span><span class="data-badge kg">${fmt(menu.fat)} g G</span></div>${button("Registrar este menú", "daily-add", "phone", "secondary", `data-category="meals" data-menu="${menu.id}"`, "plus")}</article>`).join("") || '<p class="empty-state">Crea tu primer menú personalizado.</p>'}</div></div>` +
    nav()
  );
}
function beginMenuEditor(id) {
  const menu = state.menus.find((m) => m.id === id);
  menuDraft = menu
    ? clone(menu)
    : {
        id: uid(),
        name: "",
        ingredients: "",
        kcal: 0,
        protein: 0,
        carbs: 0,
        fat: 0,
      };
  ui.phoneTab = "menu-editor";
  renderPhone();
}
function menuEditorPhone() {
  const d = menuDraft;
  return (
    phoneHead("Tu menú", "MENÚS PERSONALIZADOS", true) +
    `<div class="screen-scroll form-screen"><label>Nombre del menú<input id="menu-name" value="${escapeHtml(d.name)}" maxlength="80" placeholder="Ej. Mi desayuno de avena"></label><label>Alimentos e ingredientes<textarea id="menu-ingredients" rows="3" placeholder="Ej. Avena, yogur natural y una banana">${escapeHtml(d.ingredients ?? "")}</textarea></label><p class="subheading">Valores por una porción. Al registrar la comida podrás cambiar las cantidades.</p><label>Energía (kcal)<input id="menu-kcal" inputmode="decimal" value="${d.kcal}"></label><div class="macro-fields">${[
      ["protein", "Proteína"],
      ["carbs", "Carbos"],
      ["fat", "Grasa"],
    ]
      .map(
        ([key, title]) =>
          `<label>${title} (g)<input id="menu-${key}" inputmode="decimal" value="${d[key]}"></label>`,
      )
      .join(
        "",
      )}</div><p id="menu-error" class="form-error" role="alert"></p></div><div class="screen-actions">${button("Guardar menú", "menu-save", "phone", "primary", "", "check")}</div>`
  );
}
function handleMenuAction(action, target) {
  switch (action) {
    case "nutrition-tab":
      if (target.dataset.tab === "menus") ui.phoneTab = "menus";
      else {
        ui.dailyCategory = target.dataset.tab;
        ui.phoneTab = "daily";
      }
      renderPhone();
      return true;
    case "menu-new":
      beginMenuEditor();
      return true;
    case "menu-edit":
      beginMenuEditor(target.dataset.id);
      return true;
    case "menu-save": {
      const name = $("#menu-name").value.trim();
      if (!name) throw Error("Dale un nombre al menú.");
      const menu = {
        id: menuDraft.id,
        name,
        ingredients: $("#menu-ingredients").value.trim(),
      };
      for (const key of ["kcal", "protein", "carbs", "fat"])
        menu[key] = number($("#menu-" + key).value, 10000);
      const i = state.menus.findIndex((m) => m.id === menu.id);
      if (i < 0) state.menus.push(menu);
      else state.menus[i] = menu;
      menuDraft = null;
      ui.phoneTab = "menus";
      saveState();
      notify("Menú guardado y listo para reutilizar.");
      return true;
    }
    case "menu-delete-prompt":
      openEditor(
        "¿Eliminar este menú?",
        "<p>Las comidas registradas conservan sus datos.</p>",
        button(
          "Eliminar menú",
          "menu-delete",
          "phone",
          "danger",
          `data-id="${target.dataset.id}"`,
        ) + button("Conservar", "close-dialog", "phone", "secondary"),
      );
      return true;
    case "menu-delete":
      state.menus = state.menus.filter((m) => m.id !== target.dataset.id);
      closeEditor();
      saveState();
      return true;
    default:
      return false;
  }
}
document.addEventListener("change", (event) => {
  if (event.target.id !== "meal-menu") return;
  const menu = state.menus.find((m) => m.id === event.target.value);
  dailyDraft.menuId = menu?.id ?? null;
  if (menu) {
    $("#meal-name").value = menu.name;
    for (const key of ["kcal", "protein", "carbs", "fat"])
      $("#meal-" + key).value = menu[key];
  }
});
