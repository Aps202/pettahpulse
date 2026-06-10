// lib/screens/notifications/notifications_screen.dart
import 'package:flutter/material.dart';

import 'package:pettah_pulse/constants/colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  final List<Map<String, dynamic>> todayNotifications = const [
    {
      'title': 'Price Drop Alert',
      'message': 'Perera Electronics has 20% off on headphones',
      'time': '2h ago',
      'icon': Icons.local_offer,
      'color': AppColors.success,
    },
    {
      'title': 'New Shop Added',
      'message': 'Check out Digital Plaza on Main Street',
      'time': '5h ago',
      'icon': Icons.store,
      'color': AppColors.info,
    },
  ];

  final List<Map<String, dynamic>> earlierNotifications = const [
    {
      'title': 'Weekly Deals',
      'message': "This week's best deals in Pettah market",
      'time': '1d ago',
      'icon': Icons.percent,
      'color': AppColors.warning,
    },
    {
      'title': 'Review Reminder',
      'message': 'How was your visit to Spice Palace?',
      'time': '2d ago',
      'icon': Icons.rate_review,
      'color': AppColors.secondary,
    },
    {
      'title': 'Welcome!',
      'message': 'Welcome to PettahPulse! Start exploring Pettah markets',
      'time': '7w ago',
      'icon': Icons.waving_hand,
      'color': AppColors.primary,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Today Section
          if (todayNotifications.isNotEmpty) ...[
            Text(
              'Today',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...todayNotifications.map((notification) => 
              _buildNotificationCard(notification)
            ),
            const SizedBox(height: 24),
          ],

          // Earlier Section
          if (earlierNotifications.isNotEmpty) ...[
            Text(
              'Earlier',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...earlierNotifications.map((notification) => 
              _buildNotificationCard(notification)
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: notification['color'].withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            notification['icon'],
            color: notification['color'],
          ),
        ),
        title: Text(
          notification['title'],
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification['message'],
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              notification['time'],
              style: TextStyle(
                fontSize: 10,
                color: AppColors.textHint,
              ),
            ),
          ],
        ),
        onTap: () {},
      ),
    );
  }
}