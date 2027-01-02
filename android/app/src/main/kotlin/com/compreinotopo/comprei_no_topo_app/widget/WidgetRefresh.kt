package com.compreinotopo.comprei_no_topo_app.widget

import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.time.Instant

internal sealed interface WidgetReply {
    data class Fresh(val body: String, val etag: String?) : WidgetReply
    data object Same : WidgetReply
    data object Refused : WidgetReply
    data object Failed : WidgetReply
}

/** Reads the route. The token goes only to the address the app was built with. */
internal class WidgetApi(private val baseUrl: String) {
    fun read(token: String, etag: String?): WidgetReply {
        val connection = URL("$baseUrl/api/v1/portfolio/widget").openConnection() as HttpURLConnection
        return try {
            connection.connectTimeout = TIMEOUT_MS
            connection.readTimeout = TIMEOUT_MS
            connection.instanceFollowRedirects = false
            connection.useCaches = false
            connection.setRequestProperty("Authorization", "Bearer $token")
            connection.setRequestProperty("Accept", "application/json")
            etag?.let { connection.setRequestProperty("If-None-Match", it) }
            when (connection.responseCode) {
                200 -> WidgetReply.Fresh(
                    connection.inputStream.use { it.readBytes().toString(Charsets.UTF_8) },
                    connection.getHeaderField("ETag"),
                )
                304 -> WidgetReply.Same
                401, 403 -> WidgetReply.Refused
                else -> WidgetReply.Failed
            }
        } catch (_: IOException) {
            WidgetReply.Failed
        } finally {
            connection.disconnect()
        }
    }

    private companion object {
        // The API may be starting from zero.
        const val TIMEOUT_MS = 25_000
    }
}

/** The native Firebase session: who is signed in, and a token for them. */
internal interface WidgetSession {
    val uid: String?
    fun token(renew: Boolean): String?
}

/** One update: reads, keeps or forgets. Returns whether it is worth trying again soon. */
internal class WidgetRefresh(
    private val store: WidgetStore,
    private val session: WidgetSession,
    private val read: (token: String, etag: String?) -> WidgetReply,
    private val now: () -> Instant = Instant::now,
) {
    fun run(): Boolean {
        if (store.locked) return false
        val uid = session.uid
        if (uid == null) {
            store.clear()
            return false
        }
        val kept = store.saved()?.takeIf { it.uid == uid }
        if (kept == null) store.saved()?.let { store.clear() }
        val reply = reply(kept?.etag)
        // The account can change while the network answers.
        if (session.uid != uid) return false
        when (reply) {
            is WidgetReply.Fresh -> if (WidgetSnapshot.isLocked(reply.body)) {
                store.locked = true
                return false
            } else if (readable(reply.body)) {
                store.save(WidgetSaved(uid, reply.body, reply.etag, now()))
            } else {
                store.failed = true
                return false
            }
            WidgetReply.Same -> kept?.let { store.save(it.copy(confirmedAt = now())) }
            WidgetReply.Refused -> store.clear()
            WidgetReply.Failed -> store.failed = true
        }
        if (reply is WidgetReply.Fresh || reply == WidgetReply.Same) store.failed = false
        return reply == WidgetReply.Failed
    }

    /** A refused token is renewed once, as the app does. */
    private fun reply(etag: String?): WidgetReply {
        val first = session.token(renew = false)?.let { read(it, etag) } ?: return WidgetReply.Failed
        if (first != WidgetReply.Refused) return first
        return session.token(renew = true)?.let { read(it, etag) } ?: WidgetReply.Failed
    }

    private fun readable(body: String) = try {
        WidgetSnapshot.parse(body)
        true
    } catch (_: Exception) {
        false
    }
}
