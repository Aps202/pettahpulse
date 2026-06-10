import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pettah_pulse/providers/auth_provider.dart';
import 'package:pettah_pulse/providers/shop_provider.dart';
import 'package:pettah_pulse/providers/theme_provider.dart';
import 'package:pettah_pulse/constants/colors.dart';

// Import screens
import 'package:pettah_pulse/screens/auth/welcome_screen.dart';
import 'package:pettah_pulse/screens/auth/welcome_login_screen.dart';
import 'package:pettah_pulse/screens/auth/login_screen.dart';
import 'package:pettah_pulse/screens/auth/register_screen.dart';
import 'package:pettah_pulse/screens/auth/forgot_password_screen.dart';
import 'package:pettah_pulse/screens/auth/email_verification_screen.dart';
import 'package:pettah_pulse/screens/auth/phone_verification_screen.dart';
import 'package:pettah_pulse/screens/home/home_screen.dart';
import 'package:pettah_pulse/screens/categories/categories_screen.dart';
import 'package:pettah_pulse/screens/search/search_screen.dart';
import 'package:pettah_pulse/screens/profile/profile_screen.dart';
import 'package:pettah_pulse/screens/settings/settings_screen.dart';
import 'package:pettah_pulse/screens/emergency/emergency_screen.dart';
import 'package:pettah_pulse/screens/guide/guide_screen.dart';
import 'package:pettah_pulse/screens/information/about_screen.dart';
import 'package:pettah_pulse/screens/information/contact_screen.dart';
import 'package:pettah_pulse/screens/notifications/notifications_screen.dart';
import 'package:pettah_pulse/screens/saved/saved_shops_screen.dart';
import 'package:pettah_pulse/screens/shop_owner/shop_owner_dashboard.dart';
import 'package:pettah_pulse/screens/shop_owner/add_shop_screen.dart';
import 'package:pettah_pulse/screens/shop_owner/my_shops_screen.dart';
import 'package:pettah_pulse/screens/shop_owner/shop_verification_screen.dart'; // Add this import
import 'package:pettah_pulse/screens/admin/admin_dashboard.dart';
// Remove this line - AdminLoginScreen import
// import 'package:pettah_pulse/screens/admin/admin_login_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ShopProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'PettahPulse',
            debugShowCheckedModeBanner: false,
            theme: AppColors.lightTheme,
            darkTheme: AppColors.darkTheme,
            themeMode: themeProvider.themeMode,
            initialRoute: '/welcome',
            routes: {
              '/welcome': (context) => const WelcomeScreen(),
              '/welcome-login': (context) => const WelcomeLoginScreen(),
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/forgot-password': (context) => const ForgotPasswordScreen(),
              '/email-verification': (context) => const EmailVerificationScreen(),
              '/phone-verification': (context) => const PhoneVerificationScreen(),
              '/home': (context) => const HomeScreen(),
              '/categories': (context) => const CategoriesScreen(),
              '/search': (context) => const SearchScreen(),
              '/profile': (context) => const ProfileScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/about': (context) => const AboutScreen(),
              '/contact': (context) => const ContactScreen(),
              '/guide': (context) => const GuideScreen(),
              '/emergency': (context) => const EmergencyScreen(),
              '/notifications': (context) => const NotificationsScreen(),
              '/saved-shops': (context) => const SavedShopsScreen(),
              '/shop-owner': (context) => const ShopOwnerDashboard(),
              '/shop-owner-dashboard': (context) => const ShopOwnerDashboard(),
              '/add-shop': (context) => const AddShopScreen(),
              '/my-shops': (context) => MyShopsScreen(shops: const []),
              '/shop-verification': (context) => const ShopVerificationScreen(), // Add this route
              '/admin': (context) => const AdminDashboard(),
              // Remove this route - AdminLoginScreen
              // '/admin-login': (context) => const AdminLoginScreen(),
            },
          );
        },
      ),
    );
  }
}