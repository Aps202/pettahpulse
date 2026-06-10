// lib/screens/emergency/emergency_screen.dart
import 'package:flutter/material.dart';

import 'package:pettah_pulse/constants/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  final List<Map<String, dynamic>> emergencyContacts = const [
    {
      'name': 'Police Emergency',
      'number': '119',
      'icon': Icons.local_police,
      'color': Color(0xFF1A237E),
    },
    {
      'name': 'Ambulance',
      'number': '110',
      'icon': Icons.local_hospital,
      'color': Color(0xFFB71C1C),
    },
    {
      'name': 'Fire Brigade',
      'number': '111',
      'icon': Icons.fire_truck,
      'color': Color(0xFFE65100),
    },
    {
      'name': 'Tourist Police',
      'number': '1912',
      'icon': Icons.tour,
      'color': Color(0xFF004D40),
    },
    {
      'name': 'Pettah Market Security',
      'number': '0112323456',
      'icon': Icons.security,
      'color': Color(0xFF4A148C),
    },
    {
      'name': 'Nearest Hospital',
      'number': '0112431421',
      'icon': Icons.medical_services,
      'color': Color(0xFF880E4F),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.accent.withValues(alpha: 0.1), // Fixed
              Colors.white,
            ],
          ),
        ),
        child: Column(
          children: [
            // Emergency Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              color: AppColors.accent.withValues(alpha: 0.1), // Fixed
              child: Column(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 60,
                    color: AppColors.accent,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Emergency Assistance',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Quick access to emergency services in Pettah area',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            // SOS Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                width: double.infinity,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.accent, Color(0xFFFF6B6B)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.3), // Fixed
                      blurRadius: 10,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _callNumber('119'),
                    borderRadius: BorderRadius.circular(20),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.sos,
                            color: Colors.white,
                            size: 40,
                          ),
                          const SizedBox(width: 16),
                          Text(
                            'SOS EMERGENCY',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Emergency Contacts List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: emergencyContacts.length,
                itemBuilder: (context, index) {
                  final contact = emergencyContacts[index];
                  return _buildEmergencyCard(contact);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyCard(Map<String, dynamic> contact) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1), // Fixed
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: contact['color'].withValues(alpha: 0.1), // Fixed
            shape: BoxShape.circle,
          ),
          child: Icon(
            contact['icon'],
            color: contact['color'],
          ),
        ),
        title: Text(
          contact['name'],
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          contact['number'],
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        trailing: Container(
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.1), // Fixed
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(
              Icons.phone,
              color: AppColors.success,
            ),
            onPressed: () => _callNumber(contact['number']),
          ),
        ),
      ),
    );
  }

  Future<void> _callNumber(String number) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: number,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      throw 'Could not launch $launchUri';
    }
  }
}