package com.compreinotopo.comprei_no_topo_app.widget

import java.math.BigDecimal
import java.math.RoundingMode
import java.text.DecimalFormat
import java.text.DecimalFormatSymbols
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.temporal.ChronoUnit
import java.util.Locale
import kotlin.math.abs

/** What the app decides about the look. Money stays hidden until the app has said otherwise. */
internal data class WidgetLook(val light: Boolean = false, val highContrast: Boolean = false, val masked: Boolean = true)

internal enum class WidgetTone { NEUTRAL, POSITIVE, NEGATIVE }

/** One end of the strip. The arrow is only for a rise or a fall. */
internal data class WidgetItem(val name: String, val value: String, val arrow: WidgetTone = WidgetTone.NEUTRAL)

/** Everything the image says, ready to draw. */
internal data class WidgetFace(
    val label: String,
    val time: String,
    val old: Boolean,
    val figure: String,
    val tone: WidgetTone,
    val support: String,
    val partial: Boolean,
    val series: List<WidgetSnapshot.Point>,
    val start: WidgetItem?,
    val end: WidgetItem?,
    val spoken: String,
    val locked: Boolean = false,
) {
    companion object {
        val ZONE: ZoneId = ZoneId.of("America/Sao_Paulo")

        fun empty(waiting: Boolean) = WidgetFace(
            label = if (waiting) "Carteira" else "Sem dado",
            time = "",
            old = false,
            figure = "—",
            tone = WidgetTone.NEUTRAL,
            support = "",
            partial = false,
            series = emptyList(),
            start = WidgetItem(if (waiting) "Buscando os dados" else "Abra o app para atualizar", ""),
            end = null,
            spoken = if (waiting) "Comprei no Topo. Buscando os dados." else "Comprei no Topo. Sem dado. Abra o app para atualizar.",
        )

        /** The street mode is on. Takes no snapshot, so it has nothing to give away. */
        fun locked() = WidgetFace(
            label = "Modo rua",
            time = "",
            old = false,
            figure = "",
            tone = WidgetTone.NEUTRAL,
            support = "Toque para abrir",
            partial = false,
            series = emptyList(),
            start = null,
            end = null,
            spoken = "Comprei no Topo. Modo rua ligado. Toque para abrir.",
            locked = true,
        )

        fun of(
            snapshot: WidgetSnapshot,
            confirmedAt: Instant,
            now: Instant,
            turn: WidgetTurn?,
            masked: Boolean,
        ): WidgetFace {
            val deck = WidgetDeck(snapshot, now)
            val card = deck.card(turn)
            val today = now.atZone(ZONE).toLocalDate()
            val week = snapshot.week.takeIf { card == "week" }
            val pct = week?.pct ?: snapshot.day?.pct
            val brl = week?.brl ?: snapshot.day?.brl
            val old = deck.isStale(confirmedAt)
            val label = if (week != null) "Semana" else snapshot.day?.let { dayName(it.date, today) } ?: "Carteira"
            val time = when {
                old -> "Dado " + moment(snapshot.asOf, today)
                week != null -> shortDate(snapshot.session.tradingDate)
                snapshot.day == null -> ""
                deck.isLive -> clock(snapshot.asOf)
                else -> "Fechado"
            }
            val (start, end) = strip(card, snapshot, today, masked)
            val partial = snapshot.day?.partial == true
            return WidgetFace(
                label = label,
                time = time,
                old = old,
                figure = pct?.let(::percent) ?: "—",
                tone = pct?.let(::tone) ?: WidgetTone.NEUTRAL,
                support = brl?.let { if (masked) HIDDEN else money(it, signed = true) } ?: "",
                partial = partial,
                series = snapshot.wealth?.series ?: emptyList(),
                start = start,
                end = end,
                spoken = listOfNotNull(
                    label + ": " + (pct?.let(::sense) ?: "sem variação publicada"),
                    brl?.takeUnless { masked }?.let { money(it, signed = true) },
                    "variação parcial".takeIf { partial },
                    time.takeIf { it.isNotEmpty() }?.let { if (it == clock(snapshot.asOf)) "às $it" else it },
                    start?.let(::read),
                    end?.let(::read),
                ).joinToString(". ", postfix = "."),
            )
        }

        private fun strip(
            card: String?,
            snapshot: WidgetSnapshot,
            today: LocalDate,
            masked: Boolean,
        ): Pair<WidgetItem?, WidgetItem?> {
            fun cash(value: Double) = if (masked) HIDDEN else money(value)
            val peak = snapshot.wealth?.peak
            val fromPeak = snapshot.wealth?.fromPeakPct?.let { WidgetItem("Do topo", percent(it)) }
            val own = when (card) {
                "agenda" -> {
                    val events = snapshot.agenda.filter { it.date == today }
                    val paid = events.filter { it.payment }
                    val record = events.filterNot { it.payment }
                    val payment = paid.takeIf { it.isNotEmpty() }?.let {
                        WidgetItem(some(it) + if (it.size == 1) " paga hoje" else " pagam hoje", cash(it.sumOf { e -> e.netBrl ?: 0.0 }))
                    }
                    val date = record.takeIf { it.isNotEmpty() }?.let { WidgetItem("Data-com", some(it)) }
                    if (payment != null) payment to date else date to null
                }
                "movers" -> {
                    val up = snapshot.up?.let { WidgetItem(it.name, percent(it.pct), WidgetTone.POSITIVE) }
                    val down = snapshot.down?.let { WidgetItem(it.name, percent(it.pct), WidgetTone.NEGATIVE) }
                    if (up != null) up to down else down to null
                }
                "income" -> WidgetItem("A receber", cash(snapshot.upcomingBrl)) to
                    snapshot.next?.let { WidgetItem(it.ticker, shortDate(it.date)) }
                "peak" -> WidgetItem("Novo topo", peak?.let { cash(it.brl) } ?: "") to null
                "week" -> fromPeak to snapshot.week?.incomeBrl?.takeIf { it > 0 }?.let { WidgetItem("Proventos", cash(it)) }
                else -> null to null
            }
            // Every window has passed, or the card has nothing for today: the strip is never empty.
            return if (own.first != null) own else fromPeak to peak?.let { WidgetItem("Topo", shortDate(it.date)) }
        }

        private fun some(events: List<WidgetSnapshot.Event>) =
            events.first().ticker + if (events.size > 1) " e mais ${events.size - 1}" else ""

        private fun read(item: WidgetItem) = when (item.arrow) {
            WidgetTone.POSITIVE -> "Maior alta, ${item.name}, ${item.value}"
            WidgetTone.NEGATIVE -> "Maior queda, ${item.name}, ${item.value}"
            WidgetTone.NEUTRAL -> (item.name + " " + item.value).trim()
        }.replace(HIDDEN, "valor oculto")

        private fun tone(pct: Double) = when {
            cents(pct).signum() > 0 -> WidgetTone.POSITIVE
            cents(pct).signum() < 0 -> WidgetTone.NEGATIVE
            else -> WidgetTone.NEUTRAL
        }

        private fun sense(pct: Double) = when (tone(pct)) {
            WidgetTone.POSITIVE -> "alta de ${number(pct)}%"
            WidgetTone.NEGATIVE -> "queda de ${number(pct)}%"
            WidgetTone.NEUTRAL -> "sem variação"
        }

        fun percent(value: Double) = sign(value) + number(value) + "%"

        fun money(value: Double, signed: Boolean = false) =
            (if (signed || value < 0) sign(value) else "") + "R$\u00A0" + number(value)

        private fun sign(value: Double) = when (tone(value)) {
            WidgetTone.POSITIVE -> "+"
            WidgetTone.NEGATIVE -> "−"
            WidgetTone.NEUTRAL -> ""
        }

        private fun number(value: Double) =
            DecimalFormat("#,##0.00", DecimalFormatSymbols(Locale.forLanguageTag("pt-BR"))).format(cents(abs(value)))

        private fun cents(value: Double) = BigDecimal.valueOf(value).setScale(2, RoundingMode.HALF_UP)

        private fun dayName(date: LocalDate, today: LocalDate) = when (ChronoUnit.DAYS.between(date, today)) {
            0L -> "Hoje"
            1L -> "Ontem"
            in 2L..6L -> WEEKDAYS[date.dayOfWeek.value - 1]
            else -> shortDate(date)
        }

        private fun moment(at: Instant, today: LocalDate): String {
            val date = at.atZone(ZONE).toLocalDate()
            return if (date == today) "das ${clock(at)}" else "de ${shortDate(date)}, ${clock(at)}"
        }

        private fun clock(at: Instant) = at.atZone(ZONE).toLocalTime().let { "%02d:%02d".format(Locale.ROOT, it.hour, it.minute) }

        private fun shortDate(date: LocalDate) = "%02d %s".format(Locale.ROOT, date.dayOfMonth, MONTHS[date.monthValue - 1])

        private const val HIDDEN = "R$\u00A0•••••"
        private val WEEKDAYS = listOf("Segunda", "Terça", "Quarta", "Quinta", "Sexta", "Sábado", "Domingo")
        private val MONTHS = listOf("jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez")
    }
}
