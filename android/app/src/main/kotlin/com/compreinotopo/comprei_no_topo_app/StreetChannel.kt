package com.compreinotopo.comprei_no_topo_app

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.wifi.WifiManager
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * The street mode. The other side is lib/features/street_mode/data/datasources.
 * The app asks for the biometrics and for what only the activity can do. The system tells it that the
 * Wi-Fi changed.
 */
internal class StreetChannel(
    context: Context,
    messenger: BinaryMessenger,
    private val biometrics: StreetBiometrics,
    private val device: StreetDevice,
) {
    private val channel = MethodChannel(messenger, "comprei_no_topo/street")
    private val wifi = StreetWifi(context) { connected ->
        channel.invokeMethod(if (connected) "networkChanged" else "networkLost", null)
    }

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "availability" -> result.success(biometrics.availability().value)
                "unlock" -> biometrics.unlock(call.argument<String>("reason").orEmpty()) { result.success(it.value) }
                "biometricsChanged" -> result.success(biometrics.changed())
                "bind" -> biometrics.bind(call.argument<String>("reason").orEmpty()) { result.success(it.value) }
                "adopt" -> {
                    biometrics.adopt()
                    result.success(null)
                }
                "setSecure" -> {
                    device.setSecure(call.argument<Boolean>("secure") ?: true)
                    result.success(null)
                }
                "openSettings" -> result.success(device.openSettings(call.argument<String>("kind").orEmpty()))
                else -> result.notImplemented()
            }
        }
        wifi.start()
    }

    fun dispose() {
        wifi.stop()
        channel.setMethodCallHandler(null)
    }
}

/**
 * Connecting, leaving and moving to another access point of the same network.
 * Only says that something changed: no name and no identifier leaves this class.
 */
internal class StreetWifi(context: Context, private val changed: (connected: Boolean) -> Unit) {
    private val connectivity = context.getSystemService(ConnectivityManager::class.java)
    private val wifi = context.applicationContext.getSystemService(WifiManager::class.java)
    private val main = Handler(Looper.getMainLooper())
    private val networks = mutableSetOf<Network>()
    private var point: String? = null

    /** The system calls it on another thread. */
    val callback = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(network: Network) = post {
            networks += network
            point = currentPoint()
            changed(true)
        }

        /** Also called for every change of signal, so only a new access point counts. */
        override fun onCapabilitiesChanged(network: Network, capabilities: NetworkCapabilities) = post {
            val now = currentPoint()
            if (now != point) {
                point = now
                changed(true)
            }
        }

        override fun onLost(network: Network) = post {
            networks -= network
            point = null
            changed(networks.isNotEmpty())
        }
    }

    fun start() = connectivity.registerNetworkCallback(
        NetworkRequest.Builder().addTransportType(NetworkCapabilities.TRANSPORT_WIFI).build(),
        callback,
    )

    fun stop() {
        connectivity.unregisterNetworkCallback(callback)
        main.removeCallbacksAndMessages(null)
    }

    private fun post(body: () -> Unit) {
        main.post(body)
    }

    // The same call network_info_plus makes to read the network on demand.
    @Suppress("DEPRECATION")
    private fun currentPoint(): String? = wifi.connectionInfo?.bssid
}
