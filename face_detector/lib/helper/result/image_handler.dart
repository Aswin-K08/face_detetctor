import 'dart:typed_data';
import 'dart:ui';

import 'package:face_detector/helper/detection/face_detection.dart';

import 'package:image/image.dart' as img;

class ImageHandler {
  List<Uint8List> cropFace(Uint8List originalImageBytes, List<Rect> faceRect) {
    final img.Image? originalImage = img.decodeImage(originalImageBytes);
    final List<img.Image> croppedFace = faceRect
        .map(
          (faceRect) => img.copyCrop(
            originalImage!,
            x: (faceRect.left - 20).clamp(0, originalImage.width).toInt(),
            y: (faceRect.top - 20).clamp(0, originalImage.height).toInt(),
            width: (faceRect.width + 40).clamp(0, originalImage.width).toInt(),
            height: (faceRect.height + 40)
                .clamp(0, originalImage.height)
                .toInt(),
          ),
        )
        .toList();
    List<Uint8List> faceImageBytes = croppedFace
        .map((croppedFace) => Uint8List.fromList(img.encodePng(croppedFace)))
        .toList();
    mPrint('cropped successfully');
    return faceImageBytes;
  }
}
