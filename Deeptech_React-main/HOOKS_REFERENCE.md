# Quick Reference: Using Supabase Hooks

## Import Hooks

```typescript
import { useReports } from '../hooks/useReports'
import { useRewards } from '../hooks/useRewards'
import { useUsers } from '../hooks/useUsers'
import { useDashboardStats } from '../hooks/useDashboardStats'
```

## useReports()

### Basic Usage
```typescript
const { reports, loading, error, updateReportStatus } = useReports()
```

### Properties
- `reports: Report[]` - Array of all reports from Supabase
- `loading: boolean` - True while fetching data
- `error: string | null` - Error message if fetch fails
- `updateReportStatus(id, status)` - Update report status

### Update Status
```typescript
// Update a report's status
await updateReportStatus('report-id-123', 'approved')

// Available statuses
type ReportStatus = 'pending' | 'approved' | 'rejected' | 'reviewed' | 'resolved' | 'archived'
```

### Example Component
```typescript
function ReportsComponent() {
  const { reports, loading, error, updateReportStatus } = useReports()

  const handleApprove = async (reportId: string) => {
    try {
      await updateReportStatus(reportId, 'approved')
      alert('Report approved!')
    } catch (err) {
      alert('Failed to approve report')
    }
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

## useRewards()

### Basic Usage
```typescript
const { rewards, loading, error, updateRewardStatus } = useRewards()
```

### Properties
- `rewards: Reward[]` - Array of all rewards from Supabase
- `loading: boolean` - True while fetching data
- `error: string | null` - Error message if fetch fails
- `updateRewardStatus(id, status)` - Update reward status

### Update Status
```typescript
// Approve a reward
await updateRewardStatus('reward-id-456', 'approved')

// Reject a reward
await updateRewardStatus('reward-id-789', 'rejected')

// Mark as paid
await updateRewardStatus('reward-id-101', 'paid')

// Available statuses
type RewardStatus = 'pending' | 'approved' | 'paid' | 'rejected' | 'processed'
```

### Example Component
```typescript
function RewardsComponent() {
  const { rewards, loading, error, updateRewardStatus } = useRewards()

  const handleApprove = async (rewardId: string) => {
    try {
      await updateRewardStatus(rewardId, 'approved')
      alert('Reward approved!')
    } catch (err) {
      alert('Failed to approve')
    }
  }

  const handleReject = async (rewardId: string) => {
    try {
      await updateRewardStatus(rewardId, 'rejected')
      alert('Reward rejected!')
    } catch (err) {
      alert('Failed to reject')
    }
  }

  if (loading) return <div>Loading...</div>
  if (error) return <div>Error: {error}</div>

  return (
    <div>
      {rewards.filter(r => r.status === 'pending').map(reward => (
        <div key={reward.id}>
          ${reward.amount} - {reward.userName}
          <button onClick={() => handleApprove(reward.id)}>Approve</button>
          <button onClick={() => handleReject(reward.id)}>Reject</button>
        </div>
      ))}
    </div>
  )
}
```

## useUsers()

### Basic Usage
```typescript
const { users, loading, error } = useUsers()
```

### Properties
- `users: User[]` - Array of all users from Supabase
- `loading: boolean` - True while fetching data
- `error: string | null` - Error message if fetch fails

### Example Component
```typescript
function UsersComponent() {
  const { users, loading, error } = useUsers()

  if (loading) return <div>Loading users...</div>
  if (error) return <div>Error: {error}</div>

  return (
    <div>
      <h2>Total Users: {users.length}</h2>
      <ul>
        {users.map(user => (
          <li key={user.id}>
            {user.name} ({user.email}) - Role: {user.role}
          </li>
        ))}
      </ul>
    </div>
  )
}
```

## useDashboardStats()

### Basic Usage
```typescript
const { stats, loading, error } = useDashboardStats()
```

### Properties
- `stats.users: number` - Total number of users
- `stats.reports: number` - Total number of reports
- `stats.totalRewardsPaid: number` - Sum of all paid rewards
- `loading: boolean` - True while fetching data
- `error: string | null` - Error message if fetch fails

### Example Component
```typescript
function StatsComponent() {
  const { stats, loading, error } = useDashboardStats()

  if (loading) return <div>Loading stats...</div>
  if (error) return <div>Error: {error}</div>

  return (
    <div className="grid grid-cols-3 gap-4">
      <div className="card">
        <h3>Users</h3>
        <p>{stats.users}</p>
      </div>
      <div className="card">
        <h3>Reports</h3>
        <p>{stats.reports}</p>
      </div>
      <div className="card">
        <h3>Rewards Paid</h3>
        <p>${stats.totalRewardsPaid.toFixed(2)}</p>
      </div>
    </div>
  )
}
```

## Real-time Updates

All hooks automatically subscribe to Supabase real-time events. When data changes in the database:
- New items are automatically added to the arrays
- Updated items are automatically reflected in the UI
- No need to manually refresh or poll for updates

### Example: Listening to Changes
```typescript
function LiveReportsComponent() {
  const { reports } = useReports()
  
  // reports will automatically update when:
  // - A new report is inserted in Supabase
  // - An existing report is updated in Supabase
  
  return (
    <div>
      <h2>Live Reports (Real-time)</h2>
      {reports.map(r => <div key={r.id}>{r.description}</div>)}
    </div>
  )
}
```

## Error Handling Best Practices

```typescript
function RobustComponent() {
  const { reports, loading, error, updateReportStatus } = useReports()

  const handleUpdate = async (id: string, status: string) => {
    try {
      await updateReportStatus(id, status)
      // Success! The UI will auto-update via real-time subscription
    } catch (err) {
      console.error('Update failed:', err)
      // Show user-friendly error message
      alert('Failed to update report. Please try again.')
    }
  }

  // Show loading state
  if (loading) {
    return (
      <div className="flex items-center justify-center">
        <div className="spinner"></div>
        <p>Loading...</p>
      </div>
    )
  }

  // Show error state
  if (error) {
    return (
      <div className="error-container">
        <p>Error: {error}</p>
        <button onClick={() => window.location.reload()}>Retry</button>
      </div>
    )
  }

  // Show data
  return <div>{/* Your component */}</div>
}
```

## Common Patterns

### Filter and Search
```typescript
const { reports } = useReports()
const [searchTerm, setSearchTerm] = useState('')

const filtered = useMemo(() => {
  return reports.filter(r => 
    r.description.toLowerCase().includes(searchTerm.toLowerCase())
  )
}, [reports, searchTerm])
```

### Status Counts
```typescript
const { rewards } = useRewards()

const pending = rewards.filter(r => r.status === 'pending').length
const approved = rewards.filter(r => r.status === 'approved').length
const totalAmount = rewards.reduce((sum, r) => sum + r.amount, 0)
```

### Sorting
```typescript
const { reports } = useReports()

const sorted = useMemo(() => {
  return [...reports].sort((a, b) => 
    new Date(b.date).getTime() - new Date(a.date).getTime()
  )
}, [reports])
```

## Tips

1. **Always check loading and error states** before rendering data
2. **Use useMemo** for expensive filtering/sorting operations
3. **Don't modify the arrays directly** - they're managed by the hooks
4. **Real-time updates are automatic** - no need to manually refresh
5. **Update functions are async** - always use await or .then()

---

For more details, see `SUPABASE_INTEGRATION.md`
