import { useEffect, useState, useRef } from 'react'
import { supabase } from '../services/supabase'
import type { Report } from '../types'

type ReportWithUser = Report & { user?: { id: string; name?: string; email?: string } }

export function useReports() {
  const [reports, setReports] = useState<ReportWithUser[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const channelRef = useRef<any | null>(null)

  useEffect(() => {
    let mounted = true

    const fetchReports = async () => {
      setLoading(true)
      try {
        console.log('[useReports] Starting fetch...')
        
        // Query drug_reports table (not reports)
        const { data, error, count } = await supabase
          .from('drug_reports')
          .select('*', { count: 'exact' })
          .order('created_at', { ascending: false })

        console.log('[useReports] Query result:', { data, error, count })

        if (error) {
          console.error('[useReports] Error fetching reports:', error)
          setError(error.message)
          setReports([])
        } else {
          console.log('[useReports] Successfully fetched', data?.length || 0, 'reports')
          console.log('[useReports] First report:', data?.[0])
          
          // Map Supabase columns to our Report type
          const mappedReports = (data || []).map((item: any) => ({
            id: item.id,
            date: new Date(item.created_at || item.incident_date),
            location: {
              address: item.address || '',
              latitude: item.latitude || 0,
              longitude: item.longitude || 0,
            },
            image: item.image_urls?.[0] || undefined,
            description: item.description || '',
            status: mapStatus(item.status),
            priority: mapSeverity(item.severity),
            category: item.drug_type || undefined,
            // Keep original data for reference
            ...item,
          }))
          
          setReports(mappedReports)
          setError(null)
        }
      } catch (err: any) {
        console.error('[useReports] Exception:', err)
        setError(err?.message ?? String(err))
      } finally {
        if (mounted) setLoading(false)
      }
    }

    fetchReports()

    // subscribe to real-time INSERT and UPDATE events
    const channel = supabase.channel('public:drug_reports')

    channel.on('postgres_changes', { event: 'INSERT', schema: 'public', table: 'drug_reports' }, (payload: any) => {
      console.log('[useReports] New report inserted:', payload.new)
      const newRow = mapSupabaseToReport(payload.new)
      setReports((prev) => [newRow, ...prev])
    })

    channel.on('postgres_changes', { event: 'UPDATE', schema: 'public', table: 'drug_reports' }, (payload: any) => {
      console.log('[useReports] Report updated:', payload.new)
      const updated = mapSupabaseToReport(payload.new)
      setReports((prev) => prev.map((r) => (r.id === updated.id ? { ...r, ...updated } : r)))
    })

    channel.subscribe()
    channelRef.current = channel

    return () => {
      mounted = false
      if (channelRef.current) channelRef.current.unsubscribe()
    }
  }, [])

  const updateReportStatus = async (id: string, status: 'pending' | 'approved' | 'rejected' | 'reviewed' | 'resolved' | 'archived') => {
    try {
      // Map our status to Supabase status
      const supabaseStatus = mapStatusToSupabase(status)
      const { data, error } = await supabase
        .from('drug_reports')
        .update({ status: supabaseStatus })
        .eq('id', id)
        .select()
        
      if (error) throw error
      
      if (data && data.length > 0) {
        const updated = mapSupabaseToReport(data[0])
        setReports((prev) => prev.map((r) => (r.id === updated.id ? { ...r, ...updated } : r)))
        return updated
      }
    } catch (err: any) {
      console.error('[useReports] update error', err)
      throw err
    }
  }

  return { reports, loading, error, updateReportStatus }
}

// Helper functions to map between Supabase and our types
function mapStatus(supabaseStatus: string): 'pending' | 'reviewed' | 'resolved' | 'archived' {
  const statusMap: Record<string, 'pending' | 'reviewed' | 'resolved' | 'archived'> = {
    'pending': 'pending',
    'investigating': 'reviewed',
    'resolved': 'resolved',
    'closed': 'archived',
  }
  return statusMap[supabaseStatus] || 'pending'
}

function mapStatusToSupabase(status: string): string {
  const statusMap: Record<string, string> = {
    'pending': 'pending',
    'reviewed': 'investigating',
    'resolved': 'resolved',
    'archived': 'closed',
    'approved': 'investigating',
    'rejected': 'closed',
  }
  return statusMap[status] || status
}

function mapSeverity(supabaseSeverity: string): 'low' | 'medium' | 'high' | 'urgent' {
  const severityMap: Record<string, 'low' | 'medium' | 'high' | 'urgent'> = {
    'low': 'low',
    'medium': 'medium',
    'high': 'high',
    'critical': 'urgent',
  }
  return severityMap[supabaseSeverity] || 'medium'
}

function mapSupabaseToReport(item: any): ReportWithUser {
  return {
    id: item.id,
    date: new Date(item.created_at || item.incident_date),
    location: {
      address: item.address || '',
      latitude: item.latitude || 0,
      longitude: item.longitude || 0,
    },
    image: item.image_urls?.[0] || undefined,
    description: item.description || '',
    status: mapStatus(item.status),
    priority: mapSeverity(item.severity),
    category: item.drug_type || undefined,
    ...item,
  }
}
