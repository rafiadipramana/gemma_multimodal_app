import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gemma_multimodal_app/models/llm_model.dart';
import 'package:gemma_multimodal_app/models/chat_message.dart';
import 'package:gemma_multimodal_app/repositories/llm_repository.dart';
import 'package:gemma_multimodal_app/services/media_service.dart';
import 'package:gemma_multimodal_app/bridges/llm_platform_bridge.dart';
import 'package:image_picker/image_picker.dart';

class ChatProvider extends ChangeNotifier {
  // * Dependencies
  final LlmRepository _llmRepository = LlmRepository();
  final MediaService _mediaService = MediaService();
  final LlmPlatformBridge _llmBridge = LlmPlatformBridge();

  // * Chat State
  final List<ChatMessage> _chatMessages = [];
  List<ChatMessage> get chatMessages => _chatMessages;

  XFile? _selectedImage;
  XFile? get selectedImage => _selectedImage;

  bool _isGenerating = false;
  bool get isGenerating => _isGenerating;

  // * Helper: Add message manually
  void addMessage(ChatMessage message) {
    _chatMessages.add(message);
    notifyListeners();
  }

  // * Image Handling
  Future<void> pickImage(ImageSource source) async {
    final XFile? image = await _mediaService.pickImage(source);
    if (image != null) {
      _selectedImage = image;
      notifyListeners();
    }
  }

  // * Clear Image
  void clearImage() {
    _selectedImage = null;
    notifyListeners();
  }

  // * LLM Model State
  final List<LlmModel> _availableModels = [];
  List<LlmModel> get availableModels => _availableModels;

  LlmModel? _selectedModel;
  LlmModel? get selectedModel => _selectedModel;

  // * Scan models from storage
  void getModels() async {
    _availableModels.clear();
    final foundModels = await _llmRepository.getModels();
    _availableModels.addAll(foundModels);
    notifyListeners();
  }

  // * Select and Initialize Model
  Future<void> selectModel(LlmModel model) async {
    _selectedModel = LlmModel(
      name: model.name,
      path: model.path,
      status: LlmStatus.loading,
    );
    notifyListeners();

    try {
      await _llmBridge.initGemma(model.path);

      _selectedModel = LlmModel(
        name: model.name,
        path: model.path,
        status: LlmStatus.loaded,
      );
    } catch (e) {
      debugPrint("Error loading model: $e");
      _selectedModel = LlmModel(
        name: model.name,
        path: model.path,
        status: LlmStatus.unloaded,
      );
    }
    notifyListeners();
  }

  // * Sends the prompt and handles the streamed response.
  Future<void> sendPrompt(String text) async {
    // TODO 17 (Robustness): Add validation on provider side
    if (_selectedModel?.status != LlmStatus.loaded) {
      addMessage(ChatMessage(text: "Please load a model first.", isUser: false));
      return;
    }
    if (text.trim().isEmpty) return;

    // 1. Convert selected image to bytes (if any)
    final imageBytes = await _mediaService.imageToBytes(_selectedImage);

    // 2. Add user's ChatMessage to _chatMessages
    _chatMessages.add(
      ChatMessage(
        text: text,
        isUser: true,
        imagePath: _selectedImage?.path,
      ),
    );

    // 3. Clear the selected image and Notify Listeners
    clearImage();
    notifyListeners();

    // TODO 15: Prepare Placeholder for AI Response
    // 1. Set _isGenerating to true
    _isGenerating = true;

    // 2. Add an empty ChatMessage for the AI (to be filled later)
    _chatMessages.add(ChatMessage(text: "", isUser: false));
    notifyListeners();

    // TODO 16: Call LLM Bridge & Stream Response
    try {
      // 1. Call _llmBridge.promptText
      await _llmBridge.promptText(text, imageBytes: imageBytes);

      // 2. Listen to the stream and update the last message
      StreamSubscription? subscription;
      subscription = _llmBridge.responseStream.listen(
        (chunk) {
          final lastIndex = _chatMessages.length - 1;
          final currentText = _chatMessages[lastIndex].text;

          // Append new chunk to the existing text
          _chatMessages[lastIndex] = ChatMessage(
            text: currentText + chunk,
            isUser: false,
          );
          notifyListeners();
        },
        onDone: () {
          _isGenerating = false;
          subscription?.cancel();
          notifyListeners();
        },
        onError: (error) {
          _isGenerating = false;
          _chatMessages.add(
            ChatMessage(
              text: "Error: $error",
              isUser: false,
            ),
          );
          subscription?.cancel();
          notifyListeners();
        },
      );
    } catch (e) {
      _isGenerating = false;
      _chatMessages.removeLast(); // Remove the empty placeholder if fail
      addMessage(ChatMessage(text: "Failed to send: $e", isUser: false));
    }
  }
}
