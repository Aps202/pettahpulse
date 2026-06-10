import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pettah_pulse/constants/colors.dart';
import 'package:pettah_pulse/providers/auth_provider.dart';
import 'package:pettah_pulse/providers/shop_provider.dart';
import 'package:pettah_pulse/screens/shop_owner/add_shop_screen.dart';
import 'package:pettah_pulse/screens/shop_owner/manage_shops_screen.dart';
import 'package:pettah_pulse/screens/shop_owner/feedback_screen.dart';
import 'package:pettah_pulse/screens/shop_owner/shop_verification_screen.dart';
import 'package:pettah_pulse/widgets/shop_owner/shop_stat_card.dart';
import 'package:pettah_pulse/screens/home/home_screen.dart';

class ShopOwnerDashboard extends StatefulWidget {
  const ShopOwnerDashboard({super.key});

  @override
  State<ShopOwnerDashboard> createState() => _ShopOwnerDashboardState();
}

class _ShopOwnerDashboardState extends State<ShopOwnerDashboard> {
  int _currentIndex = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final shopProvider = Provider.of<ShopProvider>(context, listen: false);
      shopProvider.currentUserId = authProvider.userId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final shopProvider = Provider.of<ShopProvider>(context);
    final myShops = shopProvider.myShops;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              ),
            );
          },
          tooltip: 'Back to Home',
        ),
        title: const Text(
          'Shop Dashboard',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/welcome');
              }
            },
          ),
        ],
      ),
      body: shopProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await shopProvider.refreshMyShops();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Welcome Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.storefront, size: 60, color: Colors.white),
                          const SizedBox(height: 16),
                          Text(
                            'Welcome, ${authProvider.userName}!',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Manage your shops and grow your business',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Stats Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children: [
                        ShopStatCard(
                          title: 'Total Shops',
                          value: myShops.length.toString(),
                          icon: Icons.store,
                          color: AppColors.primary,
                        ),
                        ShopStatCard(
                          title: 'Active Shops',
                          value: myShops.where((s) => s['isApproved'] == true).length.toString(),
                          icon: Icons.verified,
                          color: AppColors.success,
                        ),
                        ShopStatCard(
                          title: 'Pending Approval',
                          value: myShops.where((s) => s['isApproved'] == false).length.toString(),
                          icon: Icons.pending,
                          color: AppColors.warning,
                        ),
                        ShopStatCard(
                          title: 'Total Views',
                          value: myShops.fold<int>(0, (sum, shop) => sum + (shop['views'] as int? ?? 0)).toString(),
                          icon: Icons.visibility,
                          color: AppColors.info,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Your Shops Section
                    if (myShops.isNotEmpty) ...[
                      const Row(
                        children: [
                          Text('Your Shops', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...myShops.map((shop) => _buildShopCard(shop, context)),
                    ],
                    
                    const SizedBox(height: 24),
                    
                    // Add New Shop Button (Always visible)
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: AppColors.primary, width: 1),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AddShopScreen()),
                          ).then((_) {
                            shopProvider.refreshMyShops();
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.add_business,
                                  color: AppColors.primary,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Add New Shop',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Register a new shop to grow your business',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.primary),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    // Show empty state message only when no shops
                    if (myShops.isEmpty) ...[
                      const SizedBox(height: 24),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.store, size: 80, color: AppColors.primary.withValues(alpha: 0.3)),
                            const SizedBox(height: 16),
                            const Text(
                              'No shops yet',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Click the "Add New Shop" button above to get started',
                              style: TextStyle(color: AppColors.textSecondary),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          
          switch (index) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
              break;
            case 1:
              // Already on Dashboard
              break;
            case 2:
              // Navigate to Shop Verification Screen
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ShopVerificationScreen()),
              );
              break;
            case 3:
              if (myShops.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FeedbackScreen(shopId: 'all'),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No shops to show feedback for'),
                    backgroundColor: AppColors.warning,
                  ),
                );
              }
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.verified),
            label: 'Verify Shop',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.rate_review),
            label: 'Feedback',
          ),
        ],
      ),
    );
  }

  Widget _buildShopCard(Map<String, dynamic> shop, BuildContext context) {
    final shopProvider = Provider.of<ShopProvider>(context, listen: false);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              height: 140,
              width: double.infinity,
              color: AppColors.primary.withValues(alpha: 0.1),
              child: shop['imageUrl'] != null && shop['imageUrl'].toString().isNotEmpty
                  ? Image.network(
                      shop['imageUrl'],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Icon(Icons.store, size: 50, color: AppColors.primary.withValues(alpha: 0.5)),
                        );
                      },
                    )
                  : Center(
                      child: Icon(Icons.store, size: 50, color: AppColors.primary.withValues(alpha: 0.5)),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        shop['name'] ?? 'Shop Name',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: shop['isApproved'] == true
                            ? AppColors.success.withValues(alpha: 0.1)
                            : AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        shop['isApproved'] == true ? 'Approved' : 'Pending',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: shop['isApproved'] == true ? AppColors.success : AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(shop['category'] ?? 'Category', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        shop['address'] ?? 'Address not available',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(shop['rating']?.toStringAsFixed(1) ?? '0.0', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 12),
                    const Icon(Icons.visibility, size: 14, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Text('${shop['views'] ?? 0} views', style: TextStyle(fontSize: 12, color: AppColors.textHint)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ShopVerificationScreen(
                            shopToManage: shop,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Manage This Shop'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.primary),
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FeedbackScreen(shopId: shop['id']),
                        ),
                      );
                    },
                    icon: const Icon(Icons.rate_review, size: 18),
                    label: const Text('View Shop Feedback'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.secondary),
                      foregroundColor: AppColors.secondary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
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