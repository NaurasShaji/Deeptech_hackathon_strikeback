# Ganache Quick Start Guide

## Option 1: Quickstart (Recommended for Testing)

**Use this if you want to get started immediately with default settings.**

### Steps:
1. **Open Ganache** application
2. Click **"Quickstart"** button
3. Ganache will automatically:
   - Create 10 test accounts with 100 ETH each
   - Start on port **7545** (default)
   - Generate accounts with known private keys

### What you get:
- ✅ Ready to use immediately
- ✅ 10 pre-funded accounts
- ✅ Port 7545 (matches our config)
- ✅ No configuration needed

### Important Settings (already set):
- **Hostname:** 127.0.0.1
- **Port:** 7545
- **Network ID:** 5777 (or similar)
- **Chain ID:** 1337

### Using Quickstart Accounts:
You can use any of the 10 accounts shown. Each account has:
- **Address** (starts with 0x...)
- **Private Key** (click the key icon to reveal)

**For the Flutter app:** You can use any account's private key, or the app will generate one automatically.

---

## Option 2: New Workspace (For Custom Setup)

**Use this if you need custom settings or want to save your workspace.**

### Steps:
1. **Open Ganache** application
2. Click **"New Workspace"** (or "Workspaces" → "New Workspace")
3. Configure settings:

#### Workspace Settings:
- **Workspace Name:** `StrikeBack Development` (or any name)
- **Server Tab:**
  - **Hostname:** `127.0.0.1`
  - **Port:** `7545` (IMPORTANT: Must match this!)
  - **Network ID:** `5777` (or leave default)
  - **Chain ID:** `1337` (or leave default)

#### Accounts Tab:
- **Number of Accounts:** `10` (default is fine)
- **Default Balance:** `100` ETH (default is fine)
- **Or:** Import accounts with specific private keys

#### Advanced Tab (usually fine as default):
- **Gas Limit:** `6721975`
- **Gas Price:** `20000000000`

4. Click **"Save Workspace"**

### Benefits of New Workspace:
- ✅ Saves your configuration
- ✅ Can reload the same accounts later
- ✅ Can customize settings
- ✅ Better for team development

---

## Which Should You Choose?

### Choose **Quickstart** if:
- ✅ You want to start immediately
- ✅ Default settings are fine
- ✅ You're just testing
- ✅ You don't need to save workspace

### Choose **New Workspace** if:
- ✅ You want to save your setup
- ✅ You need custom port/network settings
- ✅ You're working with a team
- ✅ You want to import specific accounts

---

## After Starting Ganache:

### 1. Verify It's Running:
- You should see 10 accounts listed
- Each account shows balance (100 ETH)
- Status should show "RUNNING"

### 2. Note the RPC Server:
- Should show: `HTTP://127.0.0.1:7545`
- This is what Truffle and Flutter will connect to

### 3. Get Account Info (if needed):
- Click the key icon (🔑) next to any account to reveal private key
- Copy the address (0x...) for use in contracts

### 4. Deploy Your Contract:
```bash
npx truffle compile
npx truffle migrate --network development
```

### 5. Copy Contract Address:
After deployment, copy the contract address (starts with 0x...)

### 6. Use in Flutter App:
- When the app starts, enter the contract address
- The app will connect to Ganache automatically

---

## Troubleshooting:

### Port 7545 Already in Use:
- Close other Ganache instances
- Or change port in Ganache settings (and update `truffle-config.js`)

### Can't Connect from Flutter:
- Make sure Ganache is running
- Check port is 7545
- Verify RPC server shows `HTTP://127.0.0.1:7545`

### Accounts Have No Balance:
- Reset Ganache (Settings → Reset)
- Or create a new workspace

---

## Quick Reference:

| Setting | Quickstart | New Workspace |
|---------|-----------|---------------|
| Port | 7545 (auto) | 7545 (set manually) |
| Accounts | 10 (auto) | Customizable |
| Balance | 100 ETH each | Customizable |
| Saved | No | Yes |
| Speed | Instant | 30 seconds |

**Recommendation:** Start with **Quickstart** for testing, use **New Workspace** for development.

