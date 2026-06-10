import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:pettah_pulse/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  debugPrint('🚀 Starting app initialization...');

  // ✅ Safe initialization that won't throw duplicate errors
  try {
    // Check if already initialized
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      debugPrint('✅ Firebase initialized successfully');
      debugPrint('✅ Project: ${Firebase.app().options.projectId}');
    } else {
      debugPrint('ℹ️ Firebase already initialized (${Firebase.apps.first.name}) - skipping');
    }
  } on FirebaseException catch (e) {
    // Specifically catch and ignore duplicate-app errors
    if (e.code == 'duplicate-app') {
      debugPrint('⚠️ Firebase already initialized (duplicate ignored)');
    } else {
      debugPrint('❌ Firebase error: ${e.code} - ${e.message}');
      rethrow;
    }
  } catch (e) {
    debugPrint('❌ Unexpected error: $e');
    // Don't rethrow - let the app try to run anyway
  }

  runApp(const MyApp());
}