import { useMemo } from 'react'
import { Link } from 'react-router-dom'
import { 
  FileText, 
  AlertCircle, 
  CheckCircle, 
  Clock, 
  TrendingUp, 
  Car, 
  Newspaper,
  ArrowRight,
  MapPin,
  Calendar,
  Eye
} from 'lucide-react'
import { useReports } from '../hooks/useReports'
import { useDashboardStats } from '../hooks/useDashboardStats'
import { format } from 'date-fns'

export default function DashboardPage() {
  const { reports, loading: reportsLoading } = useReports()
  const { stats: dbStats, loading: statsLoading } = useDashboardStats()

  const stats = useMemo(() => {
    const totalReports = reports.length
    const pendingReports = reports.filter(r => r.status === 'pending').length
    const reviewedReports = reports.filter(r => r.status === 'reviewed').length
    const resolvedReports = reports.filter(r => r.status === 'resolved').length
    const urgentReports = reports.filter(r => r.priority === 'urgent').length

    // Reports from last 7 days
    const sevenDaysAgo = new Date()
    sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7)
    const recentReports = reports.filter(r => new Date(r.date) >= sevenDaysAgo).length

    // Resolution rate
    const resolutionRate = totalReports > 0 
      ? Math.round((resolvedReports / totalReports) * 100) 
      : 0

    return {
      totalReports,
      pendingReports,
      reviewedReports,
      resolvedReports,
      urgentReports,
      activeVehicles: 0, // Not tracked in Supabase yet
      publishedNews: 0, // Not tracked in Supabase yet
      recentReports,
      resolutionRate,
      totalUsers: dbStats.users,
      totalRewardsPaid: dbStats.totalRewardsPaid,
    }
  }, [reports, dbStats])

  const recentReports = useMemo(() => {
    return [...reports]
      .sort((a, b) => new Date(b.date).getTime() - new Date(a.date).getTime())
      .slice(0, 5)
  }, [reports])

  const urgentReports = useMemo(() => {
    return reports
      .filter(r => r.priority === 'urgent' || r.priority === 'high')
      .sort((a, b) => {
        const priorityOrder = { urgent: 4, high: 3, medium: 2, low: 1 }
        return priorityOrder[b.priority] - priorityOrder[a.priority]
      })
      .slice(0, 3)
  }, [reports])

  const reportsByCategory = useMemo(() => {
    const categoryMap: Record<string, number> = {}
    reports.forEach(report => {
      const category = report.category || 'Uncategorized'
      categoryMap[category] = (categoryMap[category] || 0) + 1
    })
    return Object.entries(categoryMap)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 5)
  }, [reports])

  if (reportsLoading || statsLoading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="text-center">
          <div className="w-12 h-12 border-4 border-primary-600 border-t-transparent rounded-full animate-spin mx-auto mb-4"></div>
          <p className="text-gray-600">Loading dashboard...</p>
        </div>
      </div>
    )
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-gray-900">Dashboard</h1>
        <p className="text-gray-600 mt-1">Welcome back! Here's what's happening with your reports.</p>
      </div>

      {/* Key Metrics */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        <MetricCard
          title="Total Reports"
          value={stats.totalReports}
          icon={FileText}
          color="blue"
          change={`+${stats.recentReports} this week`}
        />
        <MetricCard
          title="Pending Reports"
          value={stats.pendingReports}
          icon={Clock}
          color="yellow"
          subtitle="Requires attention"
        />
        <MetricCard
          title="Resolved"
          value={stats.resolvedReports}
          icon={CheckCircle}
          color="green"
          subtitle={`${stats.resolutionRate}% resolution rate`}
        />
        <MetricCard
          title="Urgent Reports"
          value={stats.urgentReports}
          icon={AlertCircle}
          color="red"
          subtitle="High priority"
        />
      </div>

      {/* Secondary Metrics */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="card">
          <div className="flex items-center justify-between">
            <div>
              <div className="text-sm text-gray-600">Active Vehicles</div>
              <div className="text-2xl font-bold text-gray-900 mt-1">{stats.activeVehicles}</div>
            </div>
            <div className="w-12 h-12 bg-purple-100 rounded-lg flex items-center justify-center">
              <Car className="w-6 h-6 text-purple-600" />
            </div>
          </div>
          <Link to="/vehicles" className="text-sm text-primary-600 hover:text-primary-700 mt-3 inline-flex items-center gap-1">
            View all <ArrowRight className="w-4 h-4" />
          </Link>
        </div>
        <div className="card">
          <div className="flex items-center justify-between">
            <div>
              <div className="text-sm text-gray-600">Published News</div>
              <div className="text-2xl font-bold text-gray-900 mt-1">{stats.publishedNews}</div>
            </div>
            <div className="w-12 h-12 bg-indigo-100 rounded-lg flex items-center justify-center">
              <Newspaper className="w-6 h-6 text-indigo-600" />
            </div>
          </div>
          <Link to="/news" className="text-sm text-primary-600 hover:text-primary-700 mt-3 inline-flex items-center gap-1">
            Manage news <ArrowRight className="w-4 h-4" />
          </Link>
        </div>
        <div className="card">
          <div className="flex items-center justify-between">
            <div>
              <div className="text-sm text-gray-600">Resolution Rate</div>
              <div className="text-2xl font-bold text-gray-900 mt-1">{stats.resolutionRate}%</div>
            </div>
            <div className="w-12 h-12 bg-green-100 rounded-lg flex items-center justify-center">
              <TrendingUp className="w-6 h-6 text-green-600" />
            </div>
          </div>
          <Link to="/analytics" className="text-sm text-primary-600 hover:text-primary-700 mt-3 inline-flex items-center gap-1">
            View analytics <ArrowRight className="w-4 h-4" />
          </Link>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Recent Reports */}
        <div className="lg:col-span-2 card">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-lg font-semibold text-gray-900">Recent Reports</h2>
            <Link to="/reports" className="text-sm text-primary-600 hover:text-primary-700 flex items-center gap-1">
              View all <ArrowRight className="w-4 h-4" />
            </Link>
          </div>
          <div className="space-y-3">
            {recentReports.map((report) => (
              <Link
                key={report.id}
                to={`/reports/${report.id}`}
                className="block p-3 rounded-lg hover:bg-gray-50 transition-colors border border-gray-200"
              >
                <div className="flex items-start justify-between">
                  <div className="flex-1 min-w-0">
                    <p className="text-sm text-gray-900 line-clamp-1 font-medium">{report.description}</p>
                    <div className="flex items-center gap-3 mt-2 text-xs text-gray-600">
                      <div className="flex items-center gap-1">
                        <MapPin className="w-3 h-3" />
                        <span className="truncate max-w-[150px]">{report.location.address}</span>
                      </div>
                      <div className="flex items-center gap-1">
                        <Calendar className="w-3 h-3" />
                        <span>{format(report.date, 'MMM dd, HH:mm')}</span>
                      </div>
                    </div>
                  </div>
                  <div className="flex items-center gap-2 ml-3">
                    <span className={`px-2 py-1 rounded text-xs font-medium ${
                      report.priority === 'urgent' ? 'bg-red-100 text-red-800' :
                      report.priority === 'high' ? 'bg-orange-100 text-orange-800' :
                      report.priority === 'medium' ? 'bg-blue-100 text-blue-800' :
                      'bg-gray-100 text-gray-800'
                    }`}>
                      {report.priority}
                    </span>
                  </div>
                </div>
              </Link>
            ))}
          </div>
        </div>

        {/* Urgent Alerts */}
        <div className="card">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-lg font-semibold text-gray-900">Priority Alerts</h2>
            <AlertCircle className="w-5 h-5 text-red-600" />
          </div>
          {urgentReports.length === 0 ? (
            <div className="text-center py-8">
              <CheckCircle className="w-12 h-12 text-green-400 mx-auto mb-2" />
              <p className="text-sm text-gray-600">No urgent reports</p>
            </div>
          ) : (
            <div className="space-y-3">
              {urgentReports.map((report) => (
                <Link
                  key={report.id}
                  to={`/reports/${report.id}`}
                  className="block p-3 rounded-lg bg-red-50 border border-red-200 hover:bg-red-100 transition-colors"
                >
                  <div className="flex items-start justify-between mb-2">
                    <span className={`px-2 py-1 rounded text-xs font-medium ${
                      report.priority === 'urgent' ? 'bg-red-200 text-red-900' : 'bg-orange-200 text-orange-900'
                    }`}>
                      {report.priority.toUpperCase()}
                    </span>
                    <Eye className="w-4 h-4 text-red-600" />
                  </div>
                  <p className="text-sm text-gray-900 line-clamp-2 mb-2">{report.description}</p>
                  <div className="text-xs text-gray-600">
                    {format(report.date, 'MMM dd, HH:mm')}
                  </div>
                </Link>
              ))}
            </div>
          )}
        </div>
      </div>

      {/* Reports by Category & Quick Actions */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Reports by Category */}
        <div className="card">
          <h2 className="text-lg font-semibold text-gray-900 mb-4">Reports by Category</h2>
          <div className="space-y-3">
            {reportsByCategory.map(([category, count]) => {
              const percentage = Math.round((count / stats.totalReports) * 100)
              return (
                <div key={category}>
                  <div className="flex items-center justify-between mb-1">
                    <span className="text-sm text-gray-700">{category}</span>
                    <span className="text-sm font-medium text-gray-900">{count}</span>
                  </div>
                  <div className="w-full bg-gray-200 rounded-full h-2">
                    <div
                      className="bg-primary-600 h-2 rounded-full transition-all"
                      style={{ width: `${percentage}%` }}
                    />
                  </div>
                </div>
              )
            })}
          </div>
          <Link to="/analytics" className="text-sm text-primary-600 hover:text-primary-700 mt-4 inline-flex items-center gap-1">
            View detailed analytics <ArrowRight className="w-4 h-4" />
          </Link>
        </div>

        {/* Quick Actions */}
        <div className="card">
          <h2 className="text-lg font-semibold text-gray-900 mb-4">Quick Actions</h2>
          <div className="space-y-2">
            <Link
              to="/reports"
              className="flex items-center justify-between p-3 rounded-lg hover:bg-gray-50 transition-colors border border-gray-200"
            >
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 bg-blue-100 rounded-lg flex items-center justify-center">
                  <FileText className="w-5 h-5 text-blue-600" />
                </div>
                <div>
                  <div className="font-medium text-gray-900">View All Reports</div>
                  <div className="text-sm text-gray-600">Browse and manage reports</div>
                </div>
              </div>
              <ArrowRight className="w-5 h-5 text-gray-400" />
            </Link>
            <Link
              to="/vehicles"
              className="flex items-center justify-between p-3 rounded-lg hover:bg-gray-50 transition-colors border border-gray-200"
            >
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 bg-purple-100 rounded-lg flex items-center justify-center">
                  <Car className="w-5 h-5 text-purple-600" />
                </div>
                <div>
                  <div className="font-medium text-gray-900">Vehicle Tracking</div>
                  <div className="text-sm text-gray-600">Monitor vehicles of interest</div>
                </div>
              </div>
              <ArrowRight className="w-5 h-5 text-gray-400" />
            </Link>
            <Link
              to="/news"
              className="flex items-center justify-between p-3 rounded-lg hover:bg-gray-50 transition-colors border border-gray-200"
            >
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 bg-indigo-100 rounded-lg flex items-center justify-center">
                  <Newspaper className="w-5 h-5 text-indigo-600" />
                </div>
                <div>
                  <div className="font-medium text-gray-900">Manage News</div>
                  <div className="text-sm text-gray-600">Create and publish articles</div>
                </div>
              </div>
              <ArrowRight className="w-5 h-5 text-gray-400" />
            </Link>
            <Link
              to="/analytics"
              className="flex items-center justify-between p-3 rounded-lg hover:bg-gray-50 transition-colors border border-gray-200"
            >
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 bg-green-100 rounded-lg flex items-center justify-center">
                  <TrendingUp className="w-5 h-5 text-green-600" />
                </div>
                <div>
                  <div className="font-medium text-gray-900">View Analytics</div>
                  <div className="text-sm text-gray-600">Insights and statistics</div>
                </div>
              </div>
              <ArrowRight className="w-5 h-5 text-gray-400" />
            </Link>
          </div>
        </div>
      </div>
    </div>
  )
}

interface MetricCardProps {
  title: string
  value: number
  icon: React.ComponentType<{ className?: string }>
  color: 'blue' | 'yellow' | 'green' | 'red' | 'purple' | 'indigo'
  subtitle?: string
  change?: string
}

function MetricCard({ title, value, icon: Icon, color, subtitle, change }: MetricCardProps) {
  const colorClasses = {
    blue: 'bg-blue-100 text-blue-600',
    yellow: 'bg-yellow-100 text-yellow-600',
    green: 'bg-green-100 text-green-600',
    red: 'bg-red-100 text-red-600',
    purple: 'bg-purple-100 text-purple-600',
    indigo: 'bg-indigo-100 text-indigo-600',
  }

  const valueColors = {
    blue: 'text-blue-600',
    yellow: 'text-yellow-600',
    green: 'text-green-600',
    red: 'text-red-600',
    purple: 'text-purple-600',
    indigo: 'text-indigo-600',
  }

  return (
    <div className="card">
      <div className="flex items-center justify-between">
        <div className="flex-1">
          <div className="text-sm text-gray-600 mb-1">{title}</div>
          <div className={`text-3xl font-bold ${valueColors[color]} mb-1`}>{value}</div>
          {subtitle && (
            <div className="text-xs text-gray-500">{subtitle}</div>
          )}
          {change && (
            <div className="text-xs text-gray-500 mt-1">{change}</div>
          )}
        </div>
        <div className={`w-14 h-14 ${colorClasses[color]} rounded-lg flex items-center justify-center`}>
          <Icon className="w-7 h-7" />
        </div>
      </div>
    </div>
  )
}

