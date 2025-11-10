# Anonymous User ID Implementation Guide

## ✅ What Was Implemented

The anonymous user ID feature has been successfully added to your Flutter app! This allows users to maintain privacy while still having a unique identifier for tracking reports and activity.

## 🔧 Changes Made

### 1. **Database Schema** (`setup_database.sql`)
Added `anonymous_user_id` column to the `profiles` table:
```sql
ALTER TABLE public.profiles 
ADD COLUMN anonymous_user_id TEXT UNIQUE;

CREATE INDEX idx_profiles_anonymous_user_id ON public.profiles(anonymous_user_id);
```

### 2. **User Model** (`lib/models/user_model.dart`)
- Added `anonymousUserId` field to store the generated hash
- Updated `fromJson()`, `toJson()`, `fromSupabaseUser()`, and `copyWith()` methods
- Anonymous ID is now part of the user data model

### 3. **Account Creation** (`lib/screens/create_account_screen.dart`)
- Integrated with `AuthService` for Supabase authentication
- Integrated with `DatabaseService` for profile updates
- Generates unique anonymous ID using SHA256 hash of email
- Stores the anonymous ID in the user's profile after signup
- Added proper error handling and user feedback

## 📋 Setup Instructions

### Step 1: Update Your Database

**If you're setting up a new database:**
- Run the complete `setup_database.sql` file (it already includes the anonymous_user_id column)

**If you already have an existing database:**
- Run the `add_anonymous_user_id.sql` file to add the column without affecting existing data

### Step 2: Test the Feature

1. **Run your Flutter app:**
   ```powershell
   flutter run
   ```

2. **Create a new account:**
   - Enter name, email, and password
   - Click "Sign Up"
   - The app will:
     - Create a user in Supabase Auth
     - Generate an anonymous user ID
     - Store it in the profiles table

3. **Verify in Supabase Dashboard:**
   - Go to Table Editor → profiles
   - Check that your new user has an `anonymous_user_id` value

## 🎯 How It Works

### Anonymous ID Generation
```dart
String _generateUserId(String email) {
  const secret = "your_secret_salt_key";
  final bytes = utf8.encode(email.trim().toLowerCase() + secret);
  final digest = sha256.convert(bytes);
  return digest.toString().substring(0, 16); // First 16 characters
}
```

**Example:**
- Email: `user@example.com`
- Generated ID: `a3f2b7c8d1e4f5g6`

### Data Flow
1. User fills out registration form
2. App calls `AuthService.signUp()` with email & password
3. Supabase creates auth user and triggers profile creation
4. App generates anonymous_user_id from email
5. App updates profile with anonymous_user_id and display_name
6. User can now be identified by anonymous ID instead of email

## 🔒 Privacy Benefits

### Before:
- Admin sees: `john.doe@gmail.com` submitted a report
- Email is exposed everywhere

### After:
- Admin sees: `a3f2b7c8d1e4f5g6` submitted a report
- Email stays private (only for login)
- User is still traceable for legitimate purposes

## 💡 Usage Examples

### Display Anonymous ID Instead of Email

**In Reports List:**
```dart
Text('Reporter: ${report['anonymous_user_id'] ?? 'Anonymous'}')
```

**In Profile Screen:**
```dart
Text('Your ID: ${user.anonymousUserId}')
```

**In Admin Panel:**
```dart
ListView.builder(
  itemBuilder: (context, index) {
    final user = users[index];
    return ListTile(
      title: Text(user['display_name'] ?? 'User'),
      subtitle: Text('ID: ${user['anonymous_user_id']}'),
      // Email is hidden from admin view
    );
  },
)
```

## 🔄 Benefits of This Implementation

✅ **Privacy-First:** Email is only used for authentication  
✅ **Traceable:** Admin can still track user activity by anonymous ID  
✅ **Reversible:** Email is stored securely, can be revealed if legally required  
✅ **User-Friendly:** Users can recover accounts via email  
✅ **Secure:** Uses Supabase Auth for password hashing and session management  
✅ **Consistent:** Same ID generated every time from same email (deterministic hash)  

## 🛠️ Customization Options

### Change ID Length
Edit the `_generateUserId()` method:
```dart
return digest.toString().substring(0, 12); // Shorter: 12 characters
return digest.toString();                   // Full hash: 64 characters
```

### Change Secret Salt
Update the secret in `_generateUserId()`:
```dart
const secret = "your_custom_secret_key_here";
```

### Make ID Truly Random
Replace the hash with a random UUID:
```dart
import 'package:uuid/uuid.dart';

String _generateUserId(String email) {
  return const Uuid().v4().substring(0, 16);
}
```

## 📊 Database Query Examples

**Find user by anonymous ID:**
```dart
final user = await DatabaseService().getById(
  table: 'profiles',
  id: anonymousUserId,
  idColumn: 'anonymous_user_id',
);
```

**Get all reports by anonymous user:**
```dart
final reports = await DatabaseService().query(
  table: 'drug_reports',
  filters: {'anonymous_user_id': anonymousUserId},
);
```

## 🐛 Troubleshooting

### "Profile not found" error
- The database trigger creates the profile automatically
- If it fails, check that the `handle_new_user()` function exists in your database

### "Duplicate key violation" error
- Each anonymous_user_id must be unique
- This shouldn't happen with SHA256 hash unless the same email signs up twice

### Anonymous ID is null
- Check that the profile update succeeded
- Verify the database has the `anonymous_user_id` column
- Check console logs for any errors during signup

## 🎉 Next Steps

1. **Update your report submission** to include anonymous_user_id
2. **Modify admin panels** to display anonymous IDs instead of emails
3. **Update privacy policy** to explain how user data is handled
4. **Consider displaying** the anonymous ID to users in their profile

## 📝 Files Modified

- ✅ `setup_database.sql` - Added anonymous_user_id column
- ✅ `add_anonymous_user_id.sql` - Migration script for existing databases
- ✅ `lib/models/user_model.dart` - Added anonymousUserId field
- ✅ `lib/screens/create_account_screen.dart` - Implemented ID generation and storage

---

**Need help?** Check the inline comments in the code for more details!
