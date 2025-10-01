import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class Accountcamera extends StatefulWidget {
  final CameraDescription camera;
  final String? storeId;
  List<XFile>? newcapturedImages;

  Accountcamera({required this.camera, this.storeId, this.newcapturedImages});

  @override
  _AccountcameraState createState() => _AccountcameraState();
}

class _AccountcameraState extends State<Accountcamera> {
  CameraController? _cameraController;
  Future<void>? _initializeControllerFuture;
  List<XFile> _capturedImages = [];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _capturedImages.addAll(widget.newcapturedImages ?? []);
  }

  Future<void> _initializeCamera() async {
    _cameraController = CameraController(widget.camera, ResolutionPreset.high);
    _initializeControllerFuture = _cameraController!.initialize();
    await _initializeControllerFuture;
    setState(() {});
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _captureImage() async {
    try {
      await _initializeControllerFuture;
      final image = await _cameraController!.takePicture();
      setState(() {
        _capturedImages.add(image);
      });
      Navigator.pop(context, image); // 👈 Return image to previous screen
    } catch (e) {
      print("Error capturing image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Camera")),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<void>(
              future: _initializeControllerFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return CameraPreview(_cameraController!);
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
          ),
          ElevatedButton(
            onPressed: _captureImage,
            child: const Text("Click Image"),
          ),
        ],
      ),
    );
  }
}
