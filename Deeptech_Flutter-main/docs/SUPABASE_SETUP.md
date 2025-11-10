# Supabase Setup Guide

This guide will walk you through setting up Supabase backend for the Strikeback application.

## Prerequisites

- A Supabase account (free tier is sufficient to get started)
- Flutter development environment set up
- Basic understanding of SQL and authentication concepts

## Step 1: Create a Supabase Project

1. Visit [Supabase](https://supabase.com) and sign up or log in
2. Click "New Project" on your dashboard
3. Fill in the project details:
   - **Name**: Choose a name for your project (e.g., "strikeback-app")
   - **Database Password**: Create a strong password (save this securely!)
   - **Region**: Choose the region closest to your users
4. Click "Create new project" and wait for the setup to complete (1-2 minutes)

## Step 2: Get Your API Credentials

Once your project is ready:

1. Go to **Project Settings** (gear icon in the sidebar)
2. Navigate to **API** section
3. You'll find two important values:
   - **Project URL**: Something like `https://xxxxxxxxxxxxx.supabase.co`
   - **anon/public key**: A long JWT token starting with `eyJ...`

## Step 3: Configure Your Flutter App

1. Copy the `.env.example` file to `.env` in your project root:
   ```bash
   cp .env.example .env
   ```

2. Open the `.env` file and add your credentials:
   ```env
   SUPABASE_URL=https://your-project-id.supabase.co
   SUPABASE_ANON_KEY=your-actual-anon-key-here
   ```

3. **Important**: Never commit the `.env` file to version control. It's already added to `.gitignore`.

## Step 4: Set Up Authentication

### Enable Email Authentication

1. In your Supabase dashboard, go to **Authentication** > **Providers**
2. Enable **Email** provider
3. Configure email settings:
   - **Enable email confirmations**: Toggle based on your needs
   - **Secure email change**: Recommended to enable
   - **Enable email OTP**: Optional, but adds extra security

### Configure Email Templates (Optional)

1. Go to **Authentication** > **Email Templates**
2. Customize the templates for:
   - Confirm signup
   - Magic Link
   - Reset password
   - Change email address

### Configure Site URL

1. Go to **Authentication** > **URL Configuration**
2. Set your **Site URL** (for development: `http://localhost:3000` or your Flutter app URL)
3. Add **Redirect URLs** for OAuth flows if needed

## Step 5: Set Up Database Tables

See [DATABASE_SCHEMA.md](./DATABASE_SCHEMA.md) for detailed schema setup instructions.

### Basic User Profile Table

Create a `profiles` table to store additional user information:

```sql
-- Create profiles table
CREATE TABLE public.profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT,
  display_name TEXT,
  avatar_url TEXT,
  phone_number TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Create policy: Users can view their own profile
CREATE POLICY "Users can view own profile"
  ON public.profiles
  FOR SELECT
  USING (auth.uid() = id);

-- Create policy: Users can update their own profile
CREATE POLICY "Users can update own profile"
  ON public.profiles
  FOR UPDATE
  USING (auth.uid() = id);

-- Create policy: Users can insert their own profile
CREATE POLICY "Users can insert own profile"
  ON public.profiles
  FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Create function to automatically create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, display_name)
  VALUES (
    NEW.id,
    NEW.email,
    NEW.raw_user_meta_data->>'display_name'
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create trigger to call function on new user signup
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();
```

## Step 6: Test Your Setup

1. Run your Flutter app:
   ```bash
   flutter run
   ```

2. Try signing up with a new account:
   - Navigate to the signup screen (`/signup` route)
   - Enter your details
   - Submit the form

3. Check your Supabase dashboard:
   - Go to **Authentication** > **Users**
   - You should see your new user listed
   - Check the **Table Editor** > **profiles** to see the profile created

4. Try signing in:
   - Navigate to the login screen (`/supabase_login` route)
   - Use your credentials
   - You should be authenticated successfully

## Step 7: Enable Real-time (Optional)

If you want to use real-time features:

1. Go to **Database** > **Replication**
2. Select the tables you want to enable real-time for
3. Toggle on the tables in the replication list

## Security Best Practices

### Row Level Security (RLS)

Always enable RLS on your tables:

```sql
ALTER TABLE your_table_name ENABLE ROW LEVEL SECURITY;
```

Create appropriate policies:

```sql
-- Example: Users can only read their own data
CREATE POLICY "Users can view own data"
  ON your_table_name
  FOR SELECT
  USING (auth.uid() = user_id);

-- Example: Users can only insert their own data
CREATE POLICY "Users can insert own data"
  ON your_table_name
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);
```

### API Keys

- **Never** commit your API keys to version control
- Use the `anon` key for client-side code
- Store the `service_role` key securely (server-side only)
- Rotate keys if they're ever compromised

### Environment Variables

- Always use `.env` files for sensitive data
- Different `.env` files for different environments (dev, staging, production)
- Document required environment variables in `.env.example`

## Troubleshooting

### "SUPABASE_URL is not set in .env file"

- Make sure you created the `.env` file (not just `.env.example`)
- Check that the file is in the project root directory
- Verify the variable names match exactly (case-sensitive)

### "Sign up failed: Invalid email or password"

- Check that email authentication is enabled in Supabase
- Verify your password meets the minimum requirements (6+ characters)
- Check if email confirmation is required in your auth settings

### "Failed to initialize Supabase"

- Verify your API credentials are correct
- Check your internet connection
- Make sure the Supabase URL format is correct (should start with `https://`)

### Real-time subscriptions not working

- Ensure real-time is enabled for your tables in Database > Replication
- Check that your RLS policies allow the subscription
- Verify your table and schema names are correct

## Additional Resources

- [Supabase Documentation](https://supabase.com/docs)
- [Supabase Flutter Documentation](https://supabase.com/docs/reference/dart/introduction)
- [Row Level Security Guide](https://supabase.com/docs/guides/auth/row-level-security)
- [Authentication Guide](https://supabase.com/docs/guides/auth)

## Next Steps

1. Review [DATABASE_SCHEMA.md](./DATABASE_SCHEMA.md) for application-specific schema
2. Customize authentication flow for your needs
3. Set up additional OAuth providers (Google, Apple, etc.)
4. Configure storage buckets if you need file uploads
5. Set up database backups and monitoring
