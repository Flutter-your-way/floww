package com.flowwfitness.app

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        InstagramStoriesChannel(this).register(flutterEngine.dartExecutor.binaryMessenger)
        TrackedRemindersChannel(applicationContext)
            .register(flutterEngine.dartExecutor.binaryMessenger)
    }
}
