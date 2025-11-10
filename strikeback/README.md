# StrikeBack - Flutter Rewards App

A Flutter application for managing rewards and reports.

## Setup Instructions

1. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

2. **Configure Supabase:**
   - Open `lib/main.dart`
   - Replace `YOUR_SUPABASE_URL` with your Supabase project URL
   - Replace `YOUR_SUPABASE_ANON_KEY` with your Supabase anon key

3. **Run the app:**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── screens/
│   └── rewards_screen.dart  # Rewards screen with tabs
└── widgets/
    └── common_navigation_bar.dart  # Bottom navigation bar
```

## Features

- View total earnings and pending rewards
- Manage cryptocurrency wallet address
- View reward history and pending rewards
- Reward structure based on report severity

## Dependencies

- `flutter`: SDK
- `supabase_flutter`: Backend integration
- `intl`: Date formatting
- `cupertino_icons`: iOS-style icons

