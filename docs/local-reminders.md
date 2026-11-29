# Recordatorios locales

En Perfil y ajustes → Recordatorios activa Comida, Agua, Entrenamiento o Pesaje y medidas. Cada categoría tiene una hora diaria independiente. «Guardar hora» usa formato de 24 horas y guarda al momento; no requiere pulsar el botón de guardar perfil. Puedes configurar la hora antes de activar el aviso. Todos empiezan apagados.

Android solicita `POST_NOTIFICATIONS` al activar el primer recordatorio si hace falta. Si rechazas el permiso, el aviso permanece desactivado y se explica cómo habilitarlo desde «Abrir ajustes». También se comprueba si Android bloqueó la aplicación o el canal de recordatorios. «Probar aviso» permite comprobar entrega y apertura sin esperar al día siguiente.

Tocar una notificación abre Comidas, Agua, Entrenar o Peso y medidas y selecciona la fecha de hoy. Funciona al recibir un nuevo intent con Ritmo abierta y al leer el intent inicial de un arranque. Las notificaciones solo contienen un texto genérico; no incluyen valores personales.

## Persistencia y horario

SQLite `local_reminders` es la fuente de verdad. `ReminderSync` sincroniza los ajustes al puente Kotlin al guardarlos, al abrir Ritmo y al volver al primer plano. Los errores tienen un reintento visible. El planificador nativo conserva una proyección privada de la configuración para los receptores Android; no es una segunda base de registros.

Cada aviso usa un PendingIntent estable por categoría y una alarma de `AlarmManager.setAndAllowWhileIdle`. La alarma programa el siguiente día cuando se recibe, usando la fecha y zona locales en lugar de sumar 24 horas. Reinicio, cambio de hora/zona y actualización del APK reprograman los avisos. Al reabrir después de una detención forzada, se reinstalan las alarmas; las alarmas obsoletas tras editar o desactivar un aviso no notifican.

Son avisos aproximados: Android no los dispara antes de la hora elegida, pero puede retrasarlos por agrupación de alarmas, Doze o ahorro de batería. No se solicita el permiso especial de alarmas exactas. Una app detenida a la fuerza no puede emitir avisos hasta volver a abrirse. [Alarmas Android](https://developer.android.com/develop/background-work/services/alarms), [permiso de notificaciones](https://developer.android.com/develop/ui/compose/notifications/notification-permission).

No hay servidor, red, sensor continuo ni un servicio de fondo propio. Este incremento incluye un aviso diario por categoría; no incluye horarios múltiples ni días de la semana seleccionables.

## Verificación

`bin/check.sh` prueba valores iniciales, validación de hora, rechazo de permiso, activación/desactivación, errores recuperables y el recorrido de Ajustes. `bin/check-android.sh` verifica en Kotlin cambios de fecha/año, horario de verano, zona local y recuperación de un aviso pendiente.

`integration_test/reminders_android_test.dart` usa SQLite temporal y restaura la proyección nativa. Requiere permiso de notificaciones y tocar el aviso publicado durante la prueba. Se debe usar un emulador de desarrollo; no es parte de la suite automática común. El registro de alarmas y la notificación se pueden revisar con `adb shell dumpsys alarm` y `adb shell dumpsys notification`. [Resultados ejecutados](verification.md).
