package com.dco.dco_mobile

import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.os.ParcelFileDescriptor
import java.io.ByteArrayOutputStream
import android.net.Uri
import android.os.Build
import android.os.Bundle
import androidx.core.view.WindowCompat
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        val channel = MethodChannel(
            messenger, "autox/receipt_ocr", StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue()
        )
        channel.setMethodCallHandler { call, result ->
            if (call.method == "pdfPage") {
                try {
                    val file = File(call.argument<String>("path")!!)
                    val index = call.argument<Int>("page")!!
                    ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY).use { fd ->
                        PdfRenderer(fd).use { renderer ->
                            renderer.openPage(index).use { page ->
                                val scale = 2200.0 / maxOf(page.width, page.height)
                                val bitmap = Bitmap.createBitmap(
                                    (page.width * scale).toInt().coerceAtLeast(1),
                                    (page.height * scale).toInt().coerceAtLeast(1),
                                    Bitmap.Config.ARGB_8888
                                )
                                try {
                                    bitmap.eraseColor(Color.WHITE)
                                    page.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                                    val out = ByteArrayOutputStream()
                                    bitmap.compress(Bitmap.CompressFormat.JPEG, 92, out)
                                    result.success(listOf(renderer.pageCount, out.toByteArray()))
                                } finally {
                                    bitmap.recycle()
                                }
                            }
                        }
                    }
                } catch (_: Exception) {
                    result.error("invalid_pdf", null, null)
                }
                return@setMethodCallHandler
            }
            if (call.method != "recognize") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            try {
                val uri = Uri.fromFile(File(call.arguments as String))
                val image = InputImage.fromFilePath(applicationContext, uri)
                val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                recognizer.process(image).addOnCompleteListener { task ->
                    recognizer.close()
                    if (!task.isSuccessful) {
                        result.error("ocr_failed", null, null)
                        return@addOnCompleteListener
                    }
                    result.success(task.result.textBlocks.flatMap { block ->
                        block.lines.mapNotNull { line ->
                            val box = line.boundingBox ?: return@mapNotNull null
                            listOf(line.text, box.left, box.top, box.height())
                        }
                    })
                }
            } catch (_: Exception) {
                result.error("ocr_failed", null, null)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Android 15 enforces edge-to-edge. Below API 26 the navigation icons
        // need the system bar background because they cannot switch to dark.
        if (Build.VERSION.SDK_INT in Build.VERSION_CODES.O until Build.VERSION_CODES.VANILLA_ICE_CREAM) {
            WindowCompat.enableEdgeToEdge(window)
        }
    }
}
