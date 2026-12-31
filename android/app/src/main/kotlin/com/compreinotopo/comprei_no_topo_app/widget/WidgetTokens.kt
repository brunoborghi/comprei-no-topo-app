// Gerado por tool/design/widget_tokens.cjs a partir de openspec/contracts/design-tokens.json. Não editar.
package com.compreinotopo.comprei_no_topo_app.widget

internal class WidgetColours(
    val textPrimary: Int,
    val textSecondary: Int,
    val textTertiary: Int,
    val primary: Int,
    val positive: Int,
    val negative: Int,
    val warning: Int,
    val pin: Int,
    val pinHalo: Int,
    val topLevel: Int,
    val borderFaint: Int,
)

internal class WidgetStyle(val size: Float, val weight: Int, val spacing: Float)

internal object WidgetTokens {
    val dark = WidgetColours(
        textPrimary = 0xFFF1F1F4.toInt(),
        textSecondary = 0xFFB9BAC2.toInt(),
        textTertiary = 0xFF91919B.toInt(),
        primary = 0xFFAF97FF.toInt(),
        positive = 0xFF4BDBA0.toInt(),
        negative = 0xFFFF7686.toInt(),
        warning = 0xFFF7C243.toInt(),
        pin = 0xFFFF7686.toInt(),
        pinHalo = 0x2EFF7686.toInt(),
        topLevel = 0x3DF1F1F4.toInt(),
        borderFaint = 0x12FFFFFF.toInt(),
    )
    val light = WidgetColours(
        textPrimary = 0xFF1A1A21.toInt(),
        textSecondary = 0xFF54545E.toInt(),
        textTertiary = 0xFF6D6E77.toInt(),
        primary = 0xFF5D25B8.toInt(),
        positive = 0xFF006D49.toInt(),
        negative = 0xFFB6143F.toInt(),
        warning = 0xFF795A00.toInt(),
        pin = 0xFFB6143F.toInt(),
        pinHalo = 0x2EB6143F.toInt(),
        topLevel = 0x4D1A1A21.toInt(),
        borderFaint = 0x141A1A21.toInt(),
    )
    val darkHighContrast = WidgetColours(
        textPrimary = 0xFFF1F1F4.toInt(),
        textSecondary = 0xFFE4E4E9.toInt(),
        textTertiary = 0xFFE4E4E9.toInt(),
        primary = 0xFFC6B9FE.toInt(),
        positive = 0xFF93EEC2.toInt(),
        negative = 0xFFFE9FA6.toInt(),
        warning = 0xFFF7C243.toInt(),
        pin = 0xFFFF7686.toInt(),
        pinHalo = 0x2EFF7686.toInt(),
        topLevel = 0x3DF1F1F4.toInt(),
        borderFaint = 0x57FFFFFF.toInt(),
    )
    val lightHighContrast = WidgetColours(
        textPrimary = 0xFF1A1A21.toInt(),
        textSecondary = 0xFF2A2A32.toInt(),
        textTertiary = 0xFF2A2A32.toInt(),
        primary = 0xFF4B089C.toInt(),
        positive = 0xFF015F3F.toInt(),
        negative = 0xFF970030.toInt(),
        warning = 0xFF715400.toInt(),
        pin = 0xFFB6143F.toInt(),
        pinHalo = 0x2EB6143F.toInt(),
        topLevel = 0x4D1A1A21.toInt(),
        borderFaint = 0x751A1A21.toInt(),
    )

    val hero = WidgetStyle(36f, 600, -0.02f)
    val label = WidgetStyle(14f, 500, 0f)
    val labelStrong = WidgetStyle(14f, 600, 0f)
    val caption = WidgetStyle(13f, 500, 0.005f)
    val overline = WidgetStyle(12f, 600, 0.06f)
    val axis = WidgetStyle(11f, 500, 0f)
    const val HERO_LARGEST = 48f
    const val HERO_AXES = "'wght' 600, 'wdth' 96, 'opsz' 36"

    const val SPACE_X1 = 4f
    const val SPACE_X1_5 = 6f
    const val SPACE_X2 = 8f
    const val SPACE_X3 = 12f
    const val SPACE_X4 = 16f
    const val HAIRLINE = 1f
    const val LINE = 2f
    const val PIN = 10f
    const val PIN_HALO = 22f
    const val END_DOT = 9f
    const val MARK = 18f
    const val ICON = 14f
    const val ICON_STROKE = 1.75f
}
