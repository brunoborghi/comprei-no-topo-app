package com.compreinotopo.comprei_no_topo_app.widget

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import com.compreinotopo.comprei_no_topo_app.widget.Samples.day
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import java.io.File
import java.io.FileOutputStream
import kotlin.math.abs

/**
 * Reference images, in android/app/src/test/golden. After an intended change:
 * WIDGET_GOLDEN=update ./gradlew :app:testDebugUnitTest --tests '*WidgetDrawingTest'
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], manifest = Config.NONE)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class WidgetDrawingTest {
    private val fonts = "../../assets/fonts/".let { root ->
        WidgetFonts(
            Typeface.Builder(File(root + WidgetFonts.DISPLAY)).setFontVariationSettings(WidgetTokens.HERO_AXES).build()!!,
            Typeface.createFromFile(root + WidgetFonts.MEDIUM),
            Typeface.createFromFile(root + WidgetFonts.SEMI_BOLD),
        )
    }
    private val dark = WidgetLook(masked = false)

    @Test fun session() = check("pregao", Samples.face())

    @Test fun fallWithLargeFigures() = check(
        "queda",
        Samples.face(Samples.snapshot { day(-12.84, -1_284_310.55) }),
    )

    @Test fun zero() = check("zero", Samples.face(Samples.snapshot { day(0.0, 0.0) }))

    @Test fun afterClose() = check("fechado", Samples.face(Samples.afterClose(), Samples.closed))

    @Test fun morning() = check("manha", Samples.face(Samples.afterClose(), Samples.nextMorning, Samples.closed))

    @Test fun oldData() = check("antigo", Samples.face(now = Samples.nextMorning, confirmedAt = Samples.open))

    @Test fun noData() = check("sem-dado", WidgetFace.empty(waiting = false))

    @Test fun hidden() = check("oculto", Samples.face(Samples.afterClose(), Samples.closed, masked = true))

    @Test fun partial() = check("parcial", Samples.face(Samples.snapshot { getJSONObject("day").put("partial", true) }))

    @Test fun newTopWithSolidEstimatedDays() = check(
        "novo-topo",
        Samples.face(
            Samples.afterClose {
                val series = getJSONObject("wealth").getJSONArray("series")
                for (i in 0..6) series.getJSONObject(i).put("estimated", true)
                series.getJSONObject(series.length() - 1).put("brl", 111_000)
                getJSONObject("wealth").getJSONObject("peak").put("brl", 111_000)
                getJSONArray("cards").put(
                    JSONObject().put("id", "peak").put("from", "2027-03-10T20:00:00Z")
                        .put("to", "2027-03-10T22:00:00Z").put("priority", 20),
                )
            },
            Samples.closed,
        ),
    )

    @Test fun light() = check("claro", Samples.face(), dark.copy(light = true))

    @Test fun highContrast() = check("contraste", Samples.face(), dark.copy(highContrast = true))

    @Test fun lightHighContrast() = check("claro-contraste", Samples.face(), dark.copy(light = true, highContrast = true))

    @Test fun largeText() = check("texto-130", Samples.face(), fontScale = 1.3f)

    @Test fun tall() = check("alto", Samples.face(), width = 360f, height = 220f)

    @Test fun smallest() = check("minimo", Samples.face(), width = 250f, height = 110f)

    @Test fun narrow() = check("estreito", Samples.face(), width = 170f, height = 170f)

    @Test fun locked() = check("bloqueado", WidgetFace.locked())

    @Test fun lockedLight() = check("bloqueado-claro", WidgetFace.locked(), dark.copy(light = true))

    @Test fun lockedHighContrast() = check("bloqueado-contraste", WidgetFace.locked(), dark.copy(highContrast = true))

    /** The text and the mark keep apart at the largest text in the lowest widget. */
    @Test
    fun lockedFitsTheSmallest() {
        val image = WidgetDrawing(WidgetTokens.dark, fonts, 1.3f).draw(WidgetFace.locked(), 170f, 110f, 2f)
        val rows = (0 until image.height).map { y -> (0 until image.width).any { Color.alpha(image.getPixel(it, y)) > 0 } }
        val blocks = rows.indices.count { rows[it] && (it == 0 || !rows[it - 1]) }
        assertEquals("the mark and two lines", 3, blocks)
        assertFalse(rows.first() || rows.last())
        assertTrue((0 until image.height).none { Color.alpha(image.getPixel(image.width - 1, it)) > 0 })
    }

    /** The picture in the widget picker of the launcher. */
    @Test fun preview() = check("../../main/res/drawable-nodpi/widget_preview", Samples.face())

    private fun check(
        name: String,
        face: WidgetFace,
        look: WidgetLook = dark,
        width: Float = 344f,
        height: Float = 168f,
        fontScale: Float = 1f,
    ) {
        val image = WidgetDrawing(WidgetDrawing.colours(look), fonts, fontScale).draw(face, width, height, 2f)
        val drawn = Bitmap.createBitmap(image.width, image.height, Bitmap.Config.ARGB_8888)
        val ground = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor(if (look.light) "#F5F5F8" else "#0E0E12") }
        Canvas(drawn).apply {
            drawRoundRect(0f, 0f, image.width.toFloat(), image.height.toFloat(), 56f, 56f, ground)
            drawBitmap(image, 0f, 0f, null)
        }
        val file = File("src/test/golden/$name.png")
        if (System.getenv("WIDGET_GOLDEN") == "update") {
            FileOutputStream(file).use { drawn.compress(Bitmap.CompressFormat.PNG, 100, it) }
            return
        }
        val expected = BitmapFactory.decodeFile(file.path) ?: return fail("Sem imagem de referência: $name")
        val changed = if (expected.width != drawn.width || expected.height != drawn.height) {
            Int.MAX_VALUE
        } else {
            different(pixels(expected), pixels(drawn))
        }
        if (changed == 0) return
        val out = File("../../build/widget-golden").apply { mkdirs() }
        FileOutputStream(File(out, File("$name.png").name)).use { drawn.compress(Bitmap.CompressFormat.PNG, 100, it) }
        fail("$name mudou em $changed pixels. A imagem nova está em build/widget-golden.")
    }

    private fun pixels(bitmap: Bitmap) =
        IntArray(bitmap.width * bitmap.height).also { bitmap.getPixels(it, 0, bitmap.width, 0, 0, bitmap.width, bitmap.height) }

    /** One step of rounding between machines is not a change. */
    private fun different(a: IntArray, b: IntArray) = a.indices.count { i ->
        (0..24 step 8).any { abs((a[i] ushr it and 0xFF) - (b[i] ushr it and 0xFF)) > 2 }
    }
}
