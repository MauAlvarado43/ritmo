# Interfaz aprobada · Ritmo 0.8.2 / Watch 0.5.1

Implementación nativa del prototipo `prototypes/training/`, sobre Flutter/Drift y Compose/Room existentes. No incorpora servidores ni servicios externos.

## Teléfono

- **Inicio:** fecha, tiempo de ejercicio/carrera y detalle de actividad al tocarlo; rendimiento, sueño, comida y agua. Medidas se acceden desde el resumen. No incluye el histórico/calendario.
- **Entrenar:** tocar una tarjeta abre su detalle (ejercicios, series, repeticiones y cargas); solo play inicia la sesión. También permite crear un entrenamiento libre; rutinas editables y eliminables, ejercicios con series/repeticiones/carga inicial. El banco mantiene los últimos valores reales, sin convertir los objetivos en series hechas. En el editor se mantiene pulsado el asa para arrastrar; tocarla ofrece subir/bajar. Guardar conserva los UUID y los valores de cada ejercicio. Los separadores de grupo respetan el orden elegido, también si se alternan grupos.
- **Sesión:** elegir cualquier ejercicio → confirmar repeticiones/carga → guardar → descanso sugerido → siguiente serie u otro ejercicio. Los completos quedan en un apartado inferior. Pausa y finalización son controles separados, con iconos y tonos ámbar/coral. Finalizar requiere confirmación y lleva a Inicio. Una sesión sin series permite cerrar sin guardar; la rutina se conserva. Las acciones secundarias dejan al menos 12 dp entre botones.
- **Progreso:** gráficas por ejercicio, carrera, sueño, medidas, comida, agua y pulso; 7/30/90 días. Calendario separado y navegación de regreso conserva su fecha. Los días sin registro no se dibujan como observaciones.
- **Tú:** perfil, altura, objetivos y ajustes/versión. El peso pertenece a medidas. Peso y cintura se guardan juntos, con fecha/hora; la migración conserva registros previos parciales y horas desconocidas.
- **Comida:** pestañas Comidas/Menús/Agua. Crear/editar/eliminar menús, banco de alimentos, porciones y hora editable. Cada comida guarda una copia: cambiar el menú después no cambia su histórico. Los macros faltantes permanecen desconocidos.

El score es el promedio del cumplimiento de las repeticiones previstas de cada rutina, limitado a sus series planificadas. Las extras no aumentan el score y las carreras aportan tiempo/distancia, sin objetivo obligatorio ni evaluación inventada.

## Reloj

Inicio con resumen y cinco acciones: Entrenar, Correr, Medidas, Comida y Agua. Rutinas/menús/alimentos se conservan offline. Peso y cintura se confirman juntos. Comidas y agua se guardan en Room antes del envío, con fecha/hora del reloj.

La serie usa una pantalla circular: cronómetro/pulso, `1/4` junto al ejercicio, controles directos −/+ de **repeticiones**, carga en badges lb/kg y Guardar serie. Los signos tienen un contorno pequeño dentro de áreas táctiles de 48 dp. Pausar y Finalizar usan icono y texto, colores ámbar/coral y separación propia. Atrás del sistema vuelve al selector; no se superpone una flecha al cronómetro.

En el selector solo se desplaza la lista: pausa y finalizar permanecen visibles. Los terminados se agrupan abajo. Tocar una rutina abre su detalle antes de iniciar. En pantallas pequeñas con texto ampliado, la pantalla de serie permite desplazarse y deja margen inferior para los controles.

Correr inicia el tiempo sin pedir objetivo. Consulta capacidades de Health Services; distancia acumulada y GPS son opcionales según soporte/permisos. No se calcula distancia por tiempo. Si no hay lectura compatible, se permite indicar distancia explícitamente. El pulso proviene del reloj; el teléfono no tiene un sensor de frecuencia cardíaca implementado. Una sesión del teléfono reflejada en Watch puede medir mientras su app está visible y ya tiene permisos; iniciar sensores en segundo plano no se promete.

## Sueño y detalles

Se revisan novedades de sueño al abrir/reanudar Flutter si Health Connect ya está autorizado. No se simula detección de sueño ni se solicitan nuevos permisos automáticamente. Los intervalos se recortan a la sesión, se unen duplicados y se excluye el tiempo despierto del total dormido. Un conflicto de fases se marca como desconocido. La UI muestra fases, porcentaje, hora de inicio/fin y despertares; no presenta una fase ausente como cero.

El detalle de actividad muestra medias de muestras reales por minuto. Durante la elección de ejercicio se registran intervalos reales para poder filtrar su pulso. Las sesiones antiguas sin esos intervalos muestran solo la sesión completa. Las lecturas simuladas del emulador se excluyen.

## Orden, grupos y formularios

El editor usa una sola lista desplazable para reordenar, con un asa por ejercicio y alternativas de subir/bajar. El detalle y el selector durante una sesión muestran el mismo orden; aparece un divisor al cambiar de grupo y no se aplica ordenación automática. Editar una plantilla no altera las sesiones anteriores.

Se incluyen Antebrazo, Lumbar, Trapecio, Cuádriceps, Isquiotibiales, Aductores, Abductores y Pantorrillas, conservando categorías previas como Espalda y Piernas. Las etiquetas viajan en el catálogo del Watch y no requieren cambiar Room.

Los formularios reservan margen dentro del área desplazable para sus etiquetas flotantes. El encabezado y las acciones quedan fuera del desplazamiento; el teclado sigue produciendo un único ajuste de altura.

## Persistencia y actualización

SQLite 9 agrega `body_measurements.minute_of_day` nullable; migraciones 1–8 conservan los datos. Las fases de sueño ya viven en el payload Health Connect. Estado guiado, intervalos de elección y control usan `local_metadata`; las recepciones idempotentes usan `wear_receipts`. Room permanece en versión 2.

[Protocolo y recuperación](watch-training.md) · [Ejecutar en S24 Ultra](run-on-galaxy.md) · [Validación y límites](verification.md). Respaldo completo e integración AIContextExporter siguen en incrementos separados; esta entrega implementa el diseño revisado.

Capturas nativas: [Inicio del teléfono](previews/phone-home-native.png) · [Serie en Wear OS](previews/watch-guided-native.png) · [Selector en Wear OS](previews/watch-picker-native.png) · [Detalle de rutina](previews/phone-routine-native.png) · [Editor con orden](previews/routine-editor-native.png) · [Separadores de grupos](previews/routine-groups-native.png) · [Controles del teléfono](previews/phone-session-native.png). El reloj muestra una fixture aislada del emulador; su pulso se marca como simulado.
