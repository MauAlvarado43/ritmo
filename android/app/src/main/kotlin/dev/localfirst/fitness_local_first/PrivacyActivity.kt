package dev.localfirst.fitness_local_first

import android.app.Activity
import android.os.Bundle
import android.widget.ScrollView
import android.widget.TextView

/** What Health Connect shows when someone asks why the app wants to read their data. */
class PrivacyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val pad = (24 * resources.displayMetrics.density).toInt()
        setContentView(ScrollView(this).apply {
            addView(TextView(context).apply {
                setPadding(pad, pad * 2, pad, pad)
                textSize = 17f
                text = getString(R.string.health_reason)
            })
        })
    }
}
