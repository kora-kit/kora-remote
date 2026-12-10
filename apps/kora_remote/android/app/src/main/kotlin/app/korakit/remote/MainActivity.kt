package app.korakit.remote

import android.content.Context
import android.content.pm.PackageManager
import android.hardware.ConsumerIrManager
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val transmitter = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private val localNetwork = LocalNetwork(this)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.korakit.remote/network")
            .setMethodCallHandler(localNetwork)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.korakit.remote/infrared")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "ranges" -> result.success(ranges())
                    "transmit" -> {
                        val carrier = call.argument<Int>("carrierHz")
                        val pattern = call.argument<IntArray>("pattern")
                        if (carrier == null || pattern == null) {
                            result.success(false)
                        } else {
                            transmitter.execute {
                                val sent = transmit(carrier, pattern)
                                main.post { result.success(sent) }
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun emitter(): ConsumerIrManager? {
        if (!packageManager.hasSystemFeature(PackageManager.FEATURE_CONSUMER_IR)) return null
        val manager = getSystemService(Context.CONSUMER_IR_SERVICE) as? ConsumerIrManager ?: return null
        return if (manager.hasIrEmitter()) manager else null
    }

    private fun ranges(): List<List<Int>>? {
        val manager = emitter() ?: return null
        return manager.carrierFrequencies?.map { listOf(it.minFrequency, it.maxFrequency) } ?: emptyList()
    }

    private fun transmit(carrier: Int, pattern: IntArray): Boolean {
        val manager = emitter() ?: return false
        return try {
            manager.transmit(carrier, pattern)
            true
        } catch (error: RuntimeException) {
            false
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        if (!localNetwork.onPermissionResult(requestCode, grantResults)) {
            super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        }
    }

    override fun onDestroy() {
        localNetwork.endSearch()
        transmitter.shutdown()
        super.onDestroy()
    }
}
