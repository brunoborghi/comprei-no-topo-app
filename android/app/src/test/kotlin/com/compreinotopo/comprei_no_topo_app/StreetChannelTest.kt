package com.compreinotopo.comprei_no_topo_app

import android.app.Application
import android.hardware.fingerprint.FingerprintManager
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.wifi.WifiManager
import android.os.Looper
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_STRONG
import androidx.biometric.BiometricPrompt
import androidx.fragment.app.FragmentActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.StandardMethodCodec
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.shadow.api.Shadow
import org.robolectric.shadows.ShadowBiometricManager
import org.robolectric.shadows.ShadowNetwork
import java.nio.ByteBuffer

internal class FakeBiometrics : StreetBiometrics {
    var available = StreetAvailability.READY
    var outcome = StreetOutcome.OK
    var reason: String? = null

    override fun availability() = available
    override fun unlock(reason: String, done: (StreetOutcome) -> Unit) {
        this.reason = reason
        done(outcome)
    }

    var changed = false
    var adoptions = 0
    override fun changed() = changed
    override fun bind(reason: String, done: (StreetOutcome) -> Unit) = unlock("bind $reason", done)
    override fun adopt() {
        adoptions++
    }
}

private class FakeDevice : StreetDevice {
    var shielded = false
    val opened = mutableListOf<String>()
    override fun setSecure(secure: Boolean) {
        shielded = secure
    }
    override fun openSettings(kind: String) = opened.add(kind)
}

/** Keeps the handler of the channel and what goes to the Dart side. */
private class FakeMessenger : BinaryMessenger {
    var handler: BinaryMessenger.BinaryMessageHandler? = null
    val sent = mutableListOf<String>()

    override fun send(channel: String, message: ByteBuffer?) = send(channel, message, null)
    override fun send(channel: String, message: ByteBuffer?, callback: BinaryMessenger.BinaryReply?) {
        assertEquals("comprei_no_topo/street", channel)
        val call = StandardMethodCodec.INSTANCE.decodeMethodCall(message!!.apply { flip() })
        assertNull("nothing about the network goes along", call.arguments)
        sent += call.method
    }
    override fun setMessageHandler(channel: String, handler: BinaryMessenger.BinaryMessageHandler?) {
        this.handler = handler
    }

    fun call(method: String, arguments: Any? = null): Any? {
        var answer: Any? = "no answer"
        handler!!.onMessage(
            StandardMethodCodec.INSTANCE.encodeMethodCall(MethodCall(method, arguments)).apply { flip() },
        ) { reply -> answer = reply?.let { it.flip(); StandardMethodCodec.INSTANCE.decodeEnvelope(it) } }
        return answer
    }
}

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class StreetChannelTest {
    private val app: Application = RuntimeEnvironment.getApplication()
    private val biometrics = FakeBiometrics()
    private val messenger = FakeMessenger()
    private val device = FakeDevice()

    @Test
    fun `availability answers each state`() {
        StreetChannel(app, messenger, biometrics, device)
        for ((state, value) in mapOf(
            StreetAvailability.READY to "ready",
            StreetAvailability.NONE_ENROLLED to "noneEnrolled",
            StreetAvailability.NO_HARDWARE to "noHardware",
        )) {
            biometrics.available = state
            assertEquals(value, messenger.call("availability"))
        }
    }

    @Test
    fun `unlock answers each outcome and passes the reason`() {
        StreetChannel(app, messenger, biometrics, device)
        for ((outcome, value) in mapOf(
            StreetOutcome.OK to "ok",
            StreetOutcome.CANCELED to "canceled",
            StreetOutcome.LOCKED_TEMPORARILY to "lockedTemporarily",
            StreetOutcome.LOCKED_PERMANENTLY to "lockedPermanently",
            StreetOutcome.FAILED to "failed",
            StreetOutcome.CHANGED to "changed",
        )) {
            biometrics.outcome = outcome
            assertEquals(value, messenger.call("unlock", mapOf("reason" to "Abrir")))
            assertEquals("Abrir", biometrics.reason)
        }
    }

    @Test
    fun `the trusted biometrics go through the channel`() {
        StreetChannel(app, messenger, biometrics, device)
        assertEquals(false, messenger.call("biometricsChanged"))
        biometrics.changed = true
        assertEquals(true, messenger.call("biometricsChanged"))
        assertEquals("ok", messenger.call("bind", mapOf("reason" to "Confirmar")))
        assertEquals("bind Confirmar", biometrics.reason)
        assertNull(messenger.call("adopt"))
        assertEquals(1, biometrics.adoptions)
    }

    @Test
    fun `the screen and the settings go through the channel`() {
        StreetChannel(app, messenger, biometrics, device)
        assertNull(messenger.call("setSecure", mapOf("secure" to true)))
        assertTrue(device.shielded)
        messenger.call("setSecure", mapOf("secure" to false))
        assertFalse(device.shielded)
        assertEquals(true, messenger.call("openSettings", mapOf("kind" to "location")))
        assertEquals(listOf("location"), device.opened)
    }

    @Test
    fun `an unknown method is not implemented`() {
        StreetChannel(app, messenger, biometrics, device)
        assertNull(messenger.call("other"))
    }

    @Test
    fun `each status of the system becomes an availability`() {
        assertEquals(StreetAvailability.READY, StreetAvailability.of(BiometricManager.BIOMETRIC_SUCCESS))
        assertEquals(StreetAvailability.NONE_ENROLLED, StreetAvailability.of(BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED))
        for (status in listOf(
            BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE,
            BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE,
            BiometricManager.BIOMETRIC_ERROR_SECURITY_UPDATE_REQUIRED,
            BiometricManager.BIOMETRIC_ERROR_UNSUPPORTED,
            BiometricManager.BIOMETRIC_STATUS_UNKNOWN,
        )) assertEquals(StreetAvailability.NO_HARDWARE, StreetAvailability.of(status))
    }

    @Test
    fun `each error of the prompt becomes an outcome`() {
        val outcomes = mutableListOf<StreetOutcome>()
        val answer = StrongBiometrics.answer(null) { outcomes += it }
        answer.onAuthenticationFailed()
        assertTrue("a wrong finger keeps the prompt open", outcomes.isEmpty())
        for ((error, outcome) in mapOf(
            BiometricPrompt.ERROR_USER_CANCELED to StreetOutcome.CANCELED,
            BiometricPrompt.ERROR_NEGATIVE_BUTTON to StreetOutcome.CANCELED,
            BiometricPrompt.ERROR_CANCELED to StreetOutcome.CANCELED,
            BiometricPrompt.ERROR_LOCKOUT to StreetOutcome.LOCKED_TEMPORARILY,
            BiometricPrompt.ERROR_LOCKOUT_PERMANENT to StreetOutcome.LOCKED_PERMANENTLY,
            BiometricPrompt.ERROR_TIMEOUT to StreetOutcome.FAILED,
            BiometricPrompt.ERROR_NO_BIOMETRICS to StreetOutcome.FAILED,
        )) {
            outcomes.clear()
            answer.onAuthenticationError(error, "")
            assertEquals(listOf(outcome), outcomes)
        }
    }

    @Test
    fun `the prompt takes only strong biometrics`() {
        val info = StrongBiometrics.prompt("Abrir", "Cancelar")
        assertEquals(BIOMETRIC_STRONG, info.allowedAuthenticators)
        assertEquals("Cancelar", info.negativeButtonText)
        assertEquals("Abrir", info.title)
    }

    private fun fingers(activity: FragmentActivity, count: Int) {
        shadowOf(activity.getSystemService(FingerprintManager::class.java)).apply {
            setIsHardwareDetected(true)
            setDefaultFingerprints(count)
        }
    }

    /** There the library would open a prompt that never answers. */
    @Test
    @Config(sdk = [26, 28])
    fun `before Android 10 there is no biometrics, even with a finger`() {
        val activity = Robolectric.buildActivity(FragmentActivity::class.java).setup().get()
        fingers(activity, 1)
        val strong = StrongBiometrics(activity)
        assertEquals(StreetAvailability.NO_HARDWARE, strong.availability())
        val outcomes = mutableListOf<StreetOutcome>()
        strong.unlock("Abrir") { outcomes += it }
        assertEquals(listOf(StreetOutcome.FAILED), outcomes)
    }

    @Test
    @Config(sdk = [29])
    fun `on Android 10 the finger answers when the strength is unknown`() {
        shadowOf(app.getSystemService(android.app.KeyguardManager::class.java)).setIsDeviceSecure(true)
        Shadow.extract<ShadowBiometricManager>(
            app.getSystemService(android.hardware.biometrics.BiometricManager::class.java),
        ).setCanAuthenticate(true)
        val activity = Robolectric.buildActivity(FragmentActivity::class.java).setup().get()
        assertEquals(
            BiometricManager.BIOMETRIC_STATUS_UNKNOWN,
            BiometricManager.from(activity).canAuthenticate(BIOMETRIC_STRONG),
        )
        fingers(activity, 1)
        assertEquals(StreetAvailability.READY, StrongBiometrics(activity).availability())
        fingers(activity, 0)
        assertEquals(StreetAvailability.NONE_ENROLLED, StrongBiometrics(activity).availability())
    }

    @Test
    fun `with the activity in the background it answers at once`() {
        val controller = Robolectric.buildActivity(FragmentActivity::class.java).setup()
        controller.pause().stop().saveInstanceState(android.os.Bundle())
        val outcomes = mutableListOf<StreetOutcome>()
        StrongBiometrics(controller.get()).unlock("Abrir") { outcomes += it }
        assertEquals(listOf(StreetOutcome.FAILED), outcomes)
    }

    @Test
    fun `it tells when the Wi-Fi comes, moves and goes`() {
        val seen = mutableListOf<Boolean>()
        val wifi = StreetWifi(app) { seen += it }
        wifi.start()
        val info = shadowOf(app.getSystemService(WifiManager::class.java).connectionInfo)
        val network: Network = ShadowNetwork.newInstance(1)
        val capabilities = NetworkCapabilities()
        fun settle() = shadowOf(Looper.getMainLooper()).idle()

        info.setBSSID("0a:00:00:00:00:01")
        wifi.callback.onAvailable(network)
        wifi.callback.onCapabilitiesChanged(network, capabilities)
        settle()
        assertEquals("only the signal changed", listOf(true), seen)

        info.setBSSID("0a:00:00:00:00:02")
        wifi.callback.onCapabilitiesChanged(network, capabilities)
        settle()
        assertEquals(listOf(true, true), seen)

        // The phone holds both networks for a moment when it moves between them.
        val next: Network = ShadowNetwork.newInstance(2)
        wifi.callback.onAvailable(next)
        wifi.callback.onLost(network)
        wifi.callback.onLost(next)
        settle()
        assertEquals(listOf(true, true, true, true, false), seen)

        wifi.stop()
        val callbacks = shadowOf(app.getSystemService(ConnectivityManager::class.java)).networkCallbacks
        assertFalse(callbacks.contains(wifi.callback))
    }

    @Test
    fun `the change reaches the app without the network in it`() {
        val channel = StreetChannel(app, messenger, biometrics, device)
        val callback = shadowOf(app.getSystemService(ConnectivityManager::class.java)).networkCallbacks.single()
        val network: Network = ShadowNetwork.newInstance(1)
        callback.onAvailable(network)
        callback.onLost(network)
        shadowOf(Looper.getMainLooper()).idle()
        assertEquals(listOf("networkChanged", "networkLost"), messenger.sent)
        channel.dispose()
        assertNull(messenger.handler)
    }
}
