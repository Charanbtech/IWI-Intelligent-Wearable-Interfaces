import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class VirtualMouseScreen extends StatefulWidget {
  const VirtualMouseScreen({super.key});

  @override
  State<VirtualMouseScreen> createState() => _VirtualMouseScreenState();
}

class _VirtualMouseScreenState extends State<VirtualMouseScreen> with SingleTickerProviderStateMixin {
  bool _isEnabled = false;
  Offset _cursorPos = const Offset(0, 0); // Relative position
  Timer? _animTimer;
  double _directionX = 1;
  double _directionY = 1;

  @override
  void dispose() {
    _animTimer?.cancel();
    super.dispose();
  }

  void _toggleMouse(bool val) {
    setState(() {
      _isEnabled = val;
    });

    if (val) {
      // Start fake cursor movement
      _animTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
        if (!mounted) return;
        setState(() {
          // Bouncing ball logic for demo
          _cursorPos += Offset(0.01 * _directionX, 0.015 * _directionY);
          if (_cursorPos.dx > 1 || _cursorPos.dx < -1) _directionX *= -1;
          if (_cursorPos.dy > 1 || _cursorPos.dy < -1) _directionY *= -1;
        });
      });
    } else {
      _animTimer?.cancel();
      setState(() => _cursorPos = const Offset(0, 0));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Virtual Mouse")),
      body: Column(
        children: [
          // Control Panel
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Mouse Control",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        _isEnabled ? "Active - Controlling Cursor" : "Inactive",
                        style: TextStyle(
                          color: _isEnabled ? Colors.green : Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _isEnabled,
                  onChanged: _toggleMouse,
                  activeColor: AppTheme.primaryColor,
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),

          // Simulation Area
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.grey.shade100,
              child: Stack(
                children: [
                  Center(
                    child: Container(
                      width: 200,
                      height: 150,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(child: Text("Screen Area", style: TextStyle(color: Colors.grey))),
                    ),
                  ),
                  Align(
                    alignment: Alignment(_cursorPos.dx, _cursorPos.dy),
                    child: const Icon(Icons.mouse, size: 32, color: Colors.blue),
                  ),
                  if (_isEnabled)
                    const Positioned(
                      bottom: 20,
                      left: 0,
                      right: 0,
                      child: Text(
                        "Mock Cursor Movement Active",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                      ),
                    )
                ],
              ),
            ),
          ),
          
          // Instructions
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("GESTURE MAPPING", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 12),
                _MappingRow(icon: Icons.pan_tool_alt, action: "Move Hand", desc: "Move Cursor"),
                _MappingRow(icon: Icons.touch_app, action: "Index Pinch", desc: "Left Click"),
                _MappingRow(icon: Icons.two_wheeler, action: "Middle Pinch", desc: "Right Click"),
                _MappingRow(icon: Icons.swipe_vertical, action: "Fist Tilt", desc: "Scroll"),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MappingRow extends StatelessWidget {
  final IconData icon;
  final String action, desc;
  const _MappingRow({required this.icon, required this.action, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade700),
          const SizedBox(width: 12),
          Text(action, style: const TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          Text(desc, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
