import 'package:flutter/material.dart';
import '../utils/gesture_map.dart';
import '../services/sentence_service.dart';
import '../services/tts_service.dart';
import '../services/gesture_history_service.dart';

class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  final SentenceService _sentenceService = SentenceService();
  final TtsService _ttsService = TtsService();

  String currentSentence = '';

  void simulateGesture(int gestureId) {
    final word = GestureMap.getWord(gestureId);
    GestureHistoryService.add(word);
    setState(() {
      currentSentence = _sentenceService.addWord(word);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // OUTPUT BOX
          Container(
            padding: const EdgeInsets.all(16),
            height: 120,
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                currentSentence.isEmpty
                    ? 'Waiting for gesture...'
                    : currentSentence,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // CONTROL BUTTONS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => _ttsService.speak(currentSentence),
                child: const Text('Speak'),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    currentSentence = _sentenceService.deleteLast();
                  });
                },
                child: const Text('Delete'),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    currentSentence = _sentenceService.clear();
                  });
                },
                child: const Text('Clear'),
              ),
            ],
          ),

          const SizedBox(height: 30),

          const Text(
            'Simulate Gestures',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 10),

          // DUMMY GESTURE BUTTONS
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: GestureMap.gestures.entries.map((entry) {
              return ElevatedButton(
                onPressed: () => simulateGesture(entry.key),
                child: Text(entry.value),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
