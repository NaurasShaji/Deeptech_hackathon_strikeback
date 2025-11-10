# Supabase Schema Mapping

## ✅ Updated to Match Your Actual Database

The hooks have been updated to use your actual Supabase table names and columns.

## 📊 Table Name Mapping

| Admin Panel Expected | Your Supabase Table | Status |
|---------------------|---------------------|---------|
| `reports` | `drug_reports` | ✅ Updated |
| `users` | `profiles` | ✅ Updated |
| `rewards` | `rewards` | ⚠️ Not verified (table may not exist yet) |

## 🗂️ Column Mapping

### Drug Reports (drug_reports)

| Admin Panel Field | Supabase Column | Type | Mapped |
|------------------|-----------------|------|---------|
| `id` | `id` | UUID | ✅ Direct |
| `date` | `created_at` | timestamp | ✅ Mapped |
| `location.address` | `address` | text | ✅ Direct |
| `location.latitude` | `latitude` | decimal | ✅ Direct |
| `location.longitude` | `longitude` | decimal | ✅ Direct |
| `image` | `image_urls[0]` | text[] | ✅ First image |
| `description` | `description` | text | ✅ Direct |
| `status` | `status` | text | ✅ Mapped (see below) |
| `priority` | `severity` | text | ✅ Mapped (see below) |
| `category` | `drug_type` | text | ✅ Direct |

### Profiles (profiles)

| Admin Panel Field | Supabase Column | Type | Mapped |
|------------------|-----------------|------|---------|
| `id` | `id` | UUID | ✅ Direct |
| `name` | `display_name` | text | ✅ Mapped |
| `email` | `email` | text | ✅ Direct |
| `role` | `role` | text | ✅ Direct |

## 🔄 Status/Priority Mapping

### Status Mapping (drug_reports.status → Report.status)

| Supabase Status | Admin Panel Status | Description |
|-----------------|-------------------|-------------|
| `pending` | `pending` | Initial state |
| `investigating` | `reviewed` | Being reviewed |
| `resolved` | `resolved` | Resolved |
| `closed` | `archived` | Closed/archived |

### Priority/Severity Mapping (drug_reports.severity → Report.priority)

| Supabase Severity | Admin Panel Priority | Description |
|-------------------|---------------------|-------------|
| `low` | `low` | Low priority |
| `medium` | `medium` | Medium priority |
| `high` | `high` | High priority |
| `critical` | `urgent` | Urgent/critical |

## ⚠️ Missing Tables

These tables are referenced by the hooks but may not exist in your Supabase yet:

### `rewards` table
- Status: Not confirmed to exist
- Expected columns: `id`, `userId`, `amount`, `status`, `submittedAt`, etc.
- **Action**: May need to create this table or update the hook if it has a different name

## 🔧 Hooks Updated

1. **useReports.ts** ✅
   - Changed from `reports` to `drug_reports`
   - Added column mapping functions
   - Maps Supabase columns to React types

2. **useUsers.ts** ✅
   - Changed from `users` to `profiles`
   - Maps `display_name` to `name`

3. **useDashboardStats.ts** ✅
   - Changed from `users` to `profiles`
   - Changed from `reports` to `drug_reports`

4. **AuthContext.tsx** ✅
   - Changed from `users` to `profiles`
   - Maps `display_name` to `name`

5. **testConnection.ts** ✅
   - Updated to test `profiles` and `drug_reports`

## 🚀 Next Steps

1. **Restart the dev server**:
   ```powershell
   npm run dev
   ```

2. **Open browser console** (F12) and look for:
   ```
   ✅ Drug Reports query successful! Total: X
   ✅ Profiles query successful! Total: Y
   ```

3. **Check the Reports page** - Your reports should now appear!

4. **If you have a rewards system**, you may need to:
   - Create a `rewards` table in Supabase
   - Or update `useRewards.ts` to match your table name

## 🐛 Troubleshooting

### Reports still not showing?
- Check browser console for detailed error messages
- Verify RLS (Row Level Security) policies allow read access
- Check that anonymous access is enabled in policies

### Authentication issues?
- Verify `profiles` table has `display_name` column
- Check that profile is created when user signs up
- Verify the trigger `handle_new_user()` is working

## 📝 Example Data Structure

### What Supabase Returns (drug_reports):
```json
{
  "id": "uuid-here",
  "title": "Suspicious Activity",
  "description": "Saw drug dealing",
  "severity": "high",
  "status": "pending",
  "latitude": 40.7128,
  "longitude": -74.0060,
  "address": "123 Main St",
  "image_urls": ["url1.jpg", "url2.jpg"],
  "created_at": "2024-01-15T10:30:00Z"
}
```

### What React Receives (After Mapping):
```json
{
  "id": "uuid-here",
  "description": "Saw drug dealing",
  "priority": "high",
  "status": "pending",
  "date": Date object,
  "location": {
    "address": "123 Main St",
    "latitude": 40.7128,
    "longitude": -74.0060
  },
  "image": "url1.jpg",
  "category": undefined
}
```

---

**Your reports should now be visible!** 🎉
