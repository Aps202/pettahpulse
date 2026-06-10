import 'package:cloud_firestore/cloud_firestore.dart';

enum UserType {
  regular,
  shopOwner,
  admin,
}

class AppUser {
  final String id;
  final String name;
  final String username;
  final String email;
  final String? phone;
  final UserType userType;
  final String? profileImageUrl;
  final bool isEmailVerified;
  final bool isAnonymous;
  final DateTime? createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.phone,
    required this.userType,
    this.profileImageUrl,
    this.isEmailVerified = false,
    this.isAnonymous = false,
    this.createdAt,
  });

  // Create from Firestore
  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      id: doc.id,
      name: data['name'] ?? '',
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'],
      userType: _stringToUserType(data['userType'] ?? 'regular'),
      profileImageUrl: data['profileImageUrl'],
      isEmailVerified: data['emailVerified'] ?? false,
      isAnonymous: data['isAnonymous'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'username': username,
      'email': email,
      'phone': phone,
      'userType': userType.toString().split('.').last,
      'profileImageUrl': profileImageUrl,
      'emailVerified': isEmailVerified,
      'isAnonymous': isAnonymous,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }

  static UserType _stringToUserType(String type) {
    switch (type.toLowerCase()) {
      case 'shopowner':
        return UserType.shopOwner;
      case 'admin':
        return UserType.admin;
      default:
        return UserType.regular;
    }
  }
}