# Local reminders

In Perfil y ajustes → Recordatorios, enable Comida, Agua, Entrenamiento or Pesaje y medidas (meals, water, training, weigh-in and measurements). Each category has its own daily time. «Guardar hora» uses 24-hour format and saves immediately; it doesn't require pressing the profile save button. You can set the time before enabling the reminder. All of them start disabled.

Android requests `POST_NOTIFICATIONS` when the first reminder is enabled, if needed. If you deny the permission, the reminder stays disabled and the screen explains how to enable it from «Abrir ajustes». The app also checks whether Android blocked the app or the reminders channel. «Probar aviso» lets you check delivery and opening without waiting for the next day.

Tapping a notification opens Comidas, Agua, Entrenar or Peso y medidas and selects today's date. It works when a new intent arrives with Ritmo open and when reading the initial intent on launch. Notifications only contain generic text; they don't include personal values.

## Persistence and scheduling

SQLite `local_reminders` is the source of truth. `ReminderSync` syncs the settings to the Kotlin bridge when they are saved, when Ritmo opens and when it returns to the foreground. Errors have a visible retry. The native scheduler keeps a private projection of the configuration for the Android receivers; it is not a second record database.

Each reminder uses a stable PendingIntent per category and an `AlarmManager.setAndAllowWhileIdle` alarm. When received, the alarm schedules the next day using the local date and zone instead of adding 24 hours. Reboot, time/zone change and APK update reschedule the reminders. Reopening after a force stop reinstalls the alarms; stale alarms left after editing or disabling a reminder don't notify.

These are inexact reminders: Android never fires them before the chosen time, but may delay them due to alarm batching, Doze or battery saver. The special exact-alarm permission is not requested. A force-stopped app cannot post reminders until it is opened again. [Android alarms](https://developer.android.com/develop/background-work/services/alarms), [notification permission](https://developer.android.com/develop/ui/compose/notifications/notification-permission).

There's no server, network, continuous sensor or own background service. This increment includes one daily reminder per category; it doesn't include multiple times or selectable weekdays.

## Verification

`bin/check.sh` tests initial values, time validation, permission denial, enabling/disabling, recoverable errors and the Settings walkthrough. `bin/check-android.sh` verifies in Kotlin date/year changes, daylight saving time, local zone and recovery of a pending reminder.

`integration_test/reminders_android_test.dart` uses a temporary SQLite database and restores the native projection. It requires notification permission and tapping the reminder posted during the test. Use a development emulator; it is not part of the regular automated suite. Alarm registration and the notification can be inspected with `adb shell dumpsys alarm` and `adb shell dumpsys notification`. [Executed results](verification.md).
