package com.compreinotopo.comprei_no_topo_app.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.widget.RemoteViews
import com.compreinotopo.comprei_no_topo_app.MainActivity
import com.compreinotopo.comprei_no_topo_app.R
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/** Proof of the home screen widget: sample figures, real session check in the strip. */
class ProofWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        // Only the periodic work: a one-time job here would end, toggle WorkManager's
        // receivers and bring this same call back in a loop.
        ProofWorker.schedule(context)
        redraw(context, manager, ids)
    }

    override fun onEnabled(context: Context) = ProofWorker.schedule(context)

    override fun onDisabled(context: Context) = ProofWorker.cancel(context)

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) =
        redraw(context, manager, intArrayOf(id))

    companion object {
        fun redrawAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            redraw(context, manager, manager.getAppWidgetIds(ComponentName(context, ProofWidget::class.java)))
        }

        private fun redraw(context: Context, manager: AppWidgetManager, ids: IntArray) {
            if (ids.isEmpty()) return
            val face = face(ProofLog(context).runs())
            val fonts = WidgetFonts.load(context.assets)
            for (id in ids) {
                val options = manager.getAppWidgetOptions(id)
                // Portrait is the narrow width and the tall height.
                val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH).takeIf { it > 0 } ?: 344
                val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT).takeIf { it > 0 } ?: 168
                val views = RemoteViews(context.packageName, R.layout.widget_proof)
                views.setImageViewBitmap(
                    R.id.widget_image,
                    WidgetDrawing.draw(
                        face,
                        fonts,
                        width.toFloat(),
                        height.toFloat(),
                        context.resources.displayMetrics.density,
                        context.resources.configuration.fontScale,
                    ),
                )
                views.setContentDescription(
                    R.id.widget_image,
                    "Widget de teste, com números de exemplo. ${face.stripStart}. ${face.stripEnd}.",
                )
                views.setOnClickPendingIntent(R.id.widget_open_app, open(context, 0, MainActivity::class.java))
                views.setOnClickPendingIntent(R.id.widget_open_log, open(context, 1, ProofActivity::class.java))
                manager.updateAppWidget(id, views)
            }
        }

        private fun open(context: Context, code: Int, target: Class<*>): PendingIntent = PendingIntent.getActivity(
            context,
            code,
            Intent(context, target).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        internal fun face(runs: List<ProofRun>): WidgetFace {
            val last = runs.lastOrNull()
            return WidgetFace(
                label = "Exemplo",
                time = last?.let {
                    SimpleDateFormat("HH:mm", Locale.forLanguageTag("pt-BR")).format(Date(it.at))
                } ?: "—",
                figure = "+1,24%",
                support = "+R$ 2.284,10",
                series = SAMPLE,
                stripStart = last?.outcome ?: "Aguardando",
                stripStartOk = last?.ok ?: true,
                stripEnd = "${runs.count { it.ok }} de ${runs.size} ok",
            )
        }

        private val SAMPLE = listOf(
            100.0, 100.6, 101.5, 101.1, 102.3, 103.4, 103.0, 104.2, 105.6, 106.4, 107.8, 107.1, 108.9, 110.2, 109.0,
            107.2, 105.1, 103.6, 102.2, 101.5, 102.4, 103.1, 102.6, 103.9, 104.8, 104.2, 105.3, 106.0, 105.6, 106.7,
        )
    }
}
