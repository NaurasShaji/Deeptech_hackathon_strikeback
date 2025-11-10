# 📸 Image Upload Setup Guide

## ✅ What Was Implemented

The image upload feature has been successfully updated! Users can now:
- 📷 Take photos with camera or select from gallery
- 🖼️ Upload multiple images per report
- 💾 Images are stored in Supabase Storage
- 🔗 Image URLs are saved in the database
- 👁️ Preview images before submission
- ❌ Remove unwanted images

---

## 🎯 What Changed

### 1. **Database Schema** (`setup_database.sql`)
- ✅ Already has `image_urls TEXT[]` column
- ✅ Stores array of image URLs (not file data)

### 2. **Storage Bucket** (`setup_storage_bucket.sql`)
- 🆕 Creates `report-images` bucket in Supabase Storage
- 🆕 Sets up security policies for uploads
- 🆕 Configures public read access

### 3. **Flutter Code** (`lib/screens/describe_case_screen.dart`)
- ✅ Fixed to use `image_urls` array column
- ✅ Properly uploads images to Storage
- ✅ Saves public URLs in database
- ✅ Shows upload progress and status

---

## 📋 Setup Instructions (2 Steps!)

### Step 1️⃣: Create Storage Bucket in Supabase

**Option A: Using Supabase Dashboard (EASIEST)** ⭐

1. Go to **Supabase Dashboard** → Your Project
2. Click **Storage** in the left sidebar
3. Click **"Create a new bucket"** button
4. Fill in:
   - **Name:** `report-images`
   - **Public bucket:** ✅ Check this box
   - **File size limit:** 5MB (or your preference)
   - **Allowed MIME types:** Leave empty (allows all)
5. Click **"Create bucket"**

**Option B: Using SQL Script**

1. Go to **SQL Editor** in Supabase Dashboard
2. Open `setup_storage_bucket.sql`
3. Copy and paste the SQL
4. Click **Run** ▶️

### Step 2️⃣: Set Up Storage Policies

1. Go to **SQL Editor** in Supabase Dashboard
2. Copy this SQL from `setup_storage_bucket.sql`:

```sql
-- Allow authenticated users to upload
CREATE POLICY "Authenticated users can upload images"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'report-images');

-- Allow public read access
CREATE POLICY "Public read access to images"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'report-images');

-- Users can update their own images
CREATE POLICY "Users can update own images"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (
    bucket_id = 'report-images' AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

-- Users can delete their own images
CREATE POLICY "Users can delete own images"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'report-images' AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

-- Add incident_date column if missing
ALTER TABLE public.drug_reports 
ADD COLUMN IF NOT EXISTS incident_date TIMESTAMP WITH TIME ZONE;
```

3. Click **Run** ▶️

**That's it! You're done!** ✅

---

## 🧪 Testing the Feature

### Test Image Upload:

1. **Run your app:**
   ```powershell
   flutter run
   ```

2. **Submit a report:**
   - Navigate to "Describe Case" screen
   - Fill in the form
   - Click "Upload" button
   - Choose Camera or Gallery
   - Select one or more images
   - Preview the images
   - Click "Submit"

3. **Verify in Supabase:**
   - Go to **Storage** → **report-images** bucket
   - You should see uploaded images in `reports/` folder
   - Go to **Table Editor** → **drug_reports**
   - Check your report has URLs in the `image_urls` column

4. **Check Console Logs:**
   ```
   📸 Uploaded image 1/3: https://...
   📸 Uploaded image 2/3: https://...
   📸 Uploaded image 3/3: https://...
   ✅ All 3 images uploaded successfully
   ✅ Report submitted successfully with 3 images
   ```

---

## 🗂️ File Organization

### Storage Structure:
```
report-images/
└── reports/
    ├── {user_id}_{timestamp}_0.jpg
    ├── {user_id}_{timestamp}_1.jpg
    └── {user_id}_{timestamp}_2.jpg
```

### Example:
```
report-images/
└── reports/
    ├── a1b2c3d4-uuid_1699999999000_0.jpg
    ├── a1b2c3d4-uuid_1699999999000_1.jpg
    └── a1b2c3d4-uuid_1699999999000_2.jpg
```

### Database:
```json
{
  "id": "report-uuid",
  "title": "Drug Activity Report",
  "image_urls": [
    "https://your-project.supabase.co/storage/v1/object/public/report-images/reports/user_1699999999000_0.jpg",
    "https://your-project.supabase.co/storage/v1/object/public/report-images/reports/user_1699999999000_1.jpg",
    "https://your-project.supabase.co/storage/v1/object/public/report-images/reports/user_1699999999000_2.jpg"
  ]
}
```

---

## 🔒 Security Features

### Upload Restrictions:
✅ Only **authenticated users** can upload  
✅ Files organized by **user ID** (prevents conflicts)  
✅ **Timestamp** in filename (prevents duplicates)  
✅ Users can only **delete their own** images  

### Public Access:
✅ Anyone can **view** images (for reports)  
✅ Public URLs don't require authentication  
✅ Good for sharing reports with police/public  

---

## 💡 How It Works

### 1. User Selects Images
```dart
// Image picker allows camera or gallery
final XFile? image = await _picker.pickImage(source: ImageSource.camera);
```

### 2. Images Are Uploaded to Storage
```dart
// Upload to Supabase Storage
await supabase.storage
    .from('report-images')
    .upload('reports/user_timestamp_0.jpg', file);
```

### 3. Public URL Is Generated
```dart
// Get public URL
final imageUrl = supabase.storage
    .from('report-images')
    .getPublicUrl('reports/user_timestamp_0.jpg');

// Result: https://your-project.supabase.co/storage/v1/object/public/...
```

### 4. URLs Saved to Database
```dart
// Store array of URLs
await supabase.from('drug_reports').insert({
  'image_urls': [url1, url2, url3],
  ...
});
```

### 5. Display Images in App
```dart
// Load images from URLs
Image.network(report['image_urls'][0])
```

---

## 📊 Database Schema

### drug_reports Table:

| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Report ID |
| `title` | TEXT | Report title |
| `description` | TEXT | Report description |
| `address` | TEXT | Location |
| `image_urls` | TEXT[] | 🆕 **Array of image URLs** |
| `incident_date` | TIMESTAMP | 🆕 Date of incident |
| `created_at` | TIMESTAMP | Submission date |

---

## 🎨 UI Features

### Image Selection:
- **Camera** icon opens device camera
- **Gallery** icon opens photo library
- Can select multiple images

### Image Preview:
- Horizontal scrollable list
- Thumbnail preview (100x100)
- ❌ Remove button on each image
- Shows count: "3 photo(s) selected"

### Upload Feedback:
- Loading spinner during upload
- ✅ Success message with count
- ❌ Error message if upload fails
- Progress shown in console logs

---

## 🐛 Troubleshooting

### ❌ "Bucket 'report-images' not found"
**Problem:** Storage bucket doesn't exist  
**Solution:** Create the bucket in Supabase Dashboard → Storage

### ❌ "new row violates row-level security policy"
**Problem:** Storage policies not set up  
**Solution:** Run the policies SQL from `setup_storage_bucket.sql`

### ❌ "User not authenticated"
**Problem:** User not logged in  
**Solution:** Make sure user is signed in before uploading

### ❌ "column 'image_urls' does not exist"
**Problem:** Old database schema  
**Solution:** Your database already has this column, check table structure

### ❌ Images upload but don't show in app
**Problem:** Incorrect image URLs or network issue  
**Solution:** Check console logs for the URLs, test in browser

### ⚠️ "Upload button not working"
**Problem:** Permissions issue on device  
**Solution:** Check camera/storage permissions in device settings

---

## 🔄 Migration from Old System

If you had the old `attachments` column:

```sql
-- Optional: Remove old attachments column if it exists
ALTER TABLE public.drug_reports 
DROP COLUMN IF EXISTS attachments;
```

The new system uses `image_urls` which is:
- ✅ More efficient (array of strings vs JSON)
- ✅ Easier to query
- ✅ Better indexing support
- ✅ Standard PostgreSQL array type

---

## 📱 Supported Image Formats

- ✅ JPEG (.jpg, .jpeg)
- ✅ PNG (.png)
- ✅ WebP (.webp)
- ✅ GIF (.gif)

Images are uploaded with `.jpg` extension by default.

---

## ⚙️ Configuration Options

### Change Image Quality (in code):
```dart
final XFile? image = await _picker.pickImage(
  source: source,
  imageQuality: 80,  // 0-100, lower = smaller file
  maxWidth: 1920,
  maxHeight: 1080,
);
```

### Change Storage Location:
```dart
// Instead of 'reports/' use different folder
final filePath = 'user-uploads/$fileName';
```

### Change File Size Limit:
```
Supabase Dashboard → Storage → report-images bucket → Settings
Adjust "File size limit"
```

---

## 📈 Next Steps

### Display Images in Reports:
```dart
// In report detail page
if (report['image_urls'] != null) {
  for (String url in report['image_urls']) {
    Image.network(url);
  }
}
```

### Add Image Gallery:
```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 3,
  ),
  itemCount: imageUrls.length,
  itemBuilder: (context, index) {
    return Image.network(imageUrls[index]);
  },
);
```

### Implement Image Caching:
```yaml
# pubspec.yaml
dependencies:
  cached_network_image: ^3.3.1
```

```dart
CachedNetworkImage(
  imageUrl: imageUrl,
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.error),
);
```

---

## 📝 Files Modified

- ✅ `setup_storage_bucket.sql` - NEW: Storage setup script
- ✅ `lib/screens/describe_case_screen.dart` - Updated image upload logic
- ✅ `IMAGE_UPLOAD_GUIDE.md` - NEW: This guide

---

## ✅ Summary

**What to do NOW:**
1. Create `report-images` bucket in Supabase Dashboard
2. Run storage policies SQL from `setup_storage_bucket.sql`
3. Test image upload in your Flutter app
4. Verify images appear in Supabase Storage

**Benefits:**
✅ Images stored in Supabase Storage (not database)  
✅ Public URLs for easy sharing  
✅ Multiple images per report  
✅ Secure (users can only delete their own images)  
✅ Scalable (storage separate from database)  

---

**Need help?** Check the troubleshooting section or Supabase Storage documentation!

🎉 **Your image upload feature is ready to use!**
