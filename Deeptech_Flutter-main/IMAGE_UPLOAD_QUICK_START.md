# 🚀 Quick Setup: Image Upload (2 Minutes!)

## Step 1: Create Storage Bucket (30 seconds)

```
Supabase Dashboard → Storage → Create new bucket

Name: report-images
Public: ✅ YES
Click: Create bucket
```

## Step 2: Run SQL (30 seconds)

```
Supabase Dashboard → SQL Editor → New Query
```

Paste and run this:

```sql
-- Storage Policies
CREATE POLICY "Authenticated users can upload images"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'report-images');

CREATE POLICY "Public read access to images"
  ON storage.objects FOR SELECT TO public
  USING (bucket_id = 'report-images');

CREATE POLICY "Users can update own images"
  ON storage.objects FOR UPDATE TO authenticated
  USING (bucket_id = 'report-images' AND 
         (storage.foldername(name))[1] = auth.uid()::text);

CREATE POLICY "Users can delete own images"
  ON storage.objects FOR DELETE TO authenticated
  USING (bucket_id = 'report-images' AND 
         (storage.foldername(name))[1] = auth.uid()::text);

-- Add incident_date column
ALTER TABLE public.drug_reports 
ADD COLUMN IF NOT EXISTS incident_date TIMESTAMP WITH TIME ZONE;
```

## Step 3: Test (1 minute)

```powershell
flutter run
```

- Create a report
- Upload an image
- Check Supabase Storage

## ✅ Done!

Images now upload to Supabase Storage and URLs save to database.

---

## 🎯 What This Does

| Before | After |
|--------|-------|
| ❌ No image storage setup | ✅ Supabase Storage bucket ready |
| ❌ Images couldn't be uploaded | ✅ Upload to cloud storage |
| ❌ No public URLs | ✅ Shareable image links |
| ❌ Security not configured | ✅ Protected uploads |

---

## 📊 File Flow

```
User picks image → Upload to Storage → Get URL → Save to database

Example:
Image: photo.jpg
↓
Storage: report-images/reports/user_time_0.jpg
↓
URL: https://project.supabase.co/.../reports/user_time_0.jpg
↓
Database: image_urls = ["https://..."]
```

---

## 🔍 Verify It Works

### 1. Check Storage:
```
Dashboard → Storage → report-images → reports/
Should see: user_timestamp_0.jpg files
```

### 2. Check Database:
```
Dashboard → Table Editor → drug_reports → image_urls column
Should see: Array of URLs
```

### 3. Check Console:
```
📸 Uploaded image 1/1: https://...
✅ All 1 images uploaded successfully
✅ Report submitted successfully with 1 images
```

---

## 🆘 Quick Fixes

**"Bucket not found"**
→ Create `report-images` bucket in Storage

**"Policy error"**
→ Run the SQL policies again

**"Not authenticated"**
→ Make sure user is logged in

**"Permission denied"**
→ Check bucket is set to PUBLIC

---

**Full docs:** See `IMAGE_UPLOAD_GUIDE.md` for detailed instructions!
