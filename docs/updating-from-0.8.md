# Updating from 0.8

1. **Open Ritmo on the watch and on the phone, near each other,** and wait for the sessions to arrive. What had not
   left the old watch app is not read by the new one.
2. Install both on top of the old ones, without uninstalling:

   ```sh
   adb -s PHONE_ID install -r dist/ritmo-phone-release.apk
   adb -s WATCH_ID install -r dist/ritmo-watch-release.apk
   ```

3. Open Ritmo. It brings everything the first time (`lib/local/old_database.dart`), working on a copy. What came is in
   «Tu perfil (tu foto, en Hoy) → Traído de la versión anterior». If something fails it says so there, and it can be tried again.
4. Make a backup: «Tu perfil (tu foto, en Hoy) → Respaldar».

**Going back.** The old database is never touched. `dist/0.8.2/` has the previous APKs, but Android does not install an
older version on top of a newer one without `adb install -r -d`, and only on debuggable builds: back up first.

## What changes

| Before | Now |
| ------ | --- |
| Exercises written by hand | 711 in the catalog, 210 with a drawing. Known names are joined to them; the rest stay as your own |
| Reusable menus | Foods with the portion «1 menú», and a diet to check off in Comida |
| Planned meals | They are not brought: only what was eaten |
| Handing a session from the phone to the watch | Each one trains on its own, and the watch sends it when it ends |
| Samsung's exercise sessions, nutrition and heart rate | They stay in the old database. Sleep, steps and weight are brought |
