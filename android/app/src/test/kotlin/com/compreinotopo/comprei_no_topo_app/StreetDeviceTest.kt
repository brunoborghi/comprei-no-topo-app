package com.compreinotopo.comprei_no_topo_app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.Settings
import android.view.WindowManager.LayoutParams.FLAG_SECURE
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_STRONG
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/** A system without some of the settings screens. */
class PickyActivity : Activity() {
    val missing = mutableSetOf<String>()

    override fun startActivity(intent: Intent) {
        if (intent.action in missing) throw ActivityNotFoundException()
        super.startActivity(intent)
    }
}

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class StreetDeviceTest {
    private val activity = Robolectric.buildActivity(PickyActivity::class.java).setup().get()
    private val biometrics = FakeBiometrics().apply { available = StreetAvailability.NONE_ENROLLED }
    private val device = ActivityStreetDevice(activity, biometrics)

    private fun opened(): Intent? = shadowOf(activity).nextStartedActivity

    @Test
    fun `the screen is secure only while asked`() {
        fun secure() = activity.window.attributes.flags and FLAG_SECURE != 0
        assertFalse(secure())
        device.setSecure(true)
        assertTrue(secure())
        device.setSecure(false)
        assertFalse(secure())
    }

    @Test
    fun `each kind opens its settings`() {
        assertTrue(device.openSettings("app"))
        opened()!!.let {
            assertEquals(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, it.action)
            assertEquals("package:${activity.packageName}", it.dataString)
        }
        assertTrue(device.openSettings("location"))
        assertEquals(Settings.ACTION_LOCATION_SOURCE_SETTINGS, opened()!!.action)
        assertTrue(device.openSettings("biometrics"))
        opened()!!.let {
            assertEquals(Settings.ACTION_BIOMETRIC_ENROLL, it.action)
            assertEquals(
                BIOMETRIC_STRONG,
                it.getIntExtra(Settings.EXTRA_BIOMETRIC_AUTHENTICATORS_ALLOWED, 0),
            )
        }
        assertFalse(device.openSettings("other"))
        assertNull(opened())
    }

    @Test
    @Config(sdk = [29])
    @Suppress("DEPRECATION")
    fun `Android 10 enrolls a finger`() {
        assertTrue(device.openSettings("biometrics"))
        assertEquals(Settings.ACTION_FINGERPRINT_ENROLL, opened()!!.action)
    }

    @Test
    fun `the security screen stands in for the enrolment`() {
        activity.missing += Settings.ACTION_BIOMETRIC_ENROLL
        assertTrue(device.openSettings("biometrics"))
        assertEquals(Settings.ACTION_SECURITY_SETTINGS, opened()!!.action)

        activity.missing.clear()
        biometrics.available = StreetAvailability.NO_HARDWARE
        assertTrue(device.openSettings("biometrics"))
        assertEquals(Settings.ACTION_SECURITY_SETTINGS, opened()!!.action)
    }

    @Test
    fun `it says when nothing opened`() {
        activity.missing += Settings.ACTION_LOCATION_SOURCE_SETTINGS
        assertFalse(device.openSettings("location"))
    }
}
