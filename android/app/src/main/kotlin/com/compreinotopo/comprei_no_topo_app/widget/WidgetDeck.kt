package com.compreinotopo.comprei_no_topo_app.widget

import java.time.Duration
import java.time.Instant

/** A tap on the strip: how many cards ahead, until the next window opens or closes. */
internal data class WidgetTurn(val ahead: Int, val until: Instant)

/** Which card the clock of the device calls for. No network and no state. */
internal class WidgetDeck(private val snapshot: WidgetSnapshot, private val now: Instant) {
    private val cards = snapshot.cards
        .filter { now >= it.from && now < it.to }
        .sortedByDescending { it.priority }
        .map { it.id }
        .distinct()

    private val turnsAt: Instant? =
        snapshot.cards.flatMap { listOf(it.from, it.to) }.filter { it > now }.minOrNull()

    val canTurn get() = cards.size > 1

    fun card(turn: WidgetTurn?): String? =
        if (cards.isEmpty()) null else cards[ahead(turn) % cards.size]

    fun turn(turn: WidgetTurn?): WidgetTurn? =
        if (canTurn && turnsAt != null) WidgetTurn((ahead(turn) + 1) % cards.size, turnsAt) else null

    private fun ahead(turn: WidgetTurn?) = turn?.takeIf { now < it.until }?.ahead ?: 0

    /** When the image changes with no new data: another card, or data that turns old. */
    fun redrawAt(confirmedAt: Instant): Instant? = listOfNotNull(
        turnsAt,
        snapshot.session.nextChangeAt.takeIf { it > now },
        staleAt(confirmedAt).takeIf { it > now },
    ).minOrNull()

    fun isStale(confirmedAt: Instant) = now >= staleAt(confirmedAt)

    /**
     * asOf is the time of the last trade, so on a Sunday it is Friday's and still right. During
     * the session it may be an hour old. Outside, the snapshot holds until the session changes.
     */
    private fun staleAt(confirmedAt: Instant): Instant {
        val session = snapshot.session
        val from = when {
            now >= session.nextChangeAt || !session.open -> maxOf(session.nextChangeAt, confirmedAt)
            isLive -> minOf(snapshot.asOf, confirmedAt)
            else -> confirmedAt
        }
        return from + TOLERANCE
    }

    /** The day of the figure is the session that is open now, or was when it was read. */
    val isLive get() = snapshot.session.open && snapshot.day?.date == snapshot.session.tradingDate

    private companion object {
        val TOLERANCE: Duration = Duration.ofHours(1)
    }
}
