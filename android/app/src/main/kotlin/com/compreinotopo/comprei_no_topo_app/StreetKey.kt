package com.compreinotopo.comprei_no_topo_app

import android.content.Context
import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.io.File
import java.io.IOException
import java.security.KeyStore
import java.util.UUID
import javax.crypto.Cipher
import javax.crypto.KeyGenerator

internal sealed interface StreetKeyCheck {
    /** This install never trusted a key. */
    data object Missing : StreetKeyCheck

    /** The trusted key is gone or no longer works. */
    data object Changed : StreetKeyCheck

    /** [cipher] only works after the biometrics. */
    class Ready(val cipher: Cipher) : StreetKeyCheck
}

/** The keys of the system, by alias. Any call may throw. */
internal interface StreetVault {
    fun aliases(): List<String>
    fun create(alias: String)

    /** Throws when the key is missing or the biometrics changed. */
    fun cipher(alias: String): Cipher
    fun delete(alias: String)
}

/**
 * The key that stops working when the biometrics of the device change. It
 * encrypts nothing the app keeps.
 *
 * The file says which key was trusted. Without it, a key the system erased,
 * as when the screen lock is removed, would look like a device that never had
 * one. It stays out of the backup: the key does not go to another device.
 */
internal class StreetKey(context: Context, private val vault: StreetVault = AndroidVault) {
    private val trusted = File(context.noBackupFilesDir, "street_key")

    fun check(): StreetKeyCheck {
        if (!trusted.exists()) return StreetKeyCheck.Missing
        return try {
            StreetKeyCheck.Ready(vault.cipher(trusted.readText()))
        } catch (_: Exception) {
            // KeyPermanentlyInvalidatedException, a key that is gone, or NONE.
            StreetKeyCheck.Changed
        }
    }

    /** A key that only counts after [trust]. The current one stays until then. */
    fun create(): String {
        val current = if (trusted.exists()) trusted.readText() else null
        clear(except = current)
        return (PREFIX + UUID.randomUUID()).also(vault::create)
    }

    fun cipher(alias: String): Cipher = vault.cipher(alias)

    fun trust(alias: String) {
        trusted.writeText(alias)
        try {
            clear(except = alias)
        } catch (_: Exception) {
            // The next create() clears it.
        }
    }

    /** No biometrics to trust: what is enrolled later counts as a change. */
    fun trustNone() = try {
        trusted.writeText(NONE)
    } catch (_: IOException) {
        // Still missing: the next adopt() tries again.
    }

    private fun clear(except: String?) =
        vault.aliases().filter { it.startsWith(PREFIX) && it != except }.forEach(vault::delete)

    private companion object {
        const val PREFIX = "street."
        const val NONE = "none"
    }
}

internal object AndroidVault : StreetVault {
    private const val PROVIDER = "AndroidKeyStore"
    private val store by lazy { KeyStore.getInstance(PROVIDER).apply { load(null) } }

    override fun aliases(): List<String> = store.aliases().toList()

    override fun create(alias: String) {
        KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, PROVIDER).apply { init(spec(alias)) }.generateKey()
    }

    override fun cipher(alias: String): Cipher =
        Cipher.getInstance("AES/CBC/PKCS7Padding").apply {
            init(Cipher.ENCRYPT_MODE, checkNotNull(store.getKey(alias, null)))
        }

    override fun delete(alias: String) = store.deleteEntry(alias)

    fun spec(alias: String): KeyGenParameterSpec =
        KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_ENCRYPT)
            .setBlockModes(KeyProperties.BLOCK_MODE_CBC)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_PKCS7)
            .setUserAuthenticationRequired(true)
            .setInvalidatedByBiometricEnrollment(true)
            .apply {
                // Before Android 11 a key of one use already takes only strong biometrics.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    setUserAuthenticationParameters(0, KeyProperties.AUTH_BIOMETRIC_STRONG)
                }
            }
            .build()
}
