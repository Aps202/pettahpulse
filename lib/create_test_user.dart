// lib/create_test_user.dart
import 'package:flutter/foundation.dart'; // Add this import for debugPrint
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TestUserCreator {
  static Future<void> createTestUser() async {
    try {
      // Test credentials
      const String email = 'testuser@example.com'; // Use const instead of final
      const String password = 'password123'; // Use const instead of final
      const String name = 'Test User'; // Use const instead of final
      
      debugPrint('🧪 Creating test user: $email');
      
      // Create user in Firebase Auth
      UserCredential result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      User? user = result.user;
      if (user != null) {
        // Update display name
        await user.updateDisplayName(name);
        
        // Save to Firestore
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': name,
          'email': email,
          'phone': '0771234567',
          'userType': 'regular',
          'createdAt': FieldValue.serverTimestamp(),
        });
        
        debugPrint('✅ Test user created successfully!');
        debugPrint('📧 Email: $email');
        debugPrint('🔑 Password: $password');
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        debugPrint('ℹ️ Test user already exists. You can login with:');
        debugPrint('📧 Email: testuser@example.com');
        debugPrint('🔑 Password: password123');
      } else {
        debugPrint('❌ Error creating test user: ${e.message}');
      }
    } catch (e) {
      debugPrint('❌ Unexpected error: $e');
    }
  }
}