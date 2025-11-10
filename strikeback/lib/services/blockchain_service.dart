import 'dart:convert';
import 'dart:math';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BlockchainService {
  static const String _ganacheUrl = 'http://127.0.0.1:7545';
  static const String _contractAddressKey = 'rewards_contract_address';
  static const String _privateKeyKey = 'user_private_key';
  
  late Web3Client _client;
  late EthereumAddress _contractAddress;
  late DeployedContract _contract;
  late Credentials _credentials;
  
  bool _initialized = false;
  
  // Contract ABI (simplified - in production, load from JSON)
  static const String _contractABI = '''
  [
    {
      "inputs": [],
      "name": "owner",
      "outputs": [{"internalType": "address", "name": "", "type": "address"}],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [{"internalType": "address", "name": "", "type": "address"}],
      "name": "rewards",
      "outputs": [{"internalType": "uint256", "name": "", "type": "uint256"}],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [{"internalType": "address", "name": "", "type": "address"}],
      "name": "pendingRewards",
      "outputs": [{"internalType": "uint256", "name": "", "type": "uint256"}],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [{"internalType": "address", "name": "user", "type": "address"}],
      "name": "registerUser",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [
        {"internalType": "address", "name": "recipient", "type": "address"},
        {"internalType": "string", "name": "reportId", "type": "string"},
        {"internalType": "string", "name": "severity", "type": "string"}
      ],
      "name": "addPendingReward",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [{"internalType": "uint256", "name": "transactionIndex", "type": "uint256"}],
      "name": "approveReward",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [{"internalType": "address", "name": "user", "type": "address"}],
      "name": "getTotalRewards",
      "outputs": [{"internalType": "uint256", "name": "", "type": "uint256"}],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [{"internalType": "address", "name": "user", "type": "address"}],
      "name": "getPendingRewards",
      "outputs": [{"internalType": "uint256", "name": "", "type": "uint256"}],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [{"internalType": "address", "name": "user", "type": "address"}],
      "name": "getUserTransactionCount",
      "outputs": [{"internalType": "uint256", "name": "", "type": "uint256"}],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [
        {"internalType": "address", "name": "user", "type": "address"},
        {"internalType": "uint256", "name": "index", "type": "uint256"}
      ],
      "name": "getUserTransaction",
      "outputs": [
        {"internalType": "address", "name": "recipient", "type": "address"},
        {"internalType": "uint256", "name": "amount", "type": "uint256"},
        {"internalType": "string", "name": "reportId", "type": "string"},
        {"internalType": "string", "name": "severity", "type": "string"},
        {"internalType": "uint256", "name": "timestamp", "type": "uint256"},
        {"internalType": "bool", "name": "paid", "type": "bool"}
      ],
      "stateMutability": "view",
      "type": "function"
    }
  ]
  ''';
  
  Future<void> initialize({String? contractAddress, String? privateKey}) async {
    if (_initialized) return;
    
    _client = Web3Client(_ganacheUrl, Client());
    
    final prefs = await SharedPreferences.getInstance();
    
    // Get or set contract address
    String? savedAddress = prefs.getString(_contractAddressKey);
    String? addressToUse;
    
    if (contractAddress != null) {
      addressToUse = contractAddress.trim();
    } else if (savedAddress != null) {
      addressToUse = savedAddress.trim();
    } else {
      throw Exception('Contract address not provided');
    }
    
    // Validate address format
    if (!addressToUse.startsWith('0x')) {
      throw Exception('Contract address must start with 0x');
    }
    
    if (addressToUse.length != 42) {
      throw Exception('Contract address must be 42 characters (0x + 40 hex characters). Got ${addressToUse.length} characters');
    }
    
    // Validate hex characters
    final hexPattern = RegExp(r'^0x[0-9a-fA-F]{40}$');
    if (!hexPattern.hasMatch(addressToUse)) {
      throw Exception('Contract address contains invalid hex characters');
    }
    
    try {
      _contractAddress = EthereumAddress.fromHex(addressToUse);
      if (contractAddress != null) {
        await prefs.setString(_contractAddressKey, addressToUse);
      }
    } catch (e) {
      throw Exception('Invalid contract address format: $e');
    }
    
    // Get or generate private key
    String? savedKey = prefs.getString(_privateKeyKey);
    String? keyToUse;
    
    if (privateKey != null) {
      // Validate private key format
      final trimmedKey = privateKey.trim();
      if (!trimmedKey.startsWith('0x')) {
        throw Exception('Private key must start with 0x');
      }
      if (trimmedKey.length != 66) {
        throw Exception('Private key must be 66 characters (0x + 64 hex). Got ${trimmedKey.length}');
      }
      final keyPattern = RegExp(r'^0x[0-9a-fA-F]{64}$');
      if (!keyPattern.hasMatch(trimmedKey)) {
        throw Exception('Private key contains invalid hex characters');
      }
      keyToUse = trimmedKey;
    } else if (savedKey != null) {
      keyToUse = savedKey.trim();
    } else {
      // Generate a random private key for demo
      // In production, user should import their own private key from Ganache or wallet
      final random = Random();
      final keyBytes = List<int>.generate(32, (_) => random.nextInt(256));
      keyToUse = '0x${keyBytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
    }
    
    try {
      _credentials = EthPrivateKey.fromHex(keyToUse);
      if (privateKey != null || keyToUse != savedKey) {
        await prefs.setString(_privateKeyKey, keyToUse);
      }
    } catch (e) {
      throw Exception('Invalid private key format: $e');
    }
    
    // Load contract
    final contractAbi = ContractAbi.fromJson(_contractABI, 'RewardsContract');
    _contract = DeployedContract(contractAbi, _contractAddress);
    
    _initialized = true;
  }
  
  Future<String> getContractAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_contractAddressKey) ?? '';
  }
  
  Future<String> getUserAddress() async {
    if (!_initialized) await initialize();
    return _credentials.address.hex;
  }
  
  Future<String> getPrivateKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_privateKeyKey) ?? '';
  }
  
  Future<void> setContractAddress(String address) async {
    _contractAddress = EthereumAddress.fromHex(address);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_contractAddressKey, address);
    
    // Reload contract
    final contractAbi = ContractAbi.fromJson(_contractABI, 'RewardsContract');
    _contract = DeployedContract(contractAbi, _contractAddress);
  }
  
  Future<BigInt> getTotalRewards(String userAddress) async {
    if (!_initialized) await initialize();
    
    final function = _contract.function('getTotalRewards');
    final result = await _client.call(
      contract: _contract,
      function: function,
      params: [EthereumAddress.fromHex(userAddress)],
    );
    
    return result.first as BigInt;
  }
  
  Future<BigInt> getPendingRewards(String userAddress) async {
    if (!_initialized) await initialize();
    
    final function = _contract.function('getPendingRewards');
    final result = await _client.call(
      contract: _contract,
      function: function,
      params: [EthereumAddress.fromHex(userAddress)],
    );
    
    return result.first as BigInt;
  }
  
  Future<List<Map<String, dynamic>>> getUserTransactions(String userAddress) async {
    if (!_initialized) await initialize();
    
    final countFunction = _contract.function('getUserTransactionCount');
    final countResult = await _client.call(
      contract: _contract,
      function: countFunction,
      params: [EthereumAddress.fromHex(userAddress)],
    );
    
    final count = (countResult.first as BigInt).toInt();
    List<Map<String, dynamic>> transactions = [];
    
    final txFunction = _contract.function('getUserTransaction');
    for (int i = 0; i < count; i++) {
      final result = await _client.call(
        contract: _contract,
        function: txFunction,
        params: [EthereumAddress.fromHex(userAddress), BigInt.from(i)],
      );
      
      transactions.add({
        'recipient': (result[0] as EthereumAddress).hex,
        'amount': (result[1] as BigInt).toDouble() / 1e18,
        'reportId': result[2] as String,
        'severity': result[3] as String,
        'timestamp': (result[4] as BigInt).toInt(),
        'paid': result[5] as bool,
      });
    }
    
    return transactions;
  }
  
  Future<String> addPendingReward({
    required String recipientAddress,
    required String reportId,
    required String severity,
  }) async {
    if (!_initialized) await initialize();
    
    final function = _contract.function('addPendingReward');
    final transactionHash = await _client.sendTransaction(
      _credentials,
      Transaction.callContract(
        contract: _contract,
        function: function,
        parameters: [
          EthereumAddress.fromHex(recipientAddress),
          reportId,
          severity,
        ],
      ),
      chainId: 1337, // Ganache default chain ID
    );
    
    // Wait for transaction to be mined
    await _client.getTransactionReceipt(transactionHash);
    
    return transactionHash;
  }
  
  Future<String> registerUser(String userAddress) async {
    if (!_initialized) await initialize();
    
    final function = _contract.function('registerUser');
    final transactionHash = await _client.sendTransaction(
      _credentials,
      Transaction.callContract(
        contract: _contract,
        function: function,
        parameters: [EthereumAddress.fromHex(userAddress)],
      ),
      chainId: 1337,
    );
    
    // Wait for transaction to be mined
    await _client.getTransactionReceipt(transactionHash);
    
    return transactionHash;
  }
  
  Future<Map<String, dynamic>?> getTransactionReceipt(String txHash) async {
    if (!_initialized) await initialize();
    
    try {
      final receipt = await _client.getTransactionReceipt(txHash);
      if (receipt != null) {
        // Convert transaction hash to hex string
        String hashHex = txHash;
        if (receipt.transactionHash != null) {
          hashHex = '0x${receipt.transactionHash.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
        }
        
        return {
          'hash': hashHex,
          'blockNumber': receipt.blockNumber?.toString() ?? 'N/A',
          'gasUsed': receipt.gasUsed?.toString() ?? 'N/A',
          'status': receipt.status == true ? 'Success' : 'Failed',
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  void dispose() {
    _client.dispose();
  }
}

