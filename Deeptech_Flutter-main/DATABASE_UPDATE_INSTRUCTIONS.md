# 🚀 Complete Supabase Setup Guide

## Current Status
Your Supabase database is missing the following columns that the Flutter app needs:
- ❌ `crypto_wallet` - For storing cryptocurrency wallet addresses
- ❌ `anonymous_user_id` - For anonymous user identification

## 📋 What You Need To Do

### **Step 1: Update Your Supabase Database**

1. **Go to Supabase Dashboard**
   - Open: https://supabase.com
   - Sign in to your account
   - Select your project

2. **Open SQL Editor**
   - Click on the **SQL Editor** icon (looks like `</>`) in the left sidebar
   - Click **New Query**

3. **Run the Update Script**
   - Open the file: `update_existing_database.sql`
   - Copy ALL the content
   - Paste it into the SQL Editor
   - Click **Run** button (or press Ctrl+Enter)
   - You should see: "Success. No rows returned"

4. **Verify the Changes**
   - The verification query at the end will show all columns in the profiles table
   - Confirm you see `crypto_wallet` and `anonymous_user_id` in the results

### **Step 2: Verify Your .env File Exists**

Make sure you have a `.env` file in the root folder with your Supabase credentials:

```bash
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
```

**Don't have these?** See `HOW_TO_GET_SUPABASE_CREDENTIALS.md` for instructions.

### **Step 3: Test Your Flutter App**

```powershell
flutter run
```

Try creating a new account to verify everything works!

---

## 🔍 Detailed SQL Script Explanation

The `update_existing_database.sql` script does the following:

### 1. Adds crypto_wallet Column
```sql
ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS crypto_wallet TEXT;
```
- Allows users to store their cryptocurrency wallet addresses
- Used for the rewards system
- Optional field (can be NULL)

### 2. Adds anonymous_user_id Column
```sql
ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS anonymous_user_id TEXT UNIQUE;
```
- Stores a unique hash generated from the user's email
- Used to identify users without exposing their email
- UNIQUE constraint ensures no duplicates
- Optional field (can be NULL for users created before this update)

### 3. Creates Index
```sql
CREATE INDEX IF NOT EXISTS idx_profiles_anonymous_user_id 
ON public.profiles(anonymous_user_id);
```
- Makes database queries faster when searching by anonymous_user_id
- Improves performance for admin panels and reports

---

## 🎯 What Each Column Does

| Column | Purpose | Example Value | Required? |
|--------|---------|---------------|-----------|
| `id` | User's unique ID (from Supabase Auth) | `a1b2c3d4-...` | ✅ Yes |
| `email` | User's email (for login) | `user@example.com` | ✅ Yes |
| `display_name` | User's display name | `John Doe` | ❌ No |
| `avatar_url` | Profile picture URL | `https://...` | ❌ No |
| `phone_number` | User's phone number | `+1234567890` | ❌ No |
| `crypto_wallet` | Cryptocurrency wallet address | `0x742d35Cc...` | ❌ No |
| `anonymous_user_id` | Generated hash for anonymity | `a3f2b7c8d1e4f5g6` | ❌ No |
| `role` | User's role | `user`, `admin`, `police` | ✅ Yes (default: `user`) |
| `created_at` | Account creation timestamp | `2025-11-09 18:30:00` | ✅ Yes (auto) |
| `updated_at` | Last update timestamp | `2025-11-09 18:30:00` | ✅ Yes (auto) |

---

## 🔄 If You Want to Start Fresh

If you want to delete everything and start over:

### ⚠️ WARNING: This will DELETE ALL your data!

1. **Drop All Tables** (in Supabase SQL Editor):
```sql
DROP TABLE IF EXISTS public.notifications CASCADE;
DROP TABLE IF EXISTS public.report_comments CASCADE;
DROP TABLE IF EXISTS public.hotspots CASCADE;
DROP TABLE IF EXISTS public.drug_reports CASCADE;
DROP TABLE IF EXISTS public.profiles CASCADE;
```

2. **Run the Complete Setup Script**
   - Open `setup_database.sql`
   - Copy ALL the content
   - Paste into SQL Editor
   - Click Run

---

## ✅ Verification Checklist

After running the update script, verify:

- [ ] SQL script ran without errors
- [ ] Verification query shows `crypto_wallet` column
- [ ] Verification query shows `anonymous_user_id` column
- [ ] `.env` file exists with Supabase credentials
- [ ] `flutter run` works without database errors
- [ ] Can create a new account successfully
- [ ] New accounts have `anonymous_user_id` populated

---

## 🐛 Troubleshooting

### "column already exists" Error
✅ This is fine! It means the column was already there. The script uses `IF NOT EXISTS` to safely skip existing columns.

### "relation 'public.profiles' does not exist" Error
❌ Your profiles table doesn't exist. Run the complete `setup_database.sql` instead.

### "permission denied" Error
❌ You may not have the right permissions. Make sure you're the project owner or have admin access.

### App crashes with "null" error for anonymous_user_id
✅ This is expected for users created BEFORE the update. The app handles this gracefully.
- New users will automatically get an anonymous_user_id
- Old users can be migrated with a data migration script if needed

---

## 📊 Current vs Updated Schema

### Before (Your Current Database):
```sql
profiles (
  id,
  email,
  display_name,
  avatar_url,
  phone_number,
  role,
  created_at,
  updated_at
)
```

### After (Updated Database):
```sql
profiles (
  id,
  email,
  display_name,
  avatar_url,
  phone_number,
  crypto_wallet,        -- ✨ NEW
  anonymous_user_id,    -- ✨ NEW
  role,
  created_at,
  updated_at
)
```

---

## 🎉 Next Steps After Database Update

1. **Test Account Creation**
   ```powershell
   flutter run
   ```
   - Create a new account
   - Check console logs for "Generated Anonymous User ID"
   - Verify in Supabase Dashboard → Table Editor → profiles

2. **Update Other Features** (optional)
   - Add crypto wallet input in profile screen
   - Display anonymous ID in user profile
   - Use anonymous ID in reports instead of email

3. **Set Up Storage** (if you need image uploads)
   - See the comments at the end of `setup_database.sql`
   - Create a `report-images` bucket in Supabase Storage

---

## 📞 Need Help?

- Check `ANONYMOUS_USER_ID_GUIDE.md` for detailed anonymous ID documentation
- Check `HOW_TO_GET_SUPABASE_CREDENTIALS.md` for credential setup
- Check inline comments in `setup_database.sql` for database schema details

---

**Ready to update?** Open Supabase SQL Editor and run `update_existing_database.sql`! 🚀
