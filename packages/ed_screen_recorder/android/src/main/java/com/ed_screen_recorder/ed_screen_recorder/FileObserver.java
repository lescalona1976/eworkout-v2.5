package com.ed_screen_recorder.ed_screen_recorder;

import java.io.File;
import java.util.ArrayList;
import java.util.List;
import java.util.Stack;

import android.os.Handler;
import android.os.Looper;


class FileObserver extends android.os.FileObserver {

    private List<SingleFileObserver> mObservers;
    private final String mPath;
    private final int mMask;
    private final MyListener ml;
    // eWorkout 2.5 (9-Dic-2026): solo el video avisa «terminado». Antes, cualquier archivo que se cerrara en la carpeta (una
    // foto, una nota, la base) lo daba por terminado y dejaba de vigilar: al detener de verdad, nunca avisaba. Nulo: cualquiera.
    private final String expectedName;

    FileObserver(String path, MyListener ml) {
        this(path, ml, null);
    }

    FileObserver(String path, MyListener ml, String expectedName) {
        super(path, ALL_EVENTS);
        mPath = path;
        mMask = ALL_EVENTS;
        this.ml = ml;
        this.expectedName = expectedName;
    }


    @Override
    public void startWatching() {
        if (mObservers != null) return;

        mObservers = new ArrayList<>();
        Stack<String> stack = new Stack<>();
        stack.push(mPath);

        while (!stack.isEmpty()) {
            String parent = stack.pop();
            mObservers.add(new SingleFileObserver(parent, mMask));
            File path = new File(parent);
            File[] files = path.listFiles();
            if (null == files) continue;

            for (File f : files) {
                if (f.isDirectory() && !f.getName().equals(".") && !f.getName().equals("..")) {
                    stack.push(f.getPath());
                }
            }
        }

        for (SingleFileObserver sfo : mObservers) {
            sfo.startWatching();
        }
    }

    @Override
    public void stopWatching() {
        if (mObservers == null) return;

        for (SingleFileObserver sfo : mObservers) {
            sfo.stopWatching();
        }
        mObservers.clear();
        mObservers = null;
    }

    @Override
    public void onEvent(int event, final String path) {
        if (event == android.os.FileObserver.CLOSE_WRITE
                && (expectedName == null || (path != null && path.endsWith("/" + expectedName)))) {
            new Handler(Looper.getMainLooper()).post(new Runnable() {
                public void run() {
                    ml.onCompleteCallback();
                }
            });
        }
    }

    class SingleFileObserver extends android.os.FileObserver {
        final String mPath;


        SingleFileObserver(String path, int mask) {
            super(path, mask);
            mPath = path;
        }

        @Override
        public void onEvent(int event, String path) {
            String newPath = mPath + "/" + path;
            FileObserver.this.onEvent(event, newPath);
        }
    }
}