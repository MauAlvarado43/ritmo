# Incremento 2: diario, carrera, alimentación, pulso y gráficas

Requisitos acordados: registro por día y grupo muscular, series en lb con sugerencia del último valor real, cronómetro, carrera manual/GPS, historial/calendario, kcal por comida, menús reutilizables, estadísticas con gráficas e identidad visual. Sin backend, cuenta ni API comercial. El usuario pidió preparar la integración Watch 6 sin conectar/probar su reloj físico durante esta sesión.

## Datos y migración

Versión SQLite 3: agregar fecha calendario `performed_on` independiente del timestamp de creación, enfoque de sesión, cronómetro acumulado/segmento activo, catálogo de ejercicios por nombre normalizado + grupo y carga original en milésimas de lb. Conservar gramos anteriores sin convertirlos destructivamente; nuevas cargas lb conservan su decimal original y derivan gramos con conversión determinista. El histórico previo se asigna al día usando su offset de inicio guardado, no el huso actual.

Añadir carreras (fecha, fuente manual/GPS, estado, tiempo activo, distancia acumulada y checkpoints), puntos GPS, menús, comidas (planeadas/consumidas) y muestras de frecuencia cardiaca. UUID para registros; operaciones de entrenamiento siguen en una transacción junto con su diario. No se implementa todavía sincronización de entrenamientos completos ni respaldo de nuevos módulos.

## Sensores y límites reales

La carrera GPS requiere ubicación precisa elegida por el usuario y servicios de ubicación activos. Play solicita permiso, guarda la sesión y escucha posiciones; pausa corta la escucha y evita unir el trayecto de pausa. Servicio de ubicación en primer plano/notificación mientras se graba. Sin mapas remotos. Filtrar precisión pobre, puntos repetidos, saltos imposibles y huecos largos; distancia de GPS se presenta como aproximación. Puntos y checkpoints se guardan localmente. Tras muerte del proceso, recuperar en pausa al último checkpoint, sin inventar recorrido ni tiempo del período perdido. Carrera manual permite registrar distancia/tiempo incluso sin GPS o para caminadora.

El teléfono no inventa una medición de latidos. Companion Kotlin/Compose para Wear OS usa Health Services y sus capacidades/permisos, Room para muestras pendientes y Data Layer para transportarlas. Teléfono importa muestras reales idempotentemente y confirma después del commit; reloj conserva datos offline. Lecturas antiguas indican su edad y no se etiquetan «en vivo». Una medición real requiere llevar el reloj y probar sus permisos/capacidades; en emulador el pulso simulado se identifica como simulado. Health Connect completo permanece para un incremento posterior.

## Interfaz

Identidad «Ritmo»: fondo oscuro, acento lima, tarjetas con jerarquía clara y un símbolo vectorial propio. Navegación Diario / Calendario / Carrera / Comidas / Progreso. Sin estadísticas ficticias ni listas precargadas de entrenamientos/comidas. Calendario marca días con registros; diario muestra fecha elegida. Menús son plantillas editables y usar uno copia los datos al registro de comida, evitando cambiar el pasado al editar el menú.

Progreso consulta SQLite en una transacción y permite períodos de 7/30/90 días. Gráficas táctiles muestran series, km y kcal por fecha; líneas de máxima carga real por ejercicio y promedio de muestras de pulso reales por día; distribución de series por grupo muscular. Solo sesiones/carreras terminadas y comidas consumidas entran a los totales. La media de kcal usa días con registros y las muestras simuladas no entran al pulso. El eje de fechas respeta la separación real entre registros. Cambios de valores existentes invalidan los agregados aunque no cambie el número de filas.

## Verificación requerida

Migraciones v1/v2 → v3 sin perder datos; fechas originales; conversión lb exacta y recuperación del último valor por ejercicio/grupo; pausa y recuperación del cronómetro; filtros GPS y corte/pausa; comidas planeadas excluidas del consumo, snapshot del menú; deduplicación/conflicto de pulso; cálculo de estadísticas y exclusión de muestras simuladas; actualización de gráficas tras editar; UI diaria/calendario; compilación APK teléfono y reloj. Android/emulador verificables ahora; Watch 6 físico pospuesto por petición del usuario.

Referencias: [Geolocator](https://pub.dev/packages/geolocator), [Health Services](https://developer.android.com/health-and-fitness/health-services), [Data Layer](https://developer.android.com/training/wearables/data/overview).
