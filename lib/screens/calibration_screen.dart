import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class CalibrationScreen extends StatefulWidget {
  const CalibrationScreen({super.key});

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  int _currentStep = 0;
  bool _isCalibrating = false;
  double _progress = 0.0;
  Timer? _timer;

  final List<Map<String, String>> _steps = [
    {
      "title": "Relax Hand",
      "instruction": "Keep your hand completely open and relaxed.",
      "icon": "stop_circle_outlined", // Icons.pan_tool_outlined approx
    },
    {
      "title": "Closed Fist",
      "instruction": "Make a tight fist with your thumb over fingers.",
      "icon": "circle", // Icons.back_hand approx
    },
    {
      "title": "Maximum Extension",
      "instruction": "Stretch all your fingers as wide as possible.",
      "icon": "zoom_out_map", // Icons.open_with approx
    },
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCalibrationStep() {
    setState(() {
      _isCalibrating = true;
      _progress = 0.0;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      setState(() {
        _progress += 0.02;
        if (_progress >= 1.0) {
          _progress = 1.0;
          timer.cancel();
          _isCalibrating = false;
          _stepCompleted();
        }
      });
    });
  }

  void _stepCompleted() {
    if (_currentStep < _steps.length - 1) {
      setState(() {
        _currentStep++;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Step captured! Next...")),
      );
    } else {
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.check_circle, size: 60, color: Colors.green),
            SizedBox(height: 16),
            Text("Calibration Complete"),
          ],
        ),
        content: const Text(
          "Your Smart Glove is now calibrated to your hand range.",
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close screen
            },
            child: const Text("Done"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_currentStep];

    return Scaffold(
      appBar: AppBar(title: const Text("Device Calibration")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Step Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_steps.length, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: index <= _currentStep
                        ? AppTheme.primaryColor
                        : Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
            const SizedBox(height: 48),

            // Icon
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _currentStep == 1 ? Icons.back_hand : Icons.pan_tool_rounded, 
                size: 80,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 32),

            // Title
            Text(
              step["title"]!,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              step["instruction"]!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 48),

            // Action Button or Progress
            if (_isCalibrating)
              Column(
                children: [
                  LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  const SizedBox(height: 16),
                  const Text("Capturing sensor data...", style: TextStyle(color: Colors.grey)),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _startCalibrationStep,
                  child: Text(_currentStep == _steps.length - 1 ? "Finish" : "Start Next Step"),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
