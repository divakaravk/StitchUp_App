# Automatic Profile Creation

## Overview

The app now automatically creates a user profile when:
1. **New user signs up** - Profile is created immediately after successful sign up
2. **Existing user signs in** - Profile is checked and created if it doesn't exist

## Implementation

### 1. Helper Method in SupabaseService

Added `ensureProfileExists()` method that:
- Checks if a profile exists for the current user
- Creates one if it doesn't exist
- Uses email prefix as default name
- Returns the profile (existing or newly created)

### 2. Login Screen Updates

The login screen now:
- **On Sign Up**: Creates profile automatically after successful registration
- **On Sign In**: Ensures profile exists (for users who might not have one)

### 3. Default Profile Values

When a profile is auto-created:
- **Name**: Email prefix (part before @)
- **Phone**: null (can be updated later)
- **ID**: User's auth ID (from Supabase Auth)

## How It Works

```dart
// After sign up or sign in
await service.ensureProfileExists();
```

This method:
1. Gets the current authenticated user
2. Checks if profile exists in database
3. If not, creates a new profile with default values
4. Returns the profile (existing or new)

## Error Handling

- If profile creation fails, the app continues normally
- User can manually create/update profile later
- Errors are shown as snackbar messages

## Future Enhancements

Consider adding:
1. **Database Trigger**: Auto-create profile on user creation (more reliable)
2. **Profile Setup Screen**: After first login, guide user to complete profile
3. **Profile Validation**: Check profile completeness and prompt for missing info

## Database Trigger Alternative

For more reliable profile creation, you could add a database trigger:

```sql
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, name)
  VALUES (NEW.id, COALESCE(NEW.raw_user_meta_data->>'name', split_part(NEW.email, '@', 1)));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
```

This ensures profile is created at the database level when a user is created in auth.users.

