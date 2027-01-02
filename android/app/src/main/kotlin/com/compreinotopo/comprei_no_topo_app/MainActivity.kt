package com.compreinotopo.comprei_no_topo_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Intent
import android.os.Build
import android.os.Bundle
import com.compreinotopo.comprei_no_topo_app.widget.HomeWidget
import com.compreinotopo.comprei_no_topo_app.widget.HomeWidgetChannel
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

/** The biometric prompt of the street mode needs a FragmentActivity. */
class MainActivity : FlutterFragmentActivity() {
    private var homeWidget: HomeWidgetChannel? = null
    private var street: StreetChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        // Creating a channel asks for nothing and never resets what the user chose.
        getSystemService(NotificationManager::class.java).createNotificationChannel(
            NotificationChannel(
                getString(R.string.notices_channel),
                getString(R.string.notices_channel_name),
                NotificationManager.IMPORTANCE_DEFAULT,
            ),
        )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        homeWidget = HomeWidgetChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        val biometrics = StrongBiometrics(this)
        street = StreetChannel(
            this,
            flutterEngine.dartExecutor.binaryMessenger,
            biometrics,
            ActivityStreetDevice(this, biometrics),
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        street?.dispose()
        street = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** A cold start already opens on the overview. */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.action == HomeWidget.OPEN_OVERVIEW) homeWidget?.openOverview()
    }
}
