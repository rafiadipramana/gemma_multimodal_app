import 'dart:async';
import 'package:flutter/services.dart';

class LlmPlatformBridge {
  // TODO 10: Define Channels (Must match MainActivity.kt)
  static const MethodChannel _methodChannel = MethodChannel(
    'starter.workshop.gdgsemarang.gemma_multimodal_flutter/channel',
  );
  static const EventChannel _eventChannel = EventChannel(
    'starter.workshop.gdgsemarang.gemma_multimodal_flutter/event_channel',
  );

  // TODO 11: Initialize Gemma Model
  Future<bool> initGemma(String modelPath) async {
    try {
      final bool? result = await _methodChannel.invokeMethod('initGemma', {
        'path': modelPath,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      throw Exception('Failed to initialize Gemma: ${e.message}');
    }
  }

  // TODO 12: Stream Response (Listen to partial results)
  Stream<String> get responseStream {
    return _eventChannel.receiveBroadcastStream().map((event) {
      return event.toString();
    });
  }

  // TODO 13: Send Prompt (Text & Optional Image)
  Future<void> promptText(
    String text, {
    Uint8List? imageBytes,
  }) async {
    if (text.isEmpty) return;

    try {
      await _methodChannel.invokeMethod('promptText', {
        'text': text,
        'image': imageBytes, // Nullable, handled by Kotlin
      });
    } on PlatformException catch (e) {
      throw Exception('Failed to send prompt: ${e.message}');
    }
  }
}
