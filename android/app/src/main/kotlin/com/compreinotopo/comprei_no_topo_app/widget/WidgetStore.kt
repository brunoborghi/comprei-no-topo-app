package com.compreinotopo.comprei_no_topo_app.widget

import android.content.Context
import android.util.AtomicFile
import org.json.JSONObject
import java.io.File
import java.io.FileNotFoundException
import java.time.Instant

/** The last snapshot of one account. confirmedAt is when the API last said it is still the current one. */
internal data class WidgetSaved(val uid: String, val body: String, val etag: String?, val confirmedAt: Instant)

/** Private to the app and out of the device backup: it holds the balance. */
internal class WidgetStore(context: Context) {
    private val file = AtomicFile(File(context.noBackupFilesDir, "home_widget.json"))
    private val prefs = context.getSharedPreferences("home_widget", Context.MODE_PRIVATE)

    var look: WidgetLook
        get() = WidgetLook(
            prefs.getBoolean(LIGHT, false),
            prefs.getBoolean(HIGH_CONTRAST, false),
            prefs.getBoolean(MASKED, true),
        )
        set(value) = prefs.edit()
            .putBoolean(LIGHT, value.light)
            .putBoolean(HIGH_CONTRAST, value.highContrast)
            .putBoolean(MASKED, value.masked)
            .apply()

    var turn: WidgetTurn?
        get() = prefs.getInt(AHEAD, 0).takeIf { it > 0 }
            ?.let { WidgetTurn(it, Instant.ofEpochMilli(prefs.getLong(UNTIL, 0))) }
        set(value) = prefs.edit().putInt(AHEAD, value?.ahead ?: 0).putLong(UNTIL, value?.until?.toEpochMilli() ?: 0).apply()

    /**
     * The street mode of the account. Locking erases the snapshot. Only the app unlocks, once
     * it has read the account: signing out or removing the widget does not.
     */
    var locked: Boolean
        get() = prefs.getBoolean(LOCKED, false)
        set(value) {
            synchronized(LOCK) {
                val before = locked
                prefs.edit().putBoolean(LOCKED, value).apply()
                if (value) clear() else if (before) failed = false
            }
        }

    /** True once an attempt has ended with nothing to show. */
    var failed: Boolean
        get() = prefs.getBoolean(FAILED, false)
        set(value) = prefs.edit().putBoolean(FAILED, value).apply()

    fun saved(): WidgetSaved? = synchronized(LOCK) {
        try {
            val json = JSONObject(file.readFully().toString(Charsets.UTF_8))
            WidgetSaved(
                json.getString("uid"),
                json.getString("body"),
                if (json.isNull("etag")) null else json.getString("etag"),
                Instant.ofEpochMilli(json.getLong("confirmedAt")),
            )
        } catch (_: FileNotFoundException) {
            null
        } catch (_: Exception) {
            file.delete()
            null
        }
    }

    /** Keeps nothing while locked: the answer may be of a question made before. */
    fun save(saved: WidgetSaved): Unit = synchronized(LOCK) {
        if (locked) return
        val json = JSONObject()
            .put("uid", saved.uid)
            .put("body", saved.body)
            .put("etag", saved.etag ?: JSONObject.NULL)
            .put("confirmedAt", saved.confirmedAt.toEpochMilli())
        val out = file.startWrite()
        try {
            out.write(json.toString().toByteArray())
            file.finishWrite(out)
        } catch (e: Exception) {
            file.failWrite(out)
            throw e
        }
    }

    fun clear() = synchronized(LOCK) {
        file.delete()
        turn = null
        failed = true
    }

    private companion object {
        val LOCK = Any()
        const val LIGHT = "light"
        const val HIGH_CONTRAST = "highContrast"
        const val MASKED = "masked"
        const val AHEAD = "ahead"
        const val UNTIL = "until"
        const val LOCKED = "locked"
        const val FAILED = "failed"
    }
}
