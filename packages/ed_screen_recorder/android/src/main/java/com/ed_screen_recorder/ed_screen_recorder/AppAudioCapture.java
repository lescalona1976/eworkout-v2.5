package com.ed_screen_recorder.ed_screen_recorder;

import android.annotation.SuppressLint;
import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.AudioPlaybackCaptureConfiguration;
import android.media.AudioRecord;
import android.media.MediaCodec;
import android.media.MediaCodecInfo;
import android.media.MediaFormat;
import android.media.MediaMuxer;
import android.media.projection.MediaProjection;
import android.util.Log;

import androidx.annotation.RequiresApi;

import java.io.File;
import java.io.IOException;
import java.nio.ByteBuffer;

// eWorkout 2.5 (9-Dic-2026, `docs/sesiones/360_AUDIO_DEL_VIDEO_20261209.md`): el sonido interno de la app mientras se graba la
// pantalla sin micrófono (los sonidos del cronómetro). Android 10 o más nuevo: `AudioPlaybackCaptureConfiguration` sobre la misma
// MediaProjection, en PCM, codificado a AAC estéreo (44,1 kHz, 128 kbps) en un M4A aparte. Al detener, `VideoAudioMuxer` lo une
// al video. El sistema exige RECORD_AUDIO aunque no se use el micrófono; quien llama lo revisa antes.
@RequiresApi(29)
final class AppAudioCapture {
    private static final String TAG = "AppAudioCapture";
    private static final int RATE = 44100;
    private static final int CHANNELS = 2;
    private static final int BITRATE = 128000;
    private static final int CHUNK = 4096;
    private static final long WAIT_US = 10000;

    private final AudioRecord record;
    private final MediaCodec codec;
    private final MediaMuxer muxer;
    private Thread thread;
    private volatile boolean running;
    private int track = -1;
    private boolean muxerStarted;
    private long frames;
    private boolean wroteSamples;

    @SuppressLint("MissingPermission")
    AppAudioCapture(MediaProjection projection, File output) throws IOException {
        AudioPlaybackCaptureConfiguration config = new AudioPlaybackCaptureConfiguration.Builder(projection)
                .addMatchingUsage(AudioAttributes.USAGE_MEDIA)
                .addMatchingUsage(AudioAttributes.USAGE_GAME)
                .addMatchingUsage(AudioAttributes.USAGE_UNKNOWN)
                .build();
        AudioFormat format = new AudioFormat.Builder()
                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                .setSampleRate(RATE)
                .setChannelMask(AudioFormat.CHANNEL_IN_STEREO)
                .build();
        int min = AudioRecord.getMinBufferSize(RATE, AudioFormat.CHANNEL_IN_STEREO, AudioFormat.ENCODING_PCM_16BIT);
        record = new AudioRecord.Builder()
                .setAudioFormat(format)
                .setBufferSizeInBytes(Math.max(min * 2, CHUNK * 4))
                .setAudioPlaybackCaptureConfig(config)
                .build();
        if (record.getState() != AudioRecord.STATE_INITIALIZED) {
            record.release();
            throw new IOException("AudioRecord not initialized");
        }

        MediaFormat aac = MediaFormat.createAudioFormat(MediaFormat.MIMETYPE_AUDIO_AAC, RATE, CHANNELS);
        aac.setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC);
        aac.setInteger(MediaFormat.KEY_BIT_RATE, BITRATE);
        aac.setInteger(MediaFormat.KEY_MAX_INPUT_SIZE, CHUNK * 4);
        codec = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_AUDIO_AAC);
        codec.configure(aac, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE);

        File parent = output.getParentFile();
        if (parent != null && !parent.exists()) parent.mkdirs();
        muxer = new MediaMuxer(output.getPath(), MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);
    }

    void start() {
        codec.start();
        record.startRecording();
        running = true;
        thread = new Thread(this::loop, "ed_screen_recorder.app_audio");
        thread.start();
    }

    // Detiene y cierra el archivo. Espera al hilo (lo que quedaba por codificar), como mucho 3 segundos.
    void stop() {
        running = false;
        if (thread == null) return;
        try {
            thread.join(3000);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }

    // Si quedó audio que unir: con su pista y al menos una muestra.
    boolean hasAudio() {
        return muxerStarted && wroteSamples;
    }

    private void loop() {
        MediaCodec.BufferInfo info = new MediaCodec.BufferInfo();
        byte[] pcm = new byte[CHUNK];
        try {
            while (running) {
                int read = record.read(pcm, 0, pcm.length);
                if (read > 0) feed(pcm, read, false);
                drain(info, false);
            }
            feed(null, 0, true);
            drain(info, true);
        } catch (Exception e) {
            Log.e(TAG, "loop", e);
        } finally {
            release();
        }
    }

    // Entrega PCM al codificador; el tiempo sale de las muestras contadas, para que no se corra.
    private void feed(byte[] pcm, int size, boolean endOfStream) {
        int tries = 0;
        while (tries++ < 50) {
            int index = codec.dequeueInputBuffer(WAIT_US);
            if (index < 0) {
                if (!running && !endOfStream) return;
                continue;
            }
            ByteBuffer buffer = codec.getInputBuffer(index);
            int length = 0;
            if (buffer != null && pcm != null) {
                buffer.clear();
                length = Math.min(size, buffer.remaining());
                buffer.put(pcm, 0, length);
            }
            long pts = frames * 1_000_000L / RATE;
            frames += length / (2L * CHANNELS);
            codec.queueInputBuffer(index, 0, length, pts, endOfStream ? MediaCodec.BUFFER_FLAG_END_OF_STREAM : 0);
            return;
        }
    }

    private void drain(MediaCodec.BufferInfo info, boolean endOfStream) {
        int idle = 0;
        while (true) {
            int index = codec.dequeueOutputBuffer(info, endOfStream ? WAIT_US : 0);
            if (index == MediaCodec.INFO_TRY_AGAIN_LATER) {
                if (!endOfStream || ++idle > 100) return;
            } else if (index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                if (!muxerStarted) {
                    track = muxer.addTrack(codec.getOutputFormat());
                    muxer.start();
                    muxerStarted = true;
                }
            } else if (index >= 0) {
                ByteBuffer data = codec.getOutputBuffer(index);
                if ((info.flags & MediaCodec.BUFFER_FLAG_CODEC_CONFIG) != 0) info.size = 0;
                if (data != null && info.size > 0 && muxerStarted) {
                    data.position(info.offset);
                    data.limit(info.offset + info.size);
                    muxer.writeSampleData(track, data, info);
                    wroteSamples = true;
                }
                codec.releaseOutputBuffer(index, false);
                if ((info.flags & MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) return;
            }
        }
    }

    private void release() {
        try {
            record.stop();
        } catch (Exception ignored) {
        }
        record.release();
        try {
            codec.stop();
        } catch (Exception ignored) {
        }
        codec.release();
        try {
            if (muxerStarted) muxer.stop();
        } catch (Exception e) {
            Log.e(TAG, "muxer.stop", e);
            wroteSamples = false;
        }
        try {
            muxer.release();
        } catch (Exception ignored) {
        }
    }
}
