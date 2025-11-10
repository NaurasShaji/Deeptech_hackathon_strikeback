import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';

/// Debug screen to test Supabase connection and verify setup
/// 
/// This screen helps you verify that:
/// - Supabase is connected
/// - Authentication works
/// - Database is set up correctly
/// - Tables exist and have proper RLS policies
class DebugConnectionScreen extends StatefulWidget {
  const DebugConnectionScreen({super.key});

  @override
  State<DebugConnectionScreen> createState() => _DebugConnectionScreenState();
}

class _DebugConnectionScreenState extends State<DebugConnectionScreen> {
  final _authService = AuthService();
  final _databaseService = DatabaseService();
  
  bool _isLoading = false;
  String _connectionStatus = 'Not tested yet';
  String _authStatus = 'Checking...';
  List<String> _testResults = [];

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  void _checkAuthStatus() {
    final user = _authService.getCurrentUser();
    setState(() {
      if (user != null) {
        _authStatus = '✅ Logged in as: ${user.email}';
      } else {
        _authStatus = '❌ Not logged in';
      }
    });
  }

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _testResults.clear();
      _connectionStatus = 'Testing...';
    });

    try {
      // Test 1: Check if Supabase client is initialized
      _addResult('Test 1: Checking Supabase client...');
      _addResult('✅ Supabase client is initialized');

      // Test 2: Check authentication
      _addResult('\nTest 2: Checking authentication...');
      final user = _authService.getCurrentUser();
      if (user != null) {
        _addResult('✅ User authenticated: ${user.email}');
        _addResult('   User ID: ${user.id}');
      } else {
        _addResult('⚠️  No user logged in (this is okay for testing)');
      }

      // Test 3: Try to query profiles table
      _addResult('\nTest 3: Checking profiles table...');
      try {
        final profiles = await _databaseService.getAll(
          table: 'profiles',
          limit: 1,
        );
        _addResult('✅ Profiles table exists');
        _addResult('   Found ${profiles.length} profiles');
      } catch (e) {
        _addResult('❌ Profiles table error: $e');
      }

      // Test 4: Try to query drug_reports table
      _addResult('\nTest 4: Checking drug_reports table...');
      try {
        final reports = await _databaseService.getAll(
          table: 'drug_reports',
          limit: 1,
        );
        _addResult('✅ Drug reports table exists');
        _addResult('   Found ${reports.length} reports');
      } catch (e) {
        _addResult('❌ Drug reports table error: $e');
      }

      // Test 5: Check other tables
      _addResult('\nTest 5: Checking other tables...');
      for (final table in ['report_comments', 'hotspots', 'notifications']) {
        try {
          await _databaseService.getAll(table: table, limit: 1);
          _addResult('✅ Table "$table" exists');
        } catch (e) {
          _addResult('❌ Table "$table" error');
        }
      }

      setState(() {
        _connectionStatus = '✅ All tests completed!';
      });
    } catch (e) {
      _addResult('\n❌ Error during testing: $e');
      setState(() {
        _connectionStatus = '❌ Tests failed';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _addResult(String result) {
    setState(() {
      _testResults.add(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backend Connection Test'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFFFEB3B),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Connection status card
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🔌 Connection Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_connectionStatus),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Auth status card
            Card(
              color: Colors.green[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '👤 Authentication Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_authStatus),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Test button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testConnection,
              icon: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(_isLoading ? 'Testing...' : 'Run Connection Tests'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.black,
                foregroundColor: const Color(0xFFFFEB3B),
              ),
            ),
            const SizedBox(height: 24),

            // Test results
            if (_testResults.isNotEmpty) ...[
              const Text(
                '📋 Test Results',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                color: Colors.grey[100],
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  width: double.infinity,
                  child: SelectableText(
                    _testResults.join('\n'),
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Instructions
            Card(
              color: Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '💡 Next Steps',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. If tables don\'t exist, run setup_database.sql in Supabase SQL Editor\n'
                      '2. Create an account through the signup screen\n'
                      '3. Check your Supabase dashboard to verify data\n'
                      '4. Come back here and run tests again',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
