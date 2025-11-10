# How to Get Your Supabase Credentials

## 🎯 Quick Guide: Get Your Project URL and API Key

### Step 1: Go to Supabase
1. Open your browser
2. Go to: **https://supabase.com**
3. Click **"Sign In"** (top right)
   - If you don't have an account, click **"Start your project"** to sign up

### Step 2: Create a Project (If You Haven't Already)
1. After logging in, you'll see your dashboard
2. Click the **"New Project"** button (green button)
3. Fill in the form:
   - **Name**: Type anything (e.g., `strikeback` or `drug-reporting`)
   - **Database Password**: Create a strong password and **SAVE IT**
   - **Region**: Choose the one closest to you (e.g., `East US`, `Europe West`)
   - **Pricing Plan**: Select **"Free"** (perfect for development)
4. Click **"Create new project"**
5. Wait 1-2 minutes while Supabase sets up your project (you'll see a loading screen)

### Step 3: Get Your Project URL and API Key
Once your project is ready:

1. **Look at the left sidebar** in your Supabase dashboard
2. Click the **"Settings"** icon (looks like a ⚙️ gear icon) at the bottom
3. In the Settings menu, click **"API"**
4. You'll now see a page with your credentials:

   ```
   ┌─────────────────────────────────────────────────────┐
   │  Project URL                                        │
   │  https://xxxxxxxxxxxxx.supabase.co                  │
   │  [Copy button]                                       │
   └─────────────────────────────────────────────────────┘
   
   ┌─────────────────────────────────────────────────────┐
   │  API Keys                                           │
   │                                                      │
   │  anon public                                        │
   │  eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3M...  │
   │  [Copy button]                                       │
   │                                                      │
   │  service_role secret (⚠️ DON'T USE THIS ONE)       │
   │  eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3M...  │
   └─────────────────────────────────────────────────────┘
   ```

5. **Copy the Project URL**:
   - Find the section labeled **"Project URL"** or **"URL"**
   - Click the copy button next to it
   - It will look like: `https://abcdefghijklm.supabase.co`

6. **Copy the anon public key**:
   - Scroll down to **"API Keys"** or **"Project API keys"**
   - Find the key labeled **"anon"** or **"anon public"**
   - Click the copy button next to it
   - It's a very long string starting with `eyJ...`
   - ⚠️ **IMPORTANT**: Copy the **anon** key, NOT the **service_role** key!

### Step 4: Update Your .env File

1. Open the `.env` file in your project (it's in the root folder)
2. Replace the placeholder values:

   **BEFORE:**
   ```bash
   SUPABASE_URL=https://your-project-id.supabase.co
   SUPABASE_ANON_KEY=your-supabase-anon-key-here
   ```

   **AFTER:**
   ```bash
   SUPABASE_URL=https://abcdefghijklm.supabase.co
   SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFiY2RlZmdoaWprbG0iLCJyb2xlIjoiYW5vbiIsImlhdCI6MTYzODM2NTQwMCwiZXhwIjoxOTUzOTQxNDAwfQ.xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
   ```

3. **Save the file** (Ctrl+S)

### Step 5: Verify It Works
Run your app:
```powershell
flutter run -d chrome
```

If everything is set up correctly, the app should launch without any `.env` errors!

---

## 📸 Visual Guide

### Where to Find Settings → API:

```
Supabase Dashboard
├── 🏠 Home
├── 📊 Table Editor
├── 🔐 Authentication
├── 💾 Storage
├── 📡 Database
├── 🔧 Functions
└── ⚙️  Settings  ← CLICK HERE
    ├── General
    ├── Database
    ├── 🔑 API    ← THEN CLICK HERE
    ├── Auth
    └── Storage
```

---

## ⚠️ Important Security Notes

1. **Never share your service_role key** - It has full admin access!
2. **Use the "anon public" key** - This is safe for your Flutter app
3. **Don't commit .env to GitHub** - Keep your credentials private
4. **The anon key is safe in your app** - It's protected by Row Level Security

---

## 🆘 Troubleshooting

### "I don't see the Settings icon"
- Make sure you're logged into Supabase
- Make sure you've created a project
- Try refreshing the page

### "My project is still loading"
- Wait a bit longer (can take 1-2 minutes)
- Refresh the page
- If stuck for >5 minutes, try creating a new project

### "I can't find the API section"
- Click **Settings** (gear icon) in the left sidebar
- Look for **"API"** in the Settings submenu
- If you don't see it, try: Settings → Project Settings → API

### "The key is too long to copy"
- Click the copy button (don't manually select)
- The key should be ~150-200 characters long
- Make sure you copied the entire key

---

## ✅ Quick Checklist

- [ ] Created Supabase account
- [ ] Created new project
- [ ] Project finished loading (no spinning loader)
- [ ] Opened Settings → API
- [ ] Copied Project URL
- [ ] Copied anon public key (NOT service_role)
- [ ] Updated .env file
- [ ] Saved .env file
- [ ] Ready to run the app!

---

## 🎉 Next Steps

Once you have your credentials in the `.env` file:

1. **Set up the database** - Run the SQL from `setup_database.sql`
2. **Run your app** - `flutter run -d chrome`
3. **Create an account** - Sign up through your app
4. **Start testing!**

---

**Need more help?** Check `SUPABASE_SETUP_GUIDE.md` for the complete setup process!
