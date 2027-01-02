package com.compreinotopo.comprei_no_topo_app.widget

import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject
import java.time.Instant
import java.time.LocalDate

/** What GET /api/v1/portfolio/widget publishes. The widget shows it and calculates nothing of its own. */
internal data class WidgetSnapshot(
    val asOf: Instant,
    val session: Session,
    val day: Move?,
    val week: Week?,
    val wealth: Wealth?,
    val up: Ticker?,
    val down: Ticker?,
    val upcomingBrl: Double,
    val next: Event?,
    val agenda: List<Event>,
    val cards: List<Card>,
) {
    data class Session(val open: Boolean, val tradingDate: LocalDate, val nextChangeAt: Instant)
    data class Move(val date: LocalDate, val pct: Double, val brl: Double, val partial: Boolean)
    data class Week(val pct: Double, val brl: Double, val incomeBrl: Double)
    data class Wealth(val series: List<Point>, val peak: Peak?, val fromPeakPct: Double?)
    data class Point(val brl: Double)
    data class Peak(val date: LocalDate, val brl: Double)
    data class Ticker(val name: String, val pct: Double)
    data class Event(val ticker: String, val payment: Boolean, val date: LocalDate, val netBrl: Double?)
    data class Card(val id: String, val from: Instant, val to: Instant, val priority: Int)

    companion object {
        /** With the street mode on, the route says only this, and nothing of the portfolio. */
        fun isLocked(text: String) = try {
            JSONObject(text).optBoolean("locked")
        } catch (_: JSONException) {
            false
        }

        /** Throws on a shape it does not know, and the caller keeps the snapshot it had. */
        fun parse(text: String): WidgetSnapshot {
            val json = JSONObject(text)
            val session = json.getJSONObject("session")
            val income = json.getJSONObject("income")
            val movers = json.child("movers")
            return WidgetSnapshot(
                asOf = json.instant("asOf"),
                session = Session(
                    session.getString("state") == "open",
                    session.date("tradingDate"),
                    session.instant("nextChangeAt"),
                ),
                day = json.child("day")?.let {
                    Move(it.date("date"), it.getDouble("pct"), it.getDouble("brl"), it.getBoolean("partial"))
                },
                week = json.child("week")?.let {
                    Week(it.getDouble("pct"), it.getDouble("brl"), it.getDouble("incomeBrl"))
                },
                wealth = json.child("wealth")?.let { wealth ->
                    Wealth(
                        wealth.getJSONArray("series").each { Point(it.getDouble("brl")) },
                        wealth.child("peak")?.let { Peak(it.date("date"), it.getDouble("brl")) },
                        wealth.number("fromPeakPct"),
                    )
                },
                up = movers?.child("up")?.let(::ticker),
                down = movers?.child("down")?.let(::ticker),
                upcomingBrl = income.getDouble("upcomingTotalBrl"),
                next = income.child("next")?.let {
                    Event(it.getString("ticker"), true, it.date("date"), it.getDouble("netBrl"))
                },
                agenda = income.getJSONArray("agenda").each {
                    Event(it.getString("ticker"), it.getString("kind") == "payment", it.date("date"), it.number("netBrl"))
                },
                cards = json.getJSONArray("cards").each {
                    Card(it.getString("id"), it.instant("from"), it.instant("to"), it.getInt("priority"))
                },
            )
        }

        private fun ticker(json: JSONObject) = Ticker(json.getString("ticker"), json.getDouble("pct"))
        private fun JSONObject.child(name: String) = if (isNull(name)) null else getJSONObject(name)
        private fun JSONObject.number(name: String) = if (isNull(name)) null else getDouble(name)
        private fun JSONObject.instant(name: String) = Instant.parse(getString(name))
        private fun JSONObject.date(name: String) = LocalDate.parse(getString(name))
        private fun <T> JSONArray.each(read: (JSONObject) -> T) = (0 until length()).map { read(getJSONObject(it)) }
    }
}
