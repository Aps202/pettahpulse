import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
// Remove unused import: import 'package:image_picker/image_picker.dart';
import 'dart:io';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collections
  static const String shopsCollection = 'shops';
  static const String categoriesCollection = 'categories';

  // Initialize Firebase
  static Future<void> initialize() async {
    await Firebase.initializeApp();
  }

  // ==================== SHOP MANAGEMENT ====================

  // Add new shop
  Future<String> addShop({
    required String shopName,
    required String ownerId,
    required String ownerName,
    required String category,
    required String categoryId,
    required String description,
    required String address,
    required String phone,
    required String email,
    required double latitude,
    required double longitude,
    required List<String> items,
    required double minPrice,
    required double maxPrice,
    File? imageFile,
  }) async {
    try {
      String imageUrl = '';
      
      if (imageFile != null) {
        imageUrl = await uploadShopImage(imageFile, shopName);
      }

      DocumentReference docRef = await _firestore.collection(shopsCollection).add({
        'name': shopName,
        'ownerId': ownerId,
        'ownerName': ownerName,
        'category': category,
        'categoryId': categoryId,
        'description': description,
        'address': address,
        'phone': phone,
        'email': email,
        'latitude': latitude,
        'longitude': longitude,
        'items': items,
        'minPrice': minPrice,
        'maxPrice': maxPrice,
        'imageUrl': imageUrl,
        'rating': 0.0,
        'reviewCount': 0,
        'isApproved': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add shop: $e');
    }
  }

  // Get shops by category
  Stream<QuerySnapshot> getShopsByCategory(String categoryId) {
    return _firestore
        .collection(shopsCollection)
        .where('categoryId', isEqualTo: categoryId)
        .where('isApproved', isEqualTo: true)
        .snapshots();
  }

  // Get all approved shops
  Stream<QuerySnapshot> getAllShops() {
    return _firestore
        .collection(shopsCollection)
        .where('isApproved', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Get shops by owner
  Stream<QuerySnapshot> getShopsByOwner(String ownerId) {
    return _firestore
        .collection(shopsCollection)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots();
  }

  // Upload shop image
  Future<String> uploadShopImage(File imageFile, String shopName) async {
    try {
      String fileName = 'shops/${DateTime.now().millisecondsSinceEpoch}_$shopName.jpg';
      Reference ref = _storage.ref().child(fileName);
      UploadTask uploadTask = ref.putFile(imageFile);
      TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  // Get all categories
  Stream<QuerySnapshot> getCategories() {
    return _firestore.collection(categoriesCollection).orderBy('name').snapshots();
  }
}