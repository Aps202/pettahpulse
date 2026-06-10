// lib/test_firebase.dart
import 'package:flutter/foundation.dart'; // Add this import for debugPrint
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseTester {
  static Future<void> testAll() async {
    debugPrint('🧪 Starting Firebase tests...');
    
    // Test 1: Check Firebase Auth
    try {
      debugPrint('🧪 Test 1: Checking Firebase Auth...');
      final auth = FirebaseAuth.instance;
      debugPrint('✅ Firebase Auth instance obtained');
      
      // Try to create a test user (will be deleted immediately)
      final testEmail = 'test${DateTime.now().millisecondsSinceEpoch}@test.com';
      debugPrint('🧪 Creating test user: $testEmail');
      
      try {
        UserCredential result = await auth.createUserWithEmailAndPassword(
          email: testEmail,
          password: 'test123456',
        );
        debugPrint('✅ Test user created successfully: ${result.user?.uid}');
        
        // Delete the test user
        await result.user?.delete();
        debugPrint('✅ Test user deleted');
      } catch (e) {
        debugPrint('❌ Failed to create test user: $e');
      }
      
    } catch (e) {
      debugPrint('❌ Firebase Auth test failed: $e');
    }
    
    // Test 2: Check Firestore
    try {
      debugPrint('🧪 Test 2: Checking Firestore...');
      final firestore = FirebaseFirestore.instance;
      debugPrint('✅ Firestore instance obtained');
      
      // Try to write a test document
      try {
        await firestore.collection('test').doc('test').set({
          'timestamp': FieldValue.serverTimestamp(),
          'message': 'test',
        });
        debugPrint('✅ Firestore write successful');
        
        // Delete test document
        await firestore.collection('test').doc('test').delete();
        debugPrint('✅ Test document deleted');
      } catch (e) {
        debugPrint('❌ Firestore write failed: $e');
      }
      
    } catch (e) {
      debugPrint('❌ Firestore test failed: $e');
    }
    
    debugPrint('🧪 Firebase tests completed');
  }
}