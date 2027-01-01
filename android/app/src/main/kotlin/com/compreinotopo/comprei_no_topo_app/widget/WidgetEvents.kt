// Gerado por tool/analytics/generate.cjs a partir de openspec/contracts/analytics-events.json. Não editar.
package com.compreinotopo.comprei_no_topo_app.widget

internal object WidgetEvents {
    /** onEnabled do AppWidgetProvider: o primeiro widget entra na tela inicial. */
    const val WIDGET_ADDED = "widget_added"
    /** onDisabled do AppWidgetProvider: o último widget sai da tela inicial. */
    const val WIDGET_REMOVED = "widget_removed"
    /** Toque no próximo cartão do widget, com o cartão de destino. */
    const val WIDGET_CARD_NEXT = "widget_card_next"

    const val PARAM_CARD = "card"
    val CARD_VALUES = setOf("agenda", "movers", "income", "week", "peak")
}
