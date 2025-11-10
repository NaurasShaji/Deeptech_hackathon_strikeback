import { useMemo } from 'react'
import { BarChart3, TrendingUp, AlertCircle, CheckCircle } from 'lucide-react'
import { mockReports } from '../data/mockData'

export default function AnalyticsPage() {
  const analytics = useMemo(() => {
    const totalReports = mockReports.length
    const pendingReports = mockReports.filter(r => r.status === 'pending').length
    const resolvedReports = mockReports.filter(r => r.status === 'resolved').length
    
    const reportsByCategory: Record<string, number> = {}
    mockReports.forEach(report => {
      const category = report.category || 'Uncategorized'
      reportsByCategory[category] = (reportsByCategory[category] || 0) + 1
    })

    const reportsByPriority: Record<string, number> = {}
    mockReports.forEach(report => {
      reportsByPriority[report.priority] = (reportsByPriority[report.priority] || 0) + 1
    })

    const reportsByDate: Array<{ date: string; count: number }> = []
    const dateMap: Record<string, number> = {}
    mockReports.forEach(report => {
      const date = report.date.toISOString().split('T')[0]
      dateMap[date] = (dateMap[date] || 0) + 1
    })
    Object.entries(dateMap).forEach(([date, count]) => {
      reportsByDate.push({ date, count })
    })
    reportsByDate.sort((a, b) => a.date.localeCompare(b.date))

    return {
      totalReports,
      pendingReports,
      resolvedReports,
      reportsByCategory,
      reportsByPriority,
      reportsByDate,
    }
  }, [])

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-gray-900">Analytics</h1>
        <p className="text-gray-600 mt-1">Insights and statistics about reports</p>
      </div>

      {/* Key Metrics */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <div className="card">
          <div className="flex items-center justify-between">
            <div>
              <div className="text-sm text-gray-600">Total Reports</div>
              <div className="text-2xl font-bold text-gray-900 mt-1">{analytics.totalReports}</div>
            </div>
            <div className="w-12 h-12 bg-primary-100 rounded-lg flex items-center justify-center">
              <BarChart3 className="w-6 h-6 text-primary-600" />
            </div>
          </div>
        </div>
        <div className="card">
          <div className="flex items-center justify-between">
            <div>
              <div className="text-sm text-gray-600">Pending</div>
              <div className="text-2xl font-bold text-yellow-600 mt-1">{analytics.pendingReports}</div>
            </div>
            <div className="w-12 h-12 bg-yellow-100 rounded-lg flex items-center justify-center">
              <AlertCircle className="w-6 h-6 text-yellow-600" />
            </div>
          </div>
        </div>
        <div className="card">
          <div className="flex items-center justify-between">
            <div>
              <div className="text-sm text-gray-600">Resolved</div>
              <div className="text-2xl font-bold text-green-600 mt-1">{analytics.resolvedReports}</div>
            </div>
            <div className="w-12 h-12 bg-green-100 rounded-lg flex items-center justify-center">
              <CheckCircle className="w-6 h-6 text-green-600" />
            </div>
          </div>
        </div>
        <div className="card">
          <div className="flex items-center justify-between">
            <div>
              <div className="text-sm text-gray-600">Resolution Rate</div>
              <div className="text-2xl font-bold text-blue-600 mt-1">
                {analytics.totalReports > 0 
                  ? Math.round((analytics.resolvedReports / analytics.totalReports) * 100)
                  : 0}%
              </div>
            </div>
            <div className="w-12 h-12 bg-blue-100 rounded-lg flex items-center justify-center">
              <TrendingUp className="w-6 h-6 text-blue-600" />
            </div>
          </div>
        </div>
      </div>

      {/* Charts */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Reports by Category */}
        <div className="card">
          <h2 className="text-lg font-semibold text-gray-900 mb-4">Reports by Category</h2>
          <div className="space-y-3">
            {Object.entries(analytics.reportsByCategory).map(([category, count]) => (
              <div key={category}>
                <div className="flex items-center justify-between mb-1">
                  <span className="text-sm text-gray-700">{category}</span>
                  <span className="text-sm font-medium text-gray-900">{count}</span>
                </div>
                <div className="w-full bg-gray-200 rounded-full h-2">
                  <div
                    className="bg-primary-600 h-2 rounded-full"
                    style={{ width: `${(count / analytics.totalReports) * 100}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Reports by Priority */}
        <div className="card">
          <h2 className="text-lg font-semibold text-gray-900 mb-4">Reports by Priority</h2>
          <div className="space-y-3">
            {Object.entries(analytics.reportsByPriority).map(([priority, count]) => (
              <div key={priority}>
                <div className="flex items-center justify-between mb-1">
                  <span className="text-sm text-gray-700 capitalize">{priority}</span>
                  <span className="text-sm font-medium text-gray-900">{count}</span>
                </div>
                <div className="w-full bg-gray-200 rounded-full h-2">
                  <div
                    className={`h-2 rounded-full ${
                      priority === 'urgent' ? 'bg-red-600' :
                      priority === 'high' ? 'bg-orange-600' :
                      priority === 'medium' ? 'bg-blue-600' :
                      'bg-gray-600'
                    }`}
                    style={{ width: `${(count / analytics.totalReports) * 100}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Reports Over Time */}
      <div className="card">
        <h2 className="text-lg font-semibold text-gray-900 mb-4">Reports Over Time</h2>
        <div className="h-64 flex items-end gap-2">
          {analytics.reportsByDate.map((item, index) => {
            const maxCount = Math.max(...analytics.reportsByDate.map(d => d.count))
            return (
              <div key={index} className="flex-1 flex flex-col items-center">
                <div
                  className="w-full bg-primary-600 rounded-t-lg hover:bg-primary-700 transition-colors"
                  style={{ height: `${(item.count / maxCount) * 100}%` }}
                  title={`${item.date}: ${item.count} reports`}
                />
                <div className="text-xs text-gray-600 mt-2 transform -rotate-45 origin-top-left whitespace-nowrap">
                  {new Date(item.date).toLocaleDateString('en-US', { month: 'short', day: 'numeric' })}
                </div>
              </div>
            )
          })}
        </div>
      </div>
    </div>
  )
}

