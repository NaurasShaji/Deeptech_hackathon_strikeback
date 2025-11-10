import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../widgets/common_navigation_bar.dart';
import '../services/blockchain_service.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  _RewardsScreenState createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final BlockchainService _blockchainService = BlockchainService();
  
  List<Map<String, dynamic>> _rewardHistory = [];
  List<Map<String, dynamic>> _pendingRewards = [];
  
  bool _isLoading = true;
  bool _blockchainConnected = false;
  double _totalEarnings = 0.0;
  double _pendingEarnings = 0.0;
  int _totalReportsAccepted = 0;
  
  // Crypto wallet address
  String _walletAddress = '';
  String _contractAddress = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initializeBlockchain();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _blockchainService.dispose();
    super.dispose();
  }

  Future<void> _initializeBlockchain() async {
    try {
      // Try to get saved contract address
      final savedAddress = await _blockchainService.getContractAddress();
      if (savedAddress.isNotEmpty) {
        await _blockchainService.initialize(contractAddress: savedAddress);
        setState(() {
          _contractAddress = savedAddress;
          _blockchainConnected = true;
        });
        await _loadRewardsData();
      } else {
        // Show dialog to enter contract address
        _showContractAddressDialog();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Blockchain connection error: $e'),
            backgroundColor: Colors.orange,
            action: SnackBarAction(
              label: 'Retry',
              onPressed: _initializeBlockchain,
            ),
          ),
        );
      }
    }
  }

  Future<void> _loadRewardsData() async {
    if (!_blockchainConnected) {
      setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      // Get user wallet address
      _walletAddress = await _blockchainService.getUserAddress();
      
      // Get rewards from blockchain
      final totalRewards = await _blockchainService.getTotalRewards(_walletAddress);
      final pendingRewards = await _blockchainService.getPendingRewards(_walletAddress);
      final transactions = await _blockchainService.getUserTransactions(_walletAddress);

      // Separate paid and pending transactions
      List<Map<String, dynamic>> rewardsList = [];
      List<Map<String, dynamic>> pendingList = [];
      
      for (var tx in transactions) {
        final rewardData = {
          'id': tx['reportId'] ?? '',
          'title': 'Report ${tx['reportId']}',
          'address': 'Blockchain Transaction',
          'severity': tx['severity'] ?? 'low',
          'reward_amount': tx['amount'] ?? 0.0,
          'reward_status': tx['paid'] == true ? 'paid' : 'pending',
          'created_at': DateTime.fromMillisecondsSinceEpoch((tx['timestamp'] as int) * 1000).toIso8601String(),
          'txHash': tx['txHash'] ?? '', // Will be populated when transactions are made
          'recipient': tx['recipient'] ?? '',
        };
        
        if (tx['paid'] == true) {
          rewardsList.add(rewardData);
        } else {
          pendingList.add(rewardData);
        }
      }

      setState(() {
        _rewardHistory = rewardsList;
        _pendingRewards = pendingList;
        _totalEarnings = totalRewards.toDouble() / 1e18;
        _pendingEarnings = pendingRewards.toDouble() / 1e18;
        _totalReportsAccepted = rewardsList.length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading rewards: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showContractAddressDialog() async {
    final contractController = TextEditingController(text: _contractAddress);
    final privateKeyController = TextEditingController();
    bool useGanacheAccount = false;
    
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Connect to Blockchain'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Contract Address (Required):',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: contractController,
                  decoration: const InputDecoration(
                    labelText: 'Contract Address',
                    hintText: '0x9d7510F9E799517d7c423409D32624a833c2bea7',
                    border: OutlineInputBorder(),
                    helperText: 'Must be 42 characters (0x + 40 hex)',
                  ),
                  textCapitalization: TextCapitalization.none,
                  autocorrect: false,
                  onChanged: (value) {
                    final cleaned = value.replaceAll(' ', '').toLowerCase();
                    if (cleaned != value) {
                      contractController.value = TextEditingValue(
                        text: cleaned,
                        selection: TextSelection.collapsed(offset: cleaned.length),
                      );
                    }
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: useGanacheAccount,
                      onChanged: (value) {
                        setDialogState(() {
                          useGanacheAccount = value ?? false;
                        });
                      },
                    ),
                    const Expanded(
                      child: Text(
                        'Use specific Ganache account',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                if (useGanacheAccount) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Ganache Account Private Key (Optional):',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: privateKeyController,
                    decoration: const InputDecoration(
                      labelText: 'Private Key',
                      hintText: '0x... (66 characters)',
                      border: OutlineInputBorder(),
                      helperText: 'Leave empty to generate a new account',
                    ),
                    textCapitalization: TextCapitalization.none,
                    autocorrect: false,
                    obscureText: true,
                    onChanged: (value) {
                      final cleaned = value.replaceAll(' ', '').toLowerCase();
                      if (cleaned != value) {
                        privateKeyController.value = TextEditingValue(
                          text: cleaned,
                          selection: TextSelection.collapsed(offset: cleaned.length),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '💡 Tip: Click the key icon in Ganache to reveal the private key',
                    style: TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                ],
                const SizedBox(height: 8),
                const Text(
                  'Make sure Ganache is running on port 7545',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final address = contractController.text.trim();
                final privateKey = privateKeyController.text.trim();
                
                if (address.isEmpty) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a contract address'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                  return;
                }
                
                if (!address.startsWith('0x')) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Address must start with 0x'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                  return;
                }
                
                if (address.length != 42) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Address must be 42 characters. Current: ${address.length}'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                  return;
                }
                
                // Validate private key if provided
                if (useGanacheAccount && privateKey.isNotEmpty) {
                  if (!privateKey.startsWith('0x')) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Private key must start with 0x'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                    return;
                  }
                  
                  if (privateKey.length != 66) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Private key must be 66 characters. Current: ${privateKey.length}'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                    return;
                  }
                }
                
                try {
                  await _blockchainService.initialize(
                    contractAddress: address,
                    privateKey: useGanacheAccount && privateKey.isNotEmpty ? privateKey : null,
                  );
                  setState(() {
                    _contractAddress = address;
                    _blockchainConnected = true;
                  });
                  Navigator.pop(context);
                  await _loadRewardsData();
                  
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(useGanacheAccount && privateKey.isNotEmpty
                            ? 'Connected using Ganache account!'
                            : 'Connected to blockchain!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Connection failed: ${e.toString()}'),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 5),
                      ),
                    );
                  }
                }
              },
              child: const Text('Connect'),
            ),
          ],
        ),
      ),
    );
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
        title: const Text('Wallet Address'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Ethereum wallet address:',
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
              readOnly: true,
            ),
            const SizedBox(height: 8),
            const Text(
              'This address is generated from your private key. Rewards are sent here.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _walletAddress));
                    Navigator.pop(context);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Wallet address copied!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
            child: const Text('Copy'),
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
            Tab(text: 'Transactions'),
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
                    _buildTransactionsTab(),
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

  Widget _buildTransactionsTab() {
    // Combine all transactions (paid + pending)
    final allTransactions = [..._rewardHistory, ..._pendingRewards];
    
    // Sort by date (newest first)
    allTransactions.sort((a, b) {
      final dateA = DateTime.tryParse(a['created_at'] ?? '');
      final dateB = DateTime.tryParse(b['created_at'] ?? '');
      if (dateA == null || dateB == null) return 0;
      return dateB.compareTo(dateA);
    });

    if (allTransactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No transactions yet',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            const Text(
              'Transactions will appear here once rewards are processed',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRewardsData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: allTransactions.length,
        itemBuilder: (context, index) {
          final transaction = allTransactions[index];
          final isPaid = transaction['reward_status'] == 'paid';
          final txHash = transaction['txHash'] ?? '';
          final date = DateTime.tryParse(transaction['created_at'] ?? '');
          
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: InkWell(
              onTap: () => _showTransactionDetails(transaction),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isPaid ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isPaid ? Colors.green : Colors.orange,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isPaid ? Icons.check_circle : Icons.pending,
                                size: 14,
                                color: isPaid ? Colors.green : Colors.orange,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isPaid ? 'PAID' : 'PENDING',
                                style: TextStyle(
                                  color: isPaid ? Colors.green : Colors.orange,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '\$${transaction['reward_amount'].toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isPaid ? Colors.green : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.description, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            transaction['title'] ?? 'Report',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (txHash.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(Icons.receipt_long, size: 16, color: Colors.blue[600]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              txHash,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.blue[700],
                                fontFamily: 'monospace',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy, size: 16),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: txHash));
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Transaction hash copied!'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        if (date != null)
                          Text(
                            DateFormat('MMM dd, yyyy • HH:mm').format(date),
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getSeverityColor(transaction['severity']).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            (transaction['severity'] ?? 'low').toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              color: _getSeverityColor(transaction['severity']),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRewardCard(Map<String, dynamic> reward, bool isPaid) {
    final severity = reward['severity'];
    final amount = reward['reward_amount'];
    final date = DateTime.tryParse(reward['created_at'] ?? '');
    final txHash = reward['txHash'] ?? '';
    final reportId = reward['id'] ?? '';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showTransactionDetails(reward),
        borderRadius: BorderRadius.circular(12),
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
              Row(
                children: [
                  Icon(Icons.account_balance_wallet, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      reward['address'] ?? 'Blockchain Transaction',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (txHash.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.receipt_long, size: 14, color: Colors.blue[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'TX: ${txHash.substring(0, 10)}...${txHash.substring(txHash.length - 8)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.blue[700],
                          fontFamily: 'monospace',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 16, color: Colors.grey[400]),
                  ],
                ),
              ],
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
      ),
    );
  }

  Future<void> _showTransactionDetails(Map<String, dynamic> reward) async {
    final severity = reward['severity'];
    final amount = reward['reward_amount'];
    final date = DateTime.tryParse(reward['created_at'] ?? '');
    final txHash = reward['txHash'] ?? '';
    final reportId = reward['id'] ?? '';
    final isPaid = reward['reward_status'] == 'paid';
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.receipt_long, color: Colors.blue[700]),
            const SizedBox(width: 8),
            const Text('Transaction Details'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Report ID', reportId),
              _buildDetailRow('Severity', severity?.toUpperCase() ?? 'UNKNOWN', 
                color: _getSeverityColor(severity)),
              _buildDetailRow('Amount', '\$${amount.toStringAsFixed(2)} USDT',
                color: isPaid ? Colors.green : Colors.orange),
              _buildDetailRow('Status', isPaid ? 'Paid' : 'Pending',
                color: isPaid ? Colors.green : Colors.orange),
              if (date != null)
                _buildDetailRow('Date', DateFormat('MMM dd, yyyy HH:mm').format(date)),
              _buildDetailRow('Wallet Address', _walletAddress, isMonospace: true),
              if (txHash.isNotEmpty) ...[
                const Divider(height: 24),
                _buildDetailRow('Transaction Hash', txHash, isMonospace: true),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: txHash));
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Transaction hash copied!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copy TX Hash'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                  ),
                ),
              ] else ...[
                const Divider(height: 24),
                Text(
                  'Transaction hash will appear after the reward is processed on the blockchain.',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600], fontStyle: FontStyle.italic),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color, bool isMonospace = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          SelectableText(
            value,
            style: TextStyle(
              fontSize: 14,
              color: color ?? Colors.black87,
              fontFamily: isMonospace ? 'monospace' : null,
            ),
          ),
        ],
      ),
    );
  }
}

