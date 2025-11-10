import { createContext, useContext, useState, useEffect, ReactNode } from 'react'
import { supabase } from '../services/supabase'

interface Admin {
  id: string
  username: string
  name?: string
  email?: string
  role?: string
}

interface AuthContextType {
  admin: Admin | null
  login: (username: string, password: string) => Promise<boolean>
  logout: () => Promise<void>
  isAuthenticated: boolean
}

const AuthContext = createContext<AuthContextType | undefined>(undefined)

// Keep demo fallback admins for local demo/testing
const mockAdmins = [
  { id: '1', username: 'admin1', password: 'admin123', name: 'Admin One', role: 'admin' as const },
  { id: '2', username: 'admin2', password: 'admin456', name: 'Admin Two', role: 'admin' as const },
  { id: '3', username: 'superadmin', password: 'super123', name: 'Super Admin', role: 'super_admin' as const },
]

export function AuthProvider({ children }: { children: ReactNode }) {
  const [admin, setAdmin] = useState<Admin | null>(null)
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
    // Try to restore from Supabase session first
    let mounted = true

    const restore = async () => {
      try {
        const { data } = await supabase.auth.getSession()
        const sessionUser = data?.session?.user
        if (sessionUser) {
          // try to read profile from `profiles` table
          const { data: profile } = await supabase
            .from('profiles')
            .select('id, display_name, role, email')
            .eq('id', sessionUser.id)
            .maybeSingle()

          const adminObj: Admin = {
            id: sessionUser.id,
            username: sessionUser.email ?? sessionUser.id,
            name: profile?.display_name ?? undefined,
            email: sessionUser.email ?? undefined,
            role: profile?.role ?? undefined,
          }

          if (mounted) {
            setAdmin(adminObj)
            localStorage.setItem('admin', JSON.stringify(adminObj))
          }
        } else {
          // fallback to local storage demo admin
          const saved = localStorage.getItem('admin')
          if (saved && mounted) {
            try {
              setAdmin(JSON.parse(saved))
            } catch (err) {
              localStorage.removeItem('admin')
            }
          }
        }
      } catch (err) {
        console.warn('[Auth] restore error', err)
      } finally {
        if (mounted) setIsLoading(false)
      }
    }

    restore()

  const { data: listener } = supabase.auth.onAuthStateChange((event: string, session: any) => {
      if (event === 'SIGNED_OUT') {
        setAdmin(null)
        localStorage.removeItem('admin')
      }
      if (event === 'SIGNED_IN' && session?.user) {
        ;(async () => {
          const u = session.user
          const { data: profile } = await supabase
            .from('profiles')
            .select('id, display_name, role, email')
            .eq('id', u.id)
            .maybeSingle()

          const adminObj: Admin = {
            id: u.id,
            username: u.email ?? u.id,
            name: profile?.display_name ?? undefined,
            email: u.email ?? undefined,
            role: profile?.role ?? undefined,
          }
          setAdmin(adminObj)
          localStorage.setItem('admin', JSON.stringify(adminObj))
        })()
      }
    })

    return () => {
      mounted = false
      if (listener && typeof listener.subscription?.unsubscribe === 'function') {
        listener.subscription.unsubscribe()
      }
    }
  }, [])

  const login = async (username: string, password: string): Promise<boolean> => {
    // Try Supabase sign-in (username is treated as email)
    try {
      const { data, error } = await supabase.auth.signInWithPassword({
        email: username,
        password,
      })

      if (error) {
        console.warn('[Auth] supabase signIn error:', error)
        // fall through to demo fallback
      } else if (data?.user) {
        const u = data.user
        // try to fetch profile from `profiles` table
        const { data: profile } = await supabase
          .from('profiles')
          .select('id, display_name, role, email')
          .eq('id', u.id)
          .maybeSingle()

        const adminObj: Admin = {
          id: u.id,
          username: u.email ?? u.id,
          name: profile?.display_name ?? undefined,
          email: u.email ?? undefined,
          role: profile?.role ?? undefined,
        }
        setAdmin(adminObj)
        localStorage.setItem('admin', JSON.stringify(adminObj))
        return true
      }
    } catch (err) {
      console.warn('[Auth] signIn exception', err)
    }

    // Demo fallback for local/demo accounts
    await new Promise((r) => setTimeout(r, 300))
    const foundAdmin = mockAdmins.find((a) => a.username === username && a.password === password)
    if (foundAdmin) {
      const { password: _, ...adminData } = foundAdmin
      setAdmin(adminData as Admin)
      localStorage.setItem('admin', JSON.stringify(adminData))
      return true
    }

    return false
  }

  const logout = async () => {
    try {
      await supabase.auth.signOut()
    } catch (err) {
      console.warn('[Auth] signOut error', err)
    }
    setAdmin(null)
    localStorage.removeItem('admin')
  }

  if (isLoading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gray-50">
        <div className="text-gray-600">Loading...</div>
      </div>
    )
  }

  return (
    <AuthContext.Provider value={{ admin, login, logout, isAuthenticated: !!admin }}>
      {children}
    </AuthContext.Provider>
  )
}

export function useAuth() {
  const context = useContext(AuthContext)
  if (context === undefined) {
    throw new Error('useAuth must be used within an AuthProvider')
  }
  return context
}

