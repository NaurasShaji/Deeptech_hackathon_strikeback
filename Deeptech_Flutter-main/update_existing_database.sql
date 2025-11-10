-- ============================================================================
-- UPDATE EXISTING DATABASE - ADD MISSING COLUMNS
-- ============================================================================
-- Run this script in your Supabase SQL Editor to add missing columns
-- Go to: Supabase Dashboard → SQL Editor → New Query → Paste this → Run

-- Add crypto_wallet column to profiles table
ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS crypto_wallet TEXT;

-- Add anonymous_user_id column to profiles table
ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS anonymous_user_id TEXT UNIQUE;

-- Create index for faster queries on anonymous_user_id
CREATE INDEX IF NOT EXISTS idx_profiles_anonymous_user_id 
ON public.profiles(anonymous_user_id);

-- ============================================================================
-- VERIFICATION QUERY
-- ============================================================================
-- Run this to verify the columns were added:
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'profiles'
AND table_schema = 'public'
ORDER BY ordinal_position;

-- ============================================================================
-- COMPLETE!
-- ============================================================================
-- The following columns have been added to your profiles table:
--   ✓ crypto_wallet (TEXT) - For storing cryptocurrency wallet addresses
--   ✓ anonymous_user_id (TEXT, UNIQUE) - For anonymous user identification
--
-- Your database is now ready to use with the updated Flutter app!
-- ============================================================================
