# 🎨 App Logo & Splash Screen Setup Guide

## Overview
This guide will help you set up your app logo and splash screen using `assets/images/logo.png`.

## ✅ Configuration Complete

### Files Updated:
- ✅ `pubspec.yaml` - Added assets, launcher icons, and splash screen configuration
- ✅ Logo file exists at `assets/images/logo.png`

## 🚀 Quick Setup (3 Steps)

### Step 1: Install Dependencies
```bash
flutter pub get
```

This will install:
- `flutter_launcher_icons` - Generates app icons for all platforms
- `flutter_native_splash` - Generates splash screens

### Step 2: Generate App Icons
```bash
dart run flutter_launcher_icons
```

This will create app icons for:
- ✅ Android (all densities)
- ✅ iOS (all sizes)
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

**Output locations:**
- Android: `android/app/src/main/res/mipmap-*/`
- iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- Web: `web/icons/`
- Windows: `windows/runner/resources/`
- macOS: `macos/Runner/Assets.xcassets/AppIcon.appiconset/`

### Step 3: Generate Splash Screen
```bash
dart run flutter_native_splash:create
```

This will create splash screens for:
- ✅ Android (including Android 12+)
- ✅ iOS
- ✅ Web

**Output locations:**
- Android: `android/app/src/main/res/drawable*/`
- iOS: `ios/Runner/Assets.xcassets/LaunchImage.imageset/`
- Web: `web/splash/`

## 🎨 Configuration Details

### App Icon Settings
```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/images/logo.png"
  min_sdk_android: 21  # Required for adaptive icons
```

**Platforms configured:**
- Android ✅
- iOS ✅
- Web ✅
- Windows ✅
- macOS ✅
- Linux ✅

### Splash Screen Settings

#### Light Mode
- Background: White (`#FFFFFF`)
- Logo: `assets/images/logo.png`

#### Dark Mode
- Background: Dark (`#1A1A1A`)
- Logo: `assets/images/logo.png`

#### Android 12+
- Includes special splash screen for Android 12+ with icon background colors

## 📋 Complete Setup Commands

Run these commands in order:

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate app icons
dart run flutter_launcher_icons

# 3. Generate splash screens
dart run flutter_native_splash:create

# 4. Clean and rebuild
flutter clean
flutter pub get

# 5. Run the app
flutter run
```

## 🎯 Verification

### Check App Icon
1. Build and run the app
2. Exit the app
3. Check your device/emulator home screen
4. The app icon should display your logo

### Check Splash Screen
1. Completely close the app
2. Launch it fresh from the home screen
3. You should see your logo on the splash screen
4. Background should be white (light) or dark (dark mode)

## 🔧 Customization Options

### Change Splash Screen Background Color

Edit `pubspec.yaml`:
```yaml
flutter_native_splash:
  color: "#YOUR_HEX_COLOR"        # Light mode background
  color_dark: "#YOUR_HEX_COLOR"   # Dark mode background
```

Then run:
```bash
dart run flutter_native_splash:create
```

### Use Different Images

Light mode logo:
```yaml
flutter_native_splash:
  image: assets/images/logo_light.png
```

Dark mode logo:
```yaml
flutter_native_splash:
  image_dark: assets/images/logo_dark.png
```

### Adaptive Icons (Android)

For better Android adaptive icons, you can specify separate:
```yaml
flutter_launcher_icons:
  android: true
  adaptive_icon_background: "#FFFFFF"
  adaptive_icon_foreground: "assets/images/logo_foreground.png"
```

## 📱 Platform-Specific Notes

### Android
- **Min SDK**: Set to 21 for adaptive icons
- **Android 12+**: Separate splash screen configuration included
- **Icon sizes**: Automatically generated for all densities (mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi)

### iOS
- **Icon sizes**: Generated for all required sizes (20pt to 1024pt)
- **Splash screen**: Uses LaunchImage.imageset
- **Dark mode**: Automatically supported

### Web
- **Icons**: 192x192 and 512x512 generated
- **Favicon**: Generated automatically
- **Manifest**: Updated with icon references

### Desktop (Windows, macOS, Linux)
- **Icons**: Platform-specific formats generated
- **Sizes**: Appropriate resolutions for each platform

## 🎨 Logo Recommendations

For best results, your logo should be:

### App Icon
- **Size**: Minimum 1024x1024 pixels (recommended 2048x2048)
- **Format**: PNG with transparency
- **Style**: Simple, recognizable at small sizes
- **Padding**: Leave ~10-15% padding around edges
- **Background**: Transparent or solid color

### Splash Screen
- **Size**: Minimum 1242x2688 pixels
- **Format**: PNG with transparency
- **Style**: Can be more detailed than icon
- **Padding**: Center with adequate space around
- **Text**: Avoid text (may not scale well)

### Current Logo: `assets/images/logo.png`
Your logo is already configured! If you need to optimize it:

```bash
# Check logo dimensions
magick identify assets/images/logo.png

# Resize if needed (recommended 2048x2048)
magick assets/images/logo.png -resize 2048x2048 -background transparent -gravity center -extent 2048x2048 assets/images/logo.png
```

## 🐛 Troubleshooting

### Issue: Icons not generating
**Solution**: 
```bash
flutter clean
flutter pub get
dart run flutter_launcher_icons
```

### Issue: Splash screen not showing
**Solution**:
```bash
dart run flutter_native_splash:remove
dart run flutter_native_splash:create
flutter clean
flutter run
```

### Issue: Old icon still showing on device
**Solution**:
1. Uninstall the app completely
2. Reinstall: `flutter run`

### Issue: Wrong colors on splash screen
**Solution**:
1. Update colors in `pubspec.yaml`
2. Run: `dart run flutter_native_splash:create`
3. Rebuild: `flutter run`

### Issue: Logo appears stretched/pixelated
**Solution**: Use a higher resolution logo (at least 1024x1024, ideally 2048x2048)

## 📊 File Structure After Setup

```
your_project/
├── assets/
│   └── images/
│       └── logo.png ✅
├── android/
│   └── app/
│       └── src/
│           └── main/
│               └── res/
│                   ├── mipmap-hdpi/ (icons) ✨
│                   ├── mipmap-mdpi/ (icons) ✨
│                   ├── mipmap-xhdpi/ (icons) ✨
│                   ├── mipmap-xxhdpi/ (icons) ✨
│                   ├── mipmap-xxxhdpi/ (icons) ✨
│                   ├── drawable/ (splash) ✨
│                   └── drawable-v21/ (splash) ✨
├── ios/
│   └── Runner/
│       └── Assets.xcassets/
│           ├── AppIcon.appiconset/ (icons) ✨
│           └── LaunchImage.imageset/ (splash) ✨
├── web/
│   ├── icons/ (icons) ✨
│   ├── splash/ (splash) ✨
│   └── favicon.png ✨
├── windows/
│   └── runner/
│       └── resources/
│           └── app_icon.ico ✨
├── macos/
│   └── Runner/
│       └── Assets.xcassets/
│           └── AppIcon.appiconset/ ✨
└── pubspec.yaml ✅

✅ = Already configured
✨ = Generated by commands
```

## 🎉 Testing Checklist

After running all setup commands, verify:

- [ ] App icon shows on Android home screen
- [ ] App icon shows on iOS home screen
- [ ] Splash screen displays on Android (light mode)
- [ ] Splash screen displays on Android (dark mode)
- [ ] Splash screen displays on iOS (light mode)
- [ ] Splash screen displays on iOS (dark mode)
- [ ] Android 12+ splash screen works correctly
- [ ] Web favicon appears in browser tab
- [ ] Web splash screen shows while loading
- [ ] Desktop icon appears correctly (Windows/macOS/Linux)

## 📞 Common Commands Reference

```bash
# Full regeneration
dart run flutter_launcher_icons && dart run flutter_native_splash:create

# Remove splash screen
dart run flutter_native_splash:remove

# Clean and rebuild
flutter clean && flutter pub get && flutter run

# Check pubspec configuration
flutter pub deps | grep -E "(launcher_icons|native_splash)"
```

## 🚀 Production Deployment

Before releasing to production:

1. ✅ Verify all icons generated correctly
2. ✅ Test splash screen on all target platforms
3. ✅ Test both light and dark modes
4. ✅ Test on different screen sizes
5. ✅ Build release version: `flutter build apk --release`
6. ✅ Test release build on actual device

## 📚 Additional Resources

- [flutter_launcher_icons documentation](https://pub.dev/packages/flutter_launcher_icons)
- [flutter_native_splash documentation](https://pub.dev/packages/flutter_native_splash)
- [Android icon guidelines](https://developer.android.com/guide/practices/ui_guidelines/icon_design_adaptive)
- [iOS icon guidelines](https://developer.apple.com/design/human-interface-guidelines/app-icons)

---

**Ready to go!** Just run the commands in Step 2 and Step 3 above. 🎨✨
