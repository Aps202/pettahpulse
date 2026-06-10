import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pettah_pulse/constants/colors.dart';
import 'package:pettah_pulse/providers/auth_provider.dart';
import 'package:provider/provider.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () {
            Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
            Future.microtask(() => authProvider.refreshUserData());
          },
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Pending', icon: Icon(Icons.pending)),
            Tab(text: 'Approved', icon: Icon(Icons.check_circle)),
            Tab(text: 'All Shops', icon: Icon(Icons.store)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    const Icon(Icons.admin_panel_settings, size: 16),
                    const SizedBox(width: 4),
                    Text(authProvider.userName, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
              if (mounted) Navigator.of(context).pushNamedAndRemoveUntil('/welcome', (route) => false);
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [_PendingShopsTab(), _ApprovedShopsTab(), _AllShopsTab()],
      ),
    );
  }
}

class _PendingShopsTab extends StatelessWidget {
  const _PendingShopsTab();
  @override
  Widget build(BuildContext context) => _buildShopsStream(context, query: FirebaseFirestore.instance.collection('shops').where('isApproved', isEqualTo: false), emptyMessage: 'No pending shops');
}

class _ApprovedShopsTab extends StatelessWidget {
  const _ApprovedShopsTab();
  @override
  Widget build(BuildContext context) => _buildShopsStream(context, query: FirebaseFirestore.instance.collection('shops').where('isApproved', isEqualTo: true), emptyMessage: 'No approved shops');
}

class _AllShopsTab extends StatelessWidget {
  const _AllShopsTab();
  @override
  Widget build(BuildContext context) => _buildShopsStream(context, query: FirebaseFirestore.instance.collection('shops'), emptyMessage: 'No shops found');
}

Widget _buildShopsStream(BuildContext context, {required Query query, required String emptyMessage}) {
  return StreamBuilder<QuerySnapshot>(
    stream: query.snapshots(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
      if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
      
      final shops = snapshot.data?.docs ?? [];
      if (shops.isEmpty) {
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.store, size: 80, color: AppColors.textHint),
          const SizedBox(height: 16),
          Text(emptyMessage, style: const TextStyle(fontSize: 18)),
        ]));
      }
      
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: shops.length,
        itemBuilder: (context, index) {
          final shopData = shops[index].data() as Map<String, dynamic>;
          shopData['id'] = shops[index].id;
          return _ShopCard(shopData: shopData);
        },
      );
    },
  );
}

class _ShopCard extends StatelessWidget {
  final Map<String, dynamic> shopData;
  const _ShopCard({required this.shopData});

  @override
  Widget build(BuildContext context) {
    final isApproved = shopData['isApproved'] == true;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Container(height: 150, width: double.infinity, color: AppColors.primary.withValues(alpha: 0.1),
            child: shopData['imageUrl'] != null && shopData['imageUrl'].toString().isNotEmpty
                ? Image.network(shopData['imageUrl'], fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Icon(Icons.store, size: 50)))
                : Center(child: Icon(Icons.store, size: 50))),
          Padding(padding: const EdgeInsets.all(12), child: Column(
            children: [
              Text(shopData['name'] ?? 'Shop Name', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(shopData['category'] ?? 'Category', style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Text(shopData['address'] ?? 'Address not available', style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              Row(children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: isApproved ? AppColors.success.withValues(alpha: 0.1) : AppColors.warning.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                  child: Text(isApproved ? 'Approved' : 'Pending', style: TextStyle(color: isApproved ? AppColors.success : AppColors.warning))),
                const Spacer(),
                if (!isApproved) ElevatedButton(onPressed: () => _approveShop(context, shopData['id']), style: ElevatedButton.styleFrom(backgroundColor: AppColors.success), child: const Text('Approve')),
                const SizedBox(width: 8),
                if (!isApproved) OutlinedButton(onPressed: () => _rejectShop(context, shopData['id']), style: OutlinedButton.styleFrom(side: BorderSide(color: AppColors.error), foregroundColor: AppColors.error), child: const Text('Reject')),
                if (isApproved) OutlinedButton(onPressed: () => _viewShopDetails(context, shopData), child: const Text('View Details')),
              ]),
            ],
          )),
        ],
      ),
    );
  }

  Future<void> _approveShop(BuildContext context, String shopId) async {
    await FirebaseFirestore.instance.collection('shops').doc(shopId).update({'isApproved': true, 'approvedAt': FieldValue.serverTimestamp()});
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shop approved!'), backgroundColor: Colors.green));
  }

  Future<void> _rejectShop(BuildContext context, String shopId) async {
    final confirm = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Reject Shop'),
      content: const Text('Delete this shop?'),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete'))],
    ));
    if (confirm == true) {
      await FirebaseFirestore.instance.collection('shops').doc(shopId).delete();
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shop deleted'), backgroundColor: Colors.orange));
    }
  }

  void _viewShopDetails(BuildContext context, Map<String, dynamic> shop) {
    showDialog(context: context, builder: (c) => AlertDialog(
      title: Text(shop['name'] ?? 'Shop Details'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Shop ID: ${shop['shopId'] ?? 'N/A'}'), const SizedBox(height: 4),
        Text('Owner: ${shop['ownerName'] ?? 'N/A'}'), const SizedBox(height: 4),
        Text('Category: ${shop['category'] ?? 'N/A'}'), const SizedBox(height: 4),
        Text('Address: ${shop['address'] ?? 'N/A'}'), const SizedBox(height: 4),
        Text('Status: ${shop['isApproved'] == true ? "Approved" : "Pending"}'),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close'))],
    ));
  }
}