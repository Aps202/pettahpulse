// lib/screens/guide/guide_screen.dart
import 'package:flutter/material.dart';

import 'package:pettah_pulse/constants/colors.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  final List<Map<String, dynamic>> helpTopics = const [
    {'title': 'How to Search Shops', 'icon': Icons.search},
    {'title': 'Browse Categories', 'icon': Icons.category},
    {'title': 'Getting Directions', 'icon': Icons.directions},
    {'title': 'Emergency Services', 'icon': Icons.emergency},
    {'title': 'Shopping Tips for Pettah', 'icon': Icons.tips_and_updates},
    {'title': 'Safety Guidelines', 'icon': Icons.security},
    {'title': 'App Navigation', 'icon': Icons.navigation},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'User Guide',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome to PettahPulse!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your smart companion for navigating the bustling Pettah markets. Here\'s everything you need to know to get the most out of your shopping experience.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Help Topics
            Text(
              'Help Topics',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Help Topics List
            ...helpTopics.map((topic) => _buildHelpTopic(topic)),

            const SizedBox(height: 24),

            // Bottom Navigation Guide
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Understanding the bottom bar:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildNavGuideItem(Icons.home, 'Home', 'Dashboard & Quick Actions'),
                  const SizedBox(height: 8),
                  _buildNavGuideItem(Icons.category, 'Categories', 'Browse by item type'),
                  const SizedBox(height: 8),
                  _buildNavGuideItem(Icons.search, 'Search', 'Find specific shops'),
                  const SizedBox(height: 8),
                  _buildNavGuideItem(Icons.person, 'Profile', 'Saved places & settings'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpTopic(Map<String, dynamic> topic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            topic['icon'],
            color: AppColors.primary,
            size: 20,
          ),
        ),
        title: Text(
          topic['title'],
          style: TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {},
      ),
    );
  }

  Widget _buildNavGuideItem(IconData icon, String title, String description) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$title:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}