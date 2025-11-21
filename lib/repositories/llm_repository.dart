import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:gemma_multimodal_app/models/llm_model.dart';

class LlmRepository {
  
  /// Scans the external storage for available LLM model files.
  Future<List<LlmModel>> getModels() async {
    try {
      final Directory? appDir = await getExternalStorageDirectory();
      if (appDir == null) return [];

      final Directory modelDir = Directory('${appDir.path}/models');
      
      // If directory doesn't exist, create it and return empty list
      if (!await modelDir.exists()) {
        await modelDir.create(recursive: true);
        return [];
      }

      final files = modelDir.listSync(recursive: true).whereType<File>();

      return files
          .map((item) {
            final name = item.path.split('/').last;
            return LlmModel(name: name, path: item.path);
          })
          .where((model) {
            // Filter for valid model extensions
            // .task for MediaPipe
            // .litertlm for LiteRT
            return model.name.endsWith('.task') || model.name.endsWith('.litertlm');
          })
          .toList();
    } catch (e) {
      throw Exception('Failed to scan models: $e');
    }
  }
}