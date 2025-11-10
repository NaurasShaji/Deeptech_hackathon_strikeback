# Setup Instructions

## 1. Install Flutter

### Windows Installation:

1. **Download Flutter SDK:**
   - Visit: https://docs.flutter.dev/get-started/install/windows
   - Download the Flutter SDK zip file
   - Extract it to a location like `C:\src\flutter` (avoid spaces in path)

2. **Add Flutter to PATH:**
   - Open System Properties → Environment Variables
   - Add `C:\src\flutter\bin` to your PATH
   - Or run in PowerShell (as Administrator):
     ```powershell
     [Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\src\flutter\bin", "User")
     ```

3. **Verify Installation:**
   ```bash
   flutter doctor
   ```

4. **Install Additional Tools:**
   - Install Android Studio (for Android development)
   - Install Visual Studio (for Windows desktop development)
   - Install Xcode (for iOS development, macOS only)

## 2. Configure Supabase

1. **Get your Supabase credentials:**
   - Go to your Supabase project dashboard
   - Navigate to Settings → API
   - Copy your Project URL and anon/public key

2. **Update `lib/main.dart`:**
   - Replace `YOUR_SUPABASE_URL` with your actual Supabase URL
   - Replace `YOUR_SUPABASE_ANON_KEY` with your actual anon key

   Or set environment variables:
   ```bash
   flutter run --dart-define=SUPABASE_URL=your_url --dart-define=SUPABASE_ANON_KEY=your_key
   ```

## 3. Install Dependencies

```bash
flutter pub get
```

## 4. Run the App

### On Android/iOS Emulator:
```bash
flutter run
```

### On Chrome (Web):
```bash
flutter run -d chrome
```

### On Windows Desktop:
```bash
flutter run -d windows
```

## 5. Database Setup

Make sure your Supabase database has these tables:

### `profiles` table:
- `id` (uuid, primary key)
- `crypto_wallet` (text, nullable)

### `drug_reports` table:
- `id` (uuid, primary key)
- `user_id` (uuid, foreign key to profiles)
- `title` (text)
- `address` (text)
- `severity` (text: 'low', 'medium', 'high', 'critical')
- `status` (text: 'investigating', 'resolved')
- `created_at` (timestamp)

## Troubleshooting

- **Flutter not found:** Make sure Flutter is in your PATH and restart your terminal
- **No devices found:** Start an emulator or connect a physical device
- **Supabase errors:** Verify your credentials and database tables exist

