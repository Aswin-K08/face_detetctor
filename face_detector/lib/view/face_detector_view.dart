import 'dart:io';

import 'package:camera/camera.dart';
import 'package:face_detector/helper/detection/face_detection.dart';
import 'package:face_detector/view/detector_view.dart';

import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';

class FaceDetectorView extends StatefulWidget {
  const FaceDetectorView({super.key});

  @override
  State<StatefulWidget> createState() {
    return _FaceDetectorViewState();
  }
}

class _FaceDetectorViewState extends State<FaceDetectorView> {
  bool _isLoading = true;
  bool _isGranted = false;
  bool storageGranted = false;
  FaceDetection faceDetection = FaceDetection();

  @override
  void initState() {
    super.initState();
    _checkAllPermission();
  }

  //check camera permission
  Future<void> _checkAllPermission() async {
    var status = await Permission.camera.status;
    if (Platform.isAndroid) {
      var storageStatus = await Permission.manageExternalStorage.status;
      setState(() {
        _isGranted = status.isGranted;
        _isLoading = false;
        storageGranted = storageStatus.isGranted;
      });
    } else {
      setState(() {
        _isGranted = status.isGranted;
        _isLoading = false;
        storageGranted = true;
      });
    }
  }



  //request All permission
  Future<void> _requestAllPermissions() async {
    await _requestCameraPermission();
    await _requestStoragePermission();
    await _checkAllPermission();
  }

  //request storage permissions
  Future<void> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      var status = await Permission.manageExternalStorage.request();
      setState(() {
        storageGranted = status.isGranted;
      });
    } else {
      setState(() {
        storageGranted = true; // iOS doesn't need storage permission
      });
    }
  }

  //request camera permissions
  Future<void> _requestCameraPermission() async {
    var status = await Permission.camera.request();
    setState(() {
      _isGranted = status.isGranted;
    });
  }

  bool _canProcess = true;
  bool _isBusy = false;
  CustomPaint? _customPaint;
  var _cameraLensDirection = CameraLensDirection.front;

  @override
  void dispose() {
    _canProcess = false;
    faceDetection.faceDetector.close();
    super.dispose();
  }

  Future<void> _processOnImage(InputImage inputImage) async {
    if (!_canProcess || _isBusy) return;

    _isBusy = true;
    try {
      final customPaint = await faceDetection.processImage(inputImage);
      mPrint("faceDetection.processImage completed");

      if (mounted) {
        setState(() {
          _customPaint = customPaint;
        });
      }
    } finally {
      _isBusy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? Center(child: CircularProgressIndicator())
        : _isGranted && storageGranted
        ? DetectorView(
            title: 'Face Detector',
            customPaint: _customPaint,
            onImage: _processOnImage,
            initialCameraLensDirection: _cameraLensDirection,
            onCameraLensDirectionChanged: (value) =>
                setState(() => _cameraLensDirection = value),
          )
        : Center(
            child: TextButton(
              onPressed: _requestAllPermissions,
              child: const Text('Request Camera Permission'),
            ),
          );
  }
}
