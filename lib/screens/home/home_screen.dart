import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pettah_pulse/constants/colors.dart';
import 'package:pettah_pulse/providers/auth_provider.dart';
import 'package:pettah_pulse/widgets/home/quick_action_card.dart';
import 'package:pettah_pulse/screens/admin/admin_dashboard.dart';
import 'package:pettah_pulse/screens/shop_owner/shop_owner_dashboard.dart';
import 'package:pettah_pulse/models/user_model.dart'; // ← Add this import

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  
  // Track current user type to detect changes
  UserType? _currentUserType;
  
  final List<Map<String, dynamic>> categories = const [
    {'name': 'Electronics', 'icon': Icons.phone_android, 'color': AppColors.electronics},
    {'name': 'Clothing', 'icon': Icons.checkroom, 'color': AppColors.clothing},
    {'name': 'Spices', 'icon': Icons.spa, 'color': AppColors.spices},
    {'name': 'Jewelry', 'icon': Icons.diamond, 'color': AppColors.jewelry},
  ];

  @override
  void initState() {
    super.initState();
    _currentUserType = Provider.of<AuthProvider>(context, listen: false).userType;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    // Check if user type changed
    if (_currentUserType != authProvider.userType) {
      _currentUserType = authProvider.userType;
      // Refresh the UI when user type changes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {});
      });
    }
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('You are already on the home screen'),
                  duration: Duration(seconds: 1),
                ),
              );
            }
          },
          color: AppColors.primary,
          tooltip: 'Back',
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'PettahPulse',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        actions: [
          // User type badge - shows correct role
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: authProvider.isAdmin 
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : (authProvider.isShopOwner ? AppColors.secondary.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  authProvider.isAdmin 
                      ? Icons.admin_panel_settings 
                      : (authProvider.isShopOwner ? Icons.store : Icons.person),
                  size: 14,
                  color: authProvider.isAdmin 
                      ? AppColors.primary
                      : (authProvider.isShopOwner ? AppColors.secondary : AppColors.textSecondary),
                ),
                const SizedBox(width: 4),
                Text(
                  authProvider.isAdmin ? 'Admin' : (authProvider.isShopOwner ? 'Shop Owner' : authProvider.userName),
                  style: TextStyle(
                    fontSize: 11,
                    color: authProvider.isAdmin 
                        ? AppColors.primary
                        : (authProvider.isShopOwner ? AppColors.secondary : AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.notifications_outlined, color: AppColors.primary),
            onPressed: () => Navigator.pushNamed(context, '/notifications'),
          ),
          IconButton(
            icon: Icon(Icons.menu, color: AppColors.primary),
            onPressed: () => _showMenuDrawer(context, authProvider),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF007A3D), Color(0xFF8B4513)],
                  stops: [0.3, 0.9],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    authProvider.isAuthenticated
                        ? 'Welcome back, ${authProvider.userName}!'
                        : 'Welcome to PettahPulse!',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your smart guide to Pettah markets',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: QuickActionCard(
                          icon: Icons.search,
                          label: 'Search Shops',
                          color: AppColors.primary,
                          onTap: () => Navigator.pushNamed(context, '/search'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: QuickActionCard(
                          icon: Icons.category,
                          label: 'Categories',
                          color: AppColors.secondary,
                          onTap: () => Navigator.pushNamed(context, '/categories'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: QuickActionCard(
                          icon: Icons.emergency,
                          label: 'Emergency',
                          color: AppColors.error,
                          onTap: () => Navigator.pushNamed(context, '/emergency'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: QuickActionCard(
                          icon: Icons.menu_book,
                          label: 'User Guide',
                          color: AppColors.info,
                          onTap: () => Navigator.pushNamed(context, '/guide'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Popular Categories',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/categories'),
                        child: Text(
                          'See All',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.5,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return _buildCategoryCard(
                        category['name'],
                        category['icon'],
                        category['color'],
                        context,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          
          switch (index) {
            case 0:
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/categories');
              break;
            case 2:
              // Dashboard - Check user type and navigate accordingly
              if (authProvider.isAdmin) {
                Navigator.pushReplacementNamed(context, '/admin');
              } else if (authProvider.isShopOwner) {
                Navigator.pushReplacementNamed(context, '/shop-owner');
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please login as Shop Owner or Admin to access dashboard')),
                );
              }
              break;
            case 3:
              // Profile - Check user type
              if (authProvider.isAdmin) {
                Navigator.pushReplacementNamed(context, '/admin');
              } else {
                Navigator.pushReplacementNamed(context, '/profile');
              }
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.navigation), label: 'Navigate'),
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  void _showMenuDrawer(BuildContext context, AuthProvider authProvider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.contact_phone),
                title: const Text('Contact Us'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/contact');
                },
              ),
              ListTile(
                leading: const Icon(Icons.info),
                title: const Text('About Us'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/about');
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Settings'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/settings');
                },
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Profile'),
                onTap: () {
                  Navigator.pop(context);
                  if (authProvider.isAdmin) {
                    Navigator.pushNamed(context, '/admin');
                  } else {
                    Navigator.pushNamed(context, '/profile');
                  }
                },
              ),
              if (authProvider.isAuthenticated) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.error),
                  title: const Text('Logout', style: TextStyle(color: AppColors.error)),
                  onTap: () async {
                    Navigator.pop(context);
                    await authProvider.logout();
                    if (context.mounted) {
                      Navigator.pushReplacementNamed(context, '/welcome');
                    }
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryCard(String name, IconData icon, Color color, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/categories');
      },
      child: Container(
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
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}