import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/app_provider.dart';

class TrainingModeScreen extends StatefulWidget {
  const TrainingModeScreen({super.key});

  @override
  State<TrainingModeScreen> createState() => _TrainingModeScreenState();
}

class _TrainingModeScreenState extends State<TrainingModeScreen> {
  @override
  Widget build(BuildContext context) {
    final trainedGestures = context.watch<AppProvider>().trainedGestures;

    return Scaffold(
      appBar: AppBar(title: const Text("Self-Learning Mode")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
             // Header
             Container(
               padding: const EdgeInsets.all(24),
               decoration: BoxDecoration(
                 color: AppTheme.primaryColor,
                 borderRadius: BorderRadius.circular(20),
                 boxShadow: [
                   BoxShadow(
                     color: AppTheme.primaryColor.withOpacity(0.3),
                     blurRadius: 20,
                     offset: const Offset(0, 10),
                   ),
                 ],
               ),
               child: Column(
                 children: [
                   const Icon(Icons.school, size: 48, color: Colors.white),
                   const SizedBox(height: 16),
                   const Text(
                     "Teach a New Gesture",
                     style: TextStyle(
                       color: Colors.white,
                       fontSize: 22,
                       fontWeight: FontWeight.bold,
                     ),
                   ),
                   const SizedBox(height: 8),
                   Text(
                     "Train the glove to recognize your custom signs and gestures.",
                     textAlign: TextAlign.center,
                     style: TextStyle(
                       color: Colors.white.withOpacity(0.9),
                       fontSize: 14,
                     ),
                   ),
                   const SizedBox(height: 24),
                   SizedBox(
                     width: double.infinity,
                     height: 50,
                     child: ElevatedButton(
                       onPressed: () {
                         Navigator.push(
                           context,
                           MaterialPageRoute(builder: (_) => const NewGestureTrainingScreen()),
                         ).then((_) {
                           // Mock refresh if added (not really storing for demo persistency yet)
                         });
                       },
                       style: ElevatedButton.styleFrom(
                         backgroundColor: Colors.white,
                         foregroundColor: AppTheme.primaryColor,
                         elevation: 0,
                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                       ),
                       child: const Text("Start Training", style: TextStyle(fontWeight: FontWeight.bold)),
                     ),
                   )
                 ],
               ),
             ),
             
             const SizedBox(height: 32),
             
             const Text(
               "MY TRAINED GESTURES",
               style: TextStyle(
                 color: Colors.grey,
                 fontSize: 12,
                 fontWeight: FontWeight.bold,
                 letterSpacing: 1.2,
               ),
             ),
             const SizedBox(height: 16),
             
             if (trainedGestures.isEmpty)
               const Center(child: Text("No custom gestures yet."))
             else
               ListView.builder(
                 shrinkWrap: true,
                 physics: const NeverScrollableScrollPhysics(),
                 itemCount: trainedGestures.length,
                 itemBuilder: (context, index) {
                   return Container(
                     margin: const EdgeInsets.only(bottom: 12),
                     decoration: BoxDecoration(
                       color: Colors.white,
                       borderRadius: BorderRadius.circular(16),
                       border: Border.all(color: Colors.grey.shade100),
                     ),
                     child: ListTile(
                       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                       leading: Container(
                         padding: const EdgeInsets.all(10),
                         decoration: BoxDecoration(
                           color: Colors.purple.withOpacity(0.1),
                           shape: BoxShape.circle,
                         ),
                         child: const Icon(Icons.gesture, color: Colors.purple, size: 20),
                       ),
                       title: Text(trainedGestures[index], style: const TextStyle(fontWeight: FontWeight.bold)),
                       subtitle: const Text("Status: Active • Date: Today", style: TextStyle(fontSize: 12, color: Colors.grey)),
                       trailing: const Icon(Icons.check_circle, color: Colors.green, size: 16),
                     ),
                   );
                 },
               ),
          ],
        ),
      ),
    );
  }
}

class NewGestureTrainingScreen extends StatefulWidget {
  const NewGestureTrainingScreen({super.key});

  @override
  State<NewGestureTrainingScreen> createState() => _NewGestureTrainingScreenState();
}

class _NewGestureTrainingScreenState extends State<NewGestureTrainingScreen> {
  final TextEditingController _textController = TextEditingController();
  int _currentStep = 0; // 0: Input, 1: Record, 2: Success
  bool _isRecording = false;
  double _progress = 0.0;
  Timer? _timer;

  @override
  void dispose() {
    _textController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startRecording() {
    setState(() {
      _isRecording = true;
      _progress = 0.0;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted) return;
      setState(() {
        _progress += 0.01;
        if (_progress >= 1.0) {
          _progress = 1.0;
          timer.cancel();
          _isRecording = false;
          _currentStep = 2; // Go to success
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Train Gesture")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // STEP PROGRESS
            Row(
              children: [
                _buildStepIcon(1, "Name", _currentStep >= 0),
                Expanded(child: Container(height: 2, color: Colors.grey.shade300)),
                _buildStepIcon(2, "Record", _currentStep >= 1),
                Expanded(child: Container(height: 2, color: Colors.grey.shade300)),
                _buildStepIcon(3, "Finish", _currentStep >= 2),
              ],
            ),
            const SizedBox(height: 40),

            // CONTENT
            Expanded(
              child: _buildStepContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIcon(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? AppTheme.primaryColor : Colors.grey.shade300,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              "$step",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: isActive ? AppTheme.primaryColor : Colors.grey)),
      ],
    );
  }

  Widget _buildStepContent() {
    if (_currentStep == 0) {
      // Step 1: Input Name
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "What does this gesture mean?",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _textController,
            decoration: InputDecoration(
              hintText: "E.g., Good Morning",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                if (_textController.text.isNotEmpty) {
                  setState(() => _currentStep = 1);
                }
              },
              child: const Text("Continue"),
            ),
          )
        ],
      );
    } else if (_currentStep == 1) {
      // Step 2: Record Gesture
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.back_hand_rounded,
              size: 100,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            "Perform the gesture now",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Hold your hand steady in the position you want to record.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 40),
          
          if (_isRecording)
            Column(
              children: [
                LinearProgressIndicator(
                  value: _progress,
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
              height: 50,
              child: ElevatedButton(
                onPressed: _startRecording,
                child: const Text("Start Recording"),
              ),
            ),
        ],
      );
    } else {
      // Step 3: Success
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
           const Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
           const SizedBox(height: 24),
           const Text(
            "Gesture Learned!",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            "'${_textController.text}' has been saved to your custom library.",
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                context.read<AppProvider>().addTrainedGesture(_textController.text);
                Navigator.pop(context);
              },
              child: const Text("Done"),
            ),
          ),
        ],
      );
    }
  }
}
