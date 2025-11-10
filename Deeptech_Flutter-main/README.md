# Strikeback

A Flutter application for reporting and tracking drug-related incidents with real-time mapping and analytics.

## Features

- 🔐 **Secure Authentication**: Email/password authentication powered by Supabase
- 📍 **Location-based Reporting**: Report incidents with precise geolocation
- 🗺️ **Interactive Maps**: View reported hotspots on Google Maps
- 📊 **Real-time Updates**: Live updates using Supabase real-time subscriptions
- 👮 **Multi-role Support**: User, Police, and Admin roles with different permissions
- 🔔 **Notifications**: Stay informed about nearby incidents
- 📱 **Cross-platform**: Works on iOS, Android, Web, and Desktop

## Getting Started

### Prerequisites

- Flutter SDK (3.5.1 or higher)
- Dart SDK
- A Supabase account (free tier available)
- Google Maps API key (for map features)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/NaurasShaji/Strikeback.git
   cd Strikeback
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up Supabase Backend**
   
   See detailed instructions in [docs/SUPABASE_SETUP.md](docs/SUPABASE_SETUP.md)
   
   Quick setup:
   - Create a Supabase project at [supabase.com](https://supabase.com)
   - Copy `.env.example` to `.env`
   - Add your Supabase credentials to `.env`:
     ```env
     SUPABASE_URL=https://your-project-id.supabase.co
     SUPABASE_ANON_KEY=your-supabase-anon-key
     ```

4. **Set up the Database**
   
   See [docs/DATABASE_SCHEMA.md](docs/DATABASE_SCHEMA.md) for complete schema
   
   Quick start:
   - Open your Supabase project dashboard
   - Go to SQL Editor
   - Run the schema SQL from DATABASE_SCHEMA.md

5. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── config/
│   └── supabase_config.dart      # Supabase initialization
├── models/
│   ├── drug_report.dart          # Drug report model
│   └── user_model.dart           # User model with Supabase integration
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart     # Supabase login screen
│   │   └── signup_screen.dart    # Supabase signup screen
│   ├── home_screen.dart          # Main dashboard
│   ├── hotspots_map_screen.dart  # Interactive map view
│   ├── describe_case_screen.dart # Report submission
│   └── ...
├── services/
│   ├── supabase_service.dart     # Core Supabase service
│   ├── auth_service.dart         # Authentication service
│   └── database_service.dart     # Database operations
├── providers/
│   └── auth_provider.dart        # Authentication state management
├── widgets/
│   └── ...                       # Reusable widgets
└── main.dart                     # App entry point

docs/
├── SUPABASE_SETUP.md            # Detailed Supabase setup guide
└── DATABASE_SCHEMA.md           # Database schema documentation
```

## Supabase Backend Integration

### Authentication

The app uses Supabase Authentication for user management:

```dart
import 'package:assassinsrewards/services/auth_service.dart';

// Sign up
final authService = AuthService();
final user = await authService.signUp(
  email: 'user@example.com',
  password: 'password123',
  metadata: {'display_name': 'John Doe'},
);

// Sign in
final user = await authService.signIn(
  email: 'user@example.com',
  password: 'password123',
);

// Sign out
await authService.signOut();
```

### Database Operations

Generic CRUD operations with the DatabaseService:

```dart
import 'package:assassinsrewards/services/database_service.dart';

final dbService = DatabaseService();

// Create a record
final report = await dbService.insert(
  table: 'drug_reports',
  data: {
    'title': 'Incident Report',
    'description': 'Details...',
    'latitude': 40.7128,
    'longitude': -74.0060,
  },
);

// Read records
final reports = await dbService.getAll(
  table: 'drug_reports',
  orderBy: 'created_at',
  ascending: false,
  limit: 10,
);

// Update a record
await dbService.update(
  table: 'drug_reports',
  id: reportId,
  data: {'status': 'resolved'},
);

// Delete a record
await dbService.delete(
  table: 'drug_reports',
  id: reportId,
);
```

### Real-time Subscriptions

Listen to database changes in real-time:

```dart
// Subscribe to changes
final channel = dbService.subscribe(
  table: 'drug_reports',
  event: '*', // Listen to all events (INSERT, UPDATE, DELETE)
  callback: (payload) {
    print('Change detected: ${payload}');
    // Update your UI here
  },
);

// Later, unsubscribe
await dbService.unsubscribe(channel);
```

### State Management

Use the AuthProvider for reactive authentication state:

```dart
import 'package:provider/provider.dart';
import 'package:assassinsrewards/providers/auth_provider.dart';

// In your widget tree
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AuthProvider()),
  ],
  child: MyApp(),
);

// In your widgets
final authProvider = Provider.of<AuthProvider>(context);
if (authProvider.isAuthenticated) {
  // User is logged in
  final user = authProvider.currentUser;
}
```

## Available Routes

- `/login` - Original login page
- `/supabase_login` - Supabase-powered login screen
- `/signup` - User registration with Supabase
- `/home` - Main dashboard
- `/hotspots` - Interactive map view
- `/describe_case` - Submit a new report
- `/create_account` - Create account screen

## Environment Variables

Create a `.env` file in the project root with the following variables:

```env
# Supabase Configuration
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=your-supabase-anon-key
```

**Important**: Never commit `.env` file to version control!

## Database Schema

The application uses the following main tables:

- **profiles** - Extended user profile information
- **drug_reports** - Incident reports with location data
- **report_comments** - Comments on reports
- **hotspots** - Frequently reported areas
- **notifications** - User notifications

For detailed schema and setup SQL, see [docs/DATABASE_SCHEMA.md](docs/DATABASE_SCHEMA.md)

## Security

### Row Level Security (RLS)

All database tables use Row Level Security policies to ensure:
- Users can only access their own data (with exceptions for admin/police roles)
- Anonymous reports maintain privacy
- Sensitive data is protected

### Authentication

- Passwords are securely hashed by Supabase
- JWT tokens are used for session management
- Email verification available (optional)
- Password reset functionality included

### Best Practices

- Never hardcode API keys or secrets
- Use environment variables for configuration
- Enable RLS on all database tables
- Validate user input on both client and server
- Use HTTPS for all API requests

## Development

### Running Tests

```bash
flutter test
```

### Building for Production

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

## Supabase Setup Checklist

- [ ] Create Supabase project
- [ ] Get API credentials (URL and anon key)
- [ ] Create `.env` file with credentials
- [ ] Run database schema SQL
- [ ] Enable email authentication
- [ ] Set up Row Level Security policies
- [ ] Configure email templates (optional)
- [ ] Enable real-time for required tables
- [ ] Test authentication flow
- [ ] Create test user accounts

## Troubleshooting

### "SUPABASE_URL is not set"
- Ensure `.env` file exists in project root
- Check that environment variables are correctly named
- Verify `.env` is in the `assets` section of `pubspec.yaml`

### Authentication Issues
- Verify Supabase credentials are correct
- Check that email auth is enabled in Supabase dashboard
- Review RLS policies if access is denied

### Build Errors
- Run `flutter clean` and `flutter pub get`
- Check Flutter version compatibility
- Ensure all dependencies are up to date

For more troubleshooting tips, see [docs/SUPABASE_SETUP.md](docs/SUPABASE_SETUP.md)

## Documentation

- [Supabase Setup Guide](docs/SUPABASE_SETUP.md) - Complete Supabase configuration
- [Database Schema](docs/DATABASE_SCHEMA.md) - Database structure and SQL
- [Flutter Documentation](https://docs.flutter.dev/)
- [Supabase Documentation](https://supabase.com/docs)

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is a Flutter application for educational and development purposes.

## Support

For issues and questions:
- Check the [documentation](docs/)
- Review [Supabase documentation](https://supabase.com/docs)
- Open an issue on GitHub

## Acknowledgments

- Flutter team for the amazing framework
- Supabase for the backend infrastructure
- Google Maps for mapping capabilities
- All contributors to this project
