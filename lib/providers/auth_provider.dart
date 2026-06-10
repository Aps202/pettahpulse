import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pettah_pulse/models/user_model.dart';

enum VerificationStatus {
  notVerified,
  emailVerified,
  phoneVerified,
  fullyVerified,
}

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _firebaseUser;
  AppUser? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isAnonymous = false;
  String? _verificationId;
  String? _phoneNumber;
  VerificationStatus _verificationStatus = VerificationStatus.notVerified;

  // Getters
  User? get firebaseUser => _firebaseUser;
  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _firebaseUser != null;
  bool get isAnonymous => _isAnonymous;
  String get userId => _firebaseUser?.uid ?? '';
  String get userEmail => _firebaseUser?.email ?? '';
  String get userName =>
      _currentUser?.name ?? _firebaseUser?.displayName ?? 'User';
  String get username => _currentUser?.username ?? '';
  UserType get userType => _currentUser?.userType ?? UserType.regular;
  bool get isEmailVerified => _firebaseUser?.emailVerified ?? false;
  String? get phoneNumber => _phoneNumber;
  VerificationStatus get verificationStatus => _verificationStatus;

  bool get isShopOwner =>
      isAuthenticated && !isAnonymous && userType == UserType.shopOwner;
  bool get isAdmin =>
      isAuthenticated && !isAnonymous && userType == UserType.admin;
  bool get isRegularUser =>
      isAuthenticated && !isAnonymous && userType == UserType.regular;
  bool get canAddShops => isAuthenticated && !isAnonymous;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    _firebaseUser = _auth.currentUser;
    if (_firebaseUser != null) {
      await _loadUserData();
      _updateVerificationStatus();
    }
    notifyListeners();
  }

  void _updateVerificationStatus() {
    if (_firebaseUser != null) {
      if (_firebaseUser!.emailVerified &&
          _phoneNumber != null &&
          _phoneNumber!.isNotEmpty) {
        _verificationStatus = VerificationStatus.fullyVerified;
      } else if (_firebaseUser!.emailVerified) {
        _verificationStatus = VerificationStatus.emailVerified;
      } else if (_phoneNumber != null && _phoneNumber!.isNotEmpty) {
        _verificationStatus = VerificationStatus.phoneVerified;
      } else {
        _verificationStatus = VerificationStatus.notVerified;
      }
    }
  }

  Future<void> _loadUserData() async {
    if (_firebaseUser == null) return;

    try {
      _isAnonymous = _firebaseUser!.isAnonymous;
      if (!_isAnonymous) {
        final doc =
            await _firestore.collection('users').doc(_firebaseUser!.uid).get();
        if (doc.exists) {
          _currentUser = AppUser.fromFirestore(doc);
          _phoneNumber = _currentUser?.phone;
          debugPrint(
              '✅ User loaded: ${_currentUser?.name}, Type: ${_currentUser?.userType}');
        } else {
          debugPrint('⚠️ User document not found for: ${_firebaseUser!.uid}');
        }
      }
    } catch (e) {
      debugPrint('❌ Error loading user data: $e');
    }
  }

  Future<void> refreshUserData() async {
    await _loadUserData();
    notifyListeners();
  }

  // ==================== LOGIN ====================
  Future<bool> login(String usernameOrEmail, String password) async {
    debugPrint('🔐 Login attempt: $usernameOrEmail');
    _setLoading(true);
    _error = null;

    try {
      String email;
      if (usernameOrEmail.contains('@')) {
        email = usernameOrEmail.trim();
      } else {
        final querySnapshot = await _firestore
            .collection('users')
            .where('username', isEqualTo: usernameOrEmail.toLowerCase())
            .limit(1)
            .get();

        if (querySnapshot.docs.isEmpty) {
          _error = 'Username not found.';
          _setLoading(false);
          return false;
        }
        email = querySnapshot.docs.first.data()['email'];
      }

      final result = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      _firebaseUser = result.user;

      if (_firebaseUser != null) {
        await _loadUserData();
        _isAnonymous = false;
        _updateVerificationStatus();
        _setLoading(false);
        notifyListeners();
        return true;
      }

      _error = 'Login failed.';
      _setLoading(false);
      return false;
    } on FirebaseAuthException catch (e) {
      _error = _getFirebaseErrorMessage(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = 'An unexpected error occurred.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> loginWithEmail(String email, String password) async {
    return await login(email, password);
  }

  Future<bool> loginWithUsername(String username, String password) async {
    return await login(username, password);
  }

  // ==================== REGISTER ====================
  Future<bool> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String phone,
    required String accountType,
  }) async {
    debugPrint('🔐 Register attempt: $username, $email');
    _setLoading(true);
    _error = null;

    try {
      final usernameCheck = await _firestore
          .collection('users')
          .where('username', isEqualTo: username.toLowerCase())
          .limit(1)
          .get();
      if (usernameCheck.docs.isNotEmpty) {
        _error = 'Username already taken';
        _setLoading(false);
        return false;
      }

      final emailCheck = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.toLowerCase())
          .limit(1)
          .get();
      if (emailCheck.docs.isNotEmpty) {
        _error = 'Email already registered';
        _setLoading(false);
        return false;
      }

      final result = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      _firebaseUser = result.user;

      if (_firebaseUser != null) {
        await _firebaseUser!.updateDisplayName(name);

        UserType userType;
        if (accountType == 'shopOwner') {
          userType = UserType.shopOwner;
        } else if (accountType == 'admin') {
          userType = UserType.admin;
        } else {
          userType = UserType.regular;
        }

        _currentUser = AppUser(
          id: _firebaseUser!.uid,
          name: name,
          username: username.toLowerCase(),
          email: email.toLowerCase(),
          phone: phone,
          userType: userType,
          createdAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(_firebaseUser!.uid)
            .set(_currentUser!.toMap());
        _phoneNumber = phone;
        _isAnonymous = false;
        _updateVerificationStatus();
        _setLoading(false);
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _error = _getFirebaseErrorMessage(e.code);
    } catch (e) {
      _error = 'An unexpected error occurred';
    }

    _setLoading(false);
    return false;
  }

  // ==================== ANONYMOUS LOGIN ====================
  Future<bool> signInAnonymously() async {
    debugPrint('🔐 Anonymous login');
    _setLoading(true);
    _error = null;

    try {
      final result = await _auth.signInAnonymously();
      _firebaseUser = result.user;
      _isAnonymous = true;
      _currentUser = null;
      _updateVerificationStatus();
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Anonymous login failed';
      _setLoading(false);
      return false;
    }
  }

  // ==================== EMAIL VERIFICATION ====================
  Future<bool> sendEmailVerification() async {
    debugPrint('📧 Sending email verification');
    _setLoading(true);
    _error = null;

    try {
      User? user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        debugPrint('✅ Email verification sent');
        _setLoading(false);
        return true;
      }
      _setLoading(false);
      return false;
    } catch (e) {
      debugPrint('❌ Error: $e');
      _error = 'Failed to send verification email.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> checkEmailVerification() async {
    debugPrint('🔍 Checking email verification');

    try {
      User? user = _auth.currentUser;
      if (user != null) {
        await user.reload();
        user = _auth.currentUser;

        if (user!.emailVerified) {
          debugPrint('✅ Email verified');
          await _firestore.collection('users').doc(user.uid).update({
            'emailVerified': true,
          });
          _updateVerificationStatus();
          notifyListeners();
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint('❌ Error: $e');
      return false;
    }
  }

  // ==================== PHONE VERIFICATION ====================
  Future<bool> sendPhoneOTP(String phoneNumber) async {
    debugPrint('📱 Sending OTP to: $phoneNumber');
    _setLoading(true);
    _error = null;

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _linkPhoneCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('❌ Failed: ${e.message}');
          _error = 'Verification failed: ${e.message}';
          _setLoading(false);
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('✅ OTP sent');
          _verificationId = verificationId;
          _setLoading(false);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
      return true;
    } catch (e) {
      debugPrint('❌ Error: $e');
      _error = 'Failed to send OTP.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> verifyPhoneOTP(String smsCode) async {
    debugPrint('🔐 Verifying OTP');
    _setLoading(true);
    _error = null;

    try {
      if (_verificationId == null) {
        _error = 'No verification in progress.';
        _setLoading(false);
        return false;
      }

      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: smsCode,
      );

      return await _linkPhoneCredential(credential);
    } catch (e) {
      debugPrint('❌ Error: $e');
      _error = 'Invalid OTP. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> resendOTP(String phoneNumber) async {
    debugPrint('🔄 Resending OTP');
    return await sendPhoneOTP(phoneNumber);
  }

  Future<bool> _linkPhoneCredential(PhoneAuthCredential credential) async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        await user.linkWithCredential(credential);
        debugPrint('✅ Phone linked');

        await _firestore.collection('users').doc(user.uid).update({
          'phoneVerified': true,
          'phone': user.phoneNumber,
        });

        _phoneNumber = user.phoneNumber;
        _updateVerificationStatus();
        notifyListeners();
        _setLoading(false);
        return true;
      }
    } catch (e) {
      debugPrint('❌ Error: $e');
      _error = 'Failed to verify phone.';
    }
    _setLoading(false);
    return false;
  }

  // ==================== PASSWORD RESET ====================
  Future<bool> resetPassword(String email) async {
    debugPrint('🔐 Password reset for: $email');
    _setLoading(true);
    _error = null;

    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      debugPrint('✅ Reset email sent');
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Error: ${e.code}');
      if (e.code == 'user-not-found') {
        _error = 'No user found with this email address.';
      } else if (e.code == 'invalid-email') {
        _error = 'Invalid email address.';
      } else {
        _error = 'Password reset failed: ${e.message}';
      }
      _setLoading(false);
      return false;
    } catch (e) {
      _error = 'An unexpected error occurred.';
      _setLoading(false);
      return false;
    }
  }

  // ==================== LOGOUT ====================
  Future<void> logout() async {
    debugPrint('🔐 Logout');
    _setLoading(true);
    try {
      await _auth.signOut();
      _firebaseUser = null;
      _currentUser = null;
      _isAnonymous = false;
      _error = null;
      _verificationId = null;
      _phoneNumber = null;
      _verificationStatus = VerificationStatus.notVerified;
    } catch (e) {
      debugPrint('❌ Error: $e');
    }
    _setLoading(false);
    notifyListeners();
  }

  // ==================== HELPERS ====================
  String _getFirebaseErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email already registered.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'user-not-found':
        return 'User not found.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      default:
        return 'Login failed.';
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
