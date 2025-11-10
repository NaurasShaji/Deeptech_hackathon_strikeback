import { useParams, Link, useNavigate } from 'react-router-dom'
import { ArrowLeft, MapPin, Calendar, AlertCircle, Download, CheckCircle, Archive } from 'lucide-react'
import { useReports } from '../hooks/useReports'
import { format } from 'date-fns'

const statusColors = {
  pending: 'bg-yellow-100 text-yellow-800',
  reviewed: 'bg-blue-100 text-blue-800',
  resolved: 'bg-green-100 text-green-800',
  archived: 'bg-gray-100 text-gray-800',
}

const priorityColors = {
  low: 'text-gray-600',
  medium: 'text-blue-600',
  high: 'text-orange-600',
  urgent: 'text-red-600',
}

export default function ReportDetailPage() {
  const { id } = useParams()
  const navigate = useNavigate()
  const { reports, loading } = useReports()
  const report = reports.find(r => r.id === id)

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="text-center">
          <div className="w-12 h-12 border-4 border-primary-600 border-t-transparent rounded-full animate-spin mx-auto mb-4"></div>
          <p className="text-gray-600">Loading report...</p>
        </div>
      </div>
    )
  }

  if (!report) {
    return (
      <div className="card text-center py-12">
        <AlertCircle className="w-12 h-12 text-gray-400 mx-auto mb-4" />
        <p className="text-gray-600 mb-4">Report not found</p>
        <Link to="/reports" className="btn-primary inline-block">
          Back to Reports
        </Link>
      </div>
    )
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-4">
          <button
            onClick={() => navigate('/reports')}
            className="p-2 hover:bg-gray-100 rounded-lg transition-colors"
          >
            <ArrowLeft className="w-5 h-5" />
          </button>
          <div>
            <h1 className="text-3xl font-bold text-gray-900">Report Details</h1>
            <p className="text-gray-600 mt-1">Report ID: {report.id}</p>
          </div>
        </div>
        <div className="flex items-center gap-2">
          <span className={`px-3 py-1 rounded-full text-sm font-medium ${statusColors[report.status]}`}>
            {report.status}
          </span>
          <span className={`px-3 py-1 rounded-full text-sm font-medium ${priorityColors[report.priority]}`}>
            {report.priority.toUpperCase()}
          </span>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Main Content */}
        <div className="lg:col-span-2 space-y-6">
          {/* Image */}
          {report.image && (
            <div className="card">
              <h2 className="text-lg font-semibold text-gray-900 mb-4">Image</h2>
              <div className="rounded-lg overflow-hidden">
                <img
                  src={report.image}
                  alt="Report"
                  className="w-full h-auto"
                />
              </div>
              <button className="mt-4 btn-secondary flex items-center gap-2">
                <Download className="w-4 h-4" />
                Download Image
              </button>
            </div>
          )}

          {/* Description */}
          <div className="card">
            <h2 className="text-lg font-semibold text-gray-900 mb-4">Description</h2>
            <p className="text-gray-700 whitespace-pre-wrap">{report.description}</p>
          </div>

          {/* Location */}
          <div className="card">
            <h2 className="text-lg font-semibold text-gray-900 mb-4">Location</h2>
            <div className="space-y-3">
              <div className="flex items-start gap-2">
                <MapPin className="w-5 h-5 text-gray-400 mt-0.5" />
                <div>
                  <p className="text-gray-900 font-medium">{report.location.address}</p>
                  <p className="text-sm text-gray-600 mt-1">
                    Coordinates: {report.location.latitude.toFixed(6)}, {report.location.longitude.toFixed(6)}
                  </p>
                </div>
              </div>
              <div className="mt-4 h-64 bg-gray-100 rounded-lg flex items-center justify-center">
                <p className="text-gray-500">Map View (Integration with Google Maps/Mapbox)</p>
              </div>
              <a
                href={`https://www.google.com/maps?q=${report.location.latitude},${report.location.longitude}`}
                target="_blank"
                rel="noopener noreferrer"
                className="btn-primary inline-flex items-center gap-2"
              >
                <MapPin className="w-4 h-4" />
                Open in Google Maps
              </a>
            </div>
          </div>
        </div>

        {/* Sidebar */}
        <div className="space-y-6">
          {/* Info Card */}
          <div className="card">
            <h2 className="text-lg font-semibold text-gray-900 mb-4">Report Information</h2>
            <div className="space-y-4">
              <div>
                <div className="text-sm text-gray-600 mb-1">Date & Time</div>
                <div className="flex items-center gap-2 text-gray-900">
                  <Calendar className="w-4 h-4 text-gray-400" />
                  <span>{format(report.date, 'MMM dd, yyyy HH:mm')}</span>
                </div>
              </div>
              {report.category && (
                <div>
                  <div className="text-sm text-gray-600 mb-1">Category</div>
                  <div className="text-gray-900">{report.category}</div>
                </div>
              )}
              <div>
                <div className="text-sm text-gray-600 mb-1">Status</div>
                <span className={`px-2 py-1 rounded-full text-xs font-medium ${statusColors[report.status]}`}>
                  {report.status}
                </span>
              </div>
              <div>
                <div className="text-sm text-gray-600 mb-1">Priority</div>
                <span className={`text-sm font-medium ${priorityColors[report.priority]}`}>
                  {report.priority.toUpperCase()}
                </span>
              </div>
            </div>
          </div>

          {/* Actions */}
          <div className="card">
            <h2 className="text-lg font-semibold text-gray-900 mb-4">Actions</h2>
            <div className="space-y-2">
              <button className="w-full btn-primary flex items-center justify-center gap-2">
                <CheckCircle className="w-4 h-4" />
                Mark as Reviewed
              </button>
              <button className="w-full btn-secondary flex items-center justify-center gap-2">
                <Archive className="w-4 h-4" />
                Archive Report
              </button>
            </div>
          </div>

          {/* Related Reports */}
          <div className="card">
            <h2 className="text-lg font-semibold text-gray-900 mb-4">Related Reports</h2>
            <p className="text-sm text-gray-600">
              Reports from the same location or similar descriptions will appear here.
            </p>
          </div>
        </div>
      </div>
    </div>
  )
}

