import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/common_navigation_bar.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  _RewardsScreenState createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> with SingleTickerProviderStateMixin {
  final _supabase = Supabase.instance.client;
  late TabController _tabController;
  
  List<Map<String, dynamic>> _rewardHistory = [];
  List<Map<String, dynamic>> _pendingRewards = [];
  
  bool _isLoading = true;
  double _totalEarnings = 0.0;
  double _pendingEarnings = 0.0;
  int _totalReportsAccepted = 0;
  
  // Crypto wallet address (would be stored in user profile)
  String _walletAddress = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadRewardsData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadRewardsData() async {
    setState(() => _isLoading = true);
    
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      // Load user profile with wallet address
      final profileResponse = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      
      setState(() {
        _walletAddress = profileResponse['crypto_wallet'] ?? '';
      });

      // Load accepted reports with rewards
      final reportsResponse = await _supabase
          .from('drug_reports')
          .select()
          .eq('user_id', userId)
          .eq('status', 'resolved')
          .order('created_at', ascending: false);
      
      // Load pending reports (investigating status)
      final pendingResponse = await _supabase
          .from('drug_reports')
          .select()
          .eq('user_id', userId)
          .eq('status', 'investigating')
          .order('created_at', ascending: false);

      // Calculate rewards based on severity
      double totalEarned = 0.0;
      double pendingAmount = 0.0;
      
      List<Map<String, dynamic>> rewardsList = [];
      for (var report in reportsResponse) {
        final reward = _calculateReward(report['severity']);
        totalEarned += reward;
        rewardsList.add({
          ...report,
          'reward_amount': reward,
          'reward_status': 'paid',
        });
      }

      List<Map<String, dynamic>> pendingList = [];
      for (var report in pendingResponse) {
        final reward = _calculateReward(report['severity']);
        pendingAmount += reward;
        pendingList.add({
          ...report,
          'reward_amount': reward,
          'reward_status': 'pending',
        });
      }

      setState(() {
        _rewardHistory = rewardsList;
        _pendingRewards = pendingList;
        _totalEarnings = totalEarned;
        _pendingEarnings = pendingAmount;
        _totalReportsAccepted = rewardsList.length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading rewards: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  double _calculateReward(String? severity) {
    // Reward structure in crypto (e.g., USDT or custom token)
    switch (severity?.toLowerCase()) {
      case 'low':
        return 5.0;
      case 'medium':
        return 15.0;
      case 'high':
        return 50.0;
      case 'critical':
        return 100.0;
      default:
        return 5.0;
    }
  }

  Color _getSeverityColor(String? severity) {
    switch (severity?.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'high':
        return Colors.red;
      case 'critical':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Future<void> _showWalletDialog() async {
    final controller = TextEditingController(text: _walletAddress);
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Wallet Address'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your cryptocurrency wallet address to receive rewards:',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Wallet Address',
                hintText: '0x...',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newAddress = controller.text.trim();
              if (newAddress.isNotEmpty) {
                try {
                  final userId = _supabase.auth.currentUser?.id;
                  await _supabase.from('profiles').update({
                    'crypto_wallet': newAddress,
                  }).eq('id', userId!);
                  
                  setState(() => _walletAddress = newAddress);
                  Navigator.pop(context);
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Wallet address updated successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _copyWalletAddress() {
    if (_walletAddress.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _walletAddress));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wallet address copied!'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Rewards'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFFFEB3B),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadRewardsData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFFFFEB3B),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFFFFEB3B),
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Earned'),
            Tab(text: 'Pending'),
          ],
        ),
      ),
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(),
                    _buildEarnedTab(),
                    _buildPendingTab(),
                  ],
                ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CommonNavigationBar(currentIndex: 2),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return RefreshIndicator(
      onRefresh: _loadRewardsData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Earnings Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFEB3B), Color(0xFFFDD835)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFEB3B).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Earnings',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Icon(Icons.currency_bitcoin, size: 32, color: Colors.black),
                      const SizedBox(width: 8),
                      Text(
                        _totalEarnings.toStringAsFixed(2),
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'USDT',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '$_totalReportsAccepted reports accepted',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Stats Grid
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Pending',
                    '\$${_pendingEarnings.toStringAsFixed(2)}',
                    Icons.hourglass_empty,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Reports',
                    '${_pendingRewards.length}',
                    Icons.pending_actions,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Wallet Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.account_balance_wallet, color: Colors.black),
                      const SizedBox(width: 12),
                      const Text(
                        'Wallet Address',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: _showWalletDialog,
                        color: const Color(0xFFFFEB3B),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_walletAddress.isEmpty)
                    TextButton.icon(
                      onPressed: _showWalletDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Wallet Address'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFFFEB3B),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _walletAddress,
                              style: const TextStyle(
                                fontSize: 12,
                                fontFamily: 'monospace',
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy, size: 18),
                            onPressed: _copyWalletAddress,
                            color: Colors.grey[700],
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    'Rewards are sent to this wallet address when reports are verified.',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Reward Structure
            const Text(
              'Reward Structure',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildRewardTierCard('Low Severity', '\$5 USDT', Colors.green),
            _buildRewardTierCard('Medium Severity', '\$15 USDT', Colors.orange),
            _buildRewardTierCard('High Severity', '\$50 USDT', Colors.red),
            _buildRewardTierCard('Critical Severity', '\$100 USDT', Colors.purple),
            
            const SizedBox(height: 20),
            
            // Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Reports are reviewed within 24-48 hours. Rewards are sent automatically once verified.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blue[900],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardTierCard(String severity, String amount, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              severity,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarnedTab() {
    if (_rewardHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.monetization_on_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No rewards earned yet',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            const Text(
              'Submit reports to start earning!',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRewardsData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _rewardHistory.length,
        itemBuilder: (context, index) => _buildRewardCard(_rewardHistory[index], true),
      ),
    );
  }

  Widget _buildPendingTab() {
    if (_pendingRewards.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hourglass_empty, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No pending rewards',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRewardsData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _pendingRewards.length,
        itemBuilder: (context, index) => _buildRewardCard(_pendingRewards[index], false),
      ),
    );
  }

  Widget _buildRewardCard(Map<String, dynamic> reward, bool isPaid) {
    final severity = reward['severity'];
    final amount = reward['reward_amount'];
    final date = DateTime.tryParse(reward['created_at'] ?? '');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getSeverityColor(severity).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _getSeverityColor(severity)),
                  ),
                  child: Text(
                    severity?.toUpperCase() ?? 'UNKNOWN',
                    style: TextStyle(
                      color: _getSeverityColor(severity),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '\$${amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isPaid ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              reward['title'] ?? 'Report',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              reward['address'] ?? 'Unknown location',
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  isPaid ? Icons.check_circle : Icons.hourglass_empty,
                  size: 16,
                  color: isPaid ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  isPaid ? 'Paid' : 'Under Review',
                  style: TextStyle(
                    fontSize: 13,
                    color: isPaid ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                if (date != null)
                  Text(
                    DateFormat('MMM dd, yyyy').format(date),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
