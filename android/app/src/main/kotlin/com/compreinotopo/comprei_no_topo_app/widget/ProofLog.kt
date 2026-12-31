package com.compreinotopo.comprei_no_topo_app.widget

import android.content.Context
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import org.json.JSONArray
import org.json.JSONObject

/** One background run. Never holds the token, the account or a balance. */
internal data class ProofRun(
    val at: Long,
    val manual: Boolean,
    /** Seconds since this process started: a small number means the app was closed. */
    val processAgeSeconds: Long,
    val signedIn: Boolean,
    /** Whether the token was minted by this run. */
    val renewed: Boolean,
    val status: Int?,
    val error: String?,
    val bucket: Int?,
) {
    val ok get() = status == 200

    val outcome get() = when {
        ok -> "Sessão ok"
        !signedIn -> "Sem sessão"
        status != null -> "Erro $status"
        else -> "Sem resposta"
    }
}

internal class ProofLog(context: Context) {
    private val store = context.applicationContext.getSharedPreferences("widget_proof", Context.MODE_PRIVATE)

    fun runs(): List<ProofRun> {
        val array = JSONArray(store.getString(KEY, "[]"))
        return (0 until array.length()).map { i ->
            val o = array.getJSONObject(i)
            ProofRun(
                at = o.getLong("at"),
                manual = o.getBoolean("manual"),
                processAgeSeconds = o.getLong("age"),
                signedIn = o.getBoolean("signedIn"),
                renewed = o.getBoolean("renewed"),
                status = if (o.has("status")) o.getInt("status") else null,
                error = if (o.has("error")) o.getString("error") else null,
                bucket = if (o.has("bucket")) o.getInt("bucket") else null,
            )
        }
    }

    @Synchronized
    fun add(run: ProofRun) {
        val array = JSONArray()
        (runs() + run).takeLast(LIMIT).forEach {
            array.put(
                JSONObject()
                    .put("at", it.at)
                    .put("manual", it.manual)
                    .put("age", it.processAgeSeconds)
                    .put("signedIn", it.signedIn)
                    .put("renewed", it.renewed)
                    .putOpt("status", it.status)
                    .putOpt("error", it.error)
                    .putOpt("bucket", it.bucket),
            )
        }
        store.edit().putString(KEY, array.toString()).commit()
    }

    companion object {
        private const val KEY = "runs"
        private const val LIMIT = 400

        fun report(runs: List<ProofRun>, device: String): String {
            val stamp = SimpleDateFormat("dd/MM HH:mm", Locale.forLanguageTag("pt-BR"))
            val automatic = runs.filter { !it.manual }
            val gaps = automatic.zipWithNext { a, b -> (b.at - a.at) / 60_000 }.sorted()
            val lines = mutableListOf(
                device,
                "Automáticas: ${automatic.size}, com sessão ok: ${automatic.count { it.ok }}",
                "Token renovado com o app fechado: " +
                    automatic.count { it.ok && it.renewed && it.processAgeSeconds < COLD_SECONDS },
            )
            if (gaps.isNotEmpty()) {
                lines += "Intervalo: mediana ${gaps[gaps.size / 2]} min, maior ${gaps.last()} min"
            }
            lines += ""
            runs.asReversed().mapTo(lines) { run ->
                listOfNotNull(
                    stamp.format(Date(run.at)),
                    run.outcome,
                    run.error,
                    if (run.renewed) "token novo" else null,
                    if (run.processAgeSeconds < COLD_SECONDS) "app fechado" else "app em memória",
                    if (run.manual) "manual" else null,
                    run.bucket?.let { "faixa $it" },
                ).joinToString(" · ")
            }
            return lines.joinToString("\n")
        }

        private const val COLD_SECONDS = 30
    }
}
