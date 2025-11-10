import { useEffect, useState, useRef } from 'react'
import { supabase } from '../services/supabase'
import type { Reward } from '../types'

export function useRewards() {
  const [rewards, setRewards] = useState<Reward[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const channelRef = useRef<any | null>(null)

  useEffect(() => {
    let mounted = true

    const fetchRewards = async () => {
      setLoading(true)
      try {
        const { data, error } = await supabase.from('rewards').select('*, user:users(id, name, email)').order('submittedAt', { ascending: false })
        if (error) {
          console.warn('[useRewards] fetch error', error)
          setError(error.message)
          const { data: raw, error: rawErr } = await supabase.from('rewards').select('*').order('submittedAt', { ascending: false })
          if (rawErr) {
            setError(rawErr.message)
            setRewards([])
          } else {
            setRewards((raw as any[]) || [])
          }
        } else {
          setRewards((data as any) || [])
        }
      } catch (err: any) {
        setError(err?.message ?? String(err))
      } finally {
        if (mounted) setLoading(false)
      }
    }

    fetchRewards()

    const channel = supabase.channel('public:rewards')
    channel.on('postgres_changes', { event: '*', schema: 'public', table: 'rewards' }, (payload: any) => {
      if (payload.event === 'INSERT') {
        setRewards((prev) => [payload.new, ...prev])
      } else if (payload.event === 'UPDATE') {
        setRewards((prev) => prev.map(r => (r.id === payload.new.id ? payload.new : r)))
      }
    })

    channel.subscribe()
    channelRef.current = channel

    return () => {
      mounted = false
      if (channelRef.current) channelRef.current.unsubscribe()
    }
  }, [])

  const updateRewardStatus = async (id: string, status: 'pending' | 'approved' | 'paid' | 'rejected' | 'processed') => {
    try {
      const { data, error } = await supabase.from('rewards').update({ status }).eq('id', id).select()
      if (error) throw error
      if (data && data.length > 0) {
        const updated = data[0] as Reward
        setRewards((prev) => prev.map((r) => (r.id === updated.id ? { ...r, ...updated } : r)))
        return updated
      }
    } catch (err: any) {
      console.error('[useRewards] update error', err)
      throw err
    }
  }

  return { rewards, loading, error, updateRewardStatus }
}
