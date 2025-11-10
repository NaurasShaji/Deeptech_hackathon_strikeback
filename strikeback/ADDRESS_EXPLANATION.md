# Understanding Addresses in Blockchain

## Two Types of Addresses

### 1. **Contract Address** (What you need to enter)
This is the address of your **deployed smart contract** on the blockchain.

**Example from your deployment:**
```
0x9d7510F9E799517d7c423409D32624a833c2bea7
```

**What it is:**
- The location of your `RewardsContract` smart contract on Ganache
- Created when you ran `npx truffle migrate`
- This is where all the reward logic lives
- Think of it as the "app" or "program" address

**Where to find it:**
- After running `npx truffle migrate`, you'll see:
  ```
  > contract address:    0x9d7510F9E799517d7c423409D32624a833c2bea7
  ```
- Or check `CONTRACT_ADDRESS.txt` file

---

### 2. **Wallet Address** (Your account - auto-generated)
This is **your personal account address** on the blockchain.

**Example:**
```
0xA5e911F0036103Fef51C1a10AcdE1cB784654f41
```

**What it is:**
- Your personal wallet/account on Ganache
- Where you receive rewards
- Generated automatically by the app (or from your Ganache account)
- Think of it as your "bank account" address

**Where to find it:**
- In Ganache: Look at the list of accounts (each has an address)
- In the app: After connecting, go to Wallet Address section

---

## Visual Comparison

```
┌─────────────────────────────────────────┐
│  CONTRACT ADDRESS                       │
│  (The Smart Contract)                   │
│  0x9d7510F9E799517d7c423409D32624a833c2bea7 │
│                                         │
│  This is like the "app" - it contains: │
│  • Reward rules                         │
│  • User registrations                   │
│  • Transaction history                  │
│  • Reward calculations                  │
└─────────────────────────────────────────┘
                    │
                    │ sends rewards to
                    ▼
┌─────────────────────────────────────────┐
│  WALLET ADDRESS                         │
│  (Your Account)                         │
│  0xA5e911F0036103Fef51C1a10AcdE1cB784654f41 │
│                                         │
│  This is like your "bank account":      │
│  • Receives rewards                     │
│  • Has ETH for gas fees                 │
│  • Your personal address                │
└─────────────────────────────────────────┘
```

---

## In Your App

### When Connecting:
1. **Contract Address** (Required):
   - Enter: `0x9d7510F9E799517d7c423409D32624a833c2bea7`
   - This tells the app WHERE the smart contract is

2. **Private Key** (Optional):
   - If you want to use a specific Ganache account
   - The app will generate one automatically if you don't provide it
   - This determines your **Wallet Address**

### After Connecting:
- The app will show your **Wallet Address** in the Overview tab
- This is where rewards are sent
- You can copy it to use in Truffle console for testing

---

## Real-World Analogy

**Contract Address** = The bank's address (where the bank is located)
- You need to know where the bank is to use its services

**Wallet Address** = Your account number (your personal account)
- This is where money gets deposited to you

---

## Quick Reference

| Type | Example | Where to Get It | Used For |
|------|---------|----------------|----------|
| **Contract Address** | `0x9d7510F9E799517d7c423409D32624a833c2bea7` | After `truffle migrate` | Connecting app to contract |
| **Wallet Address** | `0xA5e911F0036103Fef51C1a10AcdE1cB784654f41` | Ganache or auto-generated | Receiving rewards |

---

## Your Current Setup

**Contract Address (Enter this in the app):**
```
0x9d7510F9E799517d7c423409D32624a833c2bea7
```

**Ganache Account Addresses (You can use any of these):**
- Account 1: `0xA5e911F0036103Fef51C1a10AcdE1cB784654f41` (used for deployment)
- Account 2-10: Other Ganache accounts

**To use a Ganache account:**
1. Click the key icon in Ganache next to an account
2. Copy the private key
3. Check "Use specific Ganache account" in the app
4. Paste the private key

The app will then use that account's wallet address!

