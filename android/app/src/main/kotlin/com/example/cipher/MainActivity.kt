package com.example.cipher // Make sure this matches your package name

// FIX: Import FlutterFragmentActivity instead of FlutterActivity
import io.flutter.embedding.android.FlutterFragmentActivity 
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.GeneratedPluginRegistrant

// FIX: Change this class to extend FlutterFragmentActivity
class MainActivity: FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        GeneratedPluginRegistrant.registerWith(flutterEngine)
    }
}