# Using a Specific Ganache Account

## How to Use Your Ganache Account

### Step 1: Get Your Private Key from Ganache

1. Open Ganache
2. Look at the list of accounts
3. Click the **key icon** (🔑) next to the account you want to use
4. Copy the **Private Key** (it starts with `0x` and is 66 characters long)

### Step 2: Connect in the Flutter App

1. When the "Connect to Blockchain" dialog appears:
   - **Contract Address:** Enter `0x9d7510F9E799517d7c423409D32624a833c2bea7`
   - **Check the box:** "Use specific Ganache account"
   - **Private Key:** Paste your Ganache account's private key
   - Click **"Connect"**

### Step 3: Verify Your Account

After connecting, you can:
- View your wallet address in the app (it should match the Ganache account address)
- Use this account to receive rewards
- The account will have 100 ETH from Ganache for gas fees

## Example

**Ganache Account:**
- Address: `0xA5e911F0036103Fef51C1a10AcdE1cB784654f41`
- Private Key: `0x4f3edf983ac636a65a842ce7c78d9aa706d3b113bce9c46f30d7d21715b23b1d`

**In the App:**
- Contract Address: `0x9d7510F9E799517d7c423409D32624a833c2bea7`
- Private Key: `0x4f3edf983ac636a65a842ce7c78d9aa706d3b113bce9c46f30d7d21715b23b1d`

## Benefits of Using a Ganache Account

✅ **Pre-funded:** Ganache accounts come with 100 ETH for gas fees  
✅ **Consistent:** Same account every time you restart  
✅ **Testable:** Easy to test with known accounts  
✅ **Traceable:** Can see transactions in Ganache UI  

## Security Note

⚠️ **Never use Ganache private keys in production!**  
These are for development only. In production, use a secure wallet like MetaMask.

