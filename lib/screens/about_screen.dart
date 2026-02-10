import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Smart Glove')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // 1. Header
            _buildHeader(),
            const SizedBox(height: 32),

            // 2. Vision Section
            _buildSection(
              title: 'Our Vision',
              content:
                  'We strive to create a world where communication has no barriers. Smart Glove empowers individuals with speech and hearing impairments to express themselves freely and independently, fostering true inclusivity through seamless, real-time technology.',
            ),
            const SizedBox(height: 24),

            // 3. What This Application Does
            _buildSection(
              title: 'What This Application Does',
              content:
                  'This mobile application acts as the intelligent bridge between the user and the Smart Glove hardware. seamlessly interfacing via Bluetooth, it processes complex gesture data instantly, converting silent hand movements into clear audible speech and textual output, enabling natural two-way conversation.',
            ),
            const SizedBox(height: 24),

            // 4. Key Capabilities
            _buildCapabilitiesSection(),
            const SizedBox(height: 24),

            // 5. Design Philosophy
            _buildPhilosophySection(),

            const SizedBox(height: 40),
            Text(
              '© 2026 Smart Glove Tech',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.pan_tool_rounded,
            size: 60,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Smart Glove',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppTheme.textColor,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Gesture-Powered Assistive Communication',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppTheme.secondaryColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Version 1.0.0',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Color(0xFF546E7A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapabilitiesSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Key Capabilities',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),
          _buildFeatureRow('Real-time Sign to Speech Conversion'),
          _buildFeatureRow('Advanced Gesture Recognition'),
          _buildFeatureRow('Emergency SOS System'),
          _buildFeatureRow('Seamless Bluetooth Connectivity'),
          _buildFeatureRow('Smart Home Control (Demo)'),
          _buildFeatureRow('Virtual Mouse Interface (Demo)'),
        ],
      ),
    );
  }

  Widget _buildPhilosophySection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Design Philosophy',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),
          _buildPhilosophyItem(Icons.accessibility_new_rounded, 'Accessibility-First', 'Designed for everyone, prioritizing ease of use.'),
          _buildPhilosophyItem(Icons.security_rounded, 'Privacy-Focused', 'Secure processing with no camera dependency.'),
          _buildPhilosophyItem(Icons.touch_app_rounded, 'Intuitive Experience', 'Simple, meaningful interactions.'),
          _buildPhilosophyItem(Icons.psychology_rounded, 'Scalable Intelligence', 'Ready for future AI integration.'),
        ],
      ),
    );
  }

  Widget _buildPhilosophyItem(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppTheme.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF78909C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildFeatureRow(String text) {
    bool isDemo = text.contains('(Demo)');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            isDemo ? Icons.science_rounded : Icons.check_circle_rounded,
            color: isDemo ? Colors.orangeAccent : AppTheme.secondaryColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text, 
              style: TextStyle(
                fontSize: 15, 
                color: const Color(0xFF455A64),
                fontWeight: isDemo ? FontWeight.w500 : FontWeight.normal,
              )
            ),
          ),
        ],
      ),
    );
  }
}
