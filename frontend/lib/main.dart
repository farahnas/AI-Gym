import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'screens/camera_screen.dart';
import 'services/constants.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Gym Trainer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ExerciseSelectionScreen(),
    );
  }
}

class ExerciseSelectionScreen extends StatefulWidget {
  const ExerciseSelectionScreen({super.key});

  @override
  State<ExerciseSelectionScreen> createState() =>
      _ExerciseSelectionScreenState();
}

class _ExerciseSelectionScreenState extends State<ExerciseSelectionScreen> {
  String? selectedExercise;
  final List<Map<String, dynamic>> exercises = [
    {
      'name': 'Squat',
      'icon': Icons.fitness_center,
      'description': 'Build lower body strength',
      'color': Colors.deepPurple,
    },
    {
      'name': 'Curl',
      'icon': Icons.sports_handball,
      'description': 'Target your biceps',
      'color': Colors.blue,
    },
    {
      'name': 'Situp',
      'icon': Icons.self_improvement,
      'description': 'Strengthen your core',
      'color': Colors.green,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              const Text(
                'AI GYM TRAINER',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your personal fitness coach',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 40),
              const Text(
                'Select Your Exercise',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...exercises.map((exercise) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ExerciseCard(
                            exercise: exercise,
                            isSelected:
                                selectedExercise ==
                                exercise['name'].toLowerCase(),
                            onTap: () {
                              setState(() {
                                selectedExercise =
                                    exercise['name'].toLowerCase();
                              });
                            },
                          ),
                        );
                      }),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed:
                            selectedExercise == null
                                ? null
                                : () async {
                                  try {
                                    final uri = Uri.parse('$backendIp/reset/');
                                    await http
                                        .get(uri)
                                        .timeout(const Duration(seconds: 3));
                                    // ignore: empty_catches
                                  } catch (e) {}
                                  Navigator.push(
                                    // ignore: use_build_context_synchronously
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => CameraScreen(
                                            exerciseType: selectedExercise!,
                                          ),
                                    ),
                                  );
                                },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurpleAccent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 5,
                        ),
                        child: const Text(
                          'START WORKOUT',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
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

class ExerciseCard extends StatelessWidget {
  final Map<String, dynamic> exercise;
  final bool isSelected;
  final VoidCallback onTap;

  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? exercise['color'].withOpacity(0.2)
                  // ignore: deprecated_member_use
                  : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border:
              isSelected
                  ? Border.all(color: exercise['color'], width: 2)
                  : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: exercise['color'].withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(exercise['icon'], color: exercise['color'], size: 28),
            ),
            const SizedBox(width: 16),
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise['name'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    exercise['description'],
                    style: TextStyle(
                      fontSize: 14,
                      // ignore: deprecated_member_use
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.greenAccent),
          ],
        ),
      ),
    );
  }
}
