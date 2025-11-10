// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract RewardsContract {
    address public owner;
    mapping(address => uint256) public rewards;
    mapping(address => uint256) public pendingRewards;
    mapping(address => bool) public registeredUsers;
    
    // Reward amounts in wei (1 USDT = 1e6, but we'll use wei for ETH)
    uint256 public constant LOW_REWARD = 5 * 1e18;      // 5 tokens
    uint256 public constant MEDIUM_REWARD = 15 * 1e18;   // 15 tokens
    uint256 public constant HIGH_REWARD = 50 * 1e18;     // 50 tokens
    uint256 public constant CRITICAL_REWARD = 100 * 1e18; // 100 tokens
    
    struct RewardTransaction {
        address recipient;
        uint256 amount;
        string reportId;
        string severity;
        uint256 timestamp;
        bool paid;
    }
    
    RewardTransaction[] public transactions;
    mapping(address => uint256[]) public userTransactions;
    
    event RewardDistributed(
        address indexed recipient,
        uint256 amount,
        string reportId,
        string severity
    );
    
    event RewardPending(
        address indexed recipient,
        uint256 amount,
        string reportId,
        string severity
    );
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }
    
    constructor() {
        owner = msg.sender;
    }
    
    function registerUser(address user) public onlyOwner {
        registeredUsers[user] = true;
    }
    
    function calculateReward(string memory severity) public pure returns (uint256) {
        bytes32 severityHash = keccak256(bytes(severity));
        
        if (severityHash == keccak256(bytes("low"))) {
            return LOW_REWARD;
        } else if (severityHash == keccak256(bytes("medium"))) {
            return MEDIUM_REWARD;
        } else if (severityHash == keccak256(bytes("high"))) {
            return HIGH_REWARD;
        } else if (severityHash == keccak256(bytes("critical"))) {
            return CRITICAL_REWARD;
        }
        return LOW_REWARD; // Default
    }
    
    function addPendingReward(
        address recipient,
        string memory reportId,
        string memory severity
    ) public onlyOwner {
        require(registeredUsers[recipient], "User not registered");
        
        uint256 amount = calculateReward(severity);
        pendingRewards[recipient] += amount;
        
        transactions.push(RewardTransaction({
            recipient: recipient,
            amount: amount,
            reportId: reportId,
            severity: severity,
            timestamp: block.timestamp,
            paid: false
        }));
        
        uint256 txIndex = transactions.length - 1;
        userTransactions[recipient].push(txIndex);
        
        emit RewardPending(recipient, amount, reportId, severity);
    }
    
    function approveReward(uint256 transactionIndex) public onlyOwner {
        require(transactionIndex < transactions.length, "Invalid transaction index");
        RewardTransaction storage transaction = transactions[transactionIndex];
        require(!transaction.paid, "Reward already paid");
        
        // Transfer reward (in a real scenario, you'd transfer tokens)
        // For now, we'll just mark it as paid and update balances
        pendingRewards[transaction.recipient] -= transaction.amount;
        rewards[transaction.recipient] += transaction.amount;
        transaction.paid = true;
        
        emit RewardDistributed(
            transaction.recipient,
            transaction.amount,
            transaction.reportId,
            transaction.severity
        );
    }
    
    function getTotalRewards(address user) public view returns (uint256) {
        return rewards[user];
    }
    
    function getPendingRewards(address user) public view returns (uint256) {
        return pendingRewards[user];
    }
    
    function getUserTransactionCount(address user) public view returns (uint256) {
        return userTransactions[user].length;
    }
    
    function getUserTransaction(address user, uint256 index) public view returns (
        address recipient,
        uint256 amount,
        string memory reportId,
        string memory severity,
        uint256 timestamp,
        bool paid
    ) {
        require(index < userTransactions[user].length, "Invalid index");
        uint256 txIndex = userTransactions[user][index];
        RewardTransaction memory tx = transactions[txIndex];
        return (tx.recipient, tx.amount, tx.reportId, tx.severity, tx.timestamp, tx.paid);
    }
    
    function getTransactionCount() public view returns (uint256) {
        return transactions.length;
    }
}

