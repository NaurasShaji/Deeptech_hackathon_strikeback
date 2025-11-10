# Truffle Console Commands - Step by Step

## Step 1: Get Your Wallet Address from Flutter App

1. **In the Flutter app**, after connecting:
   - Go to **Overview** tab
   - Look for **"Wallet Address"** section
   - **Copy your wallet address** (starts with `0x`, 42 characters)
   - Example: `0xA5e911F0036103Fef51C1a10AcdE1cB784654f41`

---

## Step 2: In Truffle Console

Run these commands **one by one**:

```javascript
// 1. Get the contract instance
let contract = await RewardsContract.deployed()

// 2. Get all accounts (optional - to see available accounts)
let accounts = await web3.eth.getAccounts()
console.log("Available accounts:", accounts)

// 3. REPLACE 'YOUR_WALLET_ADDRESS' with the address from Flutter app
// Example: await contract.registerUser('0xA5e911F0036103Fef51C1a10AcdE1cB784654f41')
await contract.registerUser('YOUR_WALLET_ADDRESS')

// 4. Add some test rewards (replace YOUR_WALLET_ADDRESS)
await contract.addPendingReward('YOUR_WALLET_ADDRESS', 'report-1', 'high')
await contract.addPendingReward('YOUR_WALLET_ADDRESS', 'report-2', 'medium')
await contract.addPendingReward('YOUR_WALLET_ADDRESS', 'report-3', 'low')
await contract.addPendingReward('YOUR_WALLET_ADDRESS', 'report-4', 'critical')

// 5. Approve the first reward (makes it "paid")
await contract.approveReward(0)

// 6. Approve the second reward
await contract.approveReward(1)
```

---

## Step 3: Verify It Worked

After running the commands, you should see transaction hashes like:
```
'0x1234567890abcdef...'
```

---

## Step 4: Refresh Flutter App

1. **Go back to the Flutter app**
2. **Pull down to refresh** (or click the refresh icon in the app bar)
3. **Go to Transactions tab**
4. **You should see your transactions!**

---

## Example with Real Address

If your wallet address is `0xA5e911F0036103Fef51C1a10AcdE1cB784654f41`, run:

```javascript
let contract = await RewardsContract.deployed()
await contract.registerUser('0xA5e911F0036103Fef51C1a10AcdE1cB784654f41')
await contract.addPendingReward('0xA5e911F0036103Fef51C1a10AcdE1cB784654f41', 'report-1', 'high')
await contract.addPendingReward('0xA5e911F0036103Fef51C1a10AcdE1cB784654f41', 'report-2', 'medium')
await contract.approveReward(0)
```

---

## Troubleshooting

**Error: "User not registered"**
- Make sure you ran `registerUser()` first
- Check that the address matches exactly (case-sensitive)

**Error: "Only owner can call"**
- The contract owner is the account that deployed it (usually Account 1 in Ganache)
- Make sure you're using the owner account in Truffle console

**No transactions showing:**
- Make sure you refreshed the Flutter app
- Check that the wallet address in the app matches the one you used in Truffle
- Verify Ganache is still running

