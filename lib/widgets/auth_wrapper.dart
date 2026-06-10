import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pettah_pulse/providers/auth_provider.dart';
import 'package:pettah_pulse/screens/auth/welcome_screen.dart';
import 'package:pettah_pulse/screens/home/home_screen.dart';
import 'package:pettah_pulse/screens/shop_owner/shop_owner_dashboard.dart';
import 'package:pettah_pulse/models/user_model.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!authProvider.isAuthenticated) {
      return const WelcomeScreen();
    }

    // Guest users - only home screen (no add shop, no dashboard)
    if (authProvider.isAnonymous) {
      return const HomeScreen();
    }

    // Shop owners - go to dashboard (will redirect to add shop if no shops)
    if (authProvider.isShopOwner) {
      return const ShopOwnerDashboard();
    }

    // Regular registered users - go to home screen (can add shops)
    return const HomeScreen();
  }
}