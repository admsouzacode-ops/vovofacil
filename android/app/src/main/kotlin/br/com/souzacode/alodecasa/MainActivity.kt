package br.com.souzacode.alodecasa

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.telephony.TelephonyManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingPermission: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "br.com.souzacode.alodecasa/calls",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasCallPermission" -> result.success(hasCallPermission())
                "hasTelephony" -> result.success(hasTelephony())
                "requestCallPermission" -> requestCallPermission(result)
                "call" -> {
                    val number = call.argument<String>("number")
                    result.success(number != null && placeCall(number))
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun hasCallPermission(): Boolean {
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.CALL_PHONE,
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun hasTelephony(): Boolean {
        val manager = getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
        return manager != null && manager.phoneType != TelephonyManager.PHONE_TYPE_NONE
    }

    private fun requestCallPermission(result: MethodChannel.Result) {
        if (hasCallPermission()) {
            result.success(true)
            return
        }
        pendingPermission = result
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.CALL_PHONE),
            callPermissionRequest,
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != callPermissionRequest) return
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        pendingPermission?.success(granted)
        pendingPermission = null
    }

    private fun placeCall(number: String): Boolean {
        if (!hasCallPermission() || !hasTelephony()) return false
        startActivity(Intent(Intent.ACTION_CALL, Uri.parse("tel:$number")))
        return true
    }

    companion object {
        private const val callPermissionRequest = 4102
    }
}
