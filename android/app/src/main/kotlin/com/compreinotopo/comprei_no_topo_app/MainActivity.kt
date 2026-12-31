package com.compreinotopo.comprei_no_topo_app

import android.content.Intent
import com.compreinotopo.comprei_no_topo_app.widget.HomeWidget
import com.compreinotopo.comprei_no_topo_app.widget.HomeWidgetChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var homeWidget: HomeWidgetChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        homeWidget = HomeWidgetChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    /** A cold start already opens on the overview. */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.action == HomeWidget.OPEN_OVERVIEW) homeWidget?.openOverview()
    }
}
