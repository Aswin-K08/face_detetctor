import 'dart:io';

import 'package:camera/camera.dart';
import 'package:face_detector/helper/detection/face_painter.dart';
import 'package:face_detector/helper/result/image_handler.dart';
import 'package:face_detector/helper/result/storage_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

//helper class for function processImage.
class FaceDetection {
  final InputImage image = InputImage.fromFile(File(''));
  final faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableLandmarks: true,
      enableContours: true,
      enableClassification: true,
    ),
  );
  final String text = '';

  var cameraLens = CameraLensDirection.front;
  //function that return face detection and process it.
  Future<CustomPaint?> processImage(InputImage image) async {
    CustomPaint? customPaint;
    final List<Face> faces = await faceDetector.processImage(image);

    // Filter faces for liveness detection
    final List<Face> validFaces = faces
        .where((face) => isValidLiveFace(face))
        .toList();

    if (validFaces.isEmpty) {
      mPrint('No valid live face detected');
      return null;
    }

    mPrint('${validFaces.length} valid live face(s) detected');

    if (image.filePath != null && validFaces.isNotEmpty) {
      try {
        final File imageFile = File(image.filePath!);
        final Uint8List imageBytes = await imageFile.readAsBytes();

        List<Rect> faceRect = validFaces
            .map((face) => face.boundingBox)
            .toList(); //using List to save valid live faces
        final imageHandler = ImageHandler();

        // Crop faces and get the cropped face images
        final List<Uint8List> croppedFaces = imageHandler.cropFace(
          imageBytes,
          faceRect,
        );
        // Save cropped faces to storage
        if (croppedFaces.isNotEmpty) {
          final storageHandler = StorageHandler();
          final List<String> savedPaths = await storageHandler.saveFaceImages(
            croppedFaces,
          );

          for (String path in savedPaths) {
            mPrint('Saved: $path');
          }
        }
      } catch (e) {
        mPrint('Error processing faces: $e');
      }
    }
    if (image.metadata?.size != null && image.metadata?.rotation != null) {
      final painter = FaceDetectorPainter(
        validFaces,
        image.metadata!.size,
        image.metadata!.rotation,
        cameraLens,
      );
      customPaint = CustomPaint(painter: painter);
    } else {
      customPaint = null;
    }
    return customPaint;
  }

  bool isValidLiveFace(Face face) {
    bool eyesOpen = checkEyesOpen(face);
    if (!eyesOpen) {
      mPrint('Face rejected: Eyes not open');
      return false;
    }

    bool frontalFace = checkFaceAngle(face);
    if (!frontalFace) {
      mPrint('Face rejected:Face  Not straight');
      return false;
    }

    bool minFaceSize =
        face.boundingBox.width > 150 && face.boundingBox.height > 150;
    if (!minFaceSize) {
      mPrint(
        'Face rejected: Too small (${face.boundingBox.width}x${face.boundingBox.height})',
      );
      return false;
    }

    bool realFace = checkFaceReal(face);
    if (!realFace) {
      mPrint('Face rejected: Poor quality');
      return false;
    }

    mPrint('Face validated: Live face detected');
    return true;
  }

  bool checkEyesOpen(Face face) {
    if (face.leftEyeOpenProbability != null) {
      bool leftEyeOpen = face.leftEyeOpenProbability! > 0.5;
      if (!leftEyeOpen) return false;
    }

    if (face.rightEyeOpenProbability != null) {
      bool rightEyeOpen = face.rightEyeOpenProbability! > 0.5;
      if (!rightEyeOpen) return false;
    }
    return true;
  }

  bool checkFaceAngle(Face face) {
    if (face.headEulerAngleY != null) {
      double yaw = face.headEulerAngleY!.abs();
      if (yaw > 30) return false;
    }

    if (face.headEulerAngleZ != null) {
      double roll = face.headEulerAngleZ!.abs();
      if (roll > 30) return false;
    }

    return true;
  }

  bool checkFaceReal(Face face) {
    if (face.landmarks.length < 5) {
      return false;
    }

    if (face.contours.isEmpty) {
      return false;
    }

    return true;
  }
}

void mPrint(String text) {
  if (kDebugMode) {
    print(text);
  }
}
