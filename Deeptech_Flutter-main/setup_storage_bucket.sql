-- ============================================================================
-- SUPABASE STORAGE SETUP - IMAGE UPLOADS
-- ============================================================================
-- Run this script to set up image storage for drug reports
-- Go to: Supabase Dashboard → SQL Editor → New Query → Paste this → Run

-- ============================================================================
-- STEP 1: CREATE STORAGE BUCKET
-- ============================================================================
-- First, create the bucket through the Supabase Dashboard UI:
-- 1. Go to Storage section in left sidebar
-- 2. Click "Create a new bucket"
-- 3. Name: report-images
-- 4. Public bucket: YES (check the box)
-- 5. Click "Create bucket"

-- If you want to create it via SQL (requires superuser):
/*
INSERT INTO storage.buckets (id, name, public)
VALUES ('report-images', 'report-images', true)
ON CONFLICT (id) DO NOTHING;
*/

-- ============================================================================
-- STEP 2: STORAGE POLICIES
-- ============================================================================

-- Policy 1: Allow authenticated users to upload images
DROP POLICY IF EXISTS "Authenticated users can upload images" ON storage.objects;
CREATE POLICY "Authenticated users can upload images"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'report-images'
  );

-- Policy 2: Allow public read access to images
DROP POLICY IF EXISTS "Public read access to images" ON storage.objects;
CREATE POLICY "Public read access to images"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'report-images');

-- Policy 3: Users can update their own images
DROP POLICY IF EXISTS "Users can update own images" ON storage.objects;
CREATE POLICY "Users can update own images"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (
    bucket_id = 'report-images' AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

-- Policy 4: Users can delete their own images
DROP POLICY IF EXISTS "Users can delete own images" ON storage.objects;
CREATE POLICY "Users can delete own images"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'report-images' AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

-- ============================================================================
-- STEP 3: ADD INCIDENT_DATE COLUMN (if not exists)
-- ============================================================================
-- The describe_case_screen uses incident_date but the table might not have it

ALTER TABLE public.drug_reports 
ADD COLUMN IF NOT EXISTS incident_date TIMESTAMP WITH TIME ZONE;

-- ============================================================================
-- VERIFICATION
-- ============================================================================
-- Check if the policies were created successfully:
SELECT 
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd
FROM pg_policies
WHERE schemaname = 'storage'
  AND tablename = 'objects'
  AND policyname LIKE '%images%';

-- Check drug_reports columns:
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'drug_reports'
  AND table_schema = 'public'
ORDER BY ordinal_position;

-- ============================================================================
-- SETUP COMPLETE!
-- ============================================================================
-- Storage bucket 'report-images' is ready with the following policies:
--   ✓ Authenticated users can upload images
--   ✓ Public read access (for viewing reports)
--   ✓ Users can update their own images
--   ✓ Users can delete their own images
--
-- File organization:
--   reports/{user_id}_{timestamp}_{index}.jpg
--
-- Example URL:
--   https://your-project.supabase.co/storage/v1/object/public/report-images/reports/abc123_1699999999_0.jpg
--
-- Next steps:
--   1. Test image upload from Flutter app
--   2. Check Storage section in Supabase Dashboard
--   3. Verify images appear in 'report-images' bucket
-- ============================================================================
