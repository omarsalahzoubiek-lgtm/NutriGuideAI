package com.nutriguideai.nutriguide

import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import java.io.ByteArrayOutputStream
import android.net.Uri
import android.provider.Settings
import android.speech.tts.TextToSpeech
import java.util.Locale
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pdfResult: MethodChannel.Result? = null
    private val pdfRequest = 4871

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Read a bounded, user-selected PDF in memory. No storage permission
        // or persistent URI grant; only reviewed text is kept by Flutter.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nutriguide/plan_pdf")
            .setMethodCallHandler { call, result ->
                if (call.method != "pickPages") {
                    result.notImplemented()
                } else if (pdfResult != null) {
                    result.error("BUSY", "A document picker is already open", null)
                } else {
                    pdfResult = result
                    try {
                        startActivityForResult(
                            Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                type = "application/pdf"
                                addCategory(Intent.CATEGORY_OPENABLE)
                            },
                            pdfRequest,
                        )
                    } catch (e: Exception) {
                        pdfResult = null
                        result.error("PDF_UNAVAILABLE", "Cannot open PDF picker", null)
                    }
                }
            }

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
                                    "ng-assistant-voice",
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

    @Deprecated("Used for the Flutter document-picker result")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != pdfRequest) return
        val callback = pdfResult ?: return
        pdfResult = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback.success(null)
            return
        }
        Thread {
            try {
                val pages = ArrayList<ByteArray>()
                val descriptor = contentResolver.openFileDescriptor(uri, "r")
                    ?: throw IllegalArgumentException("Cannot read PDF")
                // PdfRenderer takes ownership of descriptor on success.
                val renderer = try {
                    if (descriptor.statSize > 10 * 1024 * 1024) {
                        throw IllegalArgumentException("PDF too large")
                    }
                    PdfRenderer(descriptor)
                } catch (e: Exception) {
                    descriptor.close()
                    throw e
                }
                renderer.use { pdf ->
                    require(pdf.pageCount in 1..5)
                    for (i in 0 until pdf.pageCount) {
                        pdf.openPage(i).use { page ->
                            val scale = 1600.0 / maxOf(page.width, page.height)
                            val bitmap = Bitmap.createBitmap(
                                maxOf(1, (page.width * scale).toInt()),
                                maxOf(1, (page.height * scale).toInt()),
                                Bitmap.Config.ARGB_8888,
                            )
                            try {
                                bitmap.eraseColor(Color.WHITE)
                                page.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                                val bytes = ByteArrayOutputStream()
                                bitmap.compress(Bitmap.CompressFormat.JPEG, 82, bytes)
                                val image = bytes.toByteArray()
                                require(image.size <= 2 * 1024 * 1024)
                                pages.add(image)
                            } finally {
                                bitmap.recycle()
                            }
                        }
                    }
                }
                runOnUiThread { callback.success(pages) }
            } catch (e: Exception) {
                runOnUiThread {
                    callback.error("PDF_UNREADABLE", "Use an unencrypted PDF of at most 5 pages and 10 MB", null)
                }
            }
        }.start()
    }

    override fun onDestroy() {
        pdfResult?.success(null)
        pdfResult = null
        tts?.stop()
        tts?.shutdown()
        tts = null
        ttsReady = false
        super.onDestroy()
    }
}
