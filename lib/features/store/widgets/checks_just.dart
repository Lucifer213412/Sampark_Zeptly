import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Camera Fullscreen Example',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: PermissionsHandler(),
    );
  }
}

class PermissionsHandler extends StatefulWidget {
  @override
  _PermissionsHandlerState createState() => _PermissionsHandlerState();
}

class _PermissionsHandlerState extends State<PermissionsHandler> {
  bool isCameraPermissionGranted = false;
  bool isStoragePermissionGranted = false;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  // Request permissions for Camera and Storage
  Future<void> _requestPermissions() async {
    PermissionStatus cameraStatus = await Permission.camera.request();
    PermissionStatus storageStatus = await Permission.storage.request();

    setState(() {
      isCameraPermissionGranted = cameraStatus.isGranted;
      isStoragePermissionGranted = storageStatus.isGranted;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!isCameraPermissionGranted || !isStoragePermissionGranted) {
      return Scaffold(
        appBar: AppBar(title: Text("Camera and Storage Permissions")),
        body: Center(
          child: ElevatedButton(
            onPressed: _requestPermissions, // Request permissions again
            child: Text("Request Permissions"),
          ),
        ),
      );
    } else {
      return CameraScreen(); // Permissions granted, show the camera screen
    }
  }
}

class CameraScreen extends StatefulWidget {
  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _cameraController;
  Future<void>? _initializeControllerFuture;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  // Initialize the camera
  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final firstCamera = cameras.first;

    _cameraController = CameraController(firstCamera, ResolutionPreset.high);
    _initializeControllerFuture = _cameraController?.initialize();

    setState(() {});
  }

  // Capture an image
  Future<void> _captureImage() async {
    try {
      // Ensure the camera is initialized
      if (_cameraController == null ||
          !_cameraController!.value.isInitialized) {
        print("Camera is not initialized");
        return;
      }

      // Ensure initialization is complete
      await _initializeControllerFuture;

      // Capture the image
      final image = await _cameraController?.takePicture();

      if (image == null) {
        print('No image captured');
        return;
      }

      // Get the temporary directory to save the image
      final directory = await getApplicationDocumentsDirectory();
      final imagePath =
          '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Save the captured image to the file system
      final file = File(imagePath);
      await file.writeAsBytes(await image.readAsBytes());

      setState(() {
        _imagePath =
            imagePath; // Update the image path to display the captured image
      });

      print('Image saved to: $imagePath');
    } catch (e) {
      print('Error capturing image: $e');
    }
  }

  @override
  void dispose() {
    super.dispose();
    _cameraController?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Camera Screen")),
      body: Column(
        children: [
          // Camera Preview taking 80% of the screen
          Expanded(
            flex: 8, // This takes 80% of the screen height
            child: FutureBuilder<void>(
              future: _initializeControllerFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return AspectRatio(
                    aspectRatio: _cameraController?.value.aspectRatio ?? 1.0,
                    child: CameraPreview(_cameraController!),
                  );
                } else {
                  return Center(child: CircularProgressIndicator());
                }
              },
            ),
          ),

          // Captured Image preview taking 20% of the screen
          Expanded(
            flex: 2, // This takes 20% of the screen height
            child: Center(
              child: _imagePath != null
                  ? Container(
                      height: 100, // Adjust the size of the image display
                      width: 100, // Adjust the size of the image display
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Image.file(
                        File(_imagePath!),
                        fit: BoxFit.cover,
                      ),
                    )
                  : Text("No image captured"),
            ),
          ),

          // Capture Button at the bottom
          Positioned(
            bottom: 30,
            left: MediaQuery.of(context).size.width / 2 -
                35, // Center the button horizontally
            child: FloatingActionButton(
              onPressed: _captureImage,
              child: Icon(Icons.camera),
              tooltip: 'Capture Image',
            ),
          ),
        ],
      ),
    );
  }
}
