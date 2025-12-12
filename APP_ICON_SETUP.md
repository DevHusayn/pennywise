# App Icon & Name Setup Guide

## ✅ App Name Updated
The app name has been changed to **PennyWise** (proper capitalization) on both Android and iOS.

## 🎨 App Icon Setup

### Current Status
- ✅ `flutter_launcher_icons` package installed
- ✅ Configuration added to `pubspec.yaml`
- ✅ `assets/icon/` directory created
- ✅ Python script ready to generate icons

### Quick Setup (3 Steps)

#### 1. Generate Icon Images
Run the Python script to create the wallet icon:

```bash
python tool/generate_icon.py
```

This will create:
- `assets/icon/app_icon.png` - Main icon (1024x1024) with green background
- `assets/icon/app_icon_foreground.png` - Foreground for Android adaptive icon

#### 2. Apply Icons to Android & iOS
Run the flutter_launcher_icons package:

```bash
flutter pub run flutter_launcher_icons
```

This automatically generates all required icon sizes for both platforms.

#### 3. Rebuild the App
```bash
flutter clean
flutter pub get
flutter run
```

Your app will now show **"PennyWise"** with the wallet icon! 🎉

## 🎨 Quick Icon Creation (Free Tools)

### Option 1: Canva (Recommended)
1. Go to canva.com
2. Create 1024x1024 design
3. Search for "piggy bank" or "money" icons
4. Design your icon with text "PW" or "PennyWise"
5. Download as PNG

### Option 2: AppIcon.co
1. Go to appicon.co
2. Upload a simple 512x512+ image
3. It generates all sizes automatically

### Option 3: Use Flutter's Default
For now, you can use a colored square with text:
- Background: Green (#4CAF50)
- Text: "PW" in white
- This is set as the adaptive icon background in the config

## 📝 Current Configuration

```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/icon/app_icon.png"
  adaptive_icon_background: "#4CAF50"  # Green background
  adaptive_icon_foreground: "assets/icon/app_icon_foreground.png"
```

## 🔍 Verify Changes

After generating icons, check:
- Android: `android/app/src/main/res/mipmap-*/ic_launcher.png`
- iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

The app name **"PennyWise"** will show under the icon on both platforms!
