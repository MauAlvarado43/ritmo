# Perfil, medidas, sueño y navegación

La versión 0.8.0 organiza cuatro destinos: Inicio, Entrenar, Progreso y Tú. [Pantallas y flujos actuales](approved-interface.md).

Tú guarda nombre, altura, objetivos, preferencias y versión nativa del APK. Peso y cintura se registran juntos en Medidas con fecha/hora. Los registros anteriores parciales se conservan y su hora desconocida queda nullable en SQLite 9. El peso importado conserva su origen.

Inicio muestra el resumen del día; el histórico y calendario están en Progreso. Tocar actividad abre los entrenamientos/carreras de la fecha y su detalle. Alimentación incluye Comidas/Menús/Agua; agua no pertenece a Salud.

Sueño se importa al abrir/reanudar, solo si Health Connect ya está autorizado. Muestra intervalos/fases recibidos, REM/profundo/ligero/despierto, duración dormida, horas, despertares y porcentajes. Los intervalos solapados se unen, las fases se recortan a la sesión y los conflictos quedan desconocidos; las fases no disponibles no aparecen como cero. Los registros locales anteriores siguen disponibles para corregir/eliminar.

Los objetivos elegidos por el usuario no se convierten en recomendaciones médicas. El score de entrenamiento solo mide cumplimiento del plan registrado. [Persistencia y pruebas](verification.md).
