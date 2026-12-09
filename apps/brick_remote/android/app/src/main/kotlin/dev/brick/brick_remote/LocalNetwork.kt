package dev.brick.brick_remote

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class LocalNetwork(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private var lock: WifiManager.MulticastLock? = null
    private var pending: MethodChannel.Result? = null

    private val enforced: Boolean
        get() = Build.VERSION.SDK_INT >= ENFORCED_FROM && activity.applicationInfo.targetSdkVersion >= ENFORCED_FROM

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "access" -> result.success(access())
            "request" -> request(result)
            "openSettings" -> {
                openSettings()
                result.success(null)
            }
            "beginSearch" -> result.success(beginSearch())
            "endSearch" -> {
                endSearch()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun access(): String = when {
        !enforced -> "notRequired"
        activity.checkSelfPermission(PERMISSION) == PackageManager.PERMISSION_GRANTED -> "granted"
        else -> "ask"
    }

    private fun request(result: MethodChannel.Result) {
        if (access() != "ask" || pending != null) {
            result.success(access())
            return
        }
        pending = result
        activity.requestPermissions(arrayOf(PERMISSION), REQUEST_CODE)
    }

    fun onPermissionResult(requestCode: Int, grantResults: IntArray): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val granted = grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
        pending?.success(if (granted) "granted" else "denied")
        pending = null
        return true
    }

    private fun openSettings() {
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", activity.packageName, null))
        activity.startActivity(intent)
    }

    private fun beginSearch(): Boolean {
        endSearch()
        val wifi = activity.applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager ?: return false
        return try {
            lock = wifi.createMulticastLock("brick-remote-search").apply {
                setReferenceCounted(false)
                acquire()
            }
            true
        } catch (error: RuntimeException) {
            false
        }
    }

    fun endSearch() {
        lock?.takeIf { it.isHeld }?.release()
        lock = null
    }

    private companion object {
        const val PERMISSION = "android.permission.ACCESS_LOCAL_NETWORK"
        const val ENFORCED_FROM = 37
        const val REQUEST_CODE = 4107
    }
}
