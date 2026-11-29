# Importar histórico de Samsung Health

Ritmo incluye **Salud → Samsung Health** y el acceso desde Progreso. La importación por período es de lectura desde Health Connect: fechas, categorías, permisos del sistema y copia en SQLite privado del teléfono. No usa un backend, una cuenta de Ritmo ni una API cloud; no escribe ni elimina registros de Samsung Health/Health Connect.

## Preparar el S24 Ultra

1. Actualiza Samsung Health y Health Connect cuando haya actualizaciones disponibles. En Android 14 o posterior, Health Connect forma parte del sistema.
2. Abre Samsung Health → Ajustes → Health Connect. Permite a **Samsung Health escribir** las categorías que quieras compartir. Dar a Ritmo permiso de lectura no activa la escritura de Samsung.
3. Abre Samsung Health y sincroniza el Watch con el teléfono. Ritmo consulta Health Connect desde el teléfono.
4. Instala el APK actualizado sin desinstalar:

```sh
bin/build.sh
adb -s <ID_TELEFONO> install -r dist/ritmo-phone-release.apk
```

5. En Ritmo abre Salud → Samsung Health. Elige 30/90/365 días o un intervalo personalizado y categorías. Toca **Autorizar e importar** y concede los permisos elegidos en Android. Desde Sueño también puedes abrir la importación con esa categoría preseleccionada.
6. Para fechas antiguas, activa **Solicitar acceso a datos antiguos**. Solo se solicita el permiso histórico si está disponible y el intervalo lo necesita. Si lo deniegas, se importará lo que Health Connect permita y se mostrará la limitación.
7. Mantén Ritmo en primer plano hasta terminar. **Importar / actualizar** incorpora registros nuevos o corregidos sin duplicarlos. Las categorías denegadas se omiten y se identifican en el resultado.

## Qué se puede traer

| Categoría | Copia y presentación |
| --- | --- |
| Pasos | Agregado diario calculado por Health Connect, filtrado a Samsung Health; gráfica por día |
| Distancia | Agregado diario de distancia compartida, calculado por Health Connect; gráfica en km |
| Sesiones | Tipo, título/notas, intervalo y segmentos/repeticiones cuando la fuente los comparte; historial con duración |
| Peso | Mediciones en gramos; gráfica en kg usando la última medición de cada día |
| Pulso | Muestras con timestamp/bpm; promedio por fecha de medición y detalle por registro |
| Sueño | Intervalo, título/notas y etapas disponibles; gráfica de duración de sesiones, que puede incluir tiempo despierto |
| Alimentación | Nombre, kcal y macros presentes; valores ausentes se conservan como desconocidos |

La disponibilidad depende de Samsung Health y de lo que haya escrito en Health Connect. Ritmo no inventa series, cargas, alimentos ni muestras. Las importaciones conservan origen **Samsung Health**; no se suman automáticamente a registros de fuerza, comidas o carreras manuales de Ritmo, evitando contar dos veces una actividad registrada en ambas apps. La lista muestra hasta 100 registros recientes; las gráficas usan todos los importados del período.

## Límites del histórico antiguo

El permiso histórico permite acceder a datos antiguos **ya almacenados en Health Connect**. Sin él, la lectura se limita a los 30 días anteriores a la primera autorización y a los datos posteriores. Ritmo comprueba disponibilidad; no asume que el permiso exista en todos los Android.

Samsung documenta la transferencia de datos nuevos o actualizados al conectar ambas aplicaciones. Esto no garantiza que todo el histórico que ves en Samsung haya sido transferido. Comprueba sus entradas/origen en Health Connect → Datos y acceso. Ampliar las fechas en Ritmo no recupera registros ausentes allí.

Para datos anteriores ausentes, Samsung ofrece **Samsung Health → Ajustes → Descargar datos personales**. Es una posible segunda vía. Este incremento **no incluye un parser de esa exportación**: habrá que revisar un archivo real para identificar versiones, columnas, fechas, unidades y archivos asociados antes de implementar una importación fiable. Ritmo no solicita tu contraseña Samsung.

## Integridad y recuperación

SQLite 4 incorporó `health_records`, `health_heart_samples`, `health_import_jobs` y `health_import_staging`. SQLite 5 conserva esas tablas y añade perfil, medidas y sueño manual; las migraciones desde versiones 1/2/3/4 no borran datos.

Contrato Android versionado: categoría, origen, ID externo, timestamps UTC, offset disponible, fecha de modificación y datos presentes. UUID v5 derivado de origen/categoría/ID externo y restricción UNIQUE de esa combinación. Si la fuente no aporta offset, se conserva como desconocido en el contenido original y se usa el huso del teléfono al importar para presentarlo; cambiar después el huso del teléfono no crea una revisión ficticia ni un conflicto. Pasos/distancia agregados usan identidad estable por categoría/fecha; son agregados de la API.

Las páginas se validan y se guardan en staging. Solo tras terminar todas las categorías autorizadas y verificar otra vez los permisos se publican en una transacción. Igual ID/contenido es un reintento inocuo; una versión más reciente actualiza el registro y reemplaza sus muestras hijas. Versiones atrasadas se ignoran. Igual revisión con contenido diferente produce conflicto y rollback. Un fallo o cierre conserva la copia anterior; la siguiente importación reinicia desde la primera página sin duplicados y sin reutilizar tokens potencialmente vencidos.

Es una **copia importada**, no un espejo bidireccional: las bajas posteriores de Samsung no eliminan automáticamente copias locales. Un resultado vacío no se interpreta como eliminación. **Borrar copias importadas** elimina este módulo tras confirmarlo; no borra registros manuales ni el origen. Revocar permisos tampoco elimina copias guardadas. No se solicita lectura en segundo plano. Sueño comprueba novedades de los últimos 28 días al abrir/reanudar Ritmo en primer plano, únicamente con permisos ya concedidos y sin pedir nuevos. [Flujo actual](routines-and-daily-records.md).

## Verificación

Tests SQLite: migración 3 → 4, conservación, staging, interrupciones, páginas repetidas, integridad/origen, actualizaciones/conflictos, permisos parciales, unidades y fechas de muestras. UI: entrada desde Progreso, importación, gráfica de peso y repetición sin duplicados. El alcance del histórico real Samsung requiere comprobarse en el S24 Ultra; esa prueba todavía no está realizada.

Referencias oficiales: [Samsung/Health Connect](https://developer.samsung.com/health/blog/en/accessing-samsung-health-data-through-health-connect), [lectura histórica](https://developer.android.com/health-and-fitness/health-connect/read-data), [agregación](https://developer.android.com/health-and-fitness/health-connect/aggregate-data), [SDK](https://developer.android.com/jetpack/androidx/releases/health-connect) y [descarga de datos personales de Samsung](https://www.samsung.com/us/support/answer/ANS10001379/).

SQLite 7 conserva el histórico importado. La comprobación automática de Sueño reutiliza el importador y sus reglas de deduplicación; no mezcla ni borra registros manuales.
