# Blockchain Setup Guide

This guide will help you set up the blockchain integration with Ganache and Truffle.

## Prerequisites

1. **Ganache** - Ethereum blockchain for development
2. **Truffle** - Development framework for Ethereum
3. **Node.js** - Required for Truffle

## Step 1: Install Dependencies

### Install Node.js dependencies:
```bash
npm install
```

This will install Truffle and other required packages.

## Step 2: Start Ganache

1. Open Ganache application
2. Create a new workspace or use the default
3. Make sure it's running on port **7545** (default)
4. Note down one of the account addresses and private keys (you'll need this)

## Step 3: Compile Smart Contracts

```bash
npx truffle compile
```

This will compile the `RewardsContract.sol` smart contract.

## Step 4: Deploy Smart Contract

```bash
npx truffle migrate --network development
```

This will deploy the contract to your local Ganache blockchain.

**Important:** After deployment, you'll see output like:
```
RewardsContract: 0x1234567890abcdef...
```

**Copy this contract address** - you'll need it in the Flutter app!

## Step 5: Configure Flutter App

1. Run the Flutter app
2. When prompted, enter the contract address from Step 4
3. The app will connect to Ganache and load your rewards

## Step 6: Register a User (Optional)

If you want to test adding rewards, you need to register a user first. You can do this in the Truffle console:

```bash
npx truffle console --network development
```

Then in the console:
```javascript
// Get the deployed contract
let contract = await RewardsContract.deployed()

// Register a user (use your wallet address from Ganache)
await contract.registerUser('0xYourWalletAddress')

// Add a pending reward
await contract.addPendingReward('0xYourWalletAddress', 'report-1', 'high')

// Approve a reward (to move it from pending to paid)
await contract.approveReward(0)
```

## Troubleshooting

### Contract not found
- Make sure Ganache is running
- Verify the contract address is correct
- Try redeploying: `npx truffle migrate --reset --network development`

### Connection refused
- Check that Ganache is running on port 7545
- Verify the URL in `blockchain_service.dart` matches your Ganache port

### Transaction failed
- Make sure you have enough ETH in your account (Ganache gives you 100 ETH by default)
- Check that the account is registered: `await contract.registeredUsers('0xYourAddress')`

## Smart Contract Functions

- `registerUser(address)` - Register a user to receive rewards (owner only)
- `addPendingReward(address, reportId, severity)` - Add a pending reward (owner only)
- `approveReward(uint256)` - Approve and pay a pending reward (owner only)
- `getTotalRewards(address)` - Get total rewards for a user
- `getPendingRewards(address)` - Get pending rewards for a user
- `getUserTransactions(address)` - Get all transactions for a user

## Reward Structure

- Low: 5 tokens
- Medium: 15 tokens
- High: 50 tokens
- Critical: 100 tokens

