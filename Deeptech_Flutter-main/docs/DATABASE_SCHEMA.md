# Database Schema Documentation

This document outlines the recommended database schema for the Strikeback application with Supabase backend.

## Overview

The database is designed to support a drug reporting and tracking system with user authentication, geolocation, and administrative features.

## Core Tables

### 1. Profiles Table

Stores additional user profile information beyond what's in `auth.users`.

```sql
-- Create profiles table
CREATE TABLE public.profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT NOT NULL,
  display_name TEXT,
  avatar_url TEXT,
  phone_number TEXT,
  role TEXT DEFAULT 'user' CHECK (role IN ('user', 'admin', 'police')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add indexes
CREATE INDEX idx_profiles_email ON public.profiles(email);
CREATE INDEX idx_profiles_role ON public.profiles(role);

-- Enable Row Level Security
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Public profiles are viewable by everyone"
  ON public.profiles FOR SELECT
  USING (true);

CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id);

-- Trigger to automatically create profile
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

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- Trigger to update updated_at timestamp
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_profile_updated
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();
```

### 2. Drug Reports Table

Main table for storing drug-related incident reports.

```sql
-- Create drug_reports table
CREATE TABLE public.drug_reports (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  drug_type TEXT,
  severity TEXT CHECK (severity IN ('low', 'medium', 'high', 'critical')),
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'investigating', 'resolved', 'closed')),
  
  -- Location data
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  address TEXT,
  city TEXT,
  state TEXT,
  country TEXT,
  
  -- Media
  image_urls TEXT[], -- Array of image URLs
  
  -- Metadata
  is_anonymous BOOLEAN DEFAULT false,
  is_verified BOOLEAN DEFAULT false,
  verified_by UUID REFERENCES auth.users(id),
  verified_at TIMESTAMP WITH TIME ZONE,
  
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add indexes
CREATE INDEX idx_drug_reports_user_id ON public.drug_reports(user_id);
CREATE INDEX idx_drug_reports_status ON public.drug_reports(status);
CREATE INDEX idx_drug_reports_severity ON public.drug_reports(severity);
CREATE INDEX idx_drug_reports_created_at ON public.drug_reports(created_at DESC);
CREATE INDEX idx_drug_reports_location ON public.drug_reports(latitude, longitude);

-- Enable Row Level Security
ALTER TABLE public.drug_reports ENABLE ROW LEVEL SECURITY;

-- RLS Policies
-- Everyone can view non-anonymous reports or reports with sufficient details
CREATE POLICY "Reports are viewable by everyone"
  ON public.drug_reports FOR SELECT
  USING (
    NOT is_anonymous OR 
    auth.uid() = user_id OR
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'police')
    )
  );

-- Users can insert their own reports
CREATE POLICY "Users can create reports"
  ON public.drug_reports FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own reports
CREATE POLICY "Users can update own reports"
  ON public.drug_reports FOR UPDATE
  USING (auth.uid() = user_id);

-- Admins and police can update any report
CREATE POLICY "Admins and police can update any report"
  ON public.drug_reports FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'police')
    )
  );

-- Trigger to update updated_at
CREATE TRIGGER on_drug_report_updated
  BEFORE UPDATE ON public.drug_reports
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();
```

### 3. Report Comments Table

Allow users to comment on reports.

```sql
-- Create report_comments table
CREATE TABLE public.report_comments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  report_id UUID REFERENCES public.drug_reports(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  comment TEXT NOT NULL,
  is_official BOOLEAN DEFAULT false, -- For police/admin comments
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add indexes
CREATE INDEX idx_report_comments_report_id ON public.report_comments(report_id);
CREATE INDEX idx_report_comments_user_id ON public.report_comments(user_id);
CREATE INDEX idx_report_comments_created_at ON public.report_comments(created_at DESC);

-- Enable Row Level Security
ALTER TABLE public.report_comments ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Comments are viewable by everyone"
  ON public.report_comments FOR SELECT
  USING (true);

CREATE POLICY "Authenticated users can create comments"
  ON public.report_comments FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own comments"
  ON public.report_comments FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own comments"
  ON public.report_comments FOR DELETE
  USING (auth.uid() = user_id);

-- Trigger to update updated_at
CREATE TRIGGER on_comment_updated
  BEFORE UPDATE ON public.report_comments
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();
```

### 4. Hotspots Table

Track frequently reported areas.

```sql
-- Create hotspots table
CREATE TABLE public.hotspots (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  latitude DECIMAL(10, 8) NOT NULL,
  longitude DECIMAL(11, 8) NOT NULL,
  radius INTEGER DEFAULT 500, -- Radius in meters
  report_count INTEGER DEFAULT 0,
  severity_level TEXT CHECK (severity_level IN ('low', 'medium', 'high', 'critical')),
  is_active BOOLEAN DEFAULT true,
  created_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add indexes
CREATE INDEX idx_hotspots_location ON public.hotspots(latitude, longitude);
CREATE INDEX idx_hotspots_active ON public.hotspots(is_active);

-- Enable Row Level Security
ALTER TABLE public.hotspots ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Hotspots are viewable by everyone"
  ON public.hotspots FOR SELECT
  USING (is_active = true);

CREATE POLICY "Only admins can manage hotspots"
  ON public.hotspots FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

-- Trigger to update updated_at
CREATE TRIGGER on_hotspot_updated
  BEFORE UPDATE ON public.hotspots
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();
```

### 5. Notifications Table

Store user notifications.

```sql
-- Create notifications table
CREATE TABLE public.notifications (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  type TEXT CHECK (type IN ('info', 'warning', 'alert', 'success')),
  is_read BOOLEAN DEFAULT false,
  related_report_id UUID REFERENCES public.drug_reports(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add indexes
CREATE INDEX idx_notifications_user_id ON public.notifications(user_id);
CREATE INDEX idx_notifications_is_read ON public.notifications(is_read);
CREATE INDEX idx_notifications_created_at ON public.notifications(created_at DESC);

-- Enable Row Level Security
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Users can view own notifications"
  ON public.notifications FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can update own notifications"
  ON public.notifications FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "System can create notifications"
  ON public.notifications FOR INSERT
  WITH CHECK (true);
```

## Useful Database Functions

### Calculate Distance Between Coordinates

```sql
-- Function to calculate distance between two coordinates (Haversine formula)
CREATE OR REPLACE FUNCTION public.calculate_distance(
  lat1 DECIMAL,
  lon1 DECIMAL,
  lat2 DECIMAL,
  lon2 DECIMAL
)
RETURNS DECIMAL AS $$
DECLARE
  r DECIMAL := 6371; -- Earth's radius in kilometers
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
  
  RETURN r * c * 1000; -- Return distance in meters
END;
$$ LANGUAGE plpgsql IMMUTABLE;
```

### Get Nearby Reports

```sql
-- Function to get reports within a certain radius
CREATE OR REPLACE FUNCTION public.get_nearby_reports(
  user_lat DECIMAL,
  user_lon DECIMAL,
  radius_meters INTEGER DEFAULT 5000
)
RETURNS SETOF public.drug_reports AS $$
BEGIN
  RETURN QUERY
  SELECT *
  FROM public.drug_reports
  WHERE public.calculate_distance(
    user_lat,
    user_lon,
    latitude,
    longitude
  ) <= radius_meters
  ORDER BY created_at DESC;
END;
$$ LANGUAGE plpgsql;
```

### Update Hotspot Report Count

```sql
-- Trigger function to update hotspot report counts
CREATE OR REPLACE FUNCTION public.update_hotspot_counts()
RETURNS TRIGGER AS $$
BEGIN
  -- Update report counts for nearby hotspots
  UPDATE public.hotspots
  SET report_count = report_count + 1
  WHERE public.calculate_distance(
    latitude,
    longitude,
    NEW.latitude,
    NEW.longitude
  ) <= radius;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_new_report_update_hotspots
  AFTER INSERT ON public.drug_reports
  FOR EACH ROW
  EXECUTE FUNCTION public.update_hotspot_counts();
```

## Setup Instructions

1. Copy each SQL block above into the Supabase SQL Editor
2. Run them in order (top to bottom)
3. Verify tables are created in the Table Editor
4. Test RLS policies by trying to access data with different user roles

## Migrations

For production deployments, consider using Supabase migrations:

```bash
# Initialize migrations
supabase init

# Create a new migration
supabase migration new create_initial_schema

# Add your SQL to the migration file
# Then apply it
supabase db push
```

## Best Practices

1. **Always use Row Level Security (RLS)** on all tables
2. **Add indexes** on frequently queried columns
3. **Use UUID** for primary keys instead of sequential integers
4. **Timestamp all records** with `created_at` and `updated_at`
5. **Soft delete** important records instead of hard deletes
6. **Use constraints** to enforce data integrity
7. **Document relationships** between tables clearly
8. **Use database functions** for complex queries
9. **Test policies** with different user roles
10. **Backup regularly** and test restore procedures

## Additional Considerations

### Storage Buckets

For image uploads, create storage buckets:

1. Go to **Storage** in Supabase dashboard
2. Create bucket: `report-images`
3. Set appropriate policies:

```sql
-- Allow authenticated users to upload
CREATE POLICY "Authenticated users can upload images"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'report-images' AND
    auth.role() = 'authenticated'
  );

-- Allow public read access
CREATE POLICY "Public read access to images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'report-images');
```

### Real-time Subscriptions

Enable real-time for tables that need live updates:
- `drug_reports` - For live report updates
- `notifications` - For instant notifications
- `report_comments` - For live comment threads

## Testing

Test your schema with sample data:

```sql
-- Insert test profile
INSERT INTO public.profiles (id, email, display_name, role)
VALUES (
  auth.uid(),
  'test@example.com',
  'Test User',
  'user'
);

-- Insert test report
INSERT INTO public.drug_reports (
  user_id, title, description, latitude, longitude, severity
)
VALUES (
  auth.uid(),
  'Test Report',
  'This is a test drug report',
  40.7128,
  -74.0060,
  'medium'
);
```

## Support

For issues or questions about the database schema:
- Check Supabase documentation: https://supabase.com/docs
- Review RLS policies if access issues occur
- Use Supabase logs to debug query problems
