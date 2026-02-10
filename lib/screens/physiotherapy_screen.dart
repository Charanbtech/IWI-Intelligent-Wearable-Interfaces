import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class PhysiotherapyScreen extends StatefulWidget {
  const PhysiotherapyScreen({super.key});

  @override
  State<PhysiotherapyScreen> createState() => _PhysiotherapyScreenState();
}

class _PhysiotherapyScreenState extends State<PhysiotherapyScreen> {
  int _selectedExercise = 0;
  bool _isSessionActive = false;
  int _reps = 0;
  int _seconds = 0;
  Timer? _timer;

  final List<Map<String, dynamic>> _exercises = [
    {"name": "Finger Flexion", "target": 15, "icon": Icons.back_hand},
    {"name": "Wrist Rotation", "target": 20, "icon": Icons.rotate_right},
    {"name": "Grip Strength", "target": 10, "icon": Icons.fitness_center},
  ];

  void _toggleSession() {
    setState(() {
      _isSessionActive = !_isSessionActive;
    });

    if (_isSessionActive) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        setState(() {
          _seconds++;
          // Fake reps
          if (_seconds % 3 == 0) _reps++;
        });
      });
    } else {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int s) {
    int m = s ~/ 60;
    int sec = s % 60;
    return "${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    var exercise = _exercises[_selectedExercise];
    double progress = (_reps / exercise["target"]).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text("Physio Tracker")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Exercise Selector
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _exercises.length,
                itemBuilder: (context, index) {
                  bool isSelected = _selectedExercise == index;
                  return GestureDetector(
                    onTap: () {
                      if (!_isSessionActive) {
                        setState(() {
                             _selectedExercise = index;
                             _reps = 0;
                             _seconds = 0;
                        });
                      }
                    },
                    child: Container(
                      width: 100,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primaryColor : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _exercises[index]["icon"], 
                            color: isSelected ? Colors.white : Colors.grey,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _exercises[index]["name"].split(' ')[0], 
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.grey.shade700, 
                              fontSize: 12,
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // Main Progress Circle
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 20,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation(Colors.green),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "$_reps",
                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "/ ${exercise["target"]} Reps",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(label: "Time", value: _formatTime(_seconds)),
                _StatItem(label: "Accuracy", value: "92%"),
                _StatItem(label: "Calories", value: "${(_reps * 0.5).toStringAsFixed(1)}"),
              ],
            ),

            const SizedBox(height: 40),

            // Action Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _toggleSession,
                icon: Icon(_isSessionActive ? Icons.pause : Icons.play_arrow),
                label: Text(_isSessionActive ? "Pause Session" : "Start Session"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isSessionActive ? Colors.orange : AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
             
            const SizedBox(height: 24),
            const Text(
               "Mock tracking active. Hardware integration pending.",
               style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label, value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textColor)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}
