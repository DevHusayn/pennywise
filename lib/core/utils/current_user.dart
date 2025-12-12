import 'package:firebase_auth/firebase_auth.dart';

/// Get the current Firebase user ID
/// Returns empty string if no user is logged in
String getCurrentUserId() {
  final user = FirebaseAuth.instance.currentUser;
  return user?.uid ?? '';
}
