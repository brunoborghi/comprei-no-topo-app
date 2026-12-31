package com.compreinotopo.comprei_no_topo_app.widget

import android.app.Activity
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import android.os.Bundle
import android.widget.Button
import android.widget.TextView
import com.compreinotopo.comprei_no_topo_app.R

/** The diary of the proof, to read on the device and send back. */
class ProofActivity : Activity() {
    private val store by lazy { getSharedPreferences("widget_proof", MODE_PRIVATE) }
    private val listener = SharedPreferences.OnSharedPreferenceChangeListener { _, _ -> runOnUiThread(::show) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_proof)
        findViewById<Button>(R.id.proof_run).setOnClickListener { ProofWorker.runNow(this) }
        findViewById<Button>(R.id.proof_share).setOnClickListener {
            val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, report())
            startActivity(Intent.createChooser(send, null))
        }
    }

    override fun onStart() {
        super.onStart()
        store.registerOnSharedPreferenceChangeListener(listener)
        show()
    }

    override fun onStop() {
        store.unregisterOnSharedPreferenceChangeListener(listener)
        super.onStop()
    }

    private fun show() {
        findViewById<TextView>(R.id.proof_report).text = report()
    }

    private fun report() = ProofLog.report(
        ProofLog(this).runs(),
        "${Build.MANUFACTURER} ${Build.MODEL} · Android ${Build.VERSION.RELEASE}",
    )
}
