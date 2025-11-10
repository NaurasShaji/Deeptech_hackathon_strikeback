-- ============================================================================
-- STRIKEBACK DATABASE SETUP - QUICK START
-- ============================================================================
-- Run this script in your Supabase SQL Editor to set up all tables and policies
-- Go to: Supabase Dashboard → SQL Editor → New Query → Paste this → Run

-- ============================================================================
-- 1. PROFILES TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT NOT NULL,
  display_name TEXT,
  avatar_url TEXT,
  phone_number TEXT,
  crypto_wallet TEXT,
  anonymous_user_id TEXT UNIQUE,
  role TEXT DEFAULT 'user' CHECK (role IN ('user', 'admin', 'police')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_profiles_email ON public.profiles(email);
CREATE INDEX IF NOT EXISTS idx_profiles_role ON public.profiles(role);
CREATE INDEX IF NOT EXISTS idx_profiles_anonymous_user_id ON public.profiles(anonymous_user_id);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public profiles are viewable by everyone" ON public.profiles;
CREATE POLICY "Public profiles are viewable by everyone"
  ON public.profiles FOR SELECT
  USING (true);

DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;
CREATE POLICY "Users can insert own profile"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- ============================================================================
-- 2. DRUG REPORTS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.drug_reports (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  drug_type TEXT,
  severity TEXT DEFAULT 'medium' CHECK (severity IN ('low', 'medium', 'high', 'critical')),
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'investigating', 'resolved', 'closed')),
  
  -- Location data
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  address TEXT,
  city TEXT,
  state TEXT,
  country TEXT,
  
  -- Media
  image_urls TEXT[],
  
  -- Metadata
  is_anonymous BOOLEAN DEFAULT false,
  is_verified BOOLEAN DEFAULT false,
  verified_by UUID REFERENCES auth.users(id),
  verified_at TIMESTAMP WITH TIME ZONE,
  
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_drug_reports_user_id ON public.drug_reports(user_id);
CREATE INDEX IF NOT EXISTS idx_drug_reports_status ON public.drug_reports(status);
CREATE INDEX IF NOT EXISTS idx_drug_reports_severity ON public.drug_reports(severity);
CREATE INDEX IF NOT EXISTS idx_drug_reports_created_at ON public.drug_reports(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_drug_reports_location ON public.drug_reports(latitude, longitude);

ALTER TABLE public.drug_reports ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Reports are viewable by authenticated users" ON public.drug_reports;
CREATE POLICY "Reports are viewable by authenticated users"
  ON public.drug_reports FOR SELECT
  USING (
    auth.role() = 'authenticated' OR 
    NOT is_anonymous
  );

DROP POLICY IF EXISTS "Users can create reports" ON public.drug_reports;
CREATE POLICY "Users can create reports"
  ON public.drug_reports FOR INSERT
  WITH CHECK (auth.uid() = user_id OR is_anonymous = true);

DROP POLICY IF EXISTS "Users can update own reports" ON public.drug_reports;
CREATE POLICY "Users can update own reports"
  ON public.drug_reports FOR UPDATE
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Admins can update any report" ON public.drug_reports;
CREATE POLICY "Admins can update any report"
  ON public.drug_reports FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'police')
    )
  );

-- ============================================================================
-- 3. REPORT COMMENTS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.report_comments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  report_id UUID REFERENCES public.drug_reports(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  comment TEXT NOT NULL,
  is_official BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_report_comments_report_id ON public.report_comments(report_id);
CREATE INDEX IF NOT EXISTS idx_report_comments_user_id ON public.report_comments(user_id);
CREATE INDEX IF NOT EXISTS idx_report_comments_created_at ON public.report_comments(created_at DESC);

ALTER TABLE public.report_comments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Comments are viewable by everyone" ON public.report_comments;
CREATE POLICY "Comments are viewable by everyone"
  ON public.report_comments FOR SELECT
  USING (true);

DROP POLICY IF EXISTS "Authenticated users can create comments" ON public.report_comments;
CREATE POLICY "Authenticated users can create comments"
  ON public.report_comments FOR INSERT
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own comments" ON public.report_comments;
CREATE POLICY "Users can update own comments"
  ON public.report_comments FOR UPDATE
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete own comments" ON public.report_comments;
CREATE POLICY "Users can delete own comments"
  ON public.report_comments FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================================================
-- 4. HOTSPOTS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.hotspots (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  latitude DECIMAL(10, 8) NOT NULL,
  longitude DECIMAL(11, 8) NOT NULL,
  radius INTEGER DEFAULT 500,
  report_count INTEGER DEFAULT 0,
  severity_level TEXT DEFAULT 'medium' CHECK (severity_level IN ('low', 'medium', 'high', 'critical')),
  is_active BOOLEAN DEFAULT true,
  created_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_hotspots_location ON public.hotspots(latitude, longitude);
CREATE INDEX IF NOT EXISTS idx_hotspots_active ON public.hotspots(is_active);

ALTER TABLE public.hotspots ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Hotspots are viewable by everyone" ON public.hotspots;
CREATE POLICY "Hotspots are viewable by everyone"
  ON public.hotspots FOR SELECT
  USING (is_active = true);

DROP POLICY IF EXISTS "Only admins can manage hotspots" ON public.hotspots;
CREATE POLICY "Only admins can manage hotspots"
  ON public.hotspots FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

-- ============================================================================
-- 5. NOTIFICATIONS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  type TEXT DEFAULT 'info' CHECK (type IN ('info', 'warning', 'alert', 'success')),
  is_read BOOLEAN DEFAULT false,
  related_report_id UUID REFERENCES public.drug_reports(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON public.notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON public.notifications(is_read);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON public.notifications(created_at DESC);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view own notifications" ON public.notifications;
CREATE POLICY "Users can view own notifications"
  ON public.notifications FOR SELECT
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own notifications" ON public.notifications;
CREATE POLICY "Users can update own notifications"
  ON public.notifications FOR UPDATE
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "System can create notifications" ON public.notifications;
CREATE POLICY "System can create notifications"
  ON public.notifications FOR INSERT
  WITH CHECK (true);

-- ============================================================================
-- 6. HELPER FUNCTIONS
-- ============================================================================

-- Update timestamp function
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply update triggers
DROP TRIGGER IF EXISTS on_profile_updated ON public.profiles;
CREATE TRIGGER on_profile_updated
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS on_drug_report_updated ON public.drug_reports;
CREATE TRIGGER on_drug_report_updated
  BEFORE UPDATE ON public.drug_reports
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS on_comment_updated ON public.report_comments;
CREATE TRIGGER on_comment_updated
  BEFORE UPDATE ON public.report_comments
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS on_hotspot_updated ON public.hotspots;
CREATE TRIGGER on_hotspot_updated
  BEFORE UPDATE ON public.hotspots
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

-- Function to create profile on user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, display_name)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'display_name', NEW.email)
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- Distance calculation function (Haversine formula)
CREATE OR REPLACE FUNCTION public.calculate_distance(
  lat1 DECIMAL,
  lon1 DECIMAL,
  lat2 DECIMAL,
  lon2 DECIMAL
)
RETURNS DECIMAL AS $$
DECLARE
  r DECIMAL := 6371;
  dlat DECIMAL;
  dlon DECIMAL;
  a DECIMAL;
  c DECIMAL;
BEGIN
  dlat := RADIANS(lat2 - lat1);
  dlon := RADIANS(lon2 - lon1);
  
  a := SIN(dlat/2) * SIN(dlat/2) +
       COS(RADIANS(lat1)) * COS(RADIANS(lat2)) *
       SIN(dlon/2) * SIN(dlon/2);
  
  c := 2 * ATAN2(SQRT(a), SQRT(1-a));
  
  RETURN r * c * 1000;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- ============================================================================
-- 7. STORAGE BUCKETS (Run separately in Storage section)
-- ============================================================================

-- To create storage buckets, go to Supabase Dashboard → Storage → New Bucket
-- Bucket name: report-images
-- Public: true

-- Then apply these policies in SQL Editor:
/*
CREATE POLICY "Authenticated users can upload images"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'report-images' AND
    auth.role() = 'authenticated'
  );

CREATE POLICY "Public read access to images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'report-images');

CREATE POLICY "Users can update own images"
  ON storage.objects FOR UPDATE
  USING (
    bucket_id = 'report-images' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can delete own images"
  ON storage.objects FOR DELETE
  USING (
    bucket_id = 'report-images' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );
*/

-- ============================================================================
-- SETUP COMPLETE!
-- ============================================================================
-- You can now test your connection from the Flutter app
-- Tables created:
--   ✓ profiles
--   ✓ drug_reports  
--   ✓ report_comments
--   ✓ hotspots
--   ✓ notifications
--
-- Next steps:
--   1. Create a storage bucket named 'report-images' (optional)
--   2. Update your .env file with Supabase credentials
--   3. Run your Flutter app!
-- ============================================================================
