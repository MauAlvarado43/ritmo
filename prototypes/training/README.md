# Prototipo V3 · Ritmo

Prototipo interactivo de celular y Galaxy Watch para revisar el diseño antes de modificar Flutter y Compose. HTML/CSS/JavaScript local, sin dependencias para visualizarlo.

```sh
bin/prototype.sh
```

Abre <http://127.0.0.1:4173/> y recarga si ya lo tenías abierto. Otro puerto: `bin/prototype.sh 4174`. `Ctrl+C` cierra la vista previa. También funciona abriendo `index.html` directamente.

[Inicio y menú del reloj](previews/inicio-y-menu.png) · [Entrenamiento](previews/celular-y-watch.png) · [Estadísticas y detalle](previews/estadisticas.png) · [Fases del sueño](previews/sueno.png).

## Para revisar

- **Cargar 6 semanas** carga ejemplos de entrenamientos, carreras, sueño, comidas, agua, peso/cintura y pulso. **Ver gráficas** abre Progreso. Los ejemplos son registros explícitos en el estado local del prototipo.
- **Inicio** muestra el resumen diario. No contiene una lista de historial ni calendario. Toca el tiempo de actividad para abrir las actividades del día; toca una actividad para ver su detalle.
- **Detalle de actividad** muestra tiempo, series/distancia, pulso medio/máximo, frecuencia media por minuto y desglose por ejercicio. El selector permite filtrar el pulso por ejercicio. Las actividades nuevas del prototipo no tienen sensor: no se rellenan con valores inventados.
- **Progreso** tiene gráficas por tipo: ejercicio, carrera, sueño, medidas, comida, agua y pulso. Períodos de 7, 30 y 90 días. Toca los puntos para ver valores. Los días sin registros quedan vacíos.
- **Calendario** está dentro de Progreso, en una pantalla propia. Puedes cambiar de mes, seleccionar un día y ver sus actividades y resumen. El mes y la fecha seleccionada permanecen consistentes. Volver desde el detalle conserva el calendario.
- **Rutinas** permite crear/editar rutinas y ejercicios con series, repeticiones y carga inicial. Editar y eliminar están arriba a la derecha de cada tarjeta de la biblioteca. Eliminar pide confirmación y conserva los entrenamientos guardados y la sesión en curso. Puedes borrar todas y crear una nueva desde la pantalla vacía. Los badges son de una sola línea: series moradas, repeticiones verdes, lb cálidas y kg azules. La rutina se copia al iniciar una sesión; editarla conserva la sesión que ya empezaste.
- **Comida y agua** tiene pestañas Comidas, Menús y Agua. En **Menús → Crear menú** defines nombre, ingredientes, kcal y macros por porción; cada menú tiene editar/eliminar. **Registrar este menú** abre una comida con esos valores y su fecha/hora. Editar o eliminar el menú no modifica comidas anteriores. También puedes registrar una comida personalizada directamente.
- **Peso y cintura** son un único registro con ambos valores y fecha/hora. Están disponibles en teléfono y reloj. El perfil contiene nombre y altura; el IMC se calcula con el último pesaje registrado. No existe un peso editable separado en Perfil.
- **Sueño** se presenta como importación automática al abrir o volver a la app. Muestra REM, profundo, ligero y despierto, con duraciones, porcentajes del registro y una línea de tiempo cuyos tramos se pueden consultar. Incluye inicio del sueño, último despertar, despertares intermedios y porcentaje de tiempo dormido. Progreso compara los tiempos por fase. En HTML se usa un origen local simulado, marcado como tal; no hay botón de registro manual. Los IDs son estables para evitar duplicados. Los intervalos solapados no se contabilizan dos veces.
- **Correr** inicia el cronómetro directamente. No pide un objetivo de tiempo. La distancia se introduce manualmente en este prototipo. Al finalizar vuelve a Inicio.

## Reloj

- Inicio tiene un resumen del día y accesos a Entrenar, Correr, Medidas, Comida y Agua. No muestra una lista de “Terminados hoy”. Desliza para acceder a todas las opciones.
- La flecha vuelve a elegir ejercicio; desde el selector vuelve al menú. Es discreta, sin círculo de fondo, y conserva su área táctil. El cronómetro queda centrado; la serie actual (1/4, 2/4…) aparece junto al nombre del ejercicio. Pausa y Finalizar son botones anchos con texto, separados del timer.
- Los controles tienen al menos 48 px lógicos de altura en este diseño. El marco se escala entero en una ventana estrecha; el layout no reduce los controles a iconos diminutos.
- En una serie, las repeticiones tienen botones **− / repeticiones / +** directamente en la pantalla: cada toque cambia una repetición, sin abrir un editor. Confirma los valores sugeridos con Guardar. Los badges de carga permiten abrir el ajuste del peso. Los controles y las acciones de abajo caben en la pantalla redonda.
- En el resumen del día, toca **Sueño → Ver fases** para consultar los tiempos de la noche en el reloj.
- Ejercicios completos quedan en la sección plegada **Terminados**, debajo de los pendientes. Puedes volver a abrirlos o agregar una serie extra.
- Medidas muestra peso y cintura juntos. Ajusta cada valor y pulsa **Guardar ambas**. Comida reutiliza los menús del teléfono y permite ajustar porciones; agua permite ajustar ml.
- Finalizar guarda la actividad y devuelve ambos dispositivos a Inicio. La demo de enlace permite revisar el comportamiento desconectado y la recuperación de la vista del teléfono.

## Cálculos y datos

El score de rendimiento usa únicamente el cumplimiento de las rutinas: repeticiones hechas respecto a repeticiones previstas, limitado a las series planificadas. Las extras siguen en los registros. Las carreras aportan tiempo/distancia, sin objetivos implícitos ni score por duración.

Los gráficos de pulso usan medias de las muestras registradas por minuto. El filtro por ejercicio usa el ID de ejercicio de las muestras. El volumen de fuerza es carga en lb × repeticiones realizadas. Los menús y las comidas guardadas son entidades separadas; cada comida conserva una copia de sus valores.

En sueño, el tiempo dormido suma ligero, profundo, REM y dormido sin fase; excluye los tramos despierto. Un registro sin fases conserva su duración, claramente identificada como solo horario. Los huecos o fases contradictorias quedan sin clasificar: no se inventan porcentajes ni despertares con información incompleta. Los registros que solo indican «dormido» tampoco se convierten en fases específicas. El modelo admite los tipos de [SleepSessionRecord de Health Connect](https://developer.android.com/reference/androidx/health/connect/client/records/SleepSessionRecord). Las fases de los ejemplos se crean únicamente en el origen simulado; los registros locales antiguos no se rellenan con fases ficticias.

La clave de almacenamiento sigue siendo `ritmo-ui-prototype-v1` para conservar los datos de revisiones anteriores. Las mediciones antiguas parciales conservan su valor y su ID; el otro dato queda desconocido. El antiguo peso de perfil se conserva como sugerencia, sin inventar un pesaje fechado. Los registros nuevos de medidas requieren ambos valores.

Los accesos de ejemplo y Reiniciar demo reemplazan exclusivamente el estado de este prototipo. No leen ni borran SQLite, respaldos ni datos de la app instalada.

## Archivos y validación

- `app.js`: navegación, sesión y persistencia del prototipo.
- `routine_editor.js`: edición de rutinas y ejercicios.
- `daily.js`: registros, formularios y resumen diario.
- `sleep.js`, `sleep.css`: resumen determinista, fases, detalle y diseño del sueño.
- `menus.js`: biblioteca y editor de menús.
- `analytics.js`: gráficas, calendario y detalle de actividad.
- `demo_data.js`: ejemplos de seis semanas e importación de sueño simulada.
- `watch_views.js`: navegación y controles del reloj.
- `styles.css`, `daily.css`, `v3.css`: diseño y adaptación.

Verificado en Chromium: los flujos de menús, mediciones conjuntas, sueño automático sin duplicados, gráficas de todos los tipos, pulso por minuto/ejercicio, navegación del calendario y regreso desde actividades, preservación de registros de revisiones anteriores, borradores al volver a la app, carrera sin objetivo, controles grandes y desconexión simulada. La revisión posterior verifica repeticiones con un toque, edición de carga, pausa y guardado en el reloj; fases y duraciones del sueño; y eliminar/cancelar/eliminar todas las rutinas, recrear una y conservar sesión e historial. Layouts de 320, 360 y 412 px; sin errores de JavaScript.

Las pruebas de los cálculos de sueño no requieren paquetes:

```sh
node --test prototypes/training/tests/sleep.test.cjs
```

Cubren intervalos duplicados, fases contradictorias, datos parciales, registros antiguos, sueño sin fase, intervalos inválidos y sesiones separadas.

El enlace y el traspaso de control son simulaciones de diseño. No hay sensores, GPS, Health Connect real ni Data Layer en el HTML. Flutter y Kotlin permanecen sin cambios durante esta revisión; las pruebas físicas corresponden a la implementación Android posterior.
