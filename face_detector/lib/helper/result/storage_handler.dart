import 'dart:io';
import 'dart:typed_data';
import 'package:face_detector/helper/detection/face_detection.dart';
import 'package:path_provider/path_provider.dart';

class StorageHandler {
  Future<List<String>> saveFaceImages(List<Uint8List> faceImages) async {
    final Directory publicDir;
    if (Platform.isAndroid) {
      const String publicPath = '/storage/emulated/0/Pictures/FaceDetector/';
      publicDir = Directory(publicPath);
    } else {
      final Directory documentsDir = await getApplicationDocumentsDirectory();
      publicDir = Directory('${documentsDir.path}/FaceDetector');
    }

    if (!await publicDir.exists()) {
      await publicDir.create(recursive: true);
    }

    final List<String> savedFilePaths = [];

    for (int i = 0; i < faceImages.length; i++) {
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String fileName = 'face_${timestamp}_$i.png';
      final String filePath = '${publicDir.path}/$fileName';

      final File file = File(filePath);
      try {
        await file.writeAsBytes(faceImages[i]);
        savedFilePaths.add(filePath);
      } catch (e) {
        mPrint('Error occurred : $e');
      }
    }
    return savedFilePaths;
  }

  Future<List<String>> getAllSavedFaceImages() async {
    final Directory publicDir;

    if (Platform.isAndroid) {
      const String publicPath = '/storage/emulated/0/Pictures/FaceDetector/';
      publicDir = Directory(publicPath);
    } else {
      final Directory documentsDir = await getApplicationDocumentsDirectory();
      publicDir = Directory('${documentsDir.path}/FaceDetector');
    }

    if (!await publicDir.exists()) {
      return [];
    }

    final List<FileSystemEntity> files = publicDir.listSync();

    return files
        .whereType<File>()
        .where((file) => file.path.contains('face_'))
        .map((file) => file.path)
        .toList();
  }
}
