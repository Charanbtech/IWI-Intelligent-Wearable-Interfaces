import 'package:flutter/material.dart';
import '../services/gesture_history_service.dart';
import '../utils/app_theme.dart';

class GestureHistoryDetailScreen extends StatelessWidget {
  final HistoryItem item;

  const GestureHistoryDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Translation Details")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Main Card
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "TRANSLATED TEXT",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    item.content,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Details List
            _buildDetailItem(
              icon: Icons.access_time_rounded,
              title: "Timestamp",
              value: "${item.timestamp.hour}:${item.timestamp.minute.toString().padLeft(2, '0')}\n${item.timestamp.day}/${item.timestamp.month}/${item.timestamp.year}",
            ),
            const SizedBox(height: 16),
             _buildDetailItem(
              icon: Icons.check_circle_outline,
              title: "Confidence Score",
              value: "98% (High)", // Mocked as we don't store it yet
            ),
            const SizedBox(height: 16),
             _buildDetailItem(
              icon: Icons.settings_input_antenna,
              title: "Input Source",
              value: "Smart Glove (BLE)",
            ),

            const Spacer(),

            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () {
                   // Mock speak
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Replaying audio...")));
                },
                icon: const Icon(Icons.volume_up_rounded),
                label: const Text("Speak Again"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem({required IconData icon, required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
