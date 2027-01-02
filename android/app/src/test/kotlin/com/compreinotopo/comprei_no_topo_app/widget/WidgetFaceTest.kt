package com.compreinotopo.comprei_no_topo_app.widget

import com.compreinotopo.comprei_no_topo_app.widget.Samples.day
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.time.Duration
import java.time.Instant

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], manifest = Config.NONE)
class WidgetFaceTest {
    private val nbsp = "\u00A0"

    @Test
    fun `during the session it shows the day and the movers`() {
        val face = Samples.face()
        assertEquals("Hoje", face.label)
        assertEquals("14:30", face.time)
        assertEquals("+1,24%", face.figure)
        assertEquals(WidgetTone.POSITIVE, face.tone)
        assertEquals("+R$${nbsp}2.284,10", face.support)
        assertEquals(WidgetItem("AAAA3", "+3,10%", WidgetTone.POSITIVE), face.start)
        assertEquals(WidgetItem("BBBB4", "−1,42%", WidgetTone.NEGATIVE), face.end)
        assertFalse(face.old)
        assertEquals(
            "Hoje: alta de 1,24%. +R$${nbsp}2.284,10. às 14:30. Maior alta, AAAA3, +3,10%. Maior queda, BBBB4, −1,42%.",
            face.spoken,
        )
    }

    @Test
    fun `a fall uses the typographic minus and zero has no sign or colour`() {
        val fall = Samples.face(Samples.snapshot { day(-0.8, -1450.0) })
        assertEquals("−0,80%", fall.figure)
        assertEquals("−R$${nbsp}1.450,00", fall.support)
        assertEquals(WidgetTone.NEGATIVE, fall.tone)
        val zero = Samples.face(Samples.snapshot { day(-0.001, -0.001) })
        assertEquals("0,00%", zero.figure)
        assertEquals("R$${nbsp}0,00", zero.support)
        assertEquals(WidgetTone.NEUTRAL, zero.tone)
    }

    @Test
    fun `without the day it calculates nothing`() {
        val face = Samples.face(Samples.snapshot { put("day", JSONObject.NULL) })
        assertEquals("—", face.figure)
        assertEquals("", face.support)
        assertEquals("Carteira", face.label)
    }

    @Test
    fun `the card turns with the clock and no network`() {
        val saved = Samples.snapshot()
        val close = Instant.parse("2027-03-10T20:00:00Z")
        assertEquals("AAAA3", Samples.face(saved, close.minusMillis(1), Samples.open).start?.name)
        val after = Samples.face(saved, close, close.minusSeconds(600))
        assertEquals(WidgetItem("A receber", "R$${nbsp}318,40"), after.start)
        assertEquals(WidgetItem("CCCC4", "11 mar"), after.end)
        val next = Samples.face(Samples.afterClose(), Samples.nextMorning, Samples.closed)
        assertEquals("Ontem", next.label)
        assertEquals("Fechado", next.time)
        assertEquals(WidgetItem("CCCC4 paga hoje", "R$${nbsp}42,10"), next.start)
        assertEquals(WidgetItem("Data-com", "DDDD3"), next.end)
        assertFalse(next.old)
    }

    @Test
    fun `a tap brings the next card until the next window`() {
        val snapshot = Samples.snapshot()
        val deck = WidgetDeck(snapshot, Samples.open)
        assertEquals("movers", deck.card(null))
        val turn = deck.turn(null)
        assertEquals("income", deck.card(turn))
        assertEquals("movers", deck.card(deck.turn(turn)))
        val later = Instant.parse("2027-03-10T13:00:00Z") + Duration.ofHours(7)
        assertEquals("income", WidgetDeck(snapshot, later).card(turn))
        assertEquals("movers", WidgetDeck(snapshot, later).card(WidgetDeck(snapshot, later).turn(turn)))
        val single = Samples.snapshot { put("cards", JSONArray().put(getJSONArray("cards").getJSONObject(0))) }
        assertFalse(WidgetDeck(single, Samples.open).canTurn)
        assertNull(WidgetDeck(single, Samples.open).turn(null))
    }

    @Test
    fun `data turns old one hour into silence and stays right on days without a session`() {
        val saved = Samples.snapshot()
        val hour = Duration.ofHours(1)
        assertFalse(Samples.face(saved, saved.asOf + hour - Duration.ofSeconds(1), Samples.open).old)
        val old = Samples.face(saved, saved.asOf + hour, Samples.open)
        assertTrue(old.old)
        assertEquals("Dado das 14:30", old.time)
        assertEquals("+1,24%", old.figure)
        assertEquals("Dado de 10 mar, 14:30", Samples.face(saved, Samples.nextMorning, Samples.open).time)
        // The close was read. Without network, it holds until the next opening.
        assertFalse(Samples.face(Samples.afterClose(), Instant.parse("2027-03-11T12:59:00Z"), Samples.closed).old)
        assertTrue(Samples.face(Samples.afterClose(), Instant.parse("2027-03-11T14:00:00Z"), Samples.closed).old)
        // Prices of the day that never arrive keep the session before, and say so.
        val early = Samples.snapshot { getJSONObject("day").put("date", "2027-03-09") }
        assertEquals("Ontem", Samples.face(early).label)
        assertEquals("Fechado", Samples.face(early).time)
    }

    @Test
    fun `it redraws at the next window or when the data turns old`() {
        val saved = Samples.snapshot()
        assertEquals(saved.asOf + Duration.ofHours(1), WidgetDeck(saved, Samples.open).redrawAt(Samples.open))
        val late = Instant.parse("2027-03-10T19:30:00Z")
        assertEquals(Instant.parse("2027-03-10T20:00:00Z"), WidgetDeck(saved, late).redrawAt(late))
        assertNull(WidgetDeck(saved, Instant.parse("2027-03-20T12:00:00Z")).redrawAt(Samples.open))
    }

    @Test
    fun `the week and the new top have their own words`() {
        val saturday = Instant.parse("2027-03-13T14:00:00Z")
        fun JSONObject.only(id: String) {
            put("cards", JSONArray().put(card(id)))
            getJSONObject("session").put("state", "holiday").put("nextChangeAt", "2027-03-15T13:00:00Z")
        }
        val week = Samples.face(Samples.snapshot { only("week") }, saturday)
        assertEquals("Semana", week.label)
        assertEquals("10 mar", week.time)
        assertEquals("−2,06%", week.figure)
        assertEquals(WidgetItem("Do topo", "−3,18%"), week.start)
        assertEquals(WidgetItem("Proventos", "R$${nbsp}88,20"), week.end)
        val peak = Samples.face(Samples.snapshot { only("peak") }, saturday)
        assertEquals("Quarta", peak.label)
        assertEquals(WidgetItem("Novo topo", "R$${nbsp}110.200,00"), peak.start)
    }

    @Test
    fun `hidden values leave no money in the image or in the reading`() {
        val cards = listOf("agenda", "movers", "income", "week", "peak")
        for (id in cards) {
            val snapshot = Samples.snapshot {
                put("cards", JSONArray().put(card(id)))
                getJSONObject("income").getJSONArray("agenda").getJSONObject(0).put("date", "2027-03-10")
            }
            val face = Samples.face(snapshot, masked = true)
            val said = listOf(face.support, face.start.toString(), face.end.toString(), face.spoken).joinToString()
            assertFalse("$id: $said", Regex("""R\$\s?\d""").containsMatchIn(said))
            assertTrue(face.figure.endsWith("%"))
            assertFalse(face.spoken.contains("•"))
        }
    }

    @Test
    fun `days without any card still say where the top is`() {
        val face = Samples.face(now = Instant.parse("2027-03-20T12:00:00Z"), confirmedAt = Samples.open)
        assertEquals("10 mar", face.label)
        assertEquals(WidgetItem("Do topo", "−3,18%"), face.start)
        assertEquals(WidgetItem("Topo", "22 fev"), face.end)
        assertTrue(face.old)
        val empty = Samples.snapshot { put("cards", JSONArray().put(card("agenda"))) }
        assertEquals(WidgetItem("Do topo", "−3,18%"), Samples.face(empty).start)
    }

    @Test
    fun `the locked face says the mode and how to open, and nothing of the portfolio`() {
        val face = WidgetFace.locked()
        assertTrue(face.locked)
        assertEquals("Modo rua", face.label)
        assertEquals("Toque para abrir", face.support)
        assertEquals("Comprei no Topo. Modo rua ligado. Toque para abrir.", face.spoken)
        assertEquals("", face.figure + face.time)
        assertTrue(face.series.isEmpty())
        assertNull(face.start)
        assertNull(face.end)
        assertFalse(Samples.face().locked)
    }

    private fun card(id: String) = JSONObject().put("id", id).put("from", "2027-03-10T03:00:00Z")
        .put("to", "2027-03-14T03:00:00Z").put("priority", 10)
}
