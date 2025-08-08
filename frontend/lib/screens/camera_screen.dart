import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/api_service.dart';
import 'workout_summary_screen.dart';

class CameraScreen extends StatefulWidget {
  final String exerciseType;

  const CameraScreen({super.key, required this.exerciseType});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  String feedback = 'Initializing camera...';
  int repCount = 0;
  String movementState = '';
  Timer? _timer;
  bool isCapturing = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final camera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();

      if (!mounted) return;
      setState(() {});
      _startStreaming();
    } catch (e) {
      if (mounted) {
        setState(() => feedback = 'Camera error: ${e.toString()}');
      }
    }
  }

  void _startStreaming() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (_controller == null ||
          !_controller!.value.isInitialized ||
          isCapturing)
        // ignore: curly_braces_in_flow_control_structures
        return;

      setState(() => isCapturing = true);

      try {
        final image = await _controller!.takePicture();
        final bytes = await image.readAsBytes();

        final result = await ApiService.sendFrameToBackend(
          bytes: bytes,
          exerciseType: widget.exerciseType,
        );

        if (mounted) {
          setState(() {
            feedback = result['feedback'] ?? 'No feedback';
            repCount = result['count'] ?? 0;
            movementState = result['state'] ?? '';
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => feedback = 'Error: ${e.toString()}');
        }
      } finally {
        if (mounted) {
          setState(() => isCapturing = false);
        }
      }
    });
  }

  void _finishWorkout() {
    _timer?.cancel();
    _controller?.dispose();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutSummaryScreen(exerciseType: widget.exerciseType),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exerciseType.toUpperCase()),
        backgroundColor: Colors.deepPurple,
      ),
      body: Stack(
        children: [
          CameraPreview(_controller!),
          Positioned(
            bottom: 60,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                // ignore: deprecated_member_use
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Feedback: $feedback',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Reps: $repCount',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'State: $movementState',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _finishWorkout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Finish Workout',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
