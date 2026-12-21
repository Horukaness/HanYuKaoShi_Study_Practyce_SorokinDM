package com.example.flutter_application_1

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hanyu/bkrs")
            .setMethodCallHandler { call, result ->
                if (call.method != "open") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val address = call.arguments as? String
                val uri = address?.let(Uri::parse)
                if (uri?.scheme != "https" || uri.host != "bkrs.info" ||
                    uri.path != "/slovo.php" || uri.getQueryParameter("ch").isNullOrBlank()
                ) {
                    result.error("INVALID_URL", "Некорректная ссылка БКРС", null)
                    return@setMethodCallHandler
                }
                try {
                    startActivity(Intent(Intent.ACTION_VIEW, uri))
                    result.success(null)
                } catch (_: ActivityNotFoundException) {
                    result.error("NO_BROWSER", "Браузер не найден", null)
                } catch (_: SecurityException) {
                    result.error("OPEN_FAILED", "Не удалось открыть браузер", null)
                }
            }
    }
}
