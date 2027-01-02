package com.compreinotopo.comprei_no_topo_app.widget

import org.json.JSONArray
import org.json.JSONObject
import java.time.Instant

/** Made-up figures, in the shape of GET /api/v1/portfolio/widget on a Wednesday with a session. */
internal object Samples {
    val open: Instant = Instant.parse("2027-03-10T17:32:00Z")
    val closed: Instant = Instant.parse("2027-03-10T21:30:00Z")
    val nextMorning: Instant = Instant.parse("2027-03-11T10:45:00Z")

    /** The whole answer of the route with the street mode on. */
    const val LOCKED = """{ "locked": true, "asOf": "2027-03-10T17:30:00Z" }"""

    private val line = listOf(
        100.0, 100.6, 101.5, 101.1, 102.3, 103.4, 103.0, 104.2, 105.6, 106.4, 107.8, 107.1, 108.9, 110.2, 109.0,
        107.2, 105.1, 103.6, 102.2, 101.5, 102.4, 103.1, 102.6, 103.9, 104.8, 104.2, 105.3, 106.0, 105.6, 106.7,
    )

    fun json(change: JSONObject.() -> Unit = {}): String = JSONObject(
        """
        {
          "asOf": "2027-03-10T17:30:00Z", "revision": 7,
          "session": { "state": "open", "tradingDate": "2027-03-10", "nextChangeAt": "2027-03-10T20:00:00Z" },
          "day": { "date": "2027-03-10", "pct": 1.24, "brl": 2284.1, "basisDate": "2027-03-09", "partial": false },
          "week": { "from": "2027-03-05", "pct": -2.06, "brl": -3741.9, "incomeBrl": 88.2 },
          "wealth": { "balanceBrl": 106700, "series": [], "peak": { "date": "2027-02-22", "brl": 110200 },
            "fromPeakPct": -3.18, "isNewPeak": false },
          "movers": { "up": { "ticker": "AAAA3", "pct": 3.1 }, "down": { "ticker": "BBBB4", "pct": -1.42 }, "top": [] },
          "income": { "upcomingTotalBrl": 318.4, "next": { "ticker": "CCCC4", "date": "2027-03-11", "netBrl": 42.1 },
            "agenda": [
              { "ticker": "CCCC4", "kind": "payment", "date": "2027-03-11", "netBrl": 42.1 },
              { "ticker": "DDDD3", "kind": "record", "date": "2027-03-11", "netBrl": null }
            ] },
          "cards": [
            { "id": "income", "from": "2027-03-10T03:00:00Z", "to": "2027-03-11T03:00:00Z", "priority": 5 },
            { "id": "movers", "from": "2027-03-10T03:00:00Z", "to": "2027-03-10T13:00:00Z", "priority": 1 },
            { "id": "movers", "from": "2027-03-10T13:00:00Z", "to": "2027-03-10T20:00:00Z", "priority": 10 },
            { "id": "movers", "from": "2027-03-10T20:00:00Z", "to": "2027-03-11T03:00:00Z", "priority": 1 },
            { "id": "income", "from": "2027-03-11T03:00:00Z", "to": "2027-03-12T03:00:00Z", "priority": 5 },
            { "id": "agenda", "from": "2027-03-11T03:00:00Z", "to": "2027-03-11T13:00:00Z", "priority": 10 }
          ]
        }
        """,
    ).apply {
        getJSONObject("wealth").put(
            "series",
            JSONArray(line.map { JSONObject().put("date", "2027-03-10").put("brl", it * 1000).put("estimated", false) }),
        )
        change()
    }.toString()

    fun snapshot(change: JSONObject.() -> Unit = {}) = WidgetSnapshot.parse(json(change))

    /** What the API says after the close of the same day. */
    fun afterClose(change: JSONObject.() -> Unit = {}) = snapshot {
        put("asOf", "2027-03-10T19:59:00Z")
        getJSONObject("session").put("state", "closed").put("nextChangeAt", "2027-03-11T13:00:00Z")
        change()
    }

    fun JSONObject.day(pct: Double, brl: Double) {
        getJSONObject("day").put("pct", pct).put("brl", brl)
    }

    fun face(
        snapshot: WidgetSnapshot = snapshot(),
        now: Instant = open,
        confirmedAt: Instant = now,
        turn: WidgetTurn? = null,
        masked: Boolean = false,
    ) = WidgetFace.of(snapshot, confirmedAt, now, turn, masked)
}
