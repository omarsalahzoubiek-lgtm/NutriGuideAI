package com.nutriguideai.nutriguide

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import android.speech.tts.TextToSpeech
import java.util.Locale
import java.util.Date
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var tts: TextToSpeech? = null
    private var ttsReady = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // «فتح الإعدادات» after the notification permission was refused (#313).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nutriguide/settings")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openAppSettings" -> {
                        val intent = Intent(
                            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            Uri.fromParts("package", packageName, null),
                        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(null)
                    }
                    "dial" -> {
                        val number = call.arguments as? String ?: "193"
                        val intent = Intent(
                            Intent.ACTION_DIAL,
                            Uri.parse("tel:$number"),
                        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        // Spoken assistant answers use the Android system voice engine.
        // No model request is made to produce speech.
        tts = TextToSpeech(this) { status ->
            ttsReady = status == TextToSpeech.SUCCESS
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nutriguide/tts")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "speak" -> {
                        val phrase = call.argument<String>("text")?.take(3000) ?: ""
                        val localeCode = call.argument<String>("locale") ?: "ar"
                        val engine = tts
                        if (phrase.isBlank() || !ttsReady || engine == null) {
                            result.error("VOICE_UNAVAILABLE", "Speech engine unavailable", null)
                        } else {
                            val supported = engine.setLanguage(Locale.forLanguageTag(localeCode))
                            if (supported == TextToSpeech.LANG_NOT_SUPPORTED ||
                                supported == TextToSpeech.LANG_MISSING_DATA) {
                                result.error("VOICE_UNAVAILABLE", "Language voice unavailable", null)
                            } else {
                                val started = engine.speak(
                                    phrase,
                                    TextToSpeech.QUEUE_FLUSH,
                                    null,
                                    "ng-assistant-undefined",
                                )
                                if (started == TextToSpeech.ERROR) {
                                    result.error("VOICE_UNAVAILABLE", "Could not start speech", null)
                                } else {
                                    result.success(null)
                                }
                            }
                        }
                    }
                    "stop" -> {
                        tts?.stop()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        tts?.stop()
        tts?.shutdown()
        tts = null
        ttsReady = false
        super.onDestroy()
    }
}
