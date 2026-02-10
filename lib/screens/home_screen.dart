import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../utils/app_theme.dart';
import '../providers/app_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final bool isConnected = provider.connectionState == BluetoothConnectionState.connected;
        final String confidence = isConnected ? "${provider.confidence.round()}%" : "--";
        
        return Scaffold(
          appBar: AppBar(
            title: const Text('Smart Glove'),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isConnected ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isConnected ? Colors.green : Colors.red,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                      size: 16,
                      color: isConnected ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isConnected ? "Connected" : "Disconnected",
                      style: TextStyle(
                        color: isConnected ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
          body: Column(
            children: [
              if (provider.isSosActive)
                Container(
                  width: double.infinity,
                  color: Colors.red,
                  padding: const EdgeInsets.all(8),
                  child: const Text(
                    "⚠️ OFF-THE-CHARTS: SOS TRIGGERED! ⚠️",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Mode Switch
                      Row(
                         mainAxisAlignment: MainAxisAlignment.center,
                         children: [
                           const Text("Sentence Mode"),
                           Switch(
                             value: provider.isSentenceMode,
                             onChanged: (val) => provider.toggleSentenceMode(val),
                             activeColor: AppTheme.primaryColor,
                           )
                         ],
                      ),
                      
                      // 1. Live Translated Text Card
                      Expanded(
                        flex: 3,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            color: provider.gestureState == GestureState.listening 
                                ? AppTheme.primaryColor.withOpacity(0.05) 
                                : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: provider.gestureState == GestureState.lowConfidence
                                ? Border.all(color: Colors.orange, width: 2)
                                : provider.gestureState == GestureState.listening
                                    ? Border.all(color: AppTheme.primaryColor, width: 1)
                                    : null,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryColor.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (provider.currentSentence.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.all(32.0),
                                  child: Column(
                                    children: [
                                      Icon(
                                        provider.gestureState == GestureState.listening 
                                            ? Icons.hearing 
                                            : Icons.sign_language_rounded,
                                        size: 64,
                                        color: Colors.grey.shade300,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        provider.gestureState == GestureState.listening
                                            ? "Processing gesture..."
                                            : "Start signing...",
                                        style: TextStyle(
                                          fontSize: 20,
                                          color: Colors.grey.shade400,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                Padding(
                                  padding: const EdgeInsets.all(32.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        provider.currentSentence,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textColor,
                                          height: 1.3,
                                        ),
                                      ),
                                      if (provider.gestureState == GestureState.lowConfidence)
                                         Padding(
                                           padding: const EdgeInsets.only(top: 8),
                                           child: Row(
                                             mainAxisSize: MainAxisSize.min,
                                             children: const [
                                               Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange),
                                               SizedBox(width: 4),
                                               Text(
                                                  "Low confidence - Try again?",
                                                  style: TextStyle(color: Colors.orange, fontSize: 12),
                                               ),
                                             ],
                                           ),
                                         )
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
    
                      const SizedBox(height: 20),
    
                      // 2. Secondary Info (Gesture & Confidence)
                      Row(
                        children: [
                          Expanded(
                             child: _InfoCard(
                              title: "Detected",
                              value: provider.lastDetectedGesture,
                              icon: Icons.back_hand,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _InfoCard(
                              title: "Confidence",
                              value: confidence,
                              icon: Icons.check_circle_outline,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
    
                      const SizedBox(height: 20),
    
                      // 3. Actions (Speak, Clear)
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: provider.currentSentence.isEmpty ? null : provider.speakSentence,
                              icon: const Icon(Icons.volume_up_rounded),
                              label: const Text("Speak"),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                backgroundColor: AppTheme.primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          _ActionButton(
                            icon: Icons.backspace_rounded,
                            color: Colors.grey.shade700,
                            bgColor: Colors.grey.shade200,
                            onTap: provider.deleteLastWord,
                          ),
                          const SizedBox(width: 12),
                          _ActionButton(
                            icon: Icons.delete_forever_rounded,
                            color: Colors.red,
                            bgColor: Colors.red.shade50,
                            onTap: provider.clearSentence,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              // Debug/Simulation Area
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                color: Colors.grey.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                     Text(
                       "Mode: ${provider.isMocking ? 'MOCK DATA' : 'REAL BLE'}",
                       style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                     ),
                     Switch(
                       value: provider.isMocking, 
                       onChanged: (_) => provider.toggleMockMode(),
                       activeColor: Colors.orange,
                     )
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;

  const _InfoCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: color),
      ),
    );
  }
}
