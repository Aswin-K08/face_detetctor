import 'package:camera/camera.dart';
import 'package:face_detector/helper/detection/camera_helper.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';

class CameraView extends StatefulWidget {
  const CameraView({
    super.key,
    required this.customPaint,
    required this.onImage,
    this.onCameraFeedReady,
    this.onDetectorViewModeChanged,
    this.onCameraLensDirectionChanged,
    this.initialCameraLensDirection = CameraLensDirection.back,
  });

  final CustomPaint? customPaint;
  final Function(InputImage inputImage) onImage;
  final VoidCallback? onCameraFeedReady;
  final VoidCallback? onDetectorViewModeChanged;
  final Function(CameraLensDirection direction)? onCameraLensDirectionChanged;
  final CameraLensDirection initialCameraLensDirection;

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  CameraController? _controller;
  final CameraHelper _cameraHelper = CameraHelper();

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _cameraHelper.dispose(_controller);
    super.dispose();
  }

  void _initialize() async {
    _controller = await _cameraHelper.initializeCamera(
      widget.initialCameraLensDirection,
    );
    if (_controller != null) {
      await _cameraHelper.startLiveFeed(
        _controller!,
        widget.onCameraFeedReady,
        widget.onCameraLensDirectionChanged,
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _liveFeedBody());
  }

  Widget _liveFeedBody() {
    if (_controller?.value.isInitialized != true) return Container();
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Center(child: CameraPreview(_controller!, child: widget.customPaint)),
          _backButton(),
          _captureButton(),
        ],
      ),
    );
  }

  Widget _backButton() => Positioned(
    left: 10,
    top: 40,
    child: FloatingActionButton(
      heroTag: Object(),
      onPressed: () => Navigator.of(context).pop(),
      backgroundColor: const Color.fromARGB(137, 255, 255, 255),
      child: Icon(Icons.arrow_back_ios_outlined, size: 20),
    ),
  );
  Widget _captureButton() => Positioned(
    left: 10,
    top: 100,
    child: FloatingActionButton(
      heroTag: Object(),
      onPressed: () =>
          _cameraHelper.captureAndProcessImage(_controller, widget.onImage),
      backgroundColor: const Color.fromARGB(136, 255, 255, 255),
      child: Icon(Icons.camera_alt_rounded, size: 20),
    ),
  );
}
