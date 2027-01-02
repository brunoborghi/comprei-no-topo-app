package com.compreinotopo.comprei_no_topo_app.widget

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** What the app tells the widget. The other side is lib/app/home_widget_sync.dart. */
internal class HomeWidgetChannel(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "comprei_no_topo/home_widget")

    init {
        channel.setMethodCallHandler { call, result ->
            if (HomeWidget.isSupported) {
                when (call.method) {
                    "look" -> {
                        val store = WidgetStore(context)
                        store.look = WidgetLook(
                            light = call.argument<Boolean>("light") == true,
                            highContrast = call.argument<Boolean>("highContrast") == true,
                            masked = call.argument<Boolean>("masked") != false,
                        )
                        // Absent while the app has not read the mode: what was kept holds.
                        val locked = call.argument<Boolean>("locked") ?: store.locked
                        val opened = store.locked && !locked
                        store.locked = locked
                        HomeWidget.redrawAll(context)
                        if (opened) HomeWidget.refresh(context)
                    }
                    "refresh" -> HomeWidget.refresh(context)
                    "clear" -> {
                        WidgetStore(context).clear()
                        HomeWidget.redrawAll(context)
                    }
                    else -> return@setMethodCallHandler result.notImplemented()
                }
            }
            result.success(null)
        }
    }

    fun openOverview() = channel.invokeMethod("openOverview", null)
}
