-- Quick Database Check Query
-- Run this in Supabase SQL Editor to verify tables exist

-- Check if tables exist
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name IN ('profiles', 'drug_reports', 'report_comments', 'hotspots', 'notifications')
ORDER BY table_name;

-- Check if any users exist
SELECT count(*) as user_count FROM auth.users;

-- Check if any profiles exist
SELECT count(*) as profile_count FROM public.profiles;

-- Check RLS is enabled
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN ('profiles', 'drug_reports', 'report_comments', 'hotspots', 'notifications');
