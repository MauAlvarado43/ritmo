# Local reminders

In «Tu perfil (tu foto, en Hoy) → Recordatorios» there is one a day for training, food, water and measurements, each with its time. They start
off. Turning on the first one asks for the notification permission; without it the switch stays off and says why.

Tapping the notification opens the tab where that is logged. The text is generic and carries no personal values.

- The settings live in the app (`lib/local/reminders.dart`); the native scheduler (`ReminderScheduler.kt`) keeps a copy for
  when the app is closed, and `ReminderReceiver.kt` puts the alarms back after a restart, an update or a change of time zone.
- They are inexact alarms (`setAndAllowWhileIdle`): never before the time, but Android may delay them to save battery.
- Closing the app by force takes the alarms away until it is opened again.

`bin/check-android.sh` checks the dates: end of the year, daylight saving time and a reminder that was missed.
