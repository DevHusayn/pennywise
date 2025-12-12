# PennyWise Deployment Guide

## 📱 Current App Version
- **Version**: 1.0.0
- **Build Number**: 1
- **App Name**: PennyWise
- **Package**: com.elhusayn.pennywise

## 🚀 Android Deployment

### Step 1: Build Release APK/Bundle

**For Google Play Store (Recommended):**
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`

**For Direct Distribution:**
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### Step 2: Sign Your App (Required for Play Store)

You need to create a keystore file if you don't have one:

```bash
keytool -genkey -v -keystore pennywise-upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias pennywise
```

Then create `android/key.properties`:
```properties
storePassword=<your-password>
keyPassword=<your-password>
keyAlias=pennywise
storeFile=../pennywise-upload-keystore.jks
```

**IMPORTANT:** Keep your keystore file safe and never commit it to version control!

### Step 3: Upload to Google Play Store

1. Go to [Google Play Console](https://play.google.com/console)
2. Create a new app
3. Fill in app details:
   - App name: PennyWise
   - Category: Finance
   - Content rating: Everyone
4. Upload the `.aab` file
5. Fill in store listing:
   - Description
   - Screenshots (at least 2)
   - Feature graphic
   - App icon (already configured)
6. Set pricing (Free or Paid)
7. Submit for review

## 🍎 iOS Deployment

### Step 1: Build iOS Release

```bash
flutter build ios --release
```

### Step 2: Open in Xcode

```bash
open ios/Runner.xcworkspace
```

### Step 3: Configure Signing

1. Select "Runner" project
2. Go to "Signing & Capabilities"
3. Select your team
4. Ensure bundle identifier matches: `com.elhusayn.pennywise`

### Step 4: Archive and Upload

1. In Xcode: Product → Archive
2. Once archived, click "Distribute App"
3. Select "App Store Connect"
4. Follow the upload wizard
5. Go to [App Store Connect](https://appstoreconnect.apple.com)
6. Complete app listing and submit for review

## 📋 Pre-Deployment Checklist

- [x] App name set to "PennyWise"
- [x] App icon configured
- [x] Firebase configured
- [x] Email verification enabled
- [x] Multi-user data isolation
- [ ] Test on multiple devices
- [ ] Create signing key (Android)
- [ ] Prepare store listing
- [ ] Create screenshots
- [ ] Write app description
- [ ] Set privacy policy URL

## 📝 Store Listing Suggestions

### Short Description (80 characters)
"Smart budget tracker with debt management, recurring payments & AI insights"

### Full Description

**PennyWise - Your Personal Finance Companion**

Take control of your finances with PennyWise, the smart budget and debt management app designed for modern life.

**✨ Key Features:**
• 💰 Track income and expenses effortlessly
• 📊 Visual reports and insights
• 🎯 Smart budget management
• 💳 Debt tracking (IOUs & loans)
• 🔄 Recurring transaction automation
• 📈 Monthly financial reports
• 🔒 Secure with biometric authentication
• 📧 Email verification
• 🌙 Beautiful dark mode support

**Why Choose PennyWise?**
- Clean, professional interface
- Multi-user support with data isolation
- Firebase cloud sync
- AI-powered financial insights
- Category-based expense tracking
- Quick actions for common tasks

**Privacy & Security:**
Your financial data is protected with industry-standard security. Data is stored securely and synced across your devices.

Built by Elhusayn with ❤️

### Keywords
budget, finance, money, expenses, debt, tracker, savings, personal finance, budget planner, expense manager

## 🖼️ Screenshots Needed

Prepare 5-8 screenshots showing:
1. Dashboard with overview
2. Transaction list
3. Budget management
4. Debt tracking
5. Reports/charts
6. Add transaction flow
7. Settings page

Use a phone with good display and capture in portrait mode.

## 📊 Testing Before Deployment

Run these commands to ensure quality:

```bash
# Analyze code
flutter analyze

# Run tests (if you have any)
flutter test

# Build to check for errors
flutter build apk --release --verbose
```

## 🔐 Important Security Notes

1. **Never commit:**
   - `key.properties`
   - `.jks` keystore files
   - API keys or secrets

2. **Add to .gitignore:**
   ```
   android/key.properties
   *.jks
   *.keystore
   ```

3. **Keep backups:**
   - Store keystore file securely
   - Save passwords in password manager
   - Keep a copy of signing certificates

## 📱 After Deployment

1. Monitor crash reports
2. Respond to user reviews
3. Plan updates and new features
4. Track download metrics
5. Gather user feedback

## 🆙 Future Updates

To release updates, increment version in `pubspec.yaml`:

```yaml
version: 1.0.1+2  # Format: major.minor.patch+buildNumber
```

Then rebuild and upload new version to stores.

---

**Need Help?**
- Google Play: https://support.google.com/googleplay/android-developer
- App Store: https://developer.apple.com/support/app-store-connect
