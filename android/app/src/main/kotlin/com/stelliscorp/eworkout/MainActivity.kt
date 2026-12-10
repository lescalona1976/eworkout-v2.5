package com.stelliscorp.eworkout

import android.content.Intent
import android.content.pm.ApplicationInfo
import android.net.Uri
import android.provider.Settings
import android.util.Log
import android.view.KeyEvent
import android.view.View
import android.view.ViewGroup
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity: la biometría (local_auth) necesita una actividad con fragmentos (eAuction).
class MainActivity : FlutterFragmentActivity() {
    // Los botones de volumen del cronómetro (fase 3; Luis, 10-Dic, Samsung A34): Android entrega las teclas a la vista que
    // tiene el foco. Si no es la de Flutter, las teclas de volumen iban directo al sistema y el cronómetro no las oía. Aquí se le
    // entregan a Flutter; si Flutter no las atiende (no escucha), las devuelve y el volumen cambia como siempre.
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val volume = event.keyCode == KeyEvent.KEYCODE_VOLUME_UP || event.keyCode == KeyEvent.KEYCODE_VOLUME_DOWN
        if (volume) {
            val flutter = findFlutterView(window.decorView)
            if ((applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0 && event.action == KeyEvent.ACTION_DOWN && event.repeatCount == 0) {
                Log.d("eWorkoutKeys", "volumen ${event.keyCode}: foco=${currentFocus?.javaClass?.name}, flutter con foco=${flutter?.hasFocus()}")
            }
            if (flutter != null && !flutter.hasFocus() && flutter.dispatchKeyEvent(event)) return true
        }
        return super.dispatchKeyEvent(event)
    }

    private fun findFlutterView(view: View): FlutterView? {
        if (view is FlutterView) return view
        if (view is ViewGroup) {
            for (index in 0 until view.childCount) {
                findFlutterView(view.getChildAt(index))?.let { return it }
            }
        }
        return null
    }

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
