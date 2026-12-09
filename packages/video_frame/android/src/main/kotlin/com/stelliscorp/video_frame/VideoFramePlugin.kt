// Un cuadro de un video en Android, para el PDF del dossier de eAuction 2.0 (16-Nov-2026).
//
// MediaMetadataRetriever lee solo lo necesario del archivo y devuelve el cuadro sin reproducir el video. Corre en un hilo
// aparte (un video de 27 MB por la red) y responde en el principal, como pide Flutter. Toma el cuadro clave más cercano
// (OPTION_CLOSEST_SYNC), mucho más rápido que decodificar el exacto. Si el video dura menos que el segundo pedido, la mitad.
package com.stelliscorp.video_frame

import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

class VideoFramePlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null
    private var executor: ExecutorService? = null
    private val main = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "eauction/video_frame").also { it.setMethodCallHandler(this) }
        executor = Executors.newSingleThreadExecutor()
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        executor?.shutdown()
        executor = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "frameAt") {
            result.notImplemented()
            return
        }
        val source = call.argument<String>("source")
        if (source == null) {
            result.success(null)
            return
        }
        val isFile = call.argument<Boolean>("isFile") ?: false
        val atMs = call.argument<Number>("atMs")?.toLong() ?: 3000L
        val maxWidth = call.argument<Number>("maxWidth")?.toInt() ?: 720
        val worker = executor
        if (worker == null) {
            result.success(null)
            return
        }
        worker.execute {
            val bytes =
                try {
                    frame(source, isFile, atMs, maxWidth)
                } catch (error: Exception) {
                    null
                }
            main.post { result.success(bytes) }
        }
    }

    // El cuadro en JPEG, o null si no se pudo.
    private fun frame(source: String, isFile: Boolean, atMs: Long, maxWidth: Int): ByteArray? {
        val retriever = MediaMetadataRetriever()
        try {
            if (isFile) retriever.setDataSource(source) else retriever.setDataSource(source, HashMap<String, String>())
            val duration = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: 0L
            val ms = if (duration in 1..atMs) duration / 2 else atMs
            val bitmap = retriever.getFrameAtTime(ms * 1000, MediaMetadataRetriever.OPTION_CLOSEST_SYNC) ?: return null
            val scaled =
                if (bitmap.width > maxWidth) {
                    Bitmap.createScaledBitmap(bitmap, maxWidth, bitmap.height * maxWidth / bitmap.width, true)
                } else {
                    bitmap
                }
            val out = ByteArrayOutputStream()
            scaled.compress(Bitmap.CompressFormat.JPEG, 80, out)
            if (scaled !== bitmap) scaled.recycle()
            bitmap.recycle()
            return out.toByteArray()
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
            }
        }
    }
}
