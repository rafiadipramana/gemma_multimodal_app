package starter.workshop.gdgsemarang.gemma_multimodal_app

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import androidx.lifecycle.lifecycleScope
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.framework.image.MPImage
import com.google.mediapipe.tasks.genai.llminference.GraphOptions
import com.google.mediapipe.tasks.genai.llminference.LlmInference
import com.google.mediapipe.tasks.genai.llminference.LlmInferenceSession
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class MainActivity : FlutterActivity() {
    // TODO 2: Define Channel Names & Variables
    private val CHANNEL_NAME = "starter.workshop.gdgsemarang.gemma_multimodal_flutter/channel"
    private val EVENT_CHANNEL_NAME = "starter.workshop.gdgsemarang.gemma_multimodal_flutter/event_channel"

    private var llmInference: LlmInference? = null
    private var llmInferenceSession: LlmInferenceSession? = null
    private var eventSink: EventChannel.EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Setup communication channels
        setupEventChannel(flutterEngine)
        setupMethodChannel(flutterEngine)
    }

    private fun setupEventChannel(flutterEngine: FlutterEngine) {
        // TODO 3: Setup EventChannel for streaming
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            EVENT_CHANNEL_NAME
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            }
        )
    }

    private fun setupMethodChannel(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "initGemma" -> {
                    // TODO 4: Handle Init Gemma
                    val path = call.argument<String>("path")
                    if (path != null) {
                        initializeModel(path, result)
                    } else {
                        result.error("ERROR", "Model path missing", null)
                    }
                }

                "promptText" -> {
                    // TODO 5: Handle Prompt Text
                    val text = call.argument<String>("text")
                    val imageBytes = call.argument<ByteArray>("image")

                    if (text != null) {
                        generateResponse(text, imageBytes, result)
                    } else {
                        result.error("ERROR", "Text missing", null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun initializeModel(path: String, result: MethodChannel.Result) {
        lifecycleScope.launch(Dispatchers.IO) {
            try {
                // TODO 6: LlmInference Setup with Vision Modality
                val options = LlmInference.LlmInferenceOptions.builder()
                    .setModelPath(path)
                    .setMaxTokens(4096)
                    .setMaxNumImages(10) // Crucial for Multimodal
                    .build()

                llmInference = LlmInference.createFromOptions(this@MainActivity, options)

                val sessionOptions = LlmInferenceSession.LlmInferenceSessionOptions.builder()
                    .setTopK(40)
                    .setTemperature(0.8f)
                    .setGraphOptions(
                        GraphOptions.builder().setEnableVisionModality(true).build()
                    )
                    .build()

                llmInferenceSession =
                    LlmInferenceSession.createFromOptions(llmInference, sessionOptions)

                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) { result.error("INIT_ERROR", e.message, null) }
            }
        }
    }

    private fun generateResponse(
        text: String,
        imageBytes: ByteArray?,
        result: MethodChannel.Result,
    ) {
        lifecycleScope.launch(Dispatchers.IO) {
            try {
                // TODO 7: Process Input (Text & Image)
                llmInferenceSession?.addQueryChunk(text)

                if (imageBytes != null) {
                    val mpImage = convertToMPImage(imageBytes)
                    llmInferenceSession?.addImage(mpImage)
                }

                // TODO 8: Generate Async Response
                llmInferenceSession?.generateResponseAsync { partialResult, done ->
                    runOnUiThread {
                        eventSink?.success(partialResult)
                        if (done) eventSink?.endOfStream()
                    }
                }

                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) { result.error("GENERATE_ERROR", e.message, null) }
            }
        }
    }

    private fun convertToMPImage(imageBytes: ByteArray): MPImage {
        // TODO 9: Convert ByteArray to MediaPipe Image
        val options = BitmapFactory.Options()
        options.inPreferredConfig = Bitmap.Config.ARGB_8888
        val bitmap = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.size, options)
        return BitmapImageBuilder(bitmap).build()
    }

    override fun onDestroy() {
        super.onDestroy()
        llmInferenceSession = null
        llmInference = null
    }
}
