import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../services/ble_service.dart';
import '../services/gesture_processor.dart';
import '../services/sentence_service.dart';
import '../services/tts_service.dart';
import '../services/gesture_history_service.dart';

enum GestureState { idle, listening, recognized, lowConfidence }
enum DemoSpeed { slow, normal, fast }

class AppProvider extends ChangeNotifier {
  final BleService _bleService = BleService();
  final SentenceService _sentenceService = SentenceService();
  final TtsService _ttsService = TtsService();

  // state
  BluetoothConnectionState _connectionState = BluetoothConnectionState.disconnected;
  String _currentSentence = "";
  String _lastDetectedGesture = "--";
  double _confidence = 0.0;
  bool _isSosActive = false;
  
  // New States
  GestureState _gestureState = GestureState.idle;
  bool _isSentenceMode = false;
  DemoSpeed _demoSpeed = DemoSpeed.normal;
  
  // Accessibility
  bool _highContrast = false;
  double _fontSizeOption = 1.0; // 0.8, 1.0, 1.2

  // Getters
  BluetoothConnectionState get connectionState => _connectionState;
  String get currentSentence => _currentSentence;
  String get lastDetectedGesture => _lastDetectedGesture;
  double get confidence => _confidence;
  bool get isSosActive => _isSosActive;
  bool get isMocking => _bleService.isMocking;
  GestureState get gestureState => _gestureState;
  bool get isSentenceMode => _isSentenceMode;
  DemoSpeed get demoSpeed => _demoSpeed;
  bool get highContrast => _highContrast;
  double get fontSizeOption => _fontSizeOption;
  List<String> get trainedGestures => _trainedGestures;

  // Data
  final List<String> _trainedGestures = ["Good Morning", "Help Me"];


  AppProvider() {
    _init();
  }

  void _init() {
    // Listen to Connection State
    _bleService.connectionStateStream.listen((state) {
      _connectionState = state;
      if (state == BluetoothConnectionState.disconnected) {
        _gestureState = GestureState.idle;
      }
      notifyListeners();
    });

    // Listen to Data Stream
    _bleService.dataStream.listen((packet) {
      _processPacket(packet);
    });
    
    // Init other services
    TtsService().init();
    GestureHistoryService.init();
  }

  void _processPacket(String packet) {
    // Pretend we are "listening" whenever we get a packet
    if (_gestureState != GestureState.recognized) {
      _gestureState = GestureState.listening;
      // Don't notify yet to avoid flickering, wait for result
    }

    GestureResult result = GestureProcessor.processPacket(packet);
    
    if (result.isRecognized) {
       // Check confidence
       if (result.confidence < 60) {
         _gestureState = GestureState.lowConfidence;
         _confidence = result.confidence;
         notifyListeners();
         return;
       }

       // High confidence
       _gestureState = GestureState.recognized;
       
       if (result.gestureName != _lastDetectedGesture) {
         _lastDetectedGesture = result.gestureName;
         _confidence = result.confidence;
         
         if (result.gestureName == "SOS") {
           _isSosActive = true;
           _ttsService.speak("Emergency! Help needed!");
         } else {
           _isSosActive = false;
           
           if (_isSentenceMode) {
             _currentSentence = _sentenceService.addWord(result.gestureName);
           } else {
             _currentSentence = result.gestureName; // Single word mode: Replace
           }
           
           GestureHistoryService.add(result.gestureName);
           _ttsService.speak(result.gestureName);
         }
         
         notifyListeners();
         
         // Reset state to idle after a short delay to simulate "waiting for next"
         Future.delayed(const Duration(seconds: 1), () {
           if (_gestureState == GestureState.recognized) {
             _gestureState = GestureState.idle;
             notifyListeners();
           }
         });
       }
    } else {
      // Noise / No gesture
      // If we were listening, go back to idle if no result for a bit
      if (_gestureState == GestureState.listening) {
         // Keep listening or go idle? Let's just update confidence
         _confidence = 0;
         notifyListeners();
      }
    }
  }

  // --- ACTIONS ---

  void startScan() => _bleService.startScan();
  void stopScan() => _bleService.stopScan();
  
  void connect(BluetoothDevice device) => _bleService.connect(device);
  void disconnect() => _bleService.disconnect();
  
  void toggleMockMode() {
    if (_bleService.isMocking) {
      _bleService.stopMockData();
    } else {
      _bleService.startMockData();
    }
  }

  void clearSentence() {
    _currentSentence = _sentenceService.clear();
    _lastDetectedGesture = "--";
    _confidence = 0;
    _isSosActive = false;
    _gestureState = GestureState.idle;
    notifyListeners();
  }
  
  void deleteLastWord() {
    _currentSentence = _sentenceService.deleteLast();
    notifyListeners();
  }
  
  void speakSentence() {
    _ttsService.speak(_currentSentence);
  }
  
  // Settings Actions
  void setTtsEnabled(bool enabled) {
    _ttsService.setEnabled(enabled);
    notifyListeners();
  }

  void toggleSentenceMode(bool enabled) {
    _isSentenceMode = enabled;
    _sentenceService.clear(); // Clear when switching modes? Maybe safer
    _currentSentence = "";
    notifyListeners();
  }

  void setDemoSpeed(DemoSpeed speed) {
    _demoSpeed = speed;
    // In a real mock implementation, we would update the timer interval in BleService here
    // For now we just store the state
    notifyListeners();
  }
  
  // Accessibility
  void setHighContrast(bool enabled) {
    _highContrast = enabled;
    notifyListeners();
  }
  
  void setFontSizeOption(double scale) {
    _fontSizeOption = scale;
    notifyListeners();
  }

  void addTrainedGesture(String name) {
    if (!_trainedGestures.contains(name)) {
      _trainedGestures.add(name);
      notifyListeners();
    }
  }
}
