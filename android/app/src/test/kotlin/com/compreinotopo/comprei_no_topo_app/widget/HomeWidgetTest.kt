package com.compreinotopo.comprei_no_topo_app.widget

import android.app.AlarmManager
import android.app.Application
import android.appwidget.AppWidgetManager
import android.graphics.drawable.BitmapDrawable
import android.view.View
import android.widget.ImageView
import androidx.work.Configuration
import androidx.work.WorkManager
import com.compreinotopo.comprei_no_topo_app.MainActivity
import com.compreinotopo.comprei_no_topo_app.R
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.StandardMethodCodec
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import java.nio.ByteBuffer
import java.time.Duration
import java.time.Instant

/** The provider with the manifest, the layout and the fonts that go in the APK. */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class HomeWidgetTest {
    private val app: Application = RuntimeEnvironment.getApplication()
    private val manager get() = shadowOf(AppWidgetManager.getInstance(app))
    private val store = WidgetStore(app)
    private var id = 0

    /** The clock of the provider is the real one, so the snapshot is moved to today. */
    @Before
    fun place() {
        // Startup does this on the phone, before any receiver.
        if (!WorkManager.isInitialized()) WorkManager.initialize(app, Configuration.Builder().build())
        store.look = WidgetLook(masked = false)
        store.save(WidgetSaved("a", today(), "\"1\"", Instant.now()))
        id = manager.createWidget(HomeWidget::class.java, R.layout.home_widget)
    }

    private fun today(): String {
        val now = Instant.now()
        fun at(hours: Long) = now.plus(Duration.ofHours(hours)).toString()
        val date = now.atZone(WidgetFace.ZONE).toLocalDate().toString()
        return Samples.json {
            put("asOf", now.toString())
            getJSONObject("session").put("tradingDate", date).put("nextChangeAt", at(2))
            getJSONObject("day").put("date", date)
            val cards = getJSONArray("cards")
            for (i in 0 until cards.length()) cards.getJSONObject(i).put("from", at(-1)).put("to", at(if (i == 0) 5 else 3))
            cards.remove(cards.length() - 1)
        }
    }

    private fun view(): View = manager.getViewFor(id)
    private fun spoken() = view().findViewById<ImageView>(R.id.widget_image).contentDescription.toString()
    private fun tap(view: Int) {
        view().findViewById<View>(view).performClick()
        shadowOf(android.os.Looper.getMainLooper()).idle()
    }

    @Test
    fun `it draws the snapshot and keeps itself up to date`() {
        assertTrue(spoken(), spoken().startsWith("Hoje: alta de 1,24%"))
        assertNotNull((view().findViewById<ImageView>(R.id.widget_image).drawable as BitmapDrawable).bitmap)
        assertEquals(1, WorkManager.getInstance(app).getWorkInfosForUniqueWork("home_widget").get().size)
        val alarm = shadowOf(app.getSystemService(AlarmManager::class.java)).scheduledAlarms.single()
        assertEquals(AlarmManager.RTC, alarm.type)
        assertTrue(alarm.triggerAtMs > System.currentTimeMillis())
    }

    @Test
    fun `the strip turns the card and the figure opens the app`() {
        assertTrue(spoken().contains("Maior alta"))
        tap(R.id.widget_strip)
        assertTrue(spoken(), spoken().contains("A receber"))
        assertNull(shadowOf(app).nextStartedActivity)
        tap(R.id.widget_open)
        val opened = shadowOf(app).nextStartedActivity
        assertEquals(MainActivity::class.java.name, opened.component?.className)
        assertEquals(HomeWidget.OPEN_OVERVIEW, opened.action)
    }

    @Test
    fun `the look and the sign-out reach the image`() {
        for (light in listOf(false, true)) for (contrast in listOf(false, true)) {
            store.look = WidgetLook(light, contrast, masked = true)
            HomeWidget.redrawAll(app)
            assertNotNull(view().findViewById<View>(R.id.widget_background).background)
            assertFalse(spoken(), spoken().contains("R$"))
        }
        store.clear()
        HomeWidget.redrawAll(app)
        assertEquals("Comprei no Topo. Sem dado. Abra o app para atualizar.", spoken())
    }

    private val messenger = FakeMessenger()

    private fun look(vararg more: Pair<String, Boolean>) = messenger.call(
        MethodCall("look", mapOf("light" to false, "highContrast" to false, "masked" to false) + more),
    )

    /** Each request replaces the one before, so a new one has another id. */
    private fun asked() = WorkManager.getInstance(app).getWorkInfosForUniqueWork("home_widget_once").get().map { it.id }

    @Test
    fun `the mode on in the app locks the image, and any tap opens the app`() {
        HomeWidgetChannel(app, messenger)
        look("locked" to true)
        assertEquals("Comprei no Topo. Modo rua ligado. Toque para abrir.", spoken())
        assertNull(store.saved())
        for (place in listOf(R.id.widget_open, R.id.widget_strip)) {
            tap(place)
            assertEquals(HomeWidget.OPEN_OVERVIEW, shadowOf(app).nextStartedActivity.action)
        }
        // The app has not read the mode yet: what was kept holds.
        look()
        messenger.call(MethodCall("clear", null))
        HomeWidget().onDisabled(app)
        assertTrue(store.locked)
    }

    @Test
    fun `the mode off in the app waits for the data and asks for it`() {
        HomeWidgetChannel(app, messenger)
        val before = asked()
        look("locked" to false)
        assertTrue(spoken(), spoken().startsWith("Hoje: alta de 1,24%"))
        assertEquals(before, asked())
        store.locked = true
        look("locked" to false)
        assertFalse(store.locked)
        assertEquals("Comprei no Topo. Buscando os dados.", spoken())
        assertNotEquals(before, asked())
    }

    private class FakeMessenger : BinaryMessenger {
        private var handler: BinaryMessenger.BinaryMessageHandler? = null

        override fun send(channel: String, message: ByteBuffer?) = Unit
        override fun send(channel: String, message: ByteBuffer?, callback: BinaryMessenger.BinaryReply?) = Unit
        override fun setMessageHandler(channel: String, handler: BinaryMessenger.BinaryMessageHandler?) {
            this.handler = handler
        }

        fun call(call: MethodCall) =
            handler!!.onMessage(StandardMethodCodec.INSTANCE.encodeMethodCall(call).apply { flip() }) {}
    }
}
