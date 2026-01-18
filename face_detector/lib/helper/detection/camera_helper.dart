import 'dart:io';
import 'package:camera/camera.dart';
import 'package:face_detector/helper/detection/face_detection.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';

class CameraHelper {
  final Map<DeviceOrientation, int> _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  InputImage? inputImageFromCameraImage(
    CameraImage image,
    CameraController controller,
    List<CameraDescription> cameras,
    int cameraIndex,
  ) {
    mPrint("CameraHelper: Starting image conversion");
    final camera = cameras[cameraIndex];
    final sensorOrientation = camera.sensorOrientation;

    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
      mPrint("CameraHelper: iOS rotation set");
    } else if (Platform.isAndroid) {
      var rotationCompensation =
          _orientations[controller.value.deviceOrientation];
      if (rotationCompensation == null) {
        mPrint("CameraHelper: rotationCompensation is null");
        return null;
      }

      if (camera.lensDirection == CameraLensDirection.front) {
        rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
      } else {
        rotationCompensation =
            (sensorOrientation - rotationCompensation + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
      mPrint("CameraHelper: Android rotation set");
    }

    if (rotation == null) {
      mPrint("CameraHelper: rotation is null");
      return null;
    }

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    mPrint("CameraHelper: Image format: $format");

    if (format == null ||
        (Platform.isAndroid &&
            format != InputImageFormat.nv21 &&
            format != InputImageFormat.yuv_420_888) ||
        (Platform.isIOS && format != InputImageFormat.bgra8888)) {
      mPrint("CameraHelper: Format validation failed");
      return null;
    }

    if (format == InputImageFormat.nv21) {
      if (image.planes.length != 1) {
        mPrint(
          "CameraHelper: NV21 should have 1 plane, got: ${image.planes.length}",
        );
        return null;
      }
    } else if (format == InputImageFormat.yuv_420_888) {
      if (image.planes.length != 3) {
        mPrint(
          "CameraHelper: YUV420 should have 3 planes, got: ${image.planes.length}",
        );
        return null;
      }
    }

    mPrint("CameraHelper: All validations passed, creating InputImage");

    return InputImage.fromBytes(
      bytes: image.planes.first.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  CameraController initializeCameraController(CameraDescription camera) {
    return CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );
  }

  Future<CameraController?> initializeCamera(
    CameraLensDirection lensDirection,
  ) async {
    final cameras = await availableCameras();
    for (var camera in cameras) {
      if (camera.lensDirection == lensDirection) {
        return initializeCameraController(camera);
      }
    }
    return null;
  }

  Future<void> startLiveFeed(
    CameraController controller,
    VoidCallback? onCameraFeedReady,
    Function(CameraLensDirection)? onCameraLensDirectionChanged,
  ) async {
    await controller.initialize();

    if (onCameraFeedReady != null) onCameraFeedReady();
    if (onCameraLensDirectionChanged != null) {
      final cameras = await availableCameras();
      final camera = cameras.firstWhere(
        (c) => c.name == controller.description.name,
      );
      onCameraLensDirectionChanged(camera.lensDirection);
    }
  }

  Future<void> dispose(CameraController? controller) async {
    await controller?.stopImageStream();
    await controller?.dispose();
  }

  Future<void> captureAndProcessImage(
    CameraController? controller,
    Function(InputImage) onImage,
  ) async {
    mPrint("Button pressed!");
    if (controller == null || !controller.value.isInitialized) {
      mPrint("Camera not initialized");
      return;
    }

    try {
      final XFile imageFile = await controller.takePicture();
      mPrint("Image captured: ${imageFile.path}");
      final inputImage = InputImage.fromFilePath(imageFile.path);
      mPrint("InputImage created from file");

      onImage(inputImage);
      mPrint("onImage called successfully");
    } catch (e) {
      mPrint("Error capturing image: $e");
    }
  }
}
