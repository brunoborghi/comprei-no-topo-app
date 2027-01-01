package com.compreinotopo.comprei_no_topo_app

import android.hardware.fingerprint.FingerprintManager
import android.os.Build
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_STRONG
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity

/** The values are the ones lib/features/street_mode reads from the channel. */
internal enum class StreetAvailability(val value: String) {
    READY("ready"),
    NONE_ENROLLED("noneEnrolled"),
    NO_HARDWARE("noHardware");

    companion object {
        /** From BiometricManager.canAuthenticate. What cannot be used now counts as no sensor. */
        fun of(status: Int) = when (status) {
            BiometricManager.BIOMETRIC_SUCCESS -> READY
            BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED -> NONE_ENROLLED
            else -> NO_HARDWARE
        }
    }
}

internal enum class StreetOutcome(val value: String) {
    OK("ok"),
    CANCELED("canceled"),
    LOCKED_TEMPORARILY("lockedTemporarily"),
    LOCKED_PERMANENTLY("lockedPermanently"),
    FAILED("failed");

    companion object {
        /** From BiometricPrompt.onAuthenticationError. */
        fun of(error: Int) = when (error) {
            BiometricPrompt.ERROR_USER_CANCELED,
            BiometricPrompt.ERROR_NEGATIVE_BUTTON,
            BiometricPrompt.ERROR_CANCELED -> CANCELED
            BiometricPrompt.ERROR_LOCKOUT -> LOCKED_TEMPORARILY
            BiometricPrompt.ERROR_LOCKOUT_PERMANENT -> LOCKED_PERMANENTLY
            else -> FAILED
        }
    }
}

internal interface StreetBiometrics {
    fun availability(): StreetAvailability

    /** Calls [done] once. */
    fun unlock(reason: String, done: (StreetOutcome) -> Unit)
}

/**
 * Strong biometrics only: never the device password, PIN or pattern.
 *
 * Android 10 or newer. Before that androidx.biometric reads the fingerprint
 * through FingerprintManagerCompat, which androidx.core 1.18 left empty: the
 * prompt would open and never answer.
 */
internal class StrongBiometrics(private val activity: FragmentActivity) : StreetBiometrics {
    private val supported = Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q

    override fun availability(): StreetAvailability {
        if (!supported) return StreetAvailability.NO_HARDWARE
        val status = BiometricManager.from(activity).canAuthenticate(BIOMETRIC_STRONG)
        // Android 10 may not know how strong the sensor is. A fingerprint is strong.
        return if (status == BiometricManager.BIOMETRIC_STATUS_UNKNOWN) fingerprint() else StreetAvailability.of(status)
    }

    override fun unlock(reason: String, done: (StreetOutcome) -> Unit) {
        // With the activity already in the background the prompt never answers.
        if (!supported || activity.supportFragmentManager.isStateSaved) return done(StreetOutcome.FAILED)
        BiometricPrompt(activity, ContextCompat.getMainExecutor(activity), answer(done))
            .authenticate(prompt(reason, activity.getString(R.string.street_cancel)))
    }

    @Suppress("DEPRECATION")
    private fun fingerprint(): StreetAvailability {
        val manager = activity.getSystemService(FingerprintManager::class.java)
        return when {
            manager == null || !manager.isHardwareDetected -> StreetAvailability.NO_HARDWARE
            !manager.hasEnrolledFingerprints() -> StreetAvailability.NONE_ENROLLED
            else -> StreetAvailability.READY
        }
    }

    companion object {
        fun prompt(reason: String, cancel: String) = BiometricPrompt.PromptInfo.Builder()
            .setTitle(reason)
            .setNegativeButtonText(cancel)
            .setAllowedAuthenticators(BIOMETRIC_STRONG)
            .build()

        /** A finger that did not match is not an answer: the prompt stays open. */
        fun answer(done: (StreetOutcome) -> Unit) = object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) = done(StreetOutcome.OK)
            override fun onAuthenticationError(code: Int, text: CharSequence) = done(StreetOutcome.of(code))
        }
    }
}
