package com.example.butterfly_go

import android.app.Activity
import android.Manifest
import android.content.ContentValues
import android.content.pm.PackageManager
import android.os.Environment
import android.provider.MediaStore
import java.util.UUID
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
                    val bytes = call.arguments as ByteArray
                    if (export != null) {
                        result.error("busy", null, null)
                    } else if (Build.VERSION.SDK_INT in 23..28 &&
                        checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) {
                        export = Pair(bytes, result)
                        requestPermissions(arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE), 8051)
                    } else {
                        savePhoto(bytes, result)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, grants: IntArray) {
        if (code != 8051) {
            super.onRequestPermissionsResult(code, permissions, grants)
            return
        }
        val (bytes, result) = export ?: return
        export = null
        if (grants.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            savePhoto(bytes, result)
        } else {
            result.error("permission", null, null)
        }
    }

    private fun savePhoto(bytes: ByteArray, result: MethodChannel.Result) {
        val resolver = applicationContext.contentResolver
        Thread {
            val images = MediaStore.Images.Media.EXTERNAL_CONTENT_URI
            val values = ContentValues().apply {
                put(MediaStore.Images.Media.DISPLAY_NAME, "Butterfly-GO-${UUID.randomUUID()}.png")
                put(MediaStore.Images.Media.MIME_TYPE, "image/png")
                if (Build.VERSION.SDK_INT >= 29) {
                    put(MediaStore.Images.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/Butterfly GO")
                    put(MediaStore.Images.Media.IS_PENDING, 1)
                }
            }
            try {
                val uri = checkNotNull(resolver.insert(images, values))
                try {
                    checkNotNull(resolver.openOutputStream(uri)).use { it.write(bytes) }
                    if (Build.VERSION.SDK_INT >= 29) {
                        values.clear()
                        values.put(MediaStore.Images.Media.IS_PENDING, 0)
                        check(resolver.update(uri, values, null, null) == 1)
                    }
                } catch (e: Exception) {
                    resolver.delete(uri, null, null)
                    throw e
                }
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
