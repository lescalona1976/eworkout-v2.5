package com.stelliscorp.eworkout

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity: la biometría (local_auth) necesita una actividad con fragmentos (eAuction).
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Los ajustes de la app, para dar un permiso negado (Más › Permisos). Lo usa `core/platform/app_settings.dart`, como
        // el canal `eauction/settings` de eAuction 2.0.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "eworkout/settings").setMethodCallHandler { call, result ->
            if (call.method == "openAppSettings") {
                try {
                    startActivity(
                        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null))
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    )
                    result.success(true)
                } catch (error: Exception) {
                    result.success(false)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
