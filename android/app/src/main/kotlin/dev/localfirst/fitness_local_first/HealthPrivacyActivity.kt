package dev.localfirst.fitness_local_first

import android.app.Activity
import android.os.Bundle
import android.widget.ScrollView
import android.widget.TextView

class HealthPrivacyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val content = TextView(this).apply {
            text = "Ritmo · Datos de salud\n\n" +
                "Ritmo lee las categorías que elijas de Samsung Health mediante Health Connect " +
                "para mostrar tu histórico y gráficas. El permiso histórico permite leer datos antiguos " +
                "que ya estén disponibles en Health Connect.\n\n" +
                "La importación se inicia desde la app. Las copias quedan en SQLite privado en este teléfono. " +
                "Ritmo no escribe ni borra datos de Samsung Health o Health Connect; no solicita lectura en segundo plano. " +
                "No envía estos datos a servidores, anunciantes o asistentes de IA.\n\n" +
                "Puedes revocar permisos desde Health Connect y borrar las copias importadas desde la pantalla " +
                "Samsung Health de Ritmo. Revocar permisos no elimina copias ya importadas. " +
                "Las bajas de la fuente no se propagan automáticamente a esta copia local."
            textSize = 18f
            setPadding(40, 64, 40, 64)
        }
        setContentView(ScrollView(this).apply { addView(content) })
    }
}
