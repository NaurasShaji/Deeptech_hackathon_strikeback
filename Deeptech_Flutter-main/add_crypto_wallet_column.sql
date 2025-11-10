-- ============================================================================
-- ADD CRYPTO WALLET COLUMN TO PROFILES TABLE
-- ============================================================================
-- Run this SQL in your Supabase SQL Editor to add crypto wallet support
-- Go to: Supabase Dashboard → SQL Editor → New Query → Paste this → Run

-- Add crypto_wallet column if it doesn't exist
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_schema = 'public' 
    AND table_name = 'profiles' 
    AND column_name = 'crypto_wallet'
  ) THEN
    ALTER TABLE public.profiles ADD COLUMN crypto_wallet TEXT;
    RAISE NOTICE 'Column crypto_wallet added to profiles table';
  ELSE
    RAISE NOTICE 'Column crypto_wallet already exists in profiles table';
  END IF;
END $$;

-- ============================================================================
-- COLUMN ADDED!
-- ============================================================================
-- Users can now add their cryptocurrency wallet address to receive rewards
-- The rewards system will use this wallet address to send USDT payments
-- ============================================================================
