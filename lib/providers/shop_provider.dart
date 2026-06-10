import 'package:flutter/material.dart';
import 'package:pettah_pulse/constants/colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ShopProvider extends ChangeNotifier {
  final FirebaseFirestore? _firestore;
  
  List<Map<String, dynamic>> _shops = [];
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _myShops = [];
  bool _isLoading = false;
  String? _error;
  String? _currentUserId;

  List<Map<String, dynamic>> get shops => _shops;
  List<Map<String, dynamic>> get categories => _categories;
  List<Map<String, dynamic>> get myShops => _myShops;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get currentUserId => _currentUserId;
  
  FirebaseFirestore? get firestore => _firestore;

  set currentUserId(String? userId) {
    _currentUserId = userId;
    if (userId != null && userId.isNotEmpty) {
      loadMyShops(userId);
    }
    notifyListeners();
  }

  final List<Map<String, dynamic>> sampleCategories = const [
    {'id': '1', 'name': 'Electronics', 'icon': Icons.phone_android, 'color': AppColors.electronics},
    {'id': '2', 'name': 'Fashion', 'icon': Icons.checkroom, 'color': AppColors.clothing},
    {'id': '3', 'name': 'Grocery', 'icon': Icons.shopping_cart, 'color': AppColors.spices},
    {'id': '4', 'name': 'Hardware', 'icon': Icons.build, 'color': AppColors.electrical},
    {'id': '5', 'name': 'Jewelry', 'icon': Icons.diamond, 'color': AppColors.jewelry},
    {'id': '6', 'name': 'Spices', 'icon': Icons.spa, 'color': AppColors.spices},
  ];

  final List<Map<String, dynamic>> sampleShops = const [
    {
      'id': '1',
      'name': 'Singhe Electronics',
      'category': 'Electronics',
      'categoryId': '1',
      'description': 'Best electronics in Pettah',
      'rating': 4.5,
      'address': 'Main Street, Pettah',
      'phone': '0112345678',
      'email': 'info@singhe.lk',
      'minPrice': 1000,
      'maxPrice': 50000,
      'imageUrl': '',
      'isApproved': true,
      'ownerId': 'owner1',
      'views': 150,
      'feedbackCount': 12,
    },
    {
      'id': '2',
      'name': 'Fashion Hub',
      'category': 'Fashion',
      'categoryId': '2',
      'description': 'Latest fashion trends',
      'rating': 4.2,
      'address': '2nd Cross Street, Pettah',
      'phone': '0112345679',
      'email': 'info@fashionhub.lk',
      'minPrice': 500,
      'maxPrice': 25000,
      'imageUrl': '',
      'isApproved': true,
      'ownerId': 'owner2',
      'views': 89,
      'feedbackCount': 8,
    },
    {
      'id': '3',
      'name': 'City Grocers',
      'category': 'Grocery',
      'categoryId': '3',
      'description': 'Fresh groceries daily',
      'rating': 4.7,
      'address': 'Market Lane, Pettah',
      'phone': '0112345680',
      'email': 'info@citygrocers.lk',
      'minPrice': 50,
      'maxPrice': 5000,
      'imageUrl': '',
      'isApproved': true,
      'ownerId': 'owner3',
      'views': 234,
      'feedbackCount': 25,
    },
    {
      'id': '4',
      'name': 'Tool Master',
      'category': 'Hardware',
      'categoryId': '4',
      'description': 'All hardware supplies',
      'rating': 4.3,
      'address': '3rd Cross Street, Pettah',
      'phone': '0112345681',
      'email': 'info@toolmaster.lk',
      'minPrice': 200,
      'maxPrice': 15000,
      'imageUrl': '',
      'isApproved': true,
      'ownerId': 'owner4',
      'views': 67,
      'feedbackCount': 5,
    },
  ];

  ShopProvider() : _firestore = _initFirebaseFirestore() {
    loadShops();
    loadCategories();
  }

  static FirebaseFirestore? _initFirebaseFirestore() {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      debugPrint('Firebase Firestore not available: $e');
      return null;
    }
  }

  Future<void> loadShops() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_firestore != null) {
        try {
          // Remove orderBy temporarily to avoid index errors
          final snapshot = await _firestore!
              .collection('shops')
              .where('isApproved', isEqualTo: true)
              .get();

          if (snapshot.docs.isNotEmpty) {
            _shops = snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return data;
            }).toList();
            
            // Sort in memory after fetching
            _shops.sort((a, b) {
              final aTime = a['createdAt'] as Timestamp?;
              final bTime = b['createdAt'] as Timestamp?;
              if (aTime == null && bTime == null) return 0;
              if (aTime == null) return 1;
              if (bTime == null) return -1;
              return bTime.compareTo(aTime);
            });
            
            _error = null;
            _isLoading = false;
            notifyListeners();
            return;
          }
        } catch (e) {
          debugPrint('Firestore error loading shops: $e');
        }
      }
      
      await Future.delayed(const Duration(seconds: 1));
      _shops = List.from(sampleShops);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMyShops(String ownerId) async {
    if (ownerId.isEmpty) return;
    
    _isLoading = true;
    notifyListeners();

    try {
      if (_firestore != null) {
        try {
          // Remove orderBy temporarily to avoid index errors
          final snapshot = await _firestore!
              .collection('shops')
              .where('ownerId', isEqualTo: ownerId)
              .get();

          _myShops = snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
          
          // Sort in memory after fetching
          _myShops.sort((a, b) {
            final aTime = a['createdAt'] as Timestamp?;
            final bTime = b['createdAt'] as Timestamp?;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            return bTime.compareTo(aTime);
          });
        } catch (e) {
          debugPrint('Error loading my shops: $e');
          _myShops = sampleShops.where((shop) => shop['ownerId'] == ownerId).map((shop) {
            return Map<String, dynamic>.from(shop);
          }).toList();
        }
      } else {
        _myShops = sampleShops.where((shop) => shop['ownerId'] == ownerId).map((shop) {
          return Map<String, dynamic>.from(shop);
        }).toList();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategories() async {
    try {
      if (_firestore != null) {
        try {
          final snapshot = await _firestore!
              .collection('categories')
              .orderBy('name')
              .get();

          if (snapshot.docs.isNotEmpty) {
            _categories = snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              data['icon'] = _getIconForCategory(data['name']);
              data['color'] = _getColorForCategory(data['name']);
              return data;
            }).toList();
            notifyListeners();
            return;
          }
        } catch (e) {
          debugPrint('Firestore error loading categories: $e');
        }
      }
      
      _categories = List.from(sampleCategories);
    } catch (e) {
      debugPrint('Error loading categories: $e');
      _categories = List.from(sampleCategories);
    }
    notifyListeners();
  }

  IconData _getIconForCategory(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'electronics':
        return Icons.phone_android;
      case 'fashion':
        return Icons.checkroom;
      case 'grocery':
        return Icons.shopping_cart;
      case 'hardware':
        return Icons.build;
      case 'jewelry':
        return Icons.diamond;
      case 'spices':
        return Icons.spa;
      default:
        return Icons.category;
    }
  }

  Color _getColorForCategory(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'electronics':
        return AppColors.electronics;
      case 'fashion':
        return AppColors.clothing;
      case 'grocery':
        return AppColors.spices;
      case 'hardware':
        return AppColors.electrical;
      case 'jewelry':
        return AppColors.jewelry;
      case 'spices':
        return AppColors.spices;
      default:
        return AppColors.primary;
    }
  }

  Future<String?> addShop(Map<String, dynamic> shopData) async {
    if (_firestore == null) {
      debugPrint('Firestore not available, cannot add shop');
      return null;
    }
    
    try {
      _isLoading = true;
      notifyListeners();

      shopData['createdAt'] = FieldValue.serverTimestamp();
      shopData['updatedAt'] = FieldValue.serverTimestamp();
      shopData['isApproved'] = false;
      shopData['rating'] = 0.0;
      shopData['reviewCount'] = 0;
      shopData['views'] = 0;
      shopData['feedbackCount'] = 0;

      final docRef = await _firestore!
          .collection('shops')
          .add(shopData);

      shopData['id'] = docRef.id;
      _myShops.insert(0, Map.from(shopData));

      _isLoading = false;
      notifyListeners();
      return docRef.id;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateShop(String shopId, Map<String, dynamic> updates) async {
    if (_firestore == null) return false;
    
    try {
      _isLoading = true;
      notifyListeners();

      updates['updatedAt'] = FieldValue.serverTimestamp();
      
      await _firestore!
          .collection('shops')
          .doc(shopId)
          .update(updates);

      final shopIndex = _shops.indexWhere((s) => s['id'] == shopId);
      if (shopIndex != -1) {
        _shops[shopIndex] = {..._shops[shopIndex], ...updates};
      }
      
      final myShopIndex = _myShops.indexWhere((s) => s['id'] == shopId);
      if (myShopIndex != -1) {
        _myShops[myShopIndex] = {..._myShops[myShopIndex], ...updates};
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteShop(String shopId) async {
    if (_firestore == null) return false;
    
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore!
          .collection('shops')
          .doc(shopId)
          .delete();

      _shops.removeWhere((s) => s['id'] == shopId);
      _myShops.removeWhere((s) => s['id'] == shopId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  List<Map<String, dynamic>> getShopsByCategory(String categoryId) {
    return _shops.where((shop) => shop['categoryId'] == categoryId).toList();
  }

  Map<String, dynamic>? getShopById(String id) {
    try {
      return _shops.firstWhere((shop) => shop['id'] == id);
    } catch (e) {
      try {
        return _myShops.firstWhere((shop) => shop['id'] == id);
      } catch (e) {
        return null;
      }
    }
  }

  List<Map<String, dynamic>> searchShops(String query) {
    if (query.isEmpty) return [];
    
    final lowerQuery = query.toLowerCase();
    return _shops.where((shop) {
      final name = shop['name']?.toLowerCase() ?? '';
      final description = shop['description']?.toLowerCase() ?? '';
      final category = shop['category']?.toLowerCase() ?? '';
      return name.contains(lowerQuery) ||
             description.contains(lowerQuery) ||
             category.contains(lowerQuery);
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getPendingShops() async {
    if (_firestore == null) return [];
    
    try {
      final snapshot = await _firestore!
          .collection('shops')
          .where('isApproved', isEqualTo: false)
          .get();

      final shops = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
      
      shops.sort((a, b) {
        final aTime = a['createdAt'] as Timestamp?;
        final bTime = b['createdAt'] as Timestamp?;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });
      
      return shops;
    } catch (e) {
      debugPrint('Error loading pending shops: $e');
      return [];
    }
  }

  Future<void> incrementShopViews(String shopId) async {
    if (_firestore == null) return;
    
    try {
      await _firestore!
          .collection('shops')
          .doc(shopId)
          .update({
            'views': FieldValue.increment(1),
          });
    } catch (e) {
      debugPrint('Error incrementing views: $e');
    }
  }

  Future<void> refreshMyShops() async {
    if (_currentUserId != null && _currentUserId!.isNotEmpty) {
      await loadMyShops(_currentUserId!);
    }
    notifyListeners();
  }

  void clearShops() {
    _shops = [];
    _myShops = [];
    _error = null;
    notifyListeners();
  }
}