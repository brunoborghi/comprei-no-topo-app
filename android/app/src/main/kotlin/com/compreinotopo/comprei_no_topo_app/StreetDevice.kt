package com.compreinotopo.comprei_no_topo_app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.WindowManager.LayoutParams.FLAG_SECURE
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_STRONG

internal interface StreetDevice {
    /** No screenshot, and no picture of the app among the recent ones. */
    fun setSecure(secure: Boolean)

    /** [kind] is a StreetSettingsKind of the Dart side. False when nothing opened. */
    fun openSettings(kind: String): Boolean
}

internal class ActivityStreetDevice(
    private val activity: Activity,
    private val biometrics: StreetBiometrics,
) : StreetDevice {
    override fun setSecure(secure: Boolean) =
        if (secure) activity.window.addFlags(FLAG_SECURE) else activity.window.clearFlags(FLAG_SECURE)

    override fun openSettings(kind: String): Boolean = when (kind) {
        "app" -> open(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", activity.packageName, null)),
        )
        "location" -> open(Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS))
        "biometrics" -> enroll()?.let(::open) == true || open(Intent(Settings.ACTION_SECURITY_SETTINGS))
        else -> false
    }

    /** Null without a strong sensor: the enrolment would close at once. */
    @Suppress("DEPRECATION")
    private fun enroll(): Intent? = when {
        biometrics.availability() != StreetAvailability.NONE_ENROLLED -> null
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.R -> Intent(Settings.ACTION_BIOMETRIC_ENROLL)
            .putExtra(Settings.EXTRA_BIOMETRIC_AUTHENTICATORS_ALLOWED, BIOMETRIC_STRONG)
        else -> Intent(Settings.ACTION_FINGERPRINT_ENROLL)
    }

    private fun open(intent: Intent): Boolean = try {
        activity.startActivity(intent)
        true
    } catch (_: ActivityNotFoundException) {
        false
    } catch (_: SecurityException) {
        false
    }
}
