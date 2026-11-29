# Rutinas y registro con pocos toques

Entrega Ritmo 0.8.2+12, SQLite 9. Teléfono como fuente principal, sin servidor.

## Entrenar

Entrenar → Mis rutinas permite crear y editar un plan con varios ejercicios, cada uno con grupo muscular, series objetivo, repeticiones sugeridas y carga inicial en lb. Las filas mantienen sus UUID al editar y reordenar. Mantén pulsado el asa para arrastrar; tocarla permite subir o bajar. El orden se guarda en las posiciones SQLite, viaja al Watch y se copia a las sesiones nuevas. Los divisores separan cambios de grupo sin agrupar o mover los ejercicios automáticamente. «Nuevo entrenamiento» → «Usar una rutina» permite seleccionar uno de esos planes o crear uno desde el selector. Iniciarlo copia sus valores a una sesión independiente para la fecha seleccionada y arranca el cronómetro.

Repetir el inicio de la misma rutina y fecha reanuda su sesión activa sin duplicar ejercicios. Si hay otra sesión activa, se ofrece continuarla o cancelar. Solo una sesión sin series puede sustituirse por la rutina elegida, con confirmación explícita; el repositorio comprueba de nuevo esta condición dentro de la transacción. Una sesión vacía también muestra «Usar una rutina» en su detalle.

La sesión ofrece un selector de ejercicios sin obligar a seguir el orden del plan. El registro rápido sugiere la última serie real del mismo ejercicio y grupo; si no existe, usa las repeticiones y carga de la rutina. Puedes guardar esos valores con un toque o corregirlos, contar reps con +/− o empezar el contador desde cero. Cambiar de ejercicio conserva los valores preparados en esa pantalla. Cada serie se persiste al confirmarla; los objetivos nunca cuentan como trabajo realizado. Las series guardadas permanecen corregibles en el registro inferior.

Editar o borrar una rutina no modifica sesiones ya iniciadas ni su historial. La carga ajustada durante una sesión queda como última carga sugerida para la siguiente. Las preferencias aún no confirmadas del contador son borradores de UI; al reabrir se reconstruyen desde SQLite. El cronómetro y las series confirmadas sí sobreviven al cierre.

## Comidas y agua

Comidas separa Diario, Mis menús y Alimentos. El banco almacena nombre, porción (por ejemplo 100 g o una pieza), kcal y macros opcionales. Son valores indicados por el usuario, sin consultas a servicios externos. Se pueden editar, eliminar y usar directamente en una comida o para componer menús.

Las porciones se ajustan en pasos de media porción. Se almacenan como enteros de milésimas; kcal y macros se escalan con redondeo determinista por alimento. Los macros desconocidos siguen desconocidos y los subtotales incompletos se indican como parciales. Un menú guarda copias de esos valores; usarlo crea una comida independiente. Editar/eliminar un alimento o menú no recalcula el pasado. También se puede guardar una comida como menú. Los menús anteriores sin desglose siguen funcionando con sus kcal manuales.

Cada comida tiene fecha y hora local editable. Su hora es independiente de la creación del registro: corregirla conserva UUID y timestamp de creación. La migración no inventa horas para comidas antiguas. Las comidas planeadas no cuentan como consumo.

Agua ofrece accesos de 250/500 ml, cantidad personalizada, fecha/hora editable, eliminación, total diario e historial con gráfica. Dos vasos iguales son dos registros distintos. Se encuentra en Comidas, con consulta adicional desde el calendario; no aparece en Salud ni en Inicio. No impone una meta de hidratación médica.

## Borrar registros de prueba

El detalle de entrenamiento ofrece una papelera para sesiones activas y finalizadas. Historial y Calendario permiten borrar una sesión o carrera individual. La pantalla Carrera permite eliminar un recorrido en curso, deteniendo primero el GPS y el cronómetro. Comidas, agua, medidas y sueño manual también confirman su eliminación; menús, alimentos y rutinas indican que borrar una plantilla conserva los registros ya creados.

Las sesiones y carreras usan `deleted_at_ms` y operaciones idempotentes. Las sesiones de fuerza conservan su baja en el diario de operaciones con revisión e integridad. Las consultas de historial, calendario, progresión y últimos valores excluyen sesiones eliminadas; las carreras eliminadas tampoco suman km. Las ventanas de pulso se cierran y las lecturas de esas actividades se ocultan, incluidos paquetes recibidos después de la baja. Se conservan sus UUID para deduplicar esas transferencias. Borrar copias importadas se hace desde Samsung Health y no borra datos del origen.

## Recordatorios

[Ajustes → Recordatorios](local-reminders.md) guarda horas y activación en SQLite. Comida, agua, entrenamiento y pesaje tienen un aviso diario independiente, desactivado inicialmente. Solo activar un recordatorio solicita permiso de notificaciones. «Probar aviso» envía uno local; tocarlo abre el apartado correspondiente y selecciona hoy.

## Sueño al abrir Ritmo

Con el permiso de Sueño ya concedido, abrir la app, volver al primer plano o entrar en Sueño comprueba novedades de los últimos 28 días en Health Connect. No abre un diálogo de permisos ni consulta otras categorías automáticamente. El botón de importación permite conceder permisos explícitamente o buscar fechas anteriores. Hay un reintento visible y una espera de 60 segundos entre comprobaciones automáticas; no se ejecuta un servicio de fondo.

Se reutilizan el staging, validación, commit atómico y deduplicación del importador. Una lectura fallida conserva los datos anteriores y puede repetirse. Los registros manuales siguen separados. Es una importación de lo compartido por Samsung Health, no una medición de sueño por el teléfono ni una función de micrófono/cámara.

## Pulso durante actividad

Al poner Play en fuerza o carrera se abre un intervalo local de asociación y se recibe el pulso del Watch cada cinco segundos mientras vive la app. Pausar/finalizar cierra el intervalo. Los intervalos están en SQLite; una lectura recibida después de reconectar se asocia por su timestamp de medición, no por el de recepción. Si fuerza y carrera tienen cronómetros activos simultáneamente, la carrera tiene prioridad para el pulso: una muestra no se cuenta en ambas actividades. Ambos relojes de sistema deben mantener una hora coherente.

En el Watch abre Ritmo y toca Entrenar o Correr para activar Health Services con permisos del sensor. El servicio de salud muestra una notificación. No inicia sensores desde un listener en segundo plano ni sustituye el ejercicio de otra app. **Al terminar, pulsa Terminar en el Watch**; cerrar el intervalo en el teléfono no termina ese servicio remoto. La pantalla de la sesión muestra lecturas recientes, media de las lecturas, máximo y gráfica. Una lectura de más de 15 segundos se presenta como histórica. Las simuladas se excluyen de media/máximo/gráfica. El pulso suelto se retiró de Salud.

El proceso del teléfono solo recibe mientras está vivo; Room conserva las muestras para recuperar una desconexión o cierre. Al volver al primer plano se intenta una nueva recepción. Para una carrera recuperada en pausa se usa su último checkpoint como final del intervalo, evitando atribuirle el período perdido. No se ha probado el Watch 6 físico por indicación del usuario. [Instalación y contrato](watch-pulse.md).

## Esquema y migración

| Datos SQLite 7 | Uso |
| --- | --- |
| `workout_routines`, `routine_exercises` | Plantillas con UUID, posiciones, grupos, objetivos y carga inicial |
| `workout_sessions.routine_id`, nuevos campos de `session_exercises` | Snapshot de objetivos; referencia informativa a la rutina, sin borrado en cascada del historial |
| `foods` | Banco local de valores por porción; macros en miligramos |
| `components_json` en menús/comidas | Array versionado de snapshots de alimentos y cantidades enteras |
| `meal_entries.minute_of_day` | Hora local 0–1439; nullable para datos anteriores sin hora conocida |
| `water_entries` | UUID, fecha, hora, mililitros y creación |
| `pulse_windows` | Intervalos exclusivos por sesión/carrera; fin nullable mientras está activo |
| `run_sessions.deleted_at_ms` | Bajas idempotentes de carreras, excluidas de consultas y estadísticas |
| `local_reminders` | Categoría estable, activación, minuto local 0–1439 y timestamp de actualización |

Migraciones 1/2/3/4/5/6 → 7 transaccionales, sin borrar datos. Las fixtures SQLite 5 y 6 se capturaron antes de cambiar cada esquema. Se mantienen el diario de operaciones de fuerza y el contrato de muestras Watch v1; el snapshot de sesión añade objetivos opcionales. Data Layer transporta muestras/ACK, Room y SQLite son las bases persistentes.

Los formularios de registro usan `ui/form_page.dart`: pantalla amplia, cuerpo desplazable, márgenes de 24 px y acciones fijas por encima del teclado. El Scaffold ajusta una sola vez la altura disponible; las acciones forman parte de la misma columna que el contenido y no agregan de nuevo el espacio del teclado. Las confirmaciones breves conservan sus diálogos.

[Verificación](verification.md) · [Arquitectura](architecture.md) · [Organización](code-structure.md)
