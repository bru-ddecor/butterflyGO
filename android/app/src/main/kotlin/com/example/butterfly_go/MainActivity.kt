package com.example.butterfly_go

import android.app.Activity
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private lateinit var channel: MethodChannel
    private var stopListening: (() -> Unit)? = null
    private var export: Pair<ByteArray, MethodChannel.Result>? = null

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, "butterfly/card")
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "listen" -> {
                    stopListening?.invoke()
                    stopListening = null
                    if (call.arguments == true && Build.VERSION.SDK_INT >= 34) {
                        val callback = Activity.ScreenCaptureCallback {
                            channel.invokeMethod("screenshot", null)
                        }
                        registerScreenCaptureCallback(mainExecutor, callback)
                        stopListening = { unregisterScreenCaptureCallback(callback) }
                    }
                    result.success(null)
                }
                "save" -> {
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "image/png"
                        putExtra(Intent.EXTRA_TITLE, "Butterfly-GO.png")
                    }
                    export = Pair(call.arguments as ByteArray, result)
                    try {
                        startActivityForResult(intent, 8051)
                    } catch (e: Exception) {
                        export = null
                        result.error("save", null, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != 8051) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val (bytes, result) = export ?: return
        export = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) {
            result.success(false)
            return
        }
        Thread {
            try {
                checkNotNull(contentResolver.openOutputStream(uri, "wt")).use { it.write(bytes) }
                result.success(true)
            } catch (e: Exception) {
                result.error("save", null, null)
            }
        }.start()
    }

    override fun onDestroy() {
        stopListening?.invoke()
        super.onDestroy()
    }
}
