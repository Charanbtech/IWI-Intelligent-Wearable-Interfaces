import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../utils/app_theme.dart';
import 'about_screen.dart';
import 'calibration_screen.dart';
import '../providers/app_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _voiceOutput = true;
  bool _vibrationFeedback = true;
  String _selectedLanguage = "English (US)";

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final bool isConnected = provider.connectionState == BluetoothConnectionState.connected;
        
        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Connection Section
              _buildSectionHeader("Connection"),
              _buildSettingsCard([
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isConnected ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.bluetooth,
                      color: isConnected ? Colors.green : Colors.red,
                    ),
                  ),
                  title: const Text("Smart Glove"),
                  subtitle: Text(
                    isConnected ? "Connected" : "Disconnected",
                    style: TextStyle(
                      color: isConnected ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: Switch(
                    value: isConnected,
                    onChanged: (val) {
                      if (val) {
                         // Connect flow logic
                         provider.startScan();
                         if (provider.isMocking) {
                            // Re-toggle logic
                            provider.toggleMockMode(); 
                            provider.toggleMockMode();
                         } else {
                            provider.toggleMockMode(); // Force mock for demo
                             ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Demo Mode Enabled (Mock Data)")),
                             );
                         }
                      } else {
                        provider.disconnect();
                        if (provider.isMocking) provider.toggleMockMode();
                      }
                    },
                    activeColor: AppTheme.primaryColor,
                  ),
                ),
                if (isConnected) 
                  const Divider(height: 1),
                if (isConnected)
                  ListTile(
                    title: const Text("Run Calibration"),
                    leading: const Icon(Icons.tune, color: Colors.grey),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CalibrationScreen()),
                      );
                    },
                  ),
              ]),

              const SizedBox(height: 24),
              
              // Demo Controls
              _buildSectionHeader("Demo & Calibration"),
               _buildSettingsCard([
                ListTile(
                  title: const Text("Demo Speed"),
                  leading: const Icon(Icons.speed, color: Colors.grey),
                  trailing: DropdownButton<DemoSpeed>(
                    value: provider.demoSpeed,
                    underline: const SizedBox(),
                    items: const [
                       DropdownMenuItem(value: DemoSpeed.slow, child: Text("Slow")),
                       DropdownMenuItem(value: DemoSpeed.normal, child: Text("Normal")),
                       DropdownMenuItem(value: DemoSpeed.fast, child: Text("Fast")),
                    ],
                    onChanged: (val) {
                      if (val != null) provider.setDemoSpeed(val);
                    },
                  ),
                ),
               ]),

              const SizedBox(height: 24),

              // Preferences Section
              _buildSectionHeader("Preferences"),
              _buildSettingsCard([
                 ListTile(
                  leading: const Icon(Icons.language, color: Colors.grey),
                  title: const Text("Language"),
                  subtitle: Text(_selectedLanguage),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {},
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up, color: Colors.grey),
                  title: const Text("Voice Output"),
                  value: _voiceOutput,
                  onChanged: (val) {
                    setState(() {
                      _voiceOutput = val;
                      provider.setTtsEnabled(val);
                    });
                  },
                  activeColor: AppTheme.primaryColor,
                ),
              ]),

              const SizedBox(height: 24),
              
              // Accessibility Section
               _buildSectionHeader("Accessibility"),
               _buildSettingsCard([
                 SwitchListTile(
                  secondary: const Icon(Icons.contrast, color: Colors.grey),
                  title: const Text("High Contrast"),
                  value: provider.highContrast,
                  onChanged: (val) => provider.setHighContrast(val),
                  activeColor: AppTheme.primaryColor,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.text_fields, color: Colors.grey),
                  title: const Text("Text Size"),
                  subtitle: Slider(
                    value: provider.fontSizeOption,
                    min: 0.8,
                    max: 1.4,
                    divisions: 3,
                    label: provider.fontSizeOption.toString(),
                    onChanged: (val) => provider.setFontSizeOption(val),
                  ),
                ),
               ]),
               
              const SizedBox(height: 24),

              // App Info Section
              _buildSectionHeader("App Info"),
              _buildSettingsCard([
                ListTile(
                  leading: const Icon(Icons.info_outline, color: Colors.grey),
                  title: const Text("About App"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AboutScreen()),
                    );
                  },
                ),
                const Divider(height: 1),
                 ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: Colors.grey),
                  title: const Text("Privacy Policy"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {},
                ),
              ]),
              
              const SizedBox(height: 40),
              Center(
                child: Text(
                  "Version 1.0.0",
                  style: TextStyle(color: Colors.grey.shade400),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}
