# 🎨 Logo Setup - Quick Reference

## ⚡ 3-Step Setup

### 1️⃣ Install Dependencies
```bash
flutter pub get
```

### 2️⃣ Generate App Icons
```bash
dart run flutter_launcher_icons
```

### 3️⃣ Generate Splash Screen
```bash
dart run flutter_native_splash:create
```

## ✅ What's Configured

| Platform | App Icon | Splash Screen |
|----------|----------|---------------|
| Android  | ✅       | ✅            |
| iOS      | ✅       | ✅            |
| Web      | ✅       | ✅            |
| Windows  | ✅       | ➖            |
| macOS    | ✅       | ➖            |
| Linux    | ✅       | ➖            |

## 🎨 Colors

| Mode  | Background | Logo |
|-------|------------|------|
| Light | #FFFFFF (White) | assets/images/logo.png |
| Dark  | #1A1A1A (Dark) | assets/images/logo.png |

## 📝 One-Line Setup
```bash
flutter pub get && dart run flutter_launcher_icons && dart run flutter_native_splash:create && flutter clean && flutter run
```

## 🔄 Update Logo

1. Replace `assets/images/logo.png`
2. Run:
```bash
dart run flutter_launcher_icons && dart run flutter_native_splash:create
```
3. Clean & rebuild:
```bash
flutter clean && flutter run
```

## 🐛 Quick Fixes

### Icons not updating?
```bash
flutter clean
rm -rf build/
flutter pub get
dart run flutter_launcher_icons
flutter run
```

### Splash not showing?
```bash
dart run flutter_native_splash:remove
dart run flutter_native_splash:create
flutter clean
flutter run
```

### Old icon on device?
1. Uninstall app completely
2. Run: `flutter run`

## 📏 Logo Requirements

| Purpose | Min Size | Recommended | Format |
|---------|----------|-------------|--------|
| App Icon | 1024x1024 | 2048x2048 | PNG |
| Splash | 1242x2688 | 2048x2048 | PNG |

**Tips:**
- Use transparent background
- Leave 10-15% padding around logo
- Keep design simple for small sizes
- Test on actual devices

## 📂 Generated Files

```
android/app/src/main/res/
  ├── mipmap-*/ic_launcher.png (icons)
  └── drawable*/launch_background.xml (splash)

ios/Runner/Assets.xcassets/
  ├── AppIcon.appiconset/ (icons)
  └── LaunchImage.imageset/ (splash)

web/
  ├── icons/Icon-*.png
  ├── favicon.png
  └── splash/
```

## ✅ Verification

1. Build app: `flutter run`
2. Check home screen icon
3. Close app completely  
4. Relaunch from home screen
5. Verify splash screen appears

---

**Need more details?** See `LOGO_SETUP_GUIDE.md`
