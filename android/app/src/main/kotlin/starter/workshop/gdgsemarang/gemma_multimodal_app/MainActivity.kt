package starter.workshop.gdgsemarang.gemma_multimodal_app

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import androidx.lifecycle.lifecycleScope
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

    // private var llmInference: LlmInference? = null
    // private var llmInferenceSession: LlmInferenceSession? = null
    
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
                    // Assign the events sink
                    
                }

                override fun onCancel(arguments: Any?) {
                    // Clear the events sink
                    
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
                    // Get "path" argument and call initializeModel()
                    
                }

                "promptText" -> {
                    // TODO 5: Handle Prompt Text
                    // Get "text" and "image" arguments, then call generateResponse()
                    
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun initializeModel(path: String, result: MethodChannel.Result) {
        lifecycleScope.launch(Dispatchers.IO) {
            try {
                // TODO 6: LlmInference Setup with Vision Modality
                // Configure LlmInferenceOptions and SessionOptions here
                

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
                // Add query text and convert image (if available)
                

                // TODO 8: Generate Async Response
                // Call generateResponseAsync and stream results via eventSink
                

                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) { result.error("GENERATE_ERROR", e.message, null) }
            }
        }
    }

    // TODO 9: Convert ByteArray to MediaPipe Image
    /* private fun convertToMPImage(imageBytes: ByteArray): MPImage {
        // Use BitmapFactory and BitmapImageBuilder
        throw UnsupportedOperationException("TODO 9 Not implemented yet")
    }
    */

    override fun onDestroy() {
        super.onDestroy()
        // llmInferenceSession = null
        // llmInference = null
    }
}