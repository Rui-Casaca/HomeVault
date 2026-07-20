import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

/// Result of picking an attachment file.
class PickedAttachment {
  const PickedAttachment({
    required this.file,
    required this.originalName,
    this.mimeType,
    this.extension,
  });

  final File file;
  final String originalName;
  final String? mimeType;
  final String? extension;
}

/// Thin wrapper over image_picker / file_picker.
///
/// Images are captured with balanced compression (resized to a max edge and
/// JPEG quality 80) directly by the picker, so no extra image library is
/// required.
class MediaPickerService {
  final ImagePicker _imagePicker = ImagePicker();

  static const double _maxImageEdge = 1600;
  static const int _imageQuality = 80;

  /// Capture a photo from the camera. Returns null if cancelled.
  Future<File?> pickPhotoFromCamera() async {
    final x = await _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxImageEdge,
      maxHeight: _maxImageEdge,
      imageQuality: _imageQuality,
    );
    return x == null ? null : File(x.path);
  }

  /// Pick a photo from the gallery. Returns null if cancelled.
  Future<File?> pickPhotoFromGallery() async {
    final x = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxImageEdge,
      maxHeight: _maxImageEdge,
      imageQuality: _imageQuality,
    );
    return x == null ? null : File(x.path);
  }

  /// Pick any document/file as an attachment. Returns null if cancelled.
  Future<PickedAttachment?> pickAttachment() async {
    final result = await FilePicker.platform.pickFiles(withData: false);
    if (result == null || result.files.isEmpty) return null;
    final picked = result.files.single;
    final path = picked.path;
    if (path == null) return null;
    return PickedAttachment(
      file: File(path),
      originalName: picked.name,
      extension: picked.extension,
    );
  }
}
