import 'package:flutter/material.dart';
import 'package:flutter_ai_trainer/services/constants.dart';

class WorkoutSummaryScreen extends StatelessWidget {
  final String exerciseType;
  const WorkoutSummaryScreen({super.key, required this.exerciseType});

  Future<String> _getProgressImageUrl() async {
    return '$backendIp/progress_plot/?exercise_type=$exerciseType';
  }

  String _getExerciseTitle() {
    switch (exerciseType) {
      case 'squat':
        return 'Squat Analysis';
      case 'curl':
        return 'Curl Analysis';
      case 'situp':
        return 'Situp Analysis';
      default:
        return 'Workout Summary';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getExerciseTitle()),
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder<String>(
        future: _getProgressImageUrl(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error loading summary.'));
          } else {
            final imageUrl = snapshot.data!;
            return SingleChildScrollView(
              // ✅ حل المشكلة هنا
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getExerciseTitle(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Image.network(imageUrl),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                      ),
                      child: const Text('Back to Home'),
                    ),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
