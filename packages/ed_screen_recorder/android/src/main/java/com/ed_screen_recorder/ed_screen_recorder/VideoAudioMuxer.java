package com.ed_screen_recorder.ed_screen_recorder;

import android.media.MediaCodec;
import android.media.MediaExtractor;
import android.media.MediaFormat;
import android.media.MediaMuxer;
import android.util.Log;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.ByteBuffer;

// eWorkout 2.5 (9-Dic-2026, `docs/sesiones/360_AUDIO_DEL_VIDEO_20261209.md`): une la imagen (el MP4 de MediaRecorder) y el sonido
// de la app (el M4A de `AppAudioCapture`) en el MP4 final, sin volver a codificar: copia las muestras. El audio se corta donde
// termina el video. Si algo falla, queda el video sin sonido (`copy`): nunca se pierde el video.
final class VideoAudioMuxer {
    private static final String TAG = "VideoAudioMuxer";
    private static final int BUFFER = 4 * 1024 * 1024;

    private VideoAudioMuxer() {
    }

    static boolean mux(String videoPath, String audioPath, String outputPath) {
        MediaExtractor video = new MediaExtractor();
        MediaExtractor audio = new MediaExtractor();
        MediaMuxer muxer = null;
        boolean ok = false;
        try {
            video.setDataSource(videoPath);
            audio.setDataSource(audioPath);
            int videoTrack = findTrack(video, "video/");
            int audioTrack = findTrack(audio, "audio/");
            if (videoTrack < 0 || audioTrack < 0) return false;
            video.selectTrack(videoTrack);
            audio.selectTrack(audioTrack);
            MediaFormat videoFormat = video.getTrackFormat(videoTrack);
            MediaFormat audioFormat = audio.getTrackFormat(audioTrack);

            muxer = new MediaMuxer(outputPath, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);
            if (videoFormat.containsKey(MediaFormat.KEY_ROTATION)) {
                muxer.setOrientationHint(videoFormat.getInteger(MediaFormat.KEY_ROTATION));
            }
            int outVideo = muxer.addTrack(videoFormat);
            int outAudio = muxer.addTrack(audioFormat);
            muxer.start();
            long videoEnd = copySamples(video, muxer, outVideo, Long.MAX_VALUE);
            copySamples(audio, muxer, outAudio, videoEnd);
            muxer.stop();
            ok = true;
        } catch (Exception e) {
            Log.e(TAG, "mux", e);
        } finally {
            video.release();
            audio.release();
            if (muxer != null) {
                try {
                    muxer.release();
                } catch (Exception ignored) {
                }
            }
        }
        return ok;
    }

    // Copia un archivo entero (el video sin sonido, si no se pudo unir). Con escritura y cierre, para que el observador del
    // grabador vea CLOSE_WRITE y avise que terminó.
    static boolean copy(String from, String to) {
        try (InputStream in = new FileInputStream(from); OutputStream out = new FileOutputStream(to)) {
            byte[] buffer = new byte[256 * 1024];
            int read;
            while ((read = in.read(buffer)) > 0) out.write(buffer, 0, read);
            return true;
        } catch (Exception e) {
            Log.e(TAG, "copy", e);
            return false;
        }
    }

    static void delete(String path) {
        if (path == null) return;
        File file = new File(path);
        if (file.exists() && !file.delete()) Log.w(TAG, "No se pudo borrar " + path);
    }

    private static int findTrack(MediaExtractor extractor, String prefix) {
        for (int i = 0; i < extractor.getTrackCount(); i++) {
            String mime = extractor.getTrackFormat(i).getString(MediaFormat.KEY_MIME);
            if (mime != null && mime.startsWith(prefix)) return i;
        }
        return -1;
    }

    private static long copySamples(MediaExtractor extractor, MediaMuxer muxer, int track, long untilUs) {
        ByteBuffer buffer = ByteBuffer.allocate(BUFFER);
        MediaCodec.BufferInfo info = new MediaCodec.BufferInfo();
        long last = 0;
        while (true) {
            buffer.clear();
            int size = extractor.readSampleData(buffer, 0);
            if (size < 0) break;
            long time = extractor.getSampleTime();
            if (time > untilUs) break;
            info.offset = 0;
            info.size = size;
            info.presentationTimeUs = time;
            info.flags = (extractor.getSampleFlags() & MediaExtractor.SAMPLE_FLAG_SYNC) != 0 ? MediaCodec.BUFFER_FLAG_KEY_FRAME : 0;
            muxer.writeSampleData(track, buffer, info);
            last = time;
            extractor.advance();
        }
        return last;
    }
}
