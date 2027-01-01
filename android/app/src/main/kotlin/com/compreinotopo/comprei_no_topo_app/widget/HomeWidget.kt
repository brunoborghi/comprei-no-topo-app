package com.compreinotopo.comprei_no_topo_app.widget

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.widget.RemoteViews
import com.compreinotopo.comprei_no_topo_app.MainActivity
import com.compreinotopo.comprei_no_topo_app.R
import java.time.Instant

/** The 4 x 2 home screen widget: the move of the day, and a strip that follows the clock. */
class HomeWidget : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            NEXT_CARD -> {
                turn(context)
                redrawAll(context)
            }
            REDRAW -> redrawAll(context)
            else -> super.onReceive(context, intent)
        }
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        // Only the periodic work: a one-time job here would end, toggle WorkManager's
        // receivers and bring this same call back in a loop.
        WidgetWorker.schedule(context)
        redraw(context, manager, ids)
    }

    override fun onEnabled(context: Context) {
        WidgetWorker.schedule(context)
        WidgetWorker.runNow(context)
    }

    override fun onDisabled(context: Context) {
        WidgetWorker.cancel(context)
        context.getSystemService(AlarmManager::class.java).cancel(broadcast(context, REDRAW))
        WidgetStore(context).clear()
        WidgetStore(context).failed = false
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) =
        redraw(context, manager, intArrayOf(id))

    companion object {
        const val OPEN_OVERVIEW = "com.compreinotopo.widget.OPEN_OVERVIEW"
        private const val NEXT_CARD = "com.compreinotopo.widget.NEXT_CARD"
        private const val REDRAW = "com.compreinotopo.widget.REDRAW"

        /** The variable font needs API 26, and the receiver is off below it. */
        val isSupported get() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O

        /** Called by the app when it opens, comes back or signs in. */
        fun refresh(context: Context) {
            if (ids(context).isNotEmpty()) WidgetWorker.runNow(context)
        }

        internal fun redrawAll(context: Context) = redraw(context, AppWidgetManager.getInstance(context), ids(context))

        private fun ids(context: Context) = AppWidgetManager.getInstance(context)
            .getAppWidgetIds(ComponentName(context, HomeWidget::class.java))

        private fun turn(context: Context) {
            val store = WidgetStore(context)
            val snapshot = store.saved()?.let(::parse) ?: return
            store.turn = WidgetDeck(snapshot, Instant.now()).turn(store.turn)
        }

        private fun parse(saved: WidgetSaved) = try {
            WidgetSnapshot.parse(saved.body)
        } catch (_: Exception) {
            null
        }

        /** One at a time: the worker must not draw an old snapshot over the locked face. */
        @Synchronized
        private fun redraw(context: Context, manager: AppWidgetManager, ids: IntArray) {
            if (ids.isEmpty()) return
            val store = WidgetStore(context)
            val look = store.look
            val now = Instant.now()
            val saved = store.saved()
            val snapshot = saved?.let(::parse)
            val deck = snapshot?.let { WidgetDeck(it, now) }
            val face = if (store.locked) {
                WidgetFace.locked()
            } else if (saved != null && snapshot != null) {
                WidgetFace.of(snapshot, saved.confirmedAt, now, store.turn, look.masked)
            } else {
                WidgetFace.empty(waiting = !store.failed)
            }
            val fontScale = context.resources.configuration.fontScale
            val drawing = WidgetDrawing(WidgetDrawing.colours(look), WidgetFonts.load(context.assets), fontScale)
            fun views(size: SizeF) = RemoteViews(context.packageName, R.layout.home_widget).apply {
                setImageViewBitmap(
                    R.id.widget_image,
                    drawing.draw(face, size.width, size.height, context.resources.displayMetrics.density),
                )
                setContentDescription(R.id.widget_image, face.spoken)
                setInt(R.id.widget_background, "setBackgroundResource", background(look))
                setOnClickPendingIntent(R.id.widget_open, open(context))
                val turns = deck?.canTurn == true
                setOnClickPendingIntent(R.id.widget_strip, if (turns) broadcast(context, NEXT_CARD) else open(context))
                setContentDescription(R.id.widget_strip, context.getString(if (turns) R.string.widget_next else R.string.widget_open))
            }
            for (id in ids) {
                val sizes = sizes(manager.getAppWidgetOptions(id))
                manager.updateAppWidget(
                    id,
                    if (sizes.size > 1 && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        RemoteViews(sizes.associateWith(::views))
                    } else {
                        views(sizes.first())
                    },
                )
            }
            deck?.redrawAt(saved.confirmedAt)?.let { wakeAt(context, it) }
        }

        private fun background(look: WidgetLook) = when {
            look.light && look.highContrast -> R.drawable.widget_background_light_high_contrast
            look.light -> R.drawable.widget_background_light
            look.highContrast -> R.drawable.widget_background_dark_high_contrast
            else -> R.drawable.widget_background_dark
        }

        /** One image per orientation the launcher announces. */
        private fun sizes(options: Bundle): List<SizeF> {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                @Suppress("DEPRECATION")
                val announced = options.getParcelableArrayList<SizeF>(AppWidgetManager.OPTION_APPWIDGET_SIZES)
                announced?.distinct()?.filter { it.width > 0 && it.height > 0 }?.take(2)
                    ?.takeIf { it.isNotEmpty() }?.let { return it }
            }
            // Portrait is the narrow width and the tall height.
            val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH).takeIf { it > 0 } ?: 344
            val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT).takeIf { it > 0 } ?: 168
            return listOf(SizeF(width.toFloat(), height.toFloat()))
        }

        /** Does not wake the phone: the image only matters with the screen on. */
        private fun wakeAt(context: Context, at: Instant) = context.getSystemService(AlarmManager::class.java)
            .setWindow(AlarmManager.RTC, at.toEpochMilli(), WINDOW_MS, broadcast(context, REDRAW))

        private fun broadcast(context: Context, action: String): PendingIntent = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, HomeWidget::class.java).setAction(action),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        private fun open(context: Context): PendingIntent = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java).setAction(OPEN_OVERVIEW).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        private const val WINDOW_MS = 10 * 60 * 1000L
    }
}
