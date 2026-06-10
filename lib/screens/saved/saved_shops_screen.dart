// lib/screens/saved/saved_shops_screen.dart
import 'package:flutter/material.dart';

import 'package:pettah_pulse/constants/colors.dart';

class SavedShopsScreen extends StatefulWidget {
  const SavedShopsScreen({super.key});

  @override
  State<SavedShopsScreen> createState() => _SavedShopsScreenState();
}

class _SavedShopsScreenState extends State<SavedShopsScreen> {
  final TextEditingController _searchController = TextEditingController();
  
  final List<Map<String, dynamic>> savedShops = [
    {
      'name': 'Perera Electronics',
      'category': 'Electronics',
      'rating': 4.5,
      'reviews': 128,
      'icon': Icons.electrical_services,
      'color': AppColors.electronics,
    },
    {
      'name': 'Spice Palace',
      'category': 'Spices',
      'rating': 4.8,
      'reviews': 80,
      'icon': Icons.spa,
      'color': AppColors.spices,
    },
    {
      'name': 'Eashian Lish',
      'category': 'Shirts',
      'rating': null,
      'reviews': null,
      'icon': Icons.shopping_bag,
      'color': AppColors.clothing,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Saved Shops',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search saved shops...',
                  hintStyle: TextStyle(
                    color: AppColors.textHint,
                  ),
                  prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                            });
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                ),
                onChanged: (value) {
                  setState(() {});
                },
              ),
            ),
          ),

          // Saved Shops List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: savedShops.length,
              itemBuilder: (context, index) {
                return _buildSavedShopCard(savedShops[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedShopCard(Map<String, dynamic> shop) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: shop['color'].withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            shop['icon'],
            color: shop['color'],
            size: 30,
          ),
        ),
        title: Text(
          shop['name'],
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              shop['category'],
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            if (shop['rating'] != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  ...List.generate(5, (index) {
                    if (index < shop['rating'].floor()) {
                      return const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 14,
                      );
                    } else if (index < shop['rating']) {
                      return const Icon(
                        Icons.star_half,
                        color: Colors.amber,
                        size: 14,
                      );
                    } else {
                      return const Icon(
                        Icons.star_border,
                        color: Colors.amber,
                        size: 14,
                      );
                    }
                  }),
                  const SizedBox(width: 4),
                  Text(
                    '(${shop['reviews']})',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.bookmark_remove),
          color: AppColors.error,
          onPressed: () {
            // Remove from saved
          },
        ),
      ),
    );
  }
}