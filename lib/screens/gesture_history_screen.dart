import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/gesture_history_service.dart';
import '../utils/app_theme.dart';
import '../providers/app_provider.dart';
import 'gesture_history_detail_screen.dart';

class GestureHistoryScreen extends StatefulWidget {
  const GestureHistoryScreen({super.key});

  @override
  State<GestureHistoryScreen> createState() => _GestureHistoryScreenState();
}

class _GestureHistoryScreenState extends State<GestureHistoryScreen> {
  // Helper to format time manually to avoid external dependencies
  String _formatTime(DateTime dt) {
    return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        // We get history directly from Service, but Consumer ensures we rebuild when provider notifies (on new gesture)
        final history = GestureHistoryService.getHistory();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Translation History'),
            actions: [
              if (history.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    // Update service and notify provider to trigger rebuild
                    await GestureHistoryService.clear();
                    // We can't force provider to notify easily without a method, 
                    // but for now local setState is enough for this button,
                    // and provider handles additions.
                    setState(() {}); 
                  },
                ),
            ],
          ),
          body: history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                       Icon(
                        Icons.history_toggle_off_rounded,
                        size: 80,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No history yet',
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final item = history[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ListTile(
                        onTap: () {
                           Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GestureHistoryDetailScreen(item: item),
                            ),
                          );
                        },
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.text_fields_rounded,
                            color: AppTheme.primaryColor,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          item.content,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppTheme.textColor,
                          ),
                        ),
                        subtitle: Text(
                          "Translated at ${_formatTime(item.timestamp)}",
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: Colors.grey.shade300,
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
