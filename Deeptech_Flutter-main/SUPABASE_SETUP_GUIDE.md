# Supabase Setup Guide for Strikeback

This guide will walk you through setting up Supabase for your Flutter application.

## Step 1: Create a Supabase Account

1. Go to [https://supabase.com](https://supabase.com)
2. Click **"Start your project"** or **"Sign Up"**
3. Sign up with your GitHub account or email

## Step 2: Create a New Project

1. Once logged in, click **"New Project"**
2. Fill in the project details:
   - **Name**: `strikeback` (or any name you prefer)
   - **Database Password**: Choose a strong password (save this!)
   - **Region**: Select the region closest to your users
   - **Pricing Plan**: Select "Free" for development
3. Click **"Create new project"**
4. Wait for the project to be set up (takes 1-2 minutes)

## Step 3: Get Your API Credentials

1. In your Supabase project dashboard, click on **"Settings"** (gear icon) in the left sidebar
2. Click on **"API"** under Project Settings
3. You'll see two important values:
   - **Project URL**: Looks like `https://xxxxxxxxxxxxx.supabase.co`
   - **anon public key**: A long string starting with `eyJ...`

## Step 4: Update Your .env File

1. Open the `.env` file in the root of your project
2. Replace the placeholder values with your actual credentials:

```bash
SUPABASE_URL=https://xxxxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...your-actual-key
```

3. Save the file

## Step 5: Set Up Your Database Tables

### Option A: Using Supabase Dashboard (Recommended for beginners)

1. In your Supabase dashboard, click **"Table Editor"** in the left sidebar
2. Click **"Create a new table"**

#### Create the `users` table:
- **Name**: `users`
- Enable RLS (Row Level Security)
- Columns:
  - `id` (uuid) - Primary Key, Default: `gen_random_uuid()`
  - `email` (text) - Unique
  - `username` (text) - Unique
  - `full_name` (text)
  - `role` (text) - Default: `'user'`
  - `created_at` (timestamptz) - Default: `now()`
  - `updated_at` (timestamptz) - Default: `now()`

#### Create the `drug_reports` table:
- **Name**: `drug_reports`
- Enable RLS (Row Level Security)
- Columns:
  - `id` (uuid) - Primary Key, Default: `gen_random_uuid()`
  - `user_id` (uuid) - Foreign Key to `users.id`
  - `encrypted_username` (text)
  - `location` (text)
  - `description` (text)
  - `latitude` (float8)
  - `longitude` (float8)
  - `status` (text) - Default: `'Pending'`
  - `report_date` (timestamptz) - Default: `now()`
  - `created_at` (timestamptz) - Default: `now()`
  - `updated_at` (timestamptz) - Default: `now()`

### Option B: Using SQL (Advanced)

1. Click on **"SQL Editor"** in the left sidebar
2. Click **"New query"**
3. Copy and paste the SQL from `docs/DATABASE_SCHEMA.md`
4. Click **"Run"**

## Step 6: Set Up Row Level Security (RLS) Policies

### For `users` table:

```sql
-- Allow users to read their own data
CREATE POLICY "Users can view own data"
ON users FOR SELECT
USING (auth.uid() = id);

-- Allow users to update their own data
CREATE POLICY "Users can update own data"
ON users FOR UPDATE
USING (auth.uid() = id);

-- Allow insert during signup
CREATE POLICY "Enable insert for authenticated users"
ON users FOR INSERT
WITH CHECK (auth.uid() = id);
```

### For `drug_reports` table:

```sql
-- Allow anyone to insert reports (anonymous reporting)
CREATE POLICY "Enable insert for all users"
ON drug_reports FOR INSERT
WITH CHECK (true);

-- Allow authenticated users to view all reports
CREATE POLICY "Enable read for authenticated users"
ON drug_reports FOR SELECT
USING (auth.role() = 'authenticated');

-- Only admins can update reports
CREATE POLICY "Enable update for admins only"
ON drug_reports FOR UPDATE
USING (
  EXISTS (
    SELECT 1 FROM users 
    WHERE users.id = auth.uid() 
    AND users.role = 'admin'
  )
);
```

## Step 7: Set Up Authentication

1. In Supabase dashboard, click **"Authentication"** in the left sidebar
2. Click **"Providers"**
3. Make sure **"Email"** is enabled (it's enabled by default)
4. Optional: Configure other providers (Google, GitHub, etc.)

### Email Settings (Optional but Recommended):
1. Go to **"Authentication"** → **"Email Templates"**
2. Customize the confirmation and recovery email templates

## Step 8: Test Your Connection

1. Run your Flutter app:
```bash
flutter run -d chrome
# or
flutter run -d edge
```

2. The app should now start without the `.env` error

## Step 9: Create Your First Admin User (Optional)

After the app is running:

1. Sign up with an email through the app
2. Go to your Supabase dashboard → **"Table Editor"** → **"users"**
3. Find your user and change the `role` column from `'user'` to `'admin'`

## Troubleshooting

### Error: "No file or variants found for asset: .env"
- Make sure the `.env` file exists in the root directory
- Check that `pubspec.yaml` has `.env` listed under assets
- Run `flutter clean` and `flutter pub get`

### Error: "SUPABASE_URL is not set in .env file"
- Double-check your `.env` file has the correct format
- Make sure there are no extra spaces or quotes around the values
- The file should be exactly named `.env` (not `.env.txt`)

### Connection Issues
- Verify your Supabase URL and anon key are correct
- Check your internet connection
- Make sure your Supabase project is active (not paused)

### RLS Errors
- Make sure Row Level Security policies are set up
- Check that your policies match your use case
- You can temporarily disable RLS for testing (not recommended for production)

## Next Steps

1. ✅ Set up your Supabase project
2. ✅ Configure your `.env` file
3. ✅ Create database tables
4. ✅ Set up RLS policies
5. ✅ Test authentication
6. 📝 Build your features!

## Useful Links

- [Supabase Documentation](https://supabase.com/docs)
- [Flutter & Supabase Guide](https://supabase.com/docs/guides/getting-started/tutorials/with-flutter)
- [Row Level Security](https://supabase.com/docs/guides/auth/row-level-security)
- [Database Schema Reference](./docs/DATABASE_SCHEMA.md)

## Support

If you encounter any issues:
1. Check the Supabase logs in your dashboard
2. Review the error messages in your Flutter console
3. Refer to the troubleshooting section above
