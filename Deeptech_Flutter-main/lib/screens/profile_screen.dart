import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/common_navigation_bar.dart';

/// Profile Screen with document verification and user information
/// 
/// Features:
/// - Display user profile data
/// - Document verification cards (Aadhaar, PAN)
/// - User stats and verification status
/// - Logout functionality
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _supabase = Supabase.instance.client;
  final _displayNameController = TextEditingController();
  
  Map<String, dynamic>? _userProfile;
  List<Map<String, dynamic>> _userReports = [];
  bool _isLoading = true;
  int _verifiedDocuments = 0;

  final List<Map<String, dynamic>> _documents = [
    {
      'title': 'Aadhaar Card',
      'icon': Icons.badge,
      'number': '****_****_1234',
      'status': 'verified',
    },
    {
      'title': 'PAN Card',
      'icon': Icons.credit_card,
      'number': 'ABCDE1234F',
      'status': 'verified',
    },
    {
      'title': 'Driving License',
      'icon': Icons.directions_car,
      'number': 'DL********2023',
      'status': 'not_uploaded',
    },
    {
      'title': 'Passport',
      'icon': Icons.book,
      'number': 'P********2023',
      'status': 'not_uploaded',
    },
  ];

  Widget _buildStatBox(String label, String value, {Color? color}) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color ?? Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[400],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentCard(Map<String, dynamic> doc) {
    bool isVerified = doc['status'] == 'verified';
    _verifiedDocuments += isVerified ? 1 : 0;

    return Container(
      width: MediaQuery.of(context).size.width * 0.42,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F25),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          if (isVerified)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    doc['icon'] as IconData,
                    color: const Color(0xFFFFEB3B),
                    size: 24,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  doc['title'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isVerified ? doc['number'] as String : 'Not uploaded',
                  style: TextStyle(
                    color: isVerified ? const Color(0xFFFFEB3B) : Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      // TODO: Implement document upload/view
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.black12,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      isVerified ? 'View' : 'Upload',
                      style: const TextStyle(
                        color: Color(0xFFFFEB3B),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;
      
      // Load profile
      final profileResponse = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();
      
      _userProfile = profileResponse;
      _displayNameController.text = _userProfile?['display_name'] ?? '';
      
      // Load user's reports
      final reportsResponse = await _supabase
          .from('drug_reports')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(10);
      
      _userReports = List<Map<String, dynamic>>.from(reportsResponse as List);
      
      setState(() => _isLoading = false);
    } catch (e) {
      print('Error loading user data: $e');
      setState(() => _isLoading = false);
    }
  }



  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      await _supabase.auth.signOut();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/welcome');
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    final user = _supabase.auth.currentUser;
    final email = user?.email ?? 'No email';
    final displayName = _userProfile?['display_name'] ?? email.split('@').first;
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(color: Colors.black)),
        backgroundColor: const Color(0xFFFFEB3B),
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : RefreshIndicator(
              onRefresh: _loadUserData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFEB3B),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(30),
                          bottomRight: Radius.circular(30),
                        ),
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.black,
                            child: Text(
                              displayName[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[400],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildStatBox('Total Reports', _userReports.length.toString()),
                              Container(
                                height: 40,
                                width: 1,
                                color: Colors.grey[700],
                              ),
                              _buildStatBox(
                                'Verification',
                                _userProfile?['is_verified'] == true ? 'Verified' : 'Pending',
                                color: _userProfile?['is_verified'] == true ? Colors.green : Colors.orange,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    // Documents Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'KYC Documents',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _verifiedDocuments >= 2 ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _verifiedDocuments >= 2 ? 'KYC Verified' : 'KYC Pending',
                                  style: TextStyle(
                                    color: _verifiedDocuments >= 2 ? Colors.green : Colors.orange,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 180,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: (_documents.length / 2).ceil(),
                              itemBuilder: (context, pairIndex) {
                                final startIndex = pairIndex * 2;
                                final endIndex = startIndex + 1;
                                return Row(
                                  children: [
                                    _buildDocumentCard(_documents[startIndex]),
                                    if (endIndex < _documents.length)
                                      _buildDocumentCard(_documents[endIndex]),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    const SizedBox(height: 32),
                    
                    // Actions Section
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFFEB3B), width: 2),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.article_outlined, color: Color(0xFFFFEB3B)),
                            title: const Text(
                              'My Reports',
                              style: TextStyle(color: Colors.black),
                            ),
                            trailing: const Icon(Icons.chevron_right, color: Color(0xFFFFEB3B)),
                            onTap: () => Navigator.pushNamed(context, '/reports'),
                          ),
                          Divider(height: 1, color: const Color(0xFFFFEB3B)),
                          ListTile(
                            leading: const Icon(Icons.logout, color: Colors.red),
                            title: const Text(
                              'Logout',
                              style: TextStyle(color: Colors.red),
                            ),
                            onTap: _logout,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: const CommonNavigationBar(currentIndex: 3),
    );
  }
}
