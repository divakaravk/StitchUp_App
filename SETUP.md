# Setup Guide - StitchUp Tailoring Management App

## Quick Start

### 1. Supabase Setup

1. Go to [supabase.com](https://supabase.com) and create a new project
2. Wait for the project to be fully provisioned
3. Go to **SQL Editor** in your Supabase dashboard
4. Copy the entire contents of `supabase/migrations/001_initial_schema.sql`
5. Paste and run it in the SQL Editor
6. Verify all tables, policies, and views are created

### 2. Get Supabase Credentials

1. In Supabase dashboard, go to **Settings** → **API**
2. Copy your **Project URL**
3. Copy your **anon/public** key

### 3. Configure Flutter App

1. Open `lib/core/config/app_config.dart`
2. Replace the placeholders:
   ```dart
   static const String supabaseUrl = 'https://your-project.supabase.co';
   static const String supabaseAnonKey = 'your-anon-key-here';
   ```

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Generate Code

The app uses Freezed for models. Generate the required files:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This will generate:
- `*.freezed.dart` files for all models
- `*.g.dart` files for JSON serialization

### 6. Run the App

```bash
flutter run
```

## First Time Setup

1. **Sign Up**: Create a new account using email/password
2. **Profile**: The app will create a profile automatically
3. **Add Customer**: Tap the + button to add your first customer
4. **Add Measurement**: Select a customer → Add Measurement
5. **Create Order**: Swipe on a customer → Add Work

## Testing the App

### Test Customer Management
- Add a customer
- Single tap to view details
- Double tap to edit
- Swipe right to add work (order)

### Test Measurements
- Go to Customer Details
- Tap "Add Measurement"
- Select measurement type (CHUDI, BLOUSE, MAXI)
- Fill in the form dynamically generated
- Save

### Test Orders
- Swipe on a customer → Add Work
- Or go to Orders tab → Add Order
- Set order date and delivery date
- Add remarks

### Test Reports
- Go to Dashboard
- View order summary
- View payment summary
- View customer reports

### Test Settings
- Go to Settings
- Toggle dark mode
- Change primary color
- Settings sync automatically

## Troubleshooting

### Build Runner Errors

If you see errors about missing `.freezed.dart` or `.g.dart` files:

```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Supabase Connection Errors

1. Verify your URL and key in `app_config.dart`
2. Check Supabase project is active
3. Verify RLS policies are enabled
4. Check Supabase logs for errors

### RLS Policy Issues

If you can't see your data:
1. Go to Supabase → Authentication → Policies
2. Verify all tables have RLS enabled
3. Check policies use `auth.uid()` correctly

### Date Format Issues

The app uses `DateTime` objects. Supabase returns ISO 8601 strings which are automatically converted.

## Database Verification

Run this query in Supabase SQL Editor to verify setup:

```sql
-- Check tables
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public';

-- Check RLS is enabled
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public';

-- Check policies
SELECT schemaname, tablename, policyname 
FROM pg_policies 
WHERE schemaname = 'public';
```

## Next Steps

1. Customize colors in Settings
2. Add more customers
3. Create orders and track payments
4. View reports in Dashboard
5. Explore all features!

## Support

For issues:
1. Check Supabase logs
2. Check Flutter console output
3. Verify all migrations ran successfully
4. Ensure RLS policies are correct

