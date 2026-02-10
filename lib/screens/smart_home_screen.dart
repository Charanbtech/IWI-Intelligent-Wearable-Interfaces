import 'package:flutter/material.dart';

class SmartHomeScreen extends StatefulWidget {
  const SmartHomeScreen({super.key});

  @override
  State<SmartHomeScreen> createState() => _SmartHomeScreenState();
}

class _SmartHomeScreenState extends State<SmartHomeScreen> {
  final List<Map<String, dynamic>> _devices = [
    {"name": "Living Room Light", "icon": Icons.lightbulb, "isOn": false, "gesture": "Open Hand"},
    {"name": "Ceiling Fan", "icon": Icons.wind_power, "isOn": true, "gesture": "Rotation"},
    {"name": "Smart TV", "icon": Icons.tv, "isOn": false, "gesture": "Point"},
    {"name": "Air Conditioner", "icon": Icons.ac_unit, "isOn": false, "gesture": "Fist"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FA),
      appBar: AppBar(title: const Text("Smart Home Control")),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.85,
        ),
        itemCount: _devices.length,
        itemBuilder: (context, index) {
          final device = _devices[index];
          return GestureDetector(
            onTap: () {
               setState(() {
                 device["isOn"] = !device["isOn"];
               });
               ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(
                   content: Text("${device["name"]} turned ${device["isOn"] ? "ON" : "OFF"}"),
                   duration: const Duration(seconds: 1),
                 )
               );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: device["isOn"] ? Colors.indigo : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Container(
                     padding: const EdgeInsets.all(12),
                     decoration: BoxDecoration(
                       color: device["isOn"] ? Colors.white.withOpacity(0.2) : Colors.indigo.shade50,
                       shape: BoxShape.circle,
                     ),
                     child: Icon(
                       device["icon"], 
                       color: device["isOn"] ? Colors.white : Colors.indigo,
                       size: 28,
                     ),
                   ),
                   const Spacer(),
                   Text(
                     device["name"],
                     style: TextStyle(
                       color: device["isOn"] ? Colors.white : Colors.black87,
                       fontWeight: FontWeight.bold,
                       fontSize: 16,
                     ),
                   ),
                   const SizedBox(height: 4),
                   Text(
                     "Gesture: ${device["gesture"]}",
                     style: TextStyle(
                       color: device["isOn"] ? Colors.white70 : Colors.grey,
                       fontSize: 12,
                     ),
                   ),
                   const SizedBox(height: 12),
                   Align(
                     alignment: Alignment.centerRight,
                     child: Text(
                       device["isOn"] ? "ON" : "OFF",
                       style: TextStyle(
                         color: device["isOn"] ? Colors.greenAccent : Colors.grey,
                         fontWeight: FontWeight.bold,
                         fontSize: 14,
                       ),
                     ),
                   )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
