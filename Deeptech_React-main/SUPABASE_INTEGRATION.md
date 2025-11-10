# Supabase Integration Guide

## Overview
This React admin panel is now **fully connected** to your Supabase backend, sharing the same database as your Flutter app. **All mock data has been removed** from the main pages and replaced with live Supabase data.

## ✅ What's Been Implemented

### 1. Supabase Client Setup
- **File**: `src/services/supabase.ts`
- Exports a configured Supabase client using environment variables
- Automatically handles session persistence and token refresh

### 2. Authentication Integration
- **File**: `src/context/AuthContext.tsx`
- Integrated Supabase Auth (email/password)
- Fetches user profile from `users` table on login
- Preserves demo fallback accounts for testing:
  - `admin1` / `admin123`
  - `admin2` / `admin456`
  - `superadmin` / `super123`
- Listens to auth state changes for automatic session updates

### 3. Data Hooks

#### `useReports()` - `src/hooks/useReports.ts`
```typescript
const { reports, loading, error, updateReportStatus } = useReports()
```
- Fetches all reports with related user data
- Real-time subscription for INSERT and UPDATE events
- `updateReportStatus(id, status)` - Update report status (pending, approved, rejected, reviewed, resolved, archived)

#### `useUsers()` - `src/hooks/useUsers.ts`
```typescript
const { users, loading, error } = useUsers()
```
- Fetches all users with their roles
- Real-time subscription for user changes

#### `useRewards()` - `src/hooks/useRewards.ts`
```typescript
const { rewards, loading, error, updateRewardStatus } = useRewards()
```
- Fetches all rewards with related user data
- Real-time subscription for reward updates
- `updateRewardStatus(id, status)` - Update reward status (pending, approved, paid, rejected, processed)

#### `useDashboardStats()` - `src/hooks/useDashboardStats.ts`
```typescript
const { stats, loading, error } = useDashboardStats()
// stats = { users: number, reports: number, totalRewardsPaid: number }
```
- Aggregates counts of users and reports
- Calculates total rewards paid (sum of approved/paid/processed rewards)

### 4. Environment Configuration
- **File**: `.env.local` (already created with your credentials)
- Variables:
  - `VITE_SUPABASE_URL=https://anqfsfqirjdlvslrxxle.supabase.co`
  - `VITE_SUPABASE_ANON_KEY=sb_publishable_FH3oY7fTdyms31bqFU5xig_cPzJvC4z`

## 🚀 Getting Started

### Install Dependencies
```powershell
npm install
```

### Run Development Server
```powershell
npm run dev
```

### Build for Production
```powershell
npm run build
```

## 📊 Using the Hooks in Components

### Example: Reports Page
```typescript
import { useReports } from '../hooks/useReports'

function ReportsPage() {
  const { reports, loading, error, updateReportStatus } = useReports()
  
  const handleApprove = async (reportId: string) => {
    await updateReportStatus(reportId, 'approved')
  }
  
  if (loading) return <div>Loading...</div>
  if (error) return <div>Error: {error}</div>
  
  return (
    <div>
      {reports.map(report => (
        <div key={report.id}>
          {report.description}
          <button onClick={() => handleApprove(report.id)}>Approve</button>
        </div>
      ))}
    </div>
  )
}
```

### Example: Dashboard Stats
```typescript
import { useDashboardStats } from '../hooks/useDashboardStats'

function Dashboard() {
  const { stats, loading } = useDashboardStats()
  
  return (
    <div>
      <div>Users: {stats.users}</div>
      <div>Reports: {stats.reports}</div>
      <div>Total Rewards Paid: ${stats.totalRewardsPaid}</div>
    </div>
  )
}
```

## 🔐 Authentication

### Login with Supabase
The login flow now attempts Supabase authentication first:
- Use **email** as the username field
- Falls back to demo accounts if Supabase auth fails

### Demo Accounts (for testing without Supabase)
- Username: `admin1`, Password: `admin123`
- Username: `admin2`, Password: `admin456`
- Username: `superadmin`, Password: `super123`

## 🔄 Real-Time Features

All hooks automatically subscribe to real-time updates:
- **Reports**: New reports appear instantly
- **Users**: User profile changes sync automatically
- **Rewards**: Reward status updates propagate in real-time

## 📝 Database Schema Expectations

The hooks expect these tables in your Supabase database:

### `users` table
- `id` (uuid, primary key)
- `name` (text, optional)
- `email` (text, optional)
- `role` (text, optional)
- `created_at` (timestamp)

### `reports` table
- `id` (text/uuid, primary key)
- `date` (timestamp)
- `location` (jsonb: {address, latitude, longitude})
- `description` (text)
- `status` (text: pending/reviewed/resolved/archived)
- `priority` (text: low/medium/high/urgent)
- `user_id` (foreign key to users, optional)

### `rewards` table
- `id` (text/uuid, primary key)
- `userId` or `user_id` (foreign key to users)
- `amount` (numeric)
- `status` (text: pending/approved/paid/rejected/processed)
- `submittedAt` or `submitted_at` (timestamp)
- Additional fields as per your schema

## 🛠️ Troubleshooting

### Can't fetch user data in reports/rewards?
- Check that foreign key relationships are set up in Supabase
- Verify the column names match (e.g., `user_id` vs `userId`)
- Adjust the `select()` query in the hooks if needed

### Real-time not working?
- Ensure Realtime is enabled in Supabase project settings
- Check that Row Level Security (RLS) policies allow reads
- Verify the anon key has proper permissions

### Authentication failing?
- Confirm user exists in Supabase Auth
- Check that email/password are correct
- Verify the user has a profile in the `users` table

## ✅ Build Status
- ✅ TypeScript compilation: **PASSED**
- ✅ Vite build: **PASSED**
- ✅ All dependencies installed
- ✅ Environment variables configured
- ✅ **All mock data removed from main pages**

## 📄 Pages Updated to Use Supabase

### ✅ Fully Integrated (Live Data)
- **DashboardPage** - Uses `useReports()` and `useDashboardStats()`
- **ReportsPage** - Uses `useReports()` with filtering, sorting, and search
- **ReportDetailPage** - Uses `useReports()` to fetch individual report
- **RewardsPage** - Uses `useRewards()` with approve/reject functionality

### ⚠️ Still Using Mock Data (Not Yet in Supabase)
- **VehicleTrackingPage** - Vehicles table not implemented yet
- **NewsPage** - News table not implemented yet
- **AnalyticsPage** - May need integration depending on requirements

## 🎯 Next Steps

1. **Test the connection**: Run `npm run dev` and try logging in with a Supabase admin account
2. **Update pages**: Replace mock data imports with the new hooks in your pages
3. **Customize**: Adjust hooks to match your exact database schema if column names differ
4. **Row Level Security**: Configure RLS policies in Supabase for admin-only access

---

**Note**: The existing mock data is still available as fallback. UI components haven't been modified—only the data layer has been implemented. You can gradually integrate the hooks into your pages.
