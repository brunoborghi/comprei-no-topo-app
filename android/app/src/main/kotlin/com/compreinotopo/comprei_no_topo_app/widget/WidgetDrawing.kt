package com.compreinotopo.comprei_no_topo_app.widget

import android.content.res.AssetManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.DashPathEffect
import android.graphics.Paint
import android.graphics.Path
import android.graphics.Typeface
import android.text.TextPaint
import kotlin.math.max
import kotlin.math.min

/** The fonts the Flutter bundle already carries. */
internal class WidgetFonts(val display: Typeface, private val medium: Typeface, private val semiBold: Typeface) {
    fun plex(weight: Int) = if (weight >= 600) semiBold else medium

    companion object {
        private const val ROOT = "flutter_assets/assets/fonts/"
        const val DISPLAY = "BricolageGrotesque-Variable.ttf"
        const val MEDIUM = "IBMPlexSans-Medium.ttf"
        const val SEMI_BOLD = "IBMPlexSans-SemiBold.ttf"

        fun load(assets: AssetManager) = WidgetFonts(
            // The file defaults to weight 800, so the axes are always set.
            Typeface.Builder(assets, ROOT + DISPLAY).setFontVariationSettings(WidgetTokens.HERO_AXES).build(),
            Typeface.createFromAsset(assets, ROOT + MEDIUM),
            Typeface.createFromAsset(assets, ROOT + SEMI_BOLD),
        )
    }
}

/**
 * Draws the 4 x 2 widget. Flutter cannot draw while the app is closed, so this is
 * plain Canvas. The background and its corners belong to the layout, not the image.
 */
internal class WidgetDrawing(private val colours: WidgetColours, private val fonts: WidgetFonts, fontScale: Float) {
    private val scale = fontScale.coerceIn(1f, MAX_TEXT_SCALE)

    fun draw(face: WidgetFace, widthDp: Float, heightDp: Float, density: Float): Bitmap {
        val bitmap = Bitmap.createBitmap(
            max(1, (widthDp * density).toInt()),
            max(1, (heightDp * density).toInt()),
            Bitmap.Config.ARGB_8888,
        )
        bitmap.density = Bitmap.DENSITY_NONE
        val canvas = Canvas(bitmap)
        canvas.scale(density, density)
        val left = PADDING
        val right = widthDp - PADDING

        if (face.locked) {
            locked(canvas, face, left, heightDp - PADDING)
            return bitmap
        }
        val header = PADDING + WidgetTokens.MARK / 2
        header(canvas, face, left, right, header)
        val strip = heightDp - PADDING - STRIP_HALF * scale
        val rule = strip - STRIP_HALF * scale - WidgetTokens.SPACE_X2
        canvas.drawLine(left, rule, right, rule, stroke(colours.borderFaint, WidgetTokens.HAIRLINE))
        strip(canvas, face, left, right, strip)
        body(canvas, face, left, right, header + WidgetTokens.MARK / 2, rule)
        return bitmap
    }

    /** The mark stays where the other faces have it, and the two lines stand on the foot. */
    private fun locked(canvas: Canvas, face: WidgetFace, left: Float, foot: Float) {
        mark(canvas, left, PADDING)
        val label = text(WidgetTokens.label, colours.textPrimary)
        val support = text(WidgetTokens.caption, colours.textSecondary)
        val last = foot - support.fontMetrics.descent
        canvas.drawText(face.support, left, last, support)
        canvas.drawText(face.label, left, last - CAP * support.textSize - WidgetTokens.SPACE_X2 * scale, label)
    }

    private fun header(canvas: Canvas, face: WidgetFace, left: Float, right: Float, middle: Float) {
        mark(canvas, left, middle - WidgetTokens.MARK / 2)
        val label = text(WidgetTokens.overline, colours.textSecondary)
        val from = left + WidgetTokens.MARK + WidgetTokens.SPACE_X2
        canvas.drawText(face.label, from, centred(middle, label), label)
        val time = text(WidgetTokens.caption, if (face.old) colours.warning else colours.textTertiary)
        val width = time.measureText(face.time)
        // Old data is a warning and never leaves: it shrinks to the room there is.
        val room = right - from - label.measureText(face.label) - WidgetTokens.SPACE_X3
        if (width > room) time.textSize *= max(0f, room / width)
        canvas.drawText(face.time, right - time.measureText(face.time), centred(middle, time), time)
    }

    private fun strip(canvas: Canvas, face: WidgetFace, left: Float, right: Float, middle: Float) {
        val start = face.start ?: return
        val width = item(canvas, start, left, right - left, middle)
        val end = face.end ?: return
        val taken = measure(end)
        if (width + WidgetTokens.SPACE_X4 + taken <= right - left) item(canvas, end, right - taken, taken, middle)
    }

    private fun measure(item: WidgetItem): Float {
        val name = text(WidgetTokens.caption, 0).measureText(item.name)
        val value = value().measureText(item.value)
        val gap = if (item.value.isEmpty()) 0f else WidgetTokens.SPACE_X1_5
        return arrowRoom(item) + name + gap + value
    }

    private fun arrowRoom(item: WidgetItem) =
        if (item.arrow == WidgetTone.NEUTRAL) 0f else WidgetTokens.ICON + WidgetTokens.SPACE_X1

    private fun value() = text(WidgetTokens.caption, colours.textPrimary).apply { typeface = fonts.plex(600) }

    private fun item(canvas: Canvas, item: WidgetItem, x: Float, room: Float, middle: Float): Float {
        val wanted = measure(item)
        val fit = min(1f, room / wanted)
        canvas.save()
        canvas.translate(x, middle)
        canvas.scale(fit, fit)
        if (item.arrow != WidgetTone.NEUTRAL) arrow(canvas, item.arrow)
        val name = text(WidgetTokens.caption, if (item.value.isEmpty()) colours.textPrimary else colours.textSecondary)
        val value = value()
        canvas.drawText(item.name, arrowRoom(item), centred(0f, name), name)
        canvas.drawText(item.value, wanted - value.measureText(item.value), centred(0f, value), value)
        canvas.restore()
        return wanted * fit
    }

    /** Lucide arrow-up-right and its mirror, on the 24 grid. */
    private fun arrow(canvas: Canvas, tone: WidgetTone) {
        val up = tone == WidgetTone.POSITIVE
        canvas.save()
        canvas.scale(WidgetTokens.ICON / 24f, WidgetTokens.ICON / 24f * if (up) 1f else -1f)
        canvas.translate(0f, -12f)
        val path = Path().apply {
            moveTo(7f, 7f)
            lineTo(17f, 7f)
            lineTo(17f, 17f)
            moveTo(7f, 17f)
            lineTo(17f, 7f)
        }
        val width = WidgetTokens.ICON_STROKE * 24f / WidgetTokens.ICON
        canvas.drawPath(path, stroke(if (up) colours.positive else colours.negative, width))
        canvas.restore()
    }

    /** Figure and line share the room between header and strip, and grow with the height. */
    private fun body(canvas: Canvas, face: WidgetFace, left: Float, right: Float, top: Float, bottom: Float) {
        val room = bottom - top - 2 * WidgetTokens.SPACE_X3
        val middle = (top + bottom) / 2f
        val hero = text(WidgetTokens.hero, tone(face.tone), fonts.display)
        val support = text(WidgetTokens.label, colours.textSecondary)
        val partial = text(WidgetTokens.caption, colours.warning)
        val mark = if (face.partial) PARTIAL else ""
        val gap = WidgetTokens.SPACE_X3 * scale
        val full = CAP * (hero.textSize + support.textSize) + gap
        // Too low for two lines: the figure stays legible and the money leaves.
        val two = face.support.isNotEmpty() && room >= full * LEAST_FIT
        val money = if (two) face.support else ""
        val note = if (two) mark else mark.trim()
        val alone = CAP * hero.textSize
        val blockHeight = if (two) full else alone
        val noteBeside = if (two || note.isEmpty()) 0f else WidgetTokens.SPACE_X2 + partial.measureText(note)
        val below = support.measureText(money) + if (two) partial.measureText(note) else 0f
        val blockWidth = max(hero.measureText(face.figure) + noteBeside, below)
        val largest = WidgetTokens.HERO_LARGEST / WidgetTokens.hero.size
        val high = min(largest, (if (two) room else bottom - top - 2 * WidgetTokens.SPACE_X2) / blockHeight)
        // Long figures may take the room of the line, down to the size of the token.
        val wide = max((right - left) * FIGURE_SHARE / blockWidth, min(1f, (right - left) / blockWidth))
        val fit = min(high, wide)
        for (paint in listOf(hero, support, partial)) paint.textSize *= fit
        val foot = middle + blockHeight * fit / 2f
        val baseline = middle - blockHeight * fit / 2f + CAP * hero.textSize
        canvas.drawText(face.figure, left, baseline, hero)
        canvas.drawText(money, left, foot, support)
        val noteAt = if (two) support.measureText(money) else hero.measureText(face.figure) + WidgetTokens.SPACE_X2 * fit
        canvas.drawText(note, left + noteAt, foot, partial)

        val chartWidth = min((right - left) * CHART_SHARE, right - left - blockWidth * fit - WidgetTokens.SPACE_X4)
        val chartHeight = min(room + WidgetTokens.SPACE_X1, chartWidth * CHART_RATIO)
        if (chartWidth >= CHART_LEAST_WIDTH && chartHeight >= CHART_LEAST_HEIGHT) {
            line(canvas, face.series, right - chartWidth, middle - chartHeight / 2f, chartWidth, chartHeight)
        }
    }

    private fun line(canvas: Canvas, series: List<WidgetSnapshot.Point>, x: Float, y: Float, width: Float, height: Float) {
        if (series.size < 2) return
        val high = series.maxOf { it.brl }
        val low = series.minOf { it.brl }
        val span = (high - low).takeIf { it > 0 } ?: 1.0
        val name = text(WidgetTokens.axis, colours.textTertiary)
        val dot = WidgetTokens.END_DOT / 2
        val top = y + CAP * name.textSize + WidgetTokens.SPACE_X1_5
        val plot = y + height - dot - top
        fun px(i: Int) = x + WidgetTokens.LINE / 2 + i / (series.size - 1f) * (width - dot - WidgetTokens.LINE / 2)
        fun py(i: Int) = top + ((high - series[i].brl) / span).toFloat() * plot

        val level = stroke(colours.topLevel, WidgetTokens.HAIRLINE)
        level.pathEffect = DashPathEffect(floatArrayOf(3f, 3f), 0f)
        canvas.drawLine(x, top, x + width, top, level)

        // Solid on estimated days too: the app explains the estimate, and there is no room for it here.
        val path = Path().apply {
            moveTo(px(0), py(0))
            for (i in 1..series.lastIndex) lineTo(px(i), py(i))
        }
        canvas.drawPath(path, stroke(colours.primary, WidgetTokens.LINE))

        val peak = series.indexOfLast { it.brl == high }
        // The name goes to the side the pin leaves free.
        val right = px(peak) < x + name.measureText(TOP) + WidgetTokens.PIN_HALO
        canvas.drawText(TOP, if (right) x + width - name.measureText(TOP) else x, top - WidgetTokens.SPACE_X1_5, name)
        canvas.drawCircle(px(peak), py(peak), WidgetTokens.PIN_HALO / 2, fill(colours.pinHalo))
        if (peak != series.lastIndex) canvas.drawCircle(px(peak), py(peak), WidgetTokens.PIN / 2, fill(colours.pin))
        canvas.drawCircle(px(series.lastIndex), py(series.lastIndex), dot, fill(if (peak == series.lastIndex) colours.pin else colours.primary))
    }

    /** CntBrandMark at its micro weight, on the 64 grid. */
    private fun mark(canvas: Canvas, x: Float, y: Float) {
        canvas.save()
        canvas.translate(x, y)
        canvas.scale(WidgetTokens.MARK / 64f, WidgetTokens.MARK / 64f)
        val path = Path().apply {
            moveTo(8.17f, 51f)
            lineTo(22.5f, 29.5f)
            lineTo(33.5f, 46f)
            lineTo(55.5f, 13f)
        }
        canvas.drawPath(path, stroke(colours.primary, 5.2f))
        canvas.drawCircle(22.5f, 29.5f, 6.4f, fill(colours.pin))
        canvas.restore()
    }

    private fun tone(tone: WidgetTone) = when (tone) {
        WidgetTone.POSITIVE -> colours.positive
        WidgetTone.NEGATIVE -> colours.negative
        WidgetTone.NEUTRAL -> colours.textPrimary
    }

    private fun centred(middle: Float, paint: Paint) = middle + CAP / 2 * paint.textSize

    private fun text(style: WidgetStyle, colour: Int, face: Typeface = fonts.plex(style.weight)) =
        TextPaint(Paint.ANTI_ALIAS_FLAG or Paint.SUBPIXEL_TEXT_FLAG).apply {
            typeface = face
            textSize = style.size * scale
            color = colour
            letterSpacing = style.spacing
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

    companion object {
        fun colours(look: WidgetLook) = when {
            look.light && look.highContrast -> WidgetTokens.lightHighContrast
            look.light -> WidgetTokens.light
            look.highContrast -> WidgetTokens.darkHighContrast
            else -> WidgetTokens.dark
        }

        private const val PADDING = WidgetTokens.SPACE_X4
        private const val MAX_TEXT_SCALE = 1.3f
        private const val STRIP_HALF = 9f
        /** Height of a capital in both families, close enough to centre by. */
        private const val CAP = 0.7f
        /** Below this the second line is too small to read. */
        private const val LEAST_FIT = 0.85f
        private const val FIGURE_SHARE = 0.52f
        private const val CHART_SHARE = 0.46f
        private const val CHART_RATIO = 0.56f
        private const val CHART_LEAST_WIDTH = 72f
        private const val CHART_LEAST_HEIGHT = 40f
        private const val TOP = "TOPO"
        private const val PARTIAL = "  parcial"
    }
}
