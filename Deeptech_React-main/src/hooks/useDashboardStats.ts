import { useEffect, useState } from 'react'
import { supabase } from '../services/supabase'

export function useDashboardStats() {
  const [stats, setStats] = useState({ users: 0, reports: 0, totalRewardsPaid: 0 })
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    let mounted = true

    const fetchStats = async () => {
      setLoading(true)
      try {
        const usersRes = await supabase.from('profiles').select('id', { count: 'exact' })
        const reportsRes = await supabase.from('drug_reports').select('id', { count: 'exact' })
        const rewardsRes = await supabase.from('rewards').select('amount, status')

        const usersCount = usersRes.count ?? 0
        const reportsCount = reportsRes.count ?? 0

        let totalPaid = 0
        if (rewardsRes.data) {
          totalPaid = (rewardsRes.data as any[])
            .filter(r => r.status === 'paid' || r.status === 'processed' || r.status === 'approved')
            .reduce((s, r) => s + (Number(r.amount) || 0), 0)
        }

        if (mounted) setStats({ users: usersCount, reports: reportsCount, totalRewardsPaid: totalPaid })
      } catch (err: any) {
        setError(err?.message ?? String(err))
      } finally {
        if (mounted) setLoading(false)
      }
    }

    fetchStats()

    return () => {
      mounted = false
    }
  }, [])

  return { stats, loading, error }
}
