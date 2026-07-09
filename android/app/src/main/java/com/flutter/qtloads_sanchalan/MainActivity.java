package com.flutter.qtloads_sanchalan;

import android.content.Intent;

import io.flutter.embedding.android.FlutterActivity;

public class MainActivity extends FlutterActivity {

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);

        setIntent(intent);   // 🔥 REQUIRED for singleTask
    }
}
