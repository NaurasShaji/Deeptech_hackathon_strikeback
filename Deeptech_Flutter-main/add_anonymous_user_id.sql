-- ============================================================================
-- ADD ANONYMOUS USER ID SUPPORT
-- ============================================================================
-- Run this script in your Supabase SQL Editor if you already have the database set up
-- This adds support for anonymous user IDs without affecting existing data
-- Go to: Supabase Dashboard → SQL Editor → New Query → Paste this → Run

-- Add anonymous_user_id column to profiles table
ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS anonymous_user_id TEXT UNIQUE;

-- Create index for faster queries
CREATE INDEX IF NOT EXISTS idx_profiles_anonymous_user_id 
ON public.profiles(anonymous_user_id);

-- ============================================================================
-- COMPLETE!
-- ============================================================================
-- The anonymous_user_id column has been added to your profiles table.
-- Now you can:
--   1. Store generated user IDs during account creation
--   2. Display anonymous IDs instead of emails in admin panels
--   3. Keep email private for authentication only
-- ============================================================================
