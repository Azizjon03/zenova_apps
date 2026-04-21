import 'dart:io';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class FullScreenCameraPage extends StatefulWidget {
  const FullScreenCameraPage({super.key});

  @override
  State<FullScreenCameraPage> createState() => _FullScreenCameraPageState();
}

class _FullScreenCameraPageState extends State<FullScreenCameraPage> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  bool _isCameraInitialized = false;
  File? _capturedImage;
  double _currentZoomLevel = 1.0;
  double _minZoomLevel = 1.0;
  double _maxZoomLevel = 1.0;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();

    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("camera_permission_required".tr())),
      );
      return;
    }

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("no_cameras_found".tr())));
        return;
      }
      await _setupCamera(_selectedCameraIndex);
    } catch (e) {
      debugPrint("Camera init failed: $e");
    }
  }

  Future<void> _setupCamera(int index) async {
    setState(() {
      _isCameraInitialized = false;
    });

    try {
      await _cameraController?.dispose();

      final controller = CameraController(
        _cameras[index],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();
      await controller.setZoomLevel(0);

      _minZoomLevel = await controller.getMinZoomLevel();
      _maxZoomLevel = await controller.getMaxZoomLevel();

      if (!mounted) return;

      setState(() {
        _selectedCameraIndex = index;
        _cameraController = controller;
        _isCameraInitialized = true;
      });
    } catch (e) {
      debugPrint("Error initializing camera: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("${'camera_error'.tr()}: $e")));
      }
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;
    final newIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _setupCamera(newIndex);
  }

  Future<void> _takePicture() async {
    if (!(_cameraController?.value.isInitialized ?? false)) return;

    try {
      final XFile file = await _cameraController!.takePicture();
      setState(() => _capturedImage = File(file.path));
    } catch (e) {
      debugPrint("Take picture error: $e");
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isReady =
        _isCameraInitialized &&
        _cameraController != null &&
        _cameraController!.value.isInitialized;

    return Scaffold(
      backgroundColor: Colors.black,
      body: _capturedImage == null
          ? isReady
                ? Stack(
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          onScaleUpdate: (details) async {
                            if (_cameraController == null ||
                                !_cameraController!.value.isInitialized) {
                              return;
                            }

                            final newZoom = (_currentZoomLevel * details.scale)
                                .clamp(_minZoomLevel, _maxZoomLevel);
                            _currentZoomLevel = newZoom;

                            try {
                              await _cameraController?.setZoomLevel(newZoom);
                            } catch (e) {
                              debugPrint('Zoom error: $e');
                            }
                          },
                          child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width:
                                  _cameraController!.value.previewSize!.height,
                              height:
                                  _cameraController!.value.previewSize!.width,
                              child: Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..rotateY(
                                    _cameras[_selectedCameraIndex]
                                                .lensDirection ==
                                            CameraLensDirection.front
                                        ? math.pi
                                        : 0,
                                  ),
                                child: CameraPreview(_cameraController!),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 40,
                        right: 20,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 40,
                        left: 0,
                        right: 0,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            GestureDetector(
                              onTap: _takePicture,
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 4,
                                  ),
                                  color: Colors.transparent,
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 36,
                                  ),
                                ),
                              ),
                            ),

                            Positioned(
                              right: 40,
                              child: GestureDetector(
                                onTap: _switchCamera,
                                child: const Icon(
                                  Icons.cameraswitch,
                                  color: Colors.white,
                                  size: 36,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                Positioned.fill(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..rotateY(
                            _cameras[_selectedCameraIndex].lensDirection ==
                                    CameraLensDirection.front
                                ? math.pi
                                : 0,
                          ),
                        child: Image.file(_capturedImage!),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 40,
                  left: 40,
                  right: 40,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          setState(() {
                            _capturedImage = null;
                          });
                          await _setupCamera(_selectedCameraIndex);
                        },
                        icon: const Icon(Icons.refresh, color: Colors.black),
                        label: Text(
                          "retake".tr(),
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        onPressed: () {
                          Navigator.pop(context, _capturedImage);
                        },
                        icon: const Icon(Icons.check, color: Colors.white),
                        label: Text(
                          "save".tr(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
