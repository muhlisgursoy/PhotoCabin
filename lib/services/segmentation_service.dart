import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_subject_segmentation/google_mlkit_subject_segmentation.dart';
import 'package:path_provider/path_provider.dart';

class SegmentationService {
  Future<Uint8List?> removeBackground(Uint8List imageBytes) async {
    if (kIsWeb) {
      throw UnsupportedError('Web is not supported');
    }

    if (Platform.isAndroid || Platform.isIOS) {
      return _processWithMLKit(imageBytes);
    } else if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      return _processWithTFLite(imageBytes);
    }

    return null;
  }

  Future<Uint8List?> _processWithMLKit(Uint8List imageBytes) async {
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/temp_image_${DateTime.now().millisecondsSinceEpoch}.png');
    await tempFile.writeAsBytes(imageBytes);

    try {
      final inputImage = InputImage.fromFilePath(tempFile.path);

      final segmenter = SubjectSegmenter(
        options: SubjectSegmenterOptions(
          enableForegroundBitmap: true,
          enableForegroundConfidenceMask: false,
          enableMultipleSubjects: SubjectResultOptions(
            enableConfidenceMask: false,
            enableSubjectBitmap: false,
          ),
        ),
      );

      final result = await segmenter.processImage(inputImage);
      await segmenter.close();

      return result.foregroundBitmap;
    } catch (e) {
      debugPrint('MLKit error: $e');
      return null;
    } finally {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    }
  }

  Future<Uint8List?> _processWithTFLite(Uint8List imageBytes) async {
    // We throw a clear exception here instead of silently doing nothing so the UI can warn the user.
    throw UnsupportedError(
      '⚠️ Local Background Removal via ML Kit is strictly for Android/iOS.\n\n'
      'For Windows, please run using an Android emulator, OR we can implement an API fallback (remove.bg) later!'
    );
  }
}
