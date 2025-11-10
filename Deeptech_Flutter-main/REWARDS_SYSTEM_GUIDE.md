# 💰 Cryptocurrency Rewards System

## Overview

The **Assassins Rewards** app now features a comprehensive cryptocurrency rewards system that pays users in **USDT** (Tether) for submitting verified drug activity reports.

## 🎯 How It Works

### 1. Submit a Report
- Users submit reports about drug activities through the app
- Reports are categorized by severity: Low, Medium, High, or Critical
- Each report includes location, description, images, and other details

### 2. Report Review Process
- Submitted reports go into "**Pending**" status
- Admin/Police review the reports and change status to "**Investigating**"
- After verification, reports are marked as "**Resolved**"
- Only **Resolved** reports are eligible for rewards

### 3. Automatic Reward Calculation
Reports are rewarded based on severity level:

| Severity | Reward Amount |
|----------|---------------|
| Low      | $5 USDT       |
| Medium   | $15 USDT      |
| High     | $50 USDT      |
| Critical | $100 USDT     |

### 4. Wallet Setup
- Users must add their cryptocurrency wallet address in the Rewards screen
- Supports any ERC-20 compatible wallet (MetaMask, Trust Wallet, etc.)
- Wallet address is stored securely in the user's profile

### 5. Payment Distribution
- Rewards are automatically calculated when reports are marked as "Resolved"
- Payments are sent to the user's registered wallet address
- Users can track their earnings history in the Rewards screen

## 📱 Rewards Screen Features

### Three Tabs:

#### **Overview Tab**
- **Total Earnings**: Shows cumulative USDT earned
- **Pending Rewards**: Amount waiting for report verification
- **Wallet Management**: Add/edit cryptocurrency wallet address
- **Reward Structure**: Clear breakdown of reward tiers
- **Info Section**: Payment timeline and process details

#### **Earned Tab**
- List of all paid rewards from resolved reports
- Shows report details, severity, amount earned, and payment date
- Status indicator showing "Paid" with green checkmark

#### **Pending Tab**
- List of reports currently under investigation
- Shows potential reward amounts
- Status indicator showing "Under Review" with orange hourglass
- Updates in real-time as reports are verified

## 🔧 Technical Implementation

### Database Schema
Added `crypto_wallet` column to `profiles` table:
```sql
ALTER TABLE public.profiles ADD COLUMN crypto_wallet TEXT;
```

### Reward Calculation Logic
```dart
double _calculateReward(String? severity) {
  switch (severity?.toLowerCase()) {
    case 'low': return 5.0;
    case 'medium': return 15.0;
    case 'high': return 50.0;
    case 'critical': return 100.0;
    default: return 5.0;
  }
}
```

### Real-time Data Integration
- Connects to Supabase `drug_reports` table
- Filters reports by `user_id` and `status`
- Calculates rewards dynamically based on severity
- Pulls wallet address from `profiles` table

## 🚀 User Experience

### Home Screen Integration
- Prominent **"Earn Crypto Rewards"** banner with yellow gradient
- Direct navigation to Rewards screen via banner or bottom navigation
- Bottom navigation includes dedicated Rewards icon (💰)

### Navigation Flow
```
Home Screen → Rewards Button → Rewards Screen
              ↓
         View Earnings
              ↓
    Track Pending Rewards
              ↓
      Manage Wallet Address
```

## 🔐 Security Features

1. **Authentication Required**: Only authenticated users can access rewards
2. **Wallet Validation**: Users must add wallet before receiving payments
3. **Report Verification**: Only admin-verified reports count for rewards
4. **RLS Policies**: Supabase Row Level Security ensures users only see their own rewards

## 📊 Statistics Tracking

The system tracks:
- ✅ Total earnings (lifetime)
- ⏳ Pending earnings (investigating reports)
- 📝 Number of accepted reports
- 💵 Individual reward amounts per report
- 📅 Payment dates

## 💡 Future Enhancements

Potential improvements:
- [ ] **Referral System**: Earn rewards for inviting friends
- [ ] **Leaderboard**: Top reporters each month
- [ ] **Bonus Multipliers**: Extra rewards for high-quality reports
- [ ] **Milestone Badges**: Achievement system
- [ ] **Instant Notifications**: Alert when rewards are paid
- [ ] **Multi-Currency Support**: BTC, ETH, USDC options
- [ ] **Withdrawal History**: Track all payouts
- [ ] **Tax Reporting**: Generate earning statements

## 🎨 UI/UX Highlights

- **Modern Design**: Yellow/black gradient for rewards elements
- **Clear Visual Hierarchy**: Color-coded severity badges
- **Loading States**: Shimmer effects during data fetch
- **Pull-to-Refresh**: Easy data updates
- **Empty States**: Helpful messages when no rewards exist
- **Copy Functionality**: One-tap wallet address copying
- **Responsive Cards**: Touch-friendly reward cards

## 📝 Database Setup

Run this SQL in your Supabase SQL Editor:

```sql
-- Add crypto wallet column
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_schema = 'public' 
    AND table_name = 'profiles' 
    AND column_name = 'crypto_wallet'
  ) THEN
    ALTER TABLE public.profiles ADD COLUMN crypto_wallet TEXT;
  END IF;
END $$;
```

Or run the migration file: `add_crypto_wallet_column.sql`

## 🎯 Key Benefits

For **Users**:
- 💰 Earn real money for civic duty
- 🔒 Secure cryptocurrency payments
- 📈 Track earnings transparently
- ⚡ Fast payment processing

For **Community**:
- 📊 Increased report submissions
- ✨ Higher quality reports
- 👥 Active user engagement
- 🌍 Safer neighborhoods

## 📞 Support

If you have questions about the rewards system:
1. Check the "Reward Structure" in the Overview tab
2. Review the info section for payment timelines
3. Ensure your wallet address is correctly formatted
4. Contact support if payments are delayed

---

**Remember**: Only verified reports from resolved cases receive rewards. Submit accurate, detailed reports with evidence for best results! 🎯
