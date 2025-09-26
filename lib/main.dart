import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

// start with an empty list so tests or environments without calling `main()`
// don't throw a LateInitializationError. `main()` will populate this when the
// real app runs.
List<CameraDescription> _cameras = <CameraDescription>[];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _cameras = await availableCameras();
  runApp(const CameraApp());
}

class CameraApp extends StatefulWidget {
  const CameraApp({super.key});

  @override
  State<CameraApp> createState() => _CameraAppState();
}

class _CameraAppState extends State<CameraApp> {
  CameraController? _controller;
  int _currentCameraIndex = 0;

  @override
  void initState() {
    super.initState();
    // initialize the first available camera
    if (_cameras.isNotEmpty) {
      setUpCam(0);
    }
  }

  Future<void> setUpCam(int index) async {
    if (index < 0 || index >= _cameras.length) return;

    // dispose previous controller if any
    try {
      await _controller?.dispose();
    } catch (e) {
      // ignore disposal errors
    }

    _currentCameraIndex = index;
    _controller = CameraController(_cameras[index], ResolutionPreset.high);

    try {
      await _controller!.initialize();
      if (mounted) setState(() {});
    } on CameraException catch (e) {
      // handle camera errors - for now log and show a simple message
      // in a real app you might want to show a dialog or retry
      // ignore: avoid_print
      print('Camera error: ${e.code} ${e.description}');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                flex: 5,
                child: Builder(
                  builder: (context) {
                    if (_controller == null || !_controller!.value.isInitialized) {
                      // show a loader while the camera is initializing
                      return const Center(child: CircularProgressIndicator());
                    }

                    // directly return the CameraPreview (do not nest MaterialApp)
                    return CameraPreview(_controller!);
                  },
                ),
              ),
              Expanded(
                flex: 1,
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Expanded(child: SizedBox()),
                      Expanded(
                        child: IconButton(
                          onPressed: () async {
                            // TODO: implement photo capture
                            // Example placeholder: ensure controller initialized
                            if (_controller != null && _controller!.value.isInitialized) {
                              // implement taking picture here
                            }
                          },
                          icon: const Icon(Icons.camera, color: Colors.red, size: 50),
                        ),
                      ),
                      Expanded(
                        child: IconButton(
                          onPressed: () {
                            if (_cameras.length <= 1) return;
                            final next = (_currentCameraIndex + 1) % _cameras.length;
                            setUpCam(next);
                          },
                          icon: const Icon(Icons.switch_camera_outlined, size: 50),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
