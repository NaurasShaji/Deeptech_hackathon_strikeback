import { useEffect, useState, useRef } from 'react'
import { supabase } from '../services/supabase'

export function useUsers() {
  const [users, setUsers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const channelRef = useRef<any | null>(null)

  useEffect(() => {
    let mounted = true

    const fetchUsers = async () => {
      setLoading(true)
      try {
        const { data, error } = await supabase.from('profiles').select('id, display_name, email, role').order('created_at', { ascending: false })
        if (error) {
          setError(error.message)
          setUsers([])
        } else {
          // Map display_name to name for consistency
          const mappedUsers = (data || []).map((u: any) => ({
            ...u,
            name: u.display_name || u.email,
          }))
          setUsers(mappedUsers)
        }
      } catch (err: any) {
        setError(err?.message ?? String(err))
      } finally {
        if (mounted) setLoading(false)
      }
    }

    fetchUsers()

    const channel = supabase.channel('public:profiles')
    channel.on('postgres_changes', { event: '*', schema: 'public', table: 'profiles' }, (payload: any) => {
      if (payload.eventType === 'INSERT' || payload.event === 'INSERT') {
        setUsers((prev) => [payload.new, ...prev])
      } else if (payload.eventType === 'UPDATE' || payload.event === 'UPDATE') {
        setUsers((prev) => prev.map(u => (u.id === payload.new.id ? payload.new : u)))
      } else if (payload.eventType === 'DELETE' || payload.event === 'DELETE') {
        setUsers((prev) => prev.filter(u => u.id !== payload.old.id))
      }
    })

    channel.subscribe()
    channelRef.current = channel

    return () => {
      mounted = false
      if (channelRef.current) channelRef.current.unsubscribe()
    }
  }, [])

  return { users, loading, error }
}
