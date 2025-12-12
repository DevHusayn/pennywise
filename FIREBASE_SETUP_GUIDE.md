# Firebase Setup Guide for PennyWise

## Overview
Your app now has comprehensive Firebase Authentication implemented with:
- ✅ Welcome screen with beautiful animations
- ✅ Sign up with full name collection
- ✅ Login with Firebase Auth (secure password handling)
- ✅ Personalized greetings based on time of day
- ✅ Biometric authentication support
- ✅ All deprecation warnings fixed

## What's Been Implemented

### 1. Authentication Flow
```
Splash Screen (2s) 
    → Welcome Screen (Get Started / I Already Have an Account)
        → Sign Up (Full Name, Email, Password) → Firebase Auth → Home
        → Login (Email, Password) → Firebase Auth → Home
```

### 2. Files Modified/Created

**New Files:**
- `lib/firebase_options.dart` - Firebase configuration (needs your credentials)

**Updated Files:**
- `lib/main.dart` - Firebase initialization
- `lib/data/models/user_model.dart` - Added fullName, uid, biometricEnabled fields
- `lib/features/auth/auth_service.dart` - Complete Firebase Auth integration
- `lib/features/auth/welcome_screen.dart` - Beautiful animated welcome page
- `lib/features/auth/sign_up_screen.dart` - Added fullName field
- `lib/features/auth/login_screen.dart` - Fixed deprecations
- `lib/features/auth/forgot_password_screen.dart` - Fixed deprecations
- `lib/features/splash/splash_screen.dart` - Routes to welcome screen
- `lib/features/home/dashboard_screen.dart` - Shows "Good Morning, [Name]!" greeting
- `lib/app/router/app_router.dart` - Added welcome route

### 3. Security Improvements
- ❌ **Before**: Passwords stored in plain text in Hive (INSECURE!)
- ✅ **After**: Firebase Auth handles password hashing/salting (SECURE!)
- Local storage (Hive) only stores non-sensitive data: uid, email, fullName, biometric preference

### 4. User Experience Features
- **Personalized Greetings**: 
  - "Good Morning, [Name]!" (5 AM - 11:59 AM)
  - "Good Afternoon, [Name]!" (12 PM - 4:59 PM)
  - "Good Evening, [Name]!" (5 PM - 8:59 PM)
  - "Good Night, [Name]!" (9 PM - 4:59 AM)
- **Smooth Animations**: Welcome, login, and signup screens have fade/slide animations
- **User-Friendly Errors**: Firebase errors are translated to readable messages

## IMPORTANT: Firebase Configuration Required

Your `firebase_options.dart` currently has placeholder values. You need to add your real Firebase credentials.

### Option A: Automatic Configuration (Recommended)

1. **Install Node.js** (if not installed):
   - Download from: https://nodejs.org/
   - Install LTS version

2. **Install Firebase CLI**:
   ```powershell
   npm install -g firebase-tools
   ```

3. **Login to Firebase**:
   ```powershell
   firebase login
   ```

4. **Configure FlutterFire**:
   ```powershell
   cd 'C:\Users\HP\PennyWise\pennywise'
   flutterfire configure --project=pennywise
   ```
   - This will auto-generate `firebase_options.dart` with real credentials
   - Select platforms: Android, iOS, Web, Windows (as needed)

### Option B: Manual Configuration

1. **Create Firebase Project**:
   - Go to: https://console.firebase.google.com/
   - Click "Add project" and follow the wizard
   - Name it "pennywise" or similar

2. **Add Android App**:
   - In Firebase Console, click "Add app" → Android
   - Package name: `com.elhusayn.pennywise` (from your `AndroidManifest.xml`)
   - Download `google-services.json` (already in your `android/app/` folder, verify it matches)

3. **Enable Authentication**:
   - Go to "Authentication" in Firebase Console
   - Click "Get Started"
   - Enable "Email/Password" sign-in method

4. **Get Configuration Values**:
   - Go to Project Settings (gear icon) → General
   - Scroll to "Your apps" → Click your Android app
   - Copy the following values:
     - API Key
     - App ID
     - Project ID
     - Messaging Sender ID

5. **Update `firebase_options.dart`**:
   - Replace all `YOUR_*` placeholders with actual values from step 4
   - Example:
     ```dart
     apiKey: 'AIzaSyB...', // Your real API key
     appId: '1:123456789:android:abc123...', // Your real App ID
     messagingSenderId: '123456789', // Your real sender ID
     projectId: 'pennywise-12345', // Your real project ID
     ```

## Testing the Implementation

### Before Testing:
1. Complete Firebase configuration (Option A or B above)
2. Run the app: `flutter run`

### Test Cases:

**1. New User Flow:**
```
1. Launch app → See "PennyWise" splash screen for 2s
2. Welcome screen → Tap "Get Started"
3. Sign Up → Enter full name, email, password → Tap "Sign Up"
4. Should navigate to dashboard
5. Check greeting: "Good Morning, [Your Name]!" (or appropriate time greeting)
```

**2. Existing User Flow:**
```
1. Welcome screen → Tap "I Already Have an Account"
2. Login → Enter email, password → Tap "Login"
3. Should navigate to dashboard with greeting
```

**3. Error Handling:**
```
- Try signup with existing email → Should show "Email already in use"
- Try login with wrong password → Should show "Invalid credentials"
- Try login with non-existent user → Should show "User not found"
```

**4. Password Reset:**
```
- Login screen → Tap "Forgot Password?"
- Enter email → Should receive password reset email
```

## Next Steps (Optional Enhancements)

### 1. Biometric Authentication
Currently, the biometric flag is stored but not fully integrated. To add:
- After successful login, check `user.biometricEnabled`
- If enabled, show `BiometricLockScreen` before navigating to home
- Add settings page to toggle biometric preference

### 2. Profile Management
- Add screen for users to edit their full name
- Add option to change email/password
- Add profile photo support (requires Firebase Storage)

### 3. Email Verification
In `auth_service.dart`, uncomment email verification:
```dart
// await userCredential.user?.sendEmailVerification();
```

### 4. Offline Support
Current implementation:
- Firebase Auth requires internet for login/signup
- User data cached in Hive for offline access
- Consider adding connectivity check and offline error messages

## Troubleshooting

### Issue: "FirebaseCommandException: Firebase CLI not installed"
**Solution**: Install Node.js and Firebase CLI (see Option A above)

### Issue: "PlatformException: Firebase not initialized"
**Solution**: Verify `firebase_options.dart` has real credentials, not placeholders

### Issue: "Email already in use" when testing
**Solution**: Use different email or delete test users from Firebase Console → Authentication

### Issue: Build errors after changes
**Solution**: 
```powershell
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: Greeting not showing user name
**Solution**: Verify user signed up with full name field filled. Old users won't have names.

## Code Structure

### AuthService Methods:
```dart
// Sign up new user
signUp({email, password, fullName}) → UserModel

// Login existing user
login(email, password) → UserModel

// Get current user data from Hive
getCurrentUserData() → UserModel?

// Toggle biometric preference
toggleBiometric(bool enabled)

// Password reset
sendPasswordResetEmail(email)

// Logout
signOut()
```

### UserModel Fields:
```dart
uid: String              // Firebase User ID
email: String           // User email
fullName: String        // User's display name
biometricEnabled: bool  // Whether biometric auth is enabled
createdAt: DateTime     // Account creation timestamp
```

## Security Notes

✅ **What's Secure:**
- Passwords are hashed and stored in Firebase (not visible to you)
- Firebase Auth uses industry-standard security
- Local Hive storage only has non-sensitive data

❌ **Important Warnings:**
- Never commit `firebase_options.dart` to public repositories (add to `.gitignore` if not already)
- Your `google-services.json` is in the repo - this is normal for public apps
- Always use HTTPS for production (Firebase handles this)

## Support

If you encounter issues:
1. Check Firebase Console → Authentication → Users (should see registered users)
2. Check Firebase Console → Authentication → Sign-in method (Email/Password should be enabled)
3. Review Flutter logs: `flutter run -v` for detailed error messages
4. Verify `google-services.json` matches your Firebase project

---

**Built by Elhusayn** 🚀
**PennyWise - Smart Budget & Debt Manager**
