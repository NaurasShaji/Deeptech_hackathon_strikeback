import 'package:flutter/material.dart';
import 'screens/login_page.dart';
import 'screens/create_account_screen.dart';
import 'screens/describe_case_screen.dart';
import 'screens/home_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/debug_connection_screen.dart';
import 'screens/reports_list_page.dart';
import 'screens/report_detail_page.dart';
import 'screens/profile_screen.dart';
import 'screens/rewards_screen.dart';
import 'widgets/auth_wrapper.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/welcome': (context) => const LoginScreen(),
  '/login': (context) => LoginPage(),
  '/supabase_login': (context) => const LoginScreen(),
  '/signup': (context) => const SignupScreen(),
  '/debug': (context) => const DebugConnectionScreen(),
  '/home': (context) => const AuthWrapper(child: HomeScreen()),
  '/create_account': (context) => const CreateAccountScreen(),
  '/describe_case': (context) => const AuthWrapper(child: DescribeCaseScreen()),
  '/reports': (context) => const AuthWrapper(child: ReportsListPage()),
  '/profile': (context) => const AuthWrapper(child: ProfileScreen()),
  '/rewards': (context) => const AuthWrapper(child: RewardsScreen()),
};
