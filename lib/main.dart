import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';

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
  static const MethodChannel _batteryChannel = MethodChannel('com.example.camera_app/battery');

  Future<int?> _getBatteryLevel() async {
    try {
      final int level = await _batteryChannel.invokeMethod('getBatteryLevel');
      return level;
    } on PlatformException {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    // initialize the first available camera
    if (_cameras.isNotEmpty) {
      setUpCam(0);
    }
  }
  String currentBattery = "None";
  Future<void> setUpCam(int index) async {
    if (index < 0 || index >= _cameras.length) return;
    await _controller?.dispose();
    _currentCameraIndex = index;
    _controller = CameraController(_cameras[index], ResolutionPreset.high);

    await _controller!.initialize();
    if (mounted) setState(() {});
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
                    if (_controller == null ||
                        !_controller!.value.isInitialized) {
                      return const Center(child: CircularProgressIndicator());
                    }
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
                      Expanded(
                        child: Column(
                          children: [
                            Text("Battery :$currentBattery%"),
                            IconButton(
                              onPressed: () async {
                                int? level = await _getBatteryLevel();
                                setState(() {
                                  if(level == null) {
                                    currentBattery = "Null";
                                  } else {
                                    currentBattery = level.toString();
                                  }
                                });
                              },
                              icon: const Icon(Icons.battery_full),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: IconButton(
                          onPressed: () async {
                            if (_controller != null && _controller!.value.isInitialized) {
                              final XFile image = await _controller!.takePicture();
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Picture saved to ${image.path}')),
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.camera,
                            color: Colors.red,
                            size: 50,
                          ),
                        ),
                      ),
                      Expanded(
                        child: IconButton(
                          onPressed: () {
                            if (_cameras.length <= 1) return;
                            final next =
                                (_currentCameraIndex + 1) % _cameras.length;
                            setUpCam(next);
                          },
                          icon: const Icon(
                            Icons.switch_camera_outlined,
                            size: 50,
                          ),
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
