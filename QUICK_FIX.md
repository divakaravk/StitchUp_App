# Quick Fix Guide

## The Issue

You're seeing errors because:
1. Dependencies haven't been installed
2. Generated code files (Freezed) don't exist yet

## Solution - Run These Commands

### Step 1: Install Dependencies
```bash
flutter pub get
```

### Step 2: Generate Code Files
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This will generate all the `.freezed.dart` and `.g.dart` files needed.

### Step 3: Verify
After running the commands, the errors should disappear. If you still see errors, try:

```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

## What These Commands Do

1. **`flutter pub get`**: Downloads and installs all packages from `pubspec.yaml`
2. **`build_runner`**: Generates code for:
   - Freezed models (immutable classes)
   - JSON serialization code
   - All the `_$ClassNameFromJson` methods

## Expected Output

After running `build_runner`, you should see files like:
- `lib/domain/models/profile.freezed.dart`
- `lib/domain/models/profile.g.dart`
- `lib/domain/models/customer.freezed.dart`
- `lib/domain/models/customer.g.dart`
- ... and so on for all models

## If Build Runner Fails

If you get errors during code generation:

1. **Check Dart SDK version**: Should be ^3.9.2
   ```bash
   dart --version
   ```

2. **Update dependencies**:
   ```bash
   flutter pub upgrade
   ```

3. **Clean and rebuild**:
   ```bash
   flutter clean
   flutter pub get
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

## Common Errors

### Error: "Target of URI doesn't exist"
- **Cause**: Generated files don't exist
- **Fix**: Run `build_runner` (Step 2 above)

### Error: "Package not found"
- **Cause**: Dependencies not installed
- **Fix**: Run `flutter pub get` (Step 1 above)

### Error: "The method 'toJson' isn't defined"
- **Cause**: Generated files missing
- **Fix**: Run `build_runner` (Step 2 above)

## After Fixing

Once the code is generated, you should be able to:
- Run the app: `flutter run`
- See no linter errors
- Build successfully

## Next Steps

After fixing the build issues:
1. Configure Supabase in `lib/core/config/app_config.dart`
2. Run the SQL migration in Supabase
3. Start using the app!

