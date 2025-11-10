# 🎯 Quick Reference: How to Check Backend Connection

## ✅ What I Fixed:

### 1. **Improved Signup Flow**
- Now properly navigates to home screen after signup (if email confirmation is disabled)
- Or goes back to login screen (if email confirmation is enabled)
- Shows clear success messages

### 2. **Added Debug Connection Screen**
- New button on login screen: **"Test Backend Connection"**
- Tests if Supabase is connected
- Checks if database tables exist
- Shows your authentication status

### 3. **Created Database Check SQL**
- File: `check_database.sql`
- Run this in Supabase to verify tables exist

---

## 🔍 How to Check if Backend is Connected

### Method 1: Use the Debug Screen (EASIEST)

1. **Run your app**:
   ```powershell
   flutter run -d edge
   ```

2. **On the login screen**, click the button: 
   **"Test Backend Connection"** 🐛

3. **Click "Run Connection Tests"**

4. **Read the results**:
   - ✅ Green checkmarks = Everything working!
   - ❌ Red X marks = Something needs fixing
   - Tables missing? → Run `setup_database.sql` in Supabase

### Method 2: Check Supabase Dashboard

1. Go to: https://supabase.com/dashboard
2. Click your project
3. Click **"Table Editor"** on the left
4. You should see these tables:
   - ✅ profiles
   - ✅ drug_reports
   - ✅ report_comments
   - ✅ hotspots
   - ✅ notifications

**If tables DON'T exist:**
- Go to **SQL Editor**
- Copy contents of `setup_database.sql`
- Paste and click **Run**

### Method 3: Check After Signup

1. **Create an account** through the app
2. **Go to Supabase Dashboard** → **Authentication** → **Users**
3. **You should see your email** in the users list ✅
4. **Go to Table Editor** → **profiles**
5. **You should see your profile** created automatically ✅

If you see your user and profile = **Backend is working!** 🎉

---

## 🐛 Troubleshooting

### Issue: "Table does not exist" errors

**Solution:**
1. Open Supabase Dashboard → SQL Editor
2. Copy ALL content from `setup_database.sql`
3. Paste and click **Run**
4. Wait for "Success. No rows returned"
5. Go back to app and test again

### Issue: "Account created but page didn't change"

**This is now FIXED!** The app will:
- Either navigate to home (auto-login)
- Or go back to login (email verification required)

**To check Supabase email settings:**
1. Supabase Dashboard → **Authentication** → **Providers**
2. Scroll to **Email Auth**
3. Check if "Confirm email" is enabled or disabled

### Issue: "Row Level Security policy violation"

**This means:**
- Tables exist ✅
- But RLS policies might be wrong ❌

**Solution:**
- Re-run `setup_database.sql` (it will recreate policies)
- Or temporarily disable RLS for testing (not recommended for production)

### Issue: Can't access debug screen

**Solution:**
1. Make sure you're on the Supabase login screen (not the old one)
2. The route is: `/supabase_login` not `/login`
3. Update `main.dart` to use `initialRoute: '/supabase_login'` if needed

---

## 📊 What Each Test Means

When you click "Run Connection Tests":

### Test 1: Supabase Client
- Checks if `.env` file is loaded
- Verifies Supabase is initialized
- ✅ = Your credentials are working

### Test 2: Authentication
- Shows if you're logged in
- Displays your email if authenticated
- ⚠️ = Not logged in (normal if testing)

### Test 3-5: Database Tables
- Tries to read from each table
- ✅ = Table exists and is accessible
- ❌ = Table doesn't exist or RLS blocking access

---

## 🎯 Next Steps After Connection is Confirmed

1. **✅ Backend Connected?** Great! Now:
   - Test signup/login flow
   - Create a drug report
   - View the reports list
   - Check data in Supabase dashboard

2. **❌ Tables Missing?**
   - Run `setup_database.sql` in Supabase
   - Run debug tests again

3. **✅ Everything Working?**
   - Remove the debug button from production
   - Start building your features!
   - Test on physical devices

---

## 📁 Important Files

| File | Purpose |
|------|---------|
| `.env` | Your Supabase credentials (already set up ✅) |
| `setup_database.sql` | Creates all tables and policies |
| `check_database.sql` | Quick check if tables exist |
| `lib/screens/debug_connection_screen.dart` | Test screen for backend |
| `HOW_TO_GET_SUPABASE_CREDENTIALS.md` | How to get API keys |
| `SUPABASE_SETUP_GUIDE.md` | Complete setup guide |

---

## ✅ Quick Checklist

- [x] `.env` file created with credentials
- [ ] Run `setup_database.sql` in Supabase
- [ ] Test connection using debug screen
- [ ] Create test account
- [ ] Verify user appears in Supabase dashboard
- [ ] Try logging in
- [ ] Create a test report
- [ ] View reports in app and Supabase

---

## 🆘 Still Having Issues?

1. **Check browser console** (F12) for error messages
2. **Check Supabase logs**: Dashboard → Logs
3. **Verify .env file** has no extra spaces or quotes
4. **Run flutter clean** then **flutter pub get**
5. **Restart the app** completely

---

**You're almost there!** 🚀

Just need to run `setup_database.sql` in Supabase, then everything should work perfectly!
