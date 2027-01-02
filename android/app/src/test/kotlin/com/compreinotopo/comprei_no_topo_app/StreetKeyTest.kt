package com.compreinotopo.comprei_no_topo_app

import android.app.Application
import android.security.keystore.KeyPermanentlyInvalidatedException
import android.security.keystore.KeyProperties
import androidx.fragment.app.FragmentActivity
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import java.io.File
import java.security.ProviderException
import javax.crypto.Cipher
import javax.crypto.spec.SecretKeySpec

/** The keystore of the device, which Robolectric does not have. */
internal class FakeVault : StreetVault {
    val keys = mutableSetOf<String>()
    private val invalid = mutableSetOf<String>()
    var refuses = false

    fun enrollAnotherFinger() = invalid.addAll(keys)

    override fun aliases() = keys.toList()
    override fun create(alias: String) {
        if (refuses) throw ProviderException("no biometrics")
        keys += alias
    }
    override fun cipher(alias: String): Cipher {
        check(alias in keys)
        if (alias in invalid) throw KeyPermanentlyInvalidatedException()
        return Cipher.getInstance("AES/CBC/PKCS5Padding").apply {
            init(Cipher.ENCRYPT_MODE, SecretKeySpec(ByteArray(16), "AES"))
        }
    }
    override fun delete(alias: String) {
        keys -= alias
    }
}

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class StreetKeyTest {
    private val app: Application = RuntimeEnvironment.getApplication()
    private val vault = FakeVault()
    private val key = StreetKey(app, vault)

    private fun trusted() = key.create().also(key::trust)

    @Test
    fun `a device that never trusted a key has none`() {
        assertEquals(StreetKeyCheck.Missing, key.check())
        key.create()
        assertEquals("created, but not trusted", StreetKeyCheck.Missing, key.check())
    }

    @Test
    fun `a trusted key works, also after the app restarts`() {
        trusted()
        assertTrue(key.check() is StreetKeyCheck.Ready)
        assertTrue(StreetKey(app, vault).check() is StreetKeyCheck.Ready)
    }

    @Test
    fun `another finger changes it`() {
        trusted()
        vault.enrollAnotherFinger()
        assertEquals(StreetKeyCheck.Changed, key.check())
    }

    /** Removing the screen lock may erase the key. */
    @Test
    fun `a key that is gone is a change, not a new device`() {
        trusted()
        vault.keys.clear()
        assertEquals(StreetKeyCheck.Changed, key.check())
    }

    @Test
    fun `a new key only counts once trusted, and the old one goes away`() {
        trusted()
        vault.enrollAnotherFinger()
        val next = key.create()
        assertEquals("the prompt was canceled", StreetKeyCheck.Changed, key.check())
        key.trust(next)
        assertTrue(key.check() is StreetKeyCheck.Ready)
        assertEquals(setOf(next), vault.keys)
    }

    @Test
    fun `keys of others stay`() {
        vault.keys += "other"
        trusted()
        trusted()
        assertTrue("other" in vault.keys)
        assertEquals(2, vault.keys.size)
    }

    @Test
    fun `without biometrics, what comes later is a change`() {
        key.trustNone()
        assertEquals(StreetKeyCheck.Changed, key.check())
        trusted()
        assertTrue(key.check() is StreetKeyCheck.Ready)
    }

    @Test
    fun `the record stays out of the backup`() {
        trusted()
        assertTrue(File(app.noBackupFilesDir, "street_key").exists())
    }

    @Test
    @Config(sdk = [29, 30, 34])
    fun `the key asks for the biometrics and dies with them`() {
        val spec = AndroidVault.spec("street.x")
        assertTrue(spec.isUserAuthenticationRequired)
        assertTrue(spec.isInvalidatedByBiometricEnrollment)
        assertEquals(KeyProperties.PURPOSE_ENCRYPT, spec.purposes)
        if (android.os.Build.VERSION.SDK_INT >= 30) {
            assertEquals(KeyProperties.AUTH_BIOMETRIC_STRONG, spec.userAuthenticationType)
            assertEquals("each use asks again", 0, spec.userAuthenticationValidityDurationSeconds)
        }
    }

    // What StrongBiometrics does with the key. Android 10, where the finger answers.

    private fun strong(fingers: Int): Pair<FragmentActivity, StrongBiometrics> {
        shadowOf(app.getSystemService(android.app.KeyguardManager::class.java)).setIsDeviceSecure(true)
        org.robolectric.shadow.api.Shadow.extract<org.robolectric.shadows.ShadowBiometricManager>(
            app.getSystemService(android.hardware.biometrics.BiometricManager::class.java),
        ).setCanAuthenticate(true)
        val activity = Robolectric.buildActivity(FragmentActivity::class.java).setup().get()
        enroll(activity, fingers)
        return activity to StrongBiometrics(activity, key)
    }

    private fun enroll(activity: FragmentActivity, fingers: Int) =
        shadowOf(activity.getSystemService(android.hardware.fingerprint.FingerprintManager::class.java)).run {
            setIsHardwareDetected(true)
            setDefaultFingerprints(fingers)
        }

    @Test
    @Config(sdk = [29])
    fun `a changed key answers at once, without the prompt`() {
        val (_, strong) = strong(fingers = 1)
        trusted()
        assertFalse(strong.changed())
        vault.enrollAnotherFinger()
        assertTrue(strong.changed())
        val outcomes = mutableListOf<StreetOutcome>()
        strong.unlock("Abrir") { outcomes += it }
        assertEquals(listOf(StreetOutcome.CHANGED), outcomes)
    }

    @Test
    @Config(sdk = [29])
    fun `adopt trusts the finger of now, and only once`() {
        val (_, strong) = strong(fingers = 1)
        strong.adopt()
        assertTrue(key.check() is StreetKeyCheck.Ready)
        vault.enrollAnotherFinger()
        strong.adopt()
        assertTrue("adopting again does not accept the new finger", strong.changed())
    }

    @Test
    @Config(sdk = [29])
    fun `adopt without a finger makes the next one a change`() {
        val (activity, strong) = strong(fingers = 0)
        strong.adopt()
        assertFalse("there is nothing to use yet", strong.changed())
        enroll(activity, 1)
        assertTrue(strong.changed())
    }

    @Test
    @Config(sdk = [29])
    fun `a keystore that refuses never trusts`() {
        val (_, strong) = strong(fingers = 1)
        vault.refuses = true
        val outcomes = mutableListOf<StreetOutcome>()
        strong.bind("Confirmar") { outcomes += it }
        assertEquals(listOf(StreetOutcome.FAILED), outcomes)
        strong.adopt()
        assertTrue(strong.changed())
    }

    @Test
    fun `the prompt only counts when the system lets the key work`() {
        val outcomes = mutableListOf<StreetOutcome>()
        val result = org.robolectric.util.ReflectionHelpers.callConstructor(
            androidx.biometric.BiometricPrompt.AuthenticationResult::class.java,
            org.robolectric.util.ReflectionHelpers.ClassParameter.from(
                androidx.biometric.BiometricPrompt.CryptoObject::class.java,
                null,
            ),
            org.robolectric.util.ReflectionHelpers.ClassParameter.from(Int::class.javaPrimitiveType, 2),
        )
        val refused = Cipher.getInstance("AES/CBC/PKCS5Padding") // never started: doFinal throws
        StrongBiometrics.answer(refused) { outcomes += it }.onAuthenticationSucceeded(result)
        trusted()
        val ready = (key.check() as StreetKeyCheck.Ready).cipher
        StrongBiometrics.answer(ready) { outcomes += it }.onAuthenticationSucceeded(result)
        StrongBiometrics.answer(null) { outcomes += it }.onAuthenticationSucceeded(result)
        assertEquals(listOf(StreetOutcome.FAILED, StreetOutcome.OK, StreetOutcome.OK), outcomes)
    }
}
