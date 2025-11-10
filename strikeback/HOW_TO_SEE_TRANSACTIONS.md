# How to See Transactions in the App

## Step 1: Enter Contract Address (REQUIRED)

**In the app dialog, enter:**
```
0x9d7510F9E799517d7c423409D32624a833c2bea7
```

This is the **Contract Address** - the address of your deployed smart contract.

---

## Step 2: Private Key (OPTIONAL - but needed to see transactions)

### Option A: Use a Ganache Account (Recommended)

1. **Open Ganache**
2. **Pick any account** (e.g., Account 1, 2, 3, etc.)
3. **Click the key icon** (🔑) next to the account
4. **Copy the Private Key** (starts with `0x`, 66 characters)
5. **In the app:**
   - Check "Use specific Ganache account"
   - Paste the private key
   - Click "Connect"

**Why this works:**
- Ganache accounts are pre-funded with 100 ETH
- You can use them to interact with the contract
- They're consistent (same account every time)

### Option B: Let App Generate (Won't show transactions initially)

- Don't check the checkbox
- Leave private key empty
- App will generate a random wallet

**Problem:** This new wallet won't have any transactions yet because:
- It's not registered in the contract
- No rewards have been added for this address

---

## Step 3: Add Test Transactions

After connecting, you need to add some test data. Here's how:

### Method 1: Using Truffle Console

1. **Open a new terminal** (keep the app running)
2. **Run:**
   ```bash
   npx truffle console --network development
   ```

3. **In the console, run:**
   ```javascript
   // Get the contract
   let contract = await RewardsContract.deployed()
   
   // Get your wallet address from the Flutter app (shown in Overview tab)
   // Let's say it's: 0xYourWalletAddress
   
   // Register your wallet address
   await contract.registerUser('0xYourWalletAddress')
   
   // Add some test rewards
   await contract.addPendingReward('0xYourWalletAddress', 'report-1', 'high')
   await contract.addPendingReward('0xYourWalletAddress', 'report-2', 'medium')
   await contract.addPendingReward('0xYourWalletAddress', 'report-3', 'critical')
   
   // Approve one reward (to make it "paid")
   await contract.approveReward(0)
   ```

4. **Go back to the Flutter app**
5. **Pull down to refresh** (or click the refresh icon)
6. **Go to Transactions tab** - you should see the transactions!

---

## Quick Setup Guide

### To See Transactions Immediately:

1. **In Ganache:** Copy the private key of Account 1 (the one used for deployment)
   - Click the key icon next to Account 1
   - Copy the private key

2. **In Flutter App:**
   - Contract Address: `0x9d7510F9E799517d7c423409D32624a833c2bea7`
   - Check "Use specific Ganache account"
   - Paste the private key from Account 1
   - Click "Connect"

3. **Add test data using Truffle console** (see Method 1 above)

4. **Refresh the app** - transactions will appear!

---

## What You'll See

After adding test data, the **Transactions tab** will show:
- ✅ All transactions (paid and pending)
- ✅ Transaction hashes
- ✅ Amounts
- ✅ Dates
- ✅ Status (PAID/PENDING)
- ✅ Severity levels

---

## Summary

**To see transactions, you need:**

1. ✅ **Contract Address:** `0x9d7510F9E799517d7c423409D32624a833c2bea7` (always the same)
2. ✅ **Private Key:** From Ganache (any account's private key)
3. ✅ **Test Data:** Add some rewards using Truffle console

**The contract address tells the app WHERE the contract is.**
**The private key tells the app WHICH account to use.**
**The test data is WHAT transactions to display.**

