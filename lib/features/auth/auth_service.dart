import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:pennywise/data/models/user_model.dart';

class AuthService {
  // Lazy initialization - only access FirebaseAuth when methods are called
  FirebaseAuth get _auth => FirebaseAuth.instance;

  // Get current user
  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (e) {
      return null;
    }
  }

  // Stream of auth state changes
  Stream<User?> get authStateChanges {
    try {
      return _auth.authStateChanges();
    } catch (e) {
      return Stream.value(null);
    }
  }

  // Sign up with Firebase Auth and store user data in Hive
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String userName,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Send email verification
      await userCredential.user!.sendEmailVerification();

      final user = UserModel(
        uid: userCredential.user!.uid,
        email: email,
        fullName: fullName,
        userName: userName,
        biometricEnabled: false,
        createdAt: DateTime.now(),
      );

      // Store user data locally in Hive
      final box = Hive.box<UserModel>('users');
      await box.put(user.uid, user);

      // Update Firebase display name
      await userCredential.user!.updateDisplayName(fullName);

      return user;
    } catch (e) {
      throw Exception(_getErrorMessage(e.toString()));
    }
  }

  // Helper to get email from username
  String? _getEmailFromUsername(String usernameOrEmail) {
    // If it contains @, it's already an email
    if (usernameOrEmail.contains('@')) {
      return usernameOrEmail;
    }

    // Look up email from username in Hive
    final box = Hive.box<UserModel>('users');
    for (var user in box.values) {
      if (user.userName?.toLowerCase() == usernameOrEmail.toLowerCase()) {
        return user.email;
      }
    }

    // If not found, return the input (might be email without proper format)
    return usernameOrEmail;
  }

  // Login with Firebase Auth (supports email or username)
  Future<UserModel> login(String emailOrUsername, String password) async {
    try {
      // Convert username to email if needed
      final email = _getEmailFromUsername(emailOrUsername) ?? emailOrUsername;

      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Get user data from Hive or create if doesn't exist
      final box = Hive.box<UserModel>('users');
      var user = box.get(userCredential.user!.uid);

      if (user == null) {
        // For existing users without local data, create with fallback name
        final displayName = userCredential.user!.displayName;
        final fallbackName =
            email.split('@').first; // Use email prefix as fallback

        user = UserModel(
          uid: userCredential.user!.uid,
          email: email,
          fullName: displayName ?? fallbackName,
          userName: fallbackName, // Use email prefix as username fallback
          biometricEnabled: false,
          createdAt: DateTime.now(),
        );
        await box.put(user.uid, user);
      } else if (user.userName == null || user.userName!.isEmpty) {
        // Migration: Update existing users without userName
        final fallbackName = email.split('@').first;
        user = UserModel(
          uid: user.uid,
          email: user.email,
          fullName: user.fullName,
          userName: fallbackName,
          biometricEnabled: user.biometricEnabled,
          createdAt: user.createdAt,
        );
        await box.put(user.uid, user);
      }

      return user;
    } catch (e) {
      throw Exception(_getErrorMessage(e.toString()));
    }
  }

  // Get current user data from Hive
  UserModel? getCurrentUserData() {
    final user = currentUser;
    if (user == null) return null;

    final box = Hive.box<UserModel>('users');
    return box.get(user.uid);
  }

  // Enable/disable biometric authentication
  Future<void> toggleBiometric(bool enabled) async {
    final userData = getCurrentUserData();
    if (userData == null) return;

    final updatedUser = UserModel(
      uid: userData.uid,
      email: userData.email,
      fullName: userData.fullName,
      userName: userData.userName,
      biometricEnabled: enabled,
      createdAt: userData.createdAt,
    );

    final box = Hive.box<UserModel>('users');
    await box.put(userData.uid, updatedUser);
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Clear all local data (for testing/reset purposes)
  Future<void> clearAllLocalData() async {
    try {
      // Close and delete all Hive boxes
      await Hive.box<UserModel>('users').clear();
      await Hive.box('transactions').clear();
      await Hive.box('debts').clear();
      await Hive.box('budgets').clear();
      await Hive.box('recurringTransactions').clear();
    } catch (e) {
      // Ignore errors if boxes don't exist
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception(_getErrorMessage(e.toString()));
    }
  }

  String _getErrorMessage(String error) {
    if (error.contains('email-already-in-use')) {
      return 'This email is already registered';
    } else if (error.contains('invalid-email')) {
      return 'Invalid email address';
    } else if (error.contains('weak-password')) {
      return 'Password should be at least 6 characters';
    } else if (error.contains('user-not-found')) {
      return 'No user found with this email';
    } else if (error.contains('wrong-password')) {
      return 'Incorrect password';
    } else if (error.contains('invalid-credential')) {
      return 'Invalid email or password';
    }
    return 'An error occurred. Please try again';
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final currentUserProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});
