import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

class MediaService {
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickImage(ImageSource source) async {
    return await _picker.pickImage(source: source);
  }

  Future<Uint8List?> imageToBytes(XFile? image) async {
    if (image == null) return null;
    try {
      return await image.readAsBytes();
    } catch (e) {
      throw Exception('Error reading image bytes: $e');
    }
  }
}
