import 'package:flutter/material.dart';

class GamingModeScreen extends StatefulWidget {
  const GamingModeScreen({super.key});

  @override
  State<GamingModeScreen> createState() => _GamingModeScreenState();
}

class _GamingModeScreenState extends State<GamingModeScreen> {
  int _selectedProfile = 0;

  final List<String> _profiles = ["Racing Game", "FPS / Shooter", "Arcade Platformer"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gaming Mode")),
      body: Column(
        children: [
          // Profile Selector
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.black87,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("SELECT PROFILE", style: TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 1.5)),
                const SizedBox(height: 16),
                DropdownButton<int>(
                  value: _selectedProfile,
                  isExpanded: true,
                  dropdownColor: Colors.grey.shade900,
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  underline: Container(height: 2, color: Colors.greenAccent),
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.greenAccent),
                  items: List.generate(_profiles.length, (index) {
                     return DropdownMenuItem(
                       value: index,
                       child: Text(_profiles[index]),
                     );
                  }),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedProfile = val);
                  },
                ),
                const Spacer(),
                const Row(
                  children: [
                    Icon(Icons.gamepad, color: Colors.greenAccent, size: 20),
                    SizedBox(width: 8),
                    Text("Controller Active", style: TextStyle(color: Colors.greenAccent)),
                  ],
                )
              ],
            ),
          ),
          
          Expanded(
             child: ListView(
               padding: const EdgeInsets.all(16),
               children: [
                 const Text("MAPPED CONTROLS", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                 const SizedBox(height: 16),
                 _ControlItem(gesture: "Hand Tilt Left/Right", action: "Steer / Move"),
                 _ControlItem(gesture: "Fist Clench", action: "Brake / Fire"),
                 _ControlItem(gesture: "Index Point", action: "Boost / Jump"),
                 _ControlItem(gesture: "Palm Open", action: "Pause Menu"),
                 
                 const SizedBox(height: 32),
                 Container(
                   padding: const EdgeInsets.all(16),
                   decoration: BoxDecoration(
                     color: Colors.orange.shade50,
                     borderRadius: BorderRadius.circular(12),
                     border: Border.all(color: Colors.orange.shade200),
                   ),
                   child: const Row(
                     children: [
                       Icon(Icons.info_outline, color: Colors.orange),
                       SizedBox(width: 12),
                       Expanded(child: Text("HID Mode emulation is simulated. Hardware connection required for PC gaming.")),
                     ],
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

class _ControlItem extends StatelessWidget {
  final String gesture, action;
  const _ControlItem({required this.gesture, required this.action});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
         color: Colors.white,
         borderRadius: BorderRadius.circular(12),
         boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4, offset: const Offset(0,2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
           Text(gesture, style: const TextStyle(fontWeight: FontWeight.bold)),
           const Icon(Icons.arrow_right_alt, color: Colors.grey),
           Text(action, style: const TextStyle(color: Colors.blueGrey)),
        ],
      ),
    );
  }
}
