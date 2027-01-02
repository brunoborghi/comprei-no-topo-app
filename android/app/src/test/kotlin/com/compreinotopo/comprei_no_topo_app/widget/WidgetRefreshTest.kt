package com.compreinotopo.comprei_no_topo_app.widget

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config
import java.net.InetAddress
import java.net.ServerSocket
import java.time.Instant
import kotlin.concurrent.thread

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], manifest = Config.NONE)
class WidgetRefreshTest {
    private val store = WidgetStore(RuntimeEnvironment.getApplication())
    private val session = object : WidgetSession {
        override var uid: String? = "a"
        override fun token(renew: Boolean) = if (renew) "new" else "old"
    }
    private var now: Instant = Samples.open

    private fun run(read: (String, String?) -> WidgetReply) = WidgetRefresh(store, session, read) { now }.run()

    @Test
    fun `keeps what it read and confirms it with the tag`() {
        assertFalse(run { _, etag -> assertNull(etag); WidgetReply.Fresh(Samples.json(), "\"1\"") })
        now += java.time.Duration.ofMinutes(15)
        assertFalse(run { _, etag -> assertEquals("\"1\"", etag); WidgetReply.Same })
        assertEquals(WidgetSaved("a", Samples.json(), "\"1\"", now), store.saved())
    }

    @Test
    fun `a failure keeps the last value and asks for another attempt`() {
        run { _, _ -> WidgetReply.Fresh(Samples.json(), null) }
        assertTrue(run { _, _ -> WidgetReply.Failed })
        assertEquals(Samples.open, store.saved()?.confirmedAt)
        assertFalse(run { _, _ -> WidgetReply.Fresh("{}", null) })
        assertEquals(Samples.json(), store.saved()?.body)
    }

    @Test
    fun `a refused token is renewed once and then the snapshot goes`() {
        run { _, _ -> WidgetReply.Fresh(Samples.json(), null) }
        val used = mutableListOf<String>()
        run { token, _ -> used += token; if (token == "new") WidgetReply.Same else WidgetReply.Refused }
        assertEquals(listOf("old", "new"), used)
        assertTrue(store.saved() != null)
        run { _, _ -> WidgetReply.Refused }
        assertNull(store.saved())
    }

    @Test
    fun `nothing of one account reaches another`() {
        run { _, _ -> WidgetReply.Fresh(Samples.json(), "\"1\"") }
        session.uid = "b"
        run { _, etag -> assertNull(etag); assertNull(store.saved()); WidgetReply.Failed }
        run { _, _ -> session.uid = null; WidgetReply.Fresh(Samples.json(), null) }
        assertNull(store.saved())
        store.save(WidgetSaved("b", Samples.json(), null, now))
        run { _, _ -> error("signed out") }
        assertNull(store.saved())
        assertTrue(store.failed)
    }

    @Test
    fun `money is hidden until the app says otherwise`() {
        assertTrue(store.look.masked)
        store.look = WidgetLook(light = true, highContrast = true, masked = false)
        assertEquals(WidgetLook(light = true, highContrast = true, masked = false), store.look)
    }

    @Test
    fun `locking erases the snapshot and nothing is asked until the app unlocks`() {
        assertFalse(store.locked)
        run { _, _ -> WidgetReply.Fresh(Samples.json(), "\"1\"") }
        store.turn = WidgetTurn(1, now.plusSeconds(60))
        store.locked = true
        assertNull(store.saved())
        assertNull(store.turn)
        val untouched = object : WidgetSession {
            override val uid get() = error("locked")
            override fun token(renew: Boolean) = error("locked")
        }
        assertFalse(WidgetRefresh(store, untouched, { _, _ -> error("locked") }).run())
        // Signing out does not open what only the account can open.
        store.clear()
        assertTrue(WidgetStore(RuntimeEnvironment.getApplication()).locked)
        store.locked = false
        assertFalse(store.failed)
        run { _, etag -> assertNull(etag); WidgetReply.Fresh(Samples.json(), null) }
        assertEquals(Samples.json(), store.saved()?.body)
    }

    @Test
    fun `a read already under way cannot bring the snapshot back`() {
        for (reply in listOf(WidgetReply.Fresh(Samples.json(), null), WidgetReply.Same)) {
            store.locked = false
            run { _, _ -> WidgetReply.Fresh(Samples.json(), "\"1\"") }
            assertFalse(run { _, _ -> store.locked = true; reply })
            assertNull(store.saved())
            assertTrue(store.locked)
        }
    }

    @Test
    fun `the route locks the widget when another device turned the mode on`() {
        run { _, _ -> WidgetReply.Fresh(Samples.json(), "\"1\"") }
        assertFalse(run { _, _ -> WidgetReply.Fresh(Samples.LOCKED, "\"locked\"") })
        assertTrue(store.locked)
        assertNull(store.saved())
        assertFalse(run { _, _ -> error("locked") })
    }

    @Test
    fun `the route with the mode off says so and changes nothing else`() {
        val body = Samples.json { put("locked", false) }
        assertFalse(run { _, _ -> WidgetReply.Fresh(body, null) })
        assertFalse(store.locked)
        assertEquals(body, store.saved()?.body)
    }

    @Test
    fun `a locked answer for the account that left locks nobody`() {
        assertFalse(run { _, _ -> session.uid = "b"; WidgetReply.Fresh(Samples.LOCKED, null) })
        assertFalse(store.locked)
    }

    @Test
    fun `reads the route with the token and the tag`() {
        val asked = mutableListOf<List<String>>()
        val server = ServerSocket(0, 5, InetAddress.getByName("127.0.0.1"))
        thread(isDaemon = true) {
            while (!server.isClosed) {
                val client = try {
                    server.accept()
                } catch (_: java.io.IOException) {
                    break
                }
                client.use {
                    val lines = generateSequence(it.getInputStream().bufferedReader()::readLine).takeWhile(String::isNotEmpty).toList()
                    synchronized(asked) { asked += lines }
                    val head = when (lines.firstOrNull { line -> line.startsWith("If-None-Match") }?.substringAfter(": ")) {
                        "same" -> "304 Not Modified"
                        "refused" -> "403 Forbidden"
                        "moved" -> "302 Found\r\nLocation: /elsewhere\r\nContent-Length: 0"
                        else -> "200 OK\r\nETag: \"2\"\r\nContent-Length: 6"
                    }
                    val body = if (head.startsWith("200")) "ação" else ""
                    it.getOutputStream().write("HTTP/1.1 $head\r\nConnection: close\r\n\r\n$body".toByteArray())
                }
            }
        }
        server.use {
            val api = WidgetApi("http://127.0.0.1:${server.localPort}")
            assertEquals(WidgetReply.Fresh("ação", "\"2\""), api.read("t", null))
            assertEquals(WidgetReply.Same, api.read("t", "same"))
            assertEquals(WidgetReply.Refused, api.read("t", "refused"))
            assertEquals(WidgetReply.Failed, api.read("t", "moved"))
            assertTrue(asked.first().first().startsWith("GET /api/v1/portfolio/widget "))
            assertTrue("Authorization: Bearer t" in asked.first())
            assertEquals(4, asked.size)
        }
        assertEquals(WidgetReply.Failed, WidgetApi("http://127.0.0.1:1").read("t", null))
    }
}
