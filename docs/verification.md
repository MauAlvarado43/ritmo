# Verificación · 14 de octubre de 2026

Entrega: **Ritmo 0.8.2+12**, SQLite **9**, Watch **0.5.1 (7)**, Room **2**. [Interfaz implementada](approved-interface.md) · [Contratos](watch-training.md).

| Comprobación | Resultado |
| --- | --- |
| Flutter | Formato, análisis sin incidencias y **101 pruebas** de persistencia, cálculos, contratos y UI |
| Kotlin | **14 pruebas**: 6 de horarios y 8 de transiciones/unidades/cronómetro/control |
| Android teléfono | **15 recorridos**: perfil/medidas/sueño, rutinas/menús/agua, reapertura SQLite, finalización a Inicio, carrera manual, Health Connect, borrados, cinco formularios con teclado real, detalle/play con cierre vacío, arrastre y subida/bajada de ejercicios, guardado del orden y alta de antebrazo |
| Android Wear | **4 pruebas Room**: migración 1 → 2, reapertura/ACK exacto, catálogo/diarios offline, distancia con cambio de escritor y reinicio del episodio; métricas antiguas no se suman otra vez |
| Sesión guiada | Elección libre, defaults reales, guardar una sola vez, descanso, terminados, series extra y finalización |
| Control | UUID/series/distancia preservados; generación única, rechazos y snapshots antiguos sin sobrescribir |
| Recuperación | Desconexión y ACK interrumpido; confirmación después del commit y reintento automático |
| Sueño | Fases reales, recorte/unión de intervalos, despertares, huecos y conflictos; tiempo despierto excluido del total dormido |
| Migraciones | Fixtures SQLite 1/3/4/5/6/7/8 → 9 conservan datos; horas anteriores desconocidas siguen null |
| UI | Pantalla Flutter de 320 × 640 con texto al 200%; formularios con teclado Android; Wear circular de 454 × 454 (227 y 216 dp): controles de serie separados; acciones fijas mientras se desplaza el selector; texto ampliado con desplazamiento |
| APK | Ambos release en dist/, mismo application ID y clave local de desarrollo; firmas y copia exacta verificadas |

Las pruebas Android del teléfono usan bases temporales y sustituyen el transporte y el planificador de avisos. El fixture del emulador Wear desactiva su transporte para evitar enviar ejemplos a un dispositivo personal. La app normal del emulador del teléfono se reinstaló con `install -r`, conservando su base privada; no se dejaron los APK de integración como entrada principal.

Los cinco formularios se comprobaron con el IME real abierto. Las pruebas esperan geometría estable antes de tocar acciones y distinguen el cuerpo de las tarjetas de sus botones de inicio.

## Límites de esta validación

Esta corrección parte de las capturas y comentarios del usuario en sus dispositivos. El agente validó los nuevos APK en emuladores; queda confirmar su comodidad en el S24 Ultra/Watch 6 físicos y verificar enlace real, capacidades/permisos de Health Services, GPS, precisión de sensores e importación Samsung real. Los emuladores no estaban emparejados: las pruebas de sincronización validan transacciones/protocolo y transportes sustituidos, sin afirmar una conexión física extremo a extremo. Las muestras de pulso del emulador están marcadas como simuladas y se excluyen de estadísticas.

La importación canónica del Watch ocurre mientras Flutter está abierta; Room conserva los pendientes cuando el teléfono no está cerca o su proceso está cerrado. El cambio de control requiere confirmación y no promete transferirse sin conexión. Respaldo completo y AIContextExporter siguen en incrementos separados.

## Corrección de controles y navegación

Tocar rutina abre detalle sin crear sesión; play inicia. Se verificó edición reactiva, defaults, separación de controles y cancelación/confirmación al cerrar sin series. Una prueba de sueño dependía de la hora actual y buscaba el despertar en «hoy» después de medianoche: ahora selecciona el día real del intervalo de prueba.

En el emulador Wear se recorrió por UI: elegir ejercicio, +/− en un toque, guardar, pausa/reanudación, finalizar, consultar rutina sin arrancarla e iniciar explícitamente, cerrar vacía. Se revisaron capturas del área circular y sus controles inferiores. El selector mantiene pausa/finalizar fuera de la lista desplazable. No cambió SQLite 9 ni Room 2.

## Edición de rutinas y grupos

Las pruebas de SQLite verifican que reordenar mantiene UUID, series, repeticiones y carga tras cerrar/reabrir la base. El catálogo Wear y las sesiones nuevas respetan las posiciones; la sesión previa mantiene su copia. Se comprueban Antebrazo y siete grupos adicionales, sin renombrar los existentes.

La UI se prueba con arrastre real, el menú de subir/bajar, grupos alternados y un campo poblado bajo el encabezado. Las capturas nuevas usan una plantilla sintética en la app normal del emulador. Su eliminación quedó pendiente al desconectarse el emulador después de la captura; no se usaron dispositivos personales. El editor tiene un solo scroll y margen interior para la etiqueta flotante. El selector al entrenar conserva el orden de la plantilla; los divisores no reagrupan ejercicios.

## Artefactos release

- phone: `dist/ritmo-phone-release.apk`, 24,819,254 bytes, SHA-256 `8fe2bfb3d697b70e1369ccd205819d2e68f5cfa68d7f1ea6e9efebf79b812161`.
- watch: `dist/ritmo-watch-release.apk`, 24,537,028 bytes, SHA-256 `091351261d851218ca0bd31f87d319f4774a8fc05927002e52b3ebb83fe2813a`.
