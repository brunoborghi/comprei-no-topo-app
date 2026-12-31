package com.compreinotopo.comprei_no_topo_app.widget

import android.content.res.AssetManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.DashPathEffect
import android.graphics.Paint
import android.graphics.Path
import android.graphics.Typeface
import android.text.TextPaint
import kotlin.math.max
import kotlin.math.min

/** What the proof widget says. The figures are samples; only the strip is real. */
internal data class WidgetFace(
    val label: String,
    val time: String,
    val figure: String,
    val support: String,
    val series: List<Double>,
    val stripStart: String,
    val stripStartOk: Boolean,
    val stripEnd: String,
)

internal class WidgetFonts(
    val display: Typeface,
    val regular: Typeface,
    val medium: Typeface,
    val semiBold: Typeface,
) {
    companion object {
        private const val ROOT = "flutter_assets/assets/fonts/"

        fun load(assets: AssetManager): WidgetFonts {
            fun plex(name: String) = Typeface.createFromAsset(assets, "${ROOT}IBMPlexSans-$name.ttf")
            return WidgetFonts(
                // The file defaults to weight 800, so the axes are always set.
                display = Typeface.Builder(assets, "${ROOT}BricolageGrotesque-Variable.ttf")
                    .setFontVariationSettings(DISPLAY_AXES)
                    .build(),
                regular = plex("Regular"),
                medium = plex("Medium"),
                semiBold = plex("SemiBold"),
            )
        }

        const val DISPLAY_AXES = "'wght' 600, 'wdth' 96, 'opsz' 36"
    }
}

/**
 * Draws the 4 x 2 widget. Flutter cannot draw while the app is closed, so this is
 * plain Canvas. The background and its corners belong to the layout, not the image.
 *
 * Proof only: these colours copy the dark theme by hand. The real widget generates
 * them from design-tokens.json.
 */
internal object WidgetDrawing {
    private val textPrimary = Color.parseColor("#F1F1F4")
    private val textSecondary = Color.parseColor("#B9BAC2")
    private val textTertiary = Color.parseColor("#91919B")
    private val primary = Color.parseColor("#AF97FF")
    private val positive = Color.parseColor("#4BDBA0")
    private val negative = Color.parseColor("#FF7686")
    private val pin = Color.parseColor("#FF7686")
    private val pinHalo = Color.argb(46, 0xFF, 0x76, 0x86)
    private val topLevel = Color.argb(61, 0xF1, 0xF1, 0xF4)
    private val borderFaint = Color.argb(18, 0xFF, 0xFF, 0xFF)

    private const val PADDING = 16f
    private const val MAX_TEXT_SCALE = 1.3f

    fun draw(
        face: WidgetFace,
        fonts: WidgetFonts,
        widthDp: Float,
        heightDp: Float,
        density: Float,
        fontScale: Float,
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(
            max(1, (widthDp * density).toInt()),
            max(1, (heightDp * density).toInt()),
            Bitmap.Config.ARGB_8888,
        )
        bitmap.density = Bitmap.DENSITY_NONE
        val canvas = Canvas(bitmap)
        canvas.scale(density, density)
        val scale = fontScale.coerceIn(1f, MAX_TEXT_SCALE)
        val left = PADDING
        val right = widthDp - PADDING

        // Header
        val headerMiddle = PADDING + 9f
        mark(canvas, left, headerMiddle - 9f, 18f)
        val overline = text(fonts.semiBold, 12f * scale, textSecondary, spacing = 0.06f)
        canvas.drawText(face.label, left + 26f, centred(headerMiddle, overline), overline)
        val caption = text(fonts.medium, 13f * scale, textTertiary, align = Paint.Align.RIGHT)
        canvas.drawText(face.time, right, centred(headerMiddle, caption), caption)

        // Strip
        val strip = text(fonts.semiBold, 13f * scale, if (face.stripStartOk) positive else negative)
        val stripMiddle = heightDp - PADDING - 9f * scale
        val rule = stripMiddle - 9f * scale - 10f
        canvas.drawLine(left, rule, right, rule, stroke(borderFaint, 1f))
        canvas.drawText(face.stripStart, left, centred(stripMiddle, strip), strip)
        if (strip.measureText(face.stripStart) + 12f + strip.measureText(face.stripEnd) <= right - left) {
            strip.color = textPrimary
            strip.textAlign = Paint.Align.RIGHT
            canvas.drawText(face.stripEnd, right, centred(stripMiddle, strip), strip)
        }

        // Figure and support, centred in the room between the two
        val middle = (headerMiddle + 9f + rule) / 2f
        // A launcher can give less height than the widget asks for: both shrink together.
        val fit = scale * min(1f, (rule - headerMiddle - 9f) / (56f * scale))
        val hero = text(fonts.display, 36f * fit, signColour(face.figure), spacing = -0.02f)
        val support = text(fonts.medium, 14f * fit, textSecondary)
        val heroCap = 0.7f * hero.textSize
        val supportCap = 0.7f * support.textSize
        val block = heroCap + 12f * fit + supportCap
        val heroBaseline = middle - block / 2f + heroCap
        canvas.drawText(face.figure, left, heroBaseline, hero)
        canvas.drawText(face.support, left, middle + block / 2f, support)

        // Line, in what room the figure leaves
        val taken = max(hero.measureText(face.figure), support.measureText(face.support))
        val chartWidth = min(widthDp * 0.43f, right - left - taken - 16f)
        val chartHeight = min(rule - headerMiddle - 9f - 12f, 96f)
        if (chartWidth >= 72f && chartHeight >= 40f) {
            line(canvas, fonts, face.series, right - chartWidth, middle - chartHeight / 2f, chartWidth, chartHeight)
        }
        return bitmap
    }

    private fun line(
        canvas: Canvas,
        fonts: WidgetFonts,
        series: List<Double>,
        x: Float,
        y: Float,
        width: Float,
        height: Float,
    ) {
        if (series.size < 2) return
        val high = series.max()
        val low = series.min()
        val span = (high - low).takeIf { it > 0 } ?: 1.0
        val top = y + 15f
        val plotHeight = height - 15f - 6f
        fun px(i: Int) = x + 2f + i / (series.size - 1f) * (width - 8f)
        fun py(v: Double) = top + ((high - v) / span).toFloat() * plotHeight

        canvas.drawLine(x, top, x + width, top, stroke(topLevel, 1f).apply {
            pathEffect = DashPathEffect(floatArrayOf(3f, 3f), 0f)
        })
        canvas.drawText("TOPO", x, top - 5f, text(fonts.medium, 11f, textTertiary))

        val path = Path()
        series.forEachIndexed { i, v -> if (i == 0) path.moveTo(px(i), py(v)) else path.lineTo(px(i), py(v)) }
        canvas.drawPath(path, stroke(primary, 2f))

        val peak = series.indexOf(high)
        if (peak != series.lastIndex) {
            canvas.drawCircle(px(peak), py(high), 11f, fill(pinHalo))
            canvas.drawCircle(px(peak), py(high), 5f, fill(pin))
        }
        canvas.drawCircle(px(series.lastIndex), py(series.last()), 4.5f, fill(primary))
    }

    /** The brand mark at its micro weight, on the 64 grid. */
    private fun mark(canvas: Canvas, x: Float, y: Float, size: Float) {
        canvas.save()
        canvas.translate(x, y)
        canvas.scale(size / 64f, size / 64f)
        val path = Path().apply {
            moveTo(8.17f, 51f)
            lineTo(22.5f, 29.5f)
            lineTo(33.5f, 46f)
            lineTo(55.5f, 13f)
        }
        canvas.drawPath(path, stroke(primary, 5.2f))
        canvas.drawCircle(22.5f, 29.5f, 6.4f, fill(pin))
        canvas.restore()
    }

    private fun signColour(figure: String) = when (figure.firstOrNull()) {
        '+' -> positive
        '−' -> negative
        else -> textPrimary
    }

    private fun centred(middle: Float, paint: Paint) = middle + 0.35f * paint.textSize

    private fun text(
        face: Typeface,
        size: Float,
        colour: Int,
        spacing: Float = 0f,
        align: Paint.Align = Paint.Align.LEFT,
    ) = TextPaint(Paint.ANTI_ALIAS_FLAG or Paint.SUBPIXEL_TEXT_FLAG).apply {
        typeface = face
        textSize = size
        color = colour
        letterSpacing = spacing
        textAlign = align
        fontFeatureSettings = "'tnum', 'lnum'"
    }

    private fun stroke(colour: Int, width: Float) = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        color = colour
        strokeWidth = width
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
    }

    private fun fill(colour: Int) = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = colour }
}
