# Supabase Setup Checklist

Use this checklist to track your setup progress.

## ✅ Step 1: Prerequisites
- [x] Flutter installed
- [x] Dependencies installed (`flutter pub get`)
- [x] `.env` file created

## 🔧 Step 2: Supabase Account Setup
- [ ] Created Supabase account at [supabase.com](https://supabase.com)
- [ ] Created new project
- [ ] Project is fully initialized (green checkmark)

## 🔑 Step 3: Get API Credentials
- [ ] Navigated to **Settings** → **API** in Supabase dashboard
- [ ] Copied **Project URL**
- [ ] Copied **anon public** key
- [ ] Updated `.env` file with both values

## 📊 Step 4: Database Setup
Choose ONE option:

### Option A: Quick Setup (Recommended)
- [ ] Opened Supabase **SQL Editor**
- [ ] Clicked **New query**
- [ ] Pasted contents of `setup_database.sql`
- [ ] Clicked **Run** to execute
- [ ] Verified no errors in execution

### Option B: Manual Setup
- [ ] Created `profiles` table
- [ ] Created `drug_reports` table
- [ ] Created `report_comments` table
- [ ] Created `hotspots` table
- [ ] Created `notifications` table
- [ ] Set up all RLS policies
- [ ] Created triggers and functions

## 🔐 Step 5: Authentication Setup
- [ ] Opened **Authentication** in Supabase dashboard
- [ ] Verified **Email** provider is enabled
- [ ] (Optional) Configured other auth providers
- [ ] (Optional) Customized email templates

## 💾 Step 6: Storage Setup (Optional)
- [ ] Opened **Storage** in Supabase dashboard
- [ ] Created bucket named `report-images`
- [ ] Set bucket to **Public**
- [ ] Applied storage policies from `setup_database.sql`

## 🧪 Step 7: Test Connection
- [ ] Ran `flutter pub get`
- [ ] Ran `flutter run -d chrome` (or your preferred device)
- [ ] App launched without `.env` errors
- [ ] No Supabase connection errors in console

## 👤 Step 8: Create Test User
- [ ] Signed up through the app
- [ ] Received confirmation email (check spam)
- [ ] Confirmed email address
- [ ] Successfully logged in

## 👨‍💼 Step 9: Create Admin User (Optional)
- [ ] Opened **Table Editor** → **profiles** in Supabase
- [ ] Found your user record
- [ ] Changed `role` from `'user'` to `'admin'`
- [ ] Saved changes
- [ ] Logged out and back in to verify admin access

## 🎯 Step 10: Test Features
- [ ] Created a test report
- [ ] Viewed reports list
- [ ] Viewed report details
- [ ] Tested map view
- [ ] Verified data appears in Supabase dashboard

## 🐛 Troubleshooting

If you encounter issues:

### Issue: ".env file not found"
- ✓ Confirm `.env` file exists in project root
- ✓ File is named exactly `.env` (not `.env.txt`)
- ✓ Run `flutter clean` then `flutter pub get`

### Issue: "SUPABASE_URL is not set"
- ✓ Open `.env` file
- ✓ Ensure no extra spaces or quotes
- ✓ Format should be: `SUPABASE_URL=https://xxx.supabase.co`

### Issue: "Failed to initialize Supabase"
- ✓ Check internet connection
- ✓ Verify URL and anon key are correct
- ✓ Ensure project is not paused in Supabase dashboard

### Issue: "Row Level Security policy violation"
- ✓ Run `setup_database.sql` completely
- ✓ Check all policies were created
- ✓ Verify you're logged in when accessing protected data

### Issue: "Table doesn't exist"
- ✓ Verify database setup completed successfully
- ✓ Check Supabase **Table Editor** to see if tables exist
- ✓ Re-run `setup_database.sql` if needed

## 📚 Resources

- **Setup Guide**: `SUPABASE_SETUP_GUIDE.md`
- **Database Schema**: `docs/DATABASE_SCHEMA.md`
- **Quick Setup SQL**: `setup_database.sql`
- **Supabase Docs**: https://supabase.com/docs
- **Flutter Guide**: https://supabase.com/docs/guides/getting-started/tutorials/with-flutter

## ✨ You're All Set!

Once all checkboxes are marked, you're ready to start developing!

### Next Steps:
1. 🎨 Customize the UI
2. 🚀 Add more features
3. 📱 Test on physical devices
4. 🌐 Deploy your app

---

**Need Help?**
- Check the troubleshooting section above
- Review Supabase logs in your dashboard
- Check Flutter console for error messages
- Refer to the documentation in `docs/` folder
