import { useState } from 'react'
import { Plus, Edit, Trash2, Eye, EyeOff, Search } from 'lucide-react'
import { mockNews } from '../data/mockData'
import { News } from '../types'
import { format } from 'date-fns'

// Note: This page still uses mock data as news table is not yet implemented in Supabase
export default function NewsPage() {
  const [searchTerm, setSearchTerm] = useState('')
  const [showAddModal, setShowAddModal] = useState(false)

  const filteredNews = mockNews.filter(news =>
    news.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
    news.content.toLowerCase().includes(searchTerm.toLowerCase())
  )

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-gray-900">News Management</h1>
          <p className="text-gray-600 mt-1">Create and manage news articles</p>
        </div>
        <button 
          onClick={() => setShowAddModal(true)}
          className="btn-primary flex items-center gap-2"
        >
          <Plus className="w-4 h-4" />
          Add News
        </button>
      </div>

      {/* Search */}
      <div className="card">
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 w-5 h-5" />
          <input
            type="text"
            placeholder="Search news..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="input-field pl-10"
          />
        </div>
      </div>

      {/* News List */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {filteredNews.map((news) => (
          <NewsCard key={news.id} news={news} />
        ))}
      </div>

      {filteredNews.length === 0 && (
        <div className="card text-center py-12">
          <p className="text-gray-600">No news articles found</p>
        </div>
      )}

      {/* Add News Modal */}
      {showAddModal && (
        <AddNewsModal onClose={() => setShowAddModal(false)} />
      )}
    </div>
  )
}

function NewsCard({ news }: { news: News }) {
  return (
    <div className="card hover:shadow-md transition-shadow">
      {news.image && (
        <div className="w-full h-48 rounded-lg overflow-hidden mb-4">
          <img
            src={news.image}
            alt={news.title}
            className="w-full h-full object-cover"
          />
        </div>
      )}
      
      <div className="space-y-3">
        <div className="flex items-start justify-between">
          <h3 className="text-lg font-semibold text-gray-900 line-clamp-2">{news.title}</h3>
          <span className={`px-2 py-1 rounded-full text-xs font-medium flex-shrink-0 ml-2 ${
            news.isPublished 
              ? 'bg-green-100 text-green-800' 
              : 'bg-gray-100 text-gray-800'
          }`}>
            {news.isPublished ? 'Published' : 'Draft'}
          </span>
        </div>

        <p className="text-gray-600 text-sm line-clamp-3">{news.content}</p>

        <div className="text-xs text-gray-500">
          <div>By {news.author}</div>
          <div>{format(news.publishedAt, 'MMM dd, yyyy')}</div>
        </div>

        <div className="flex items-center gap-2 pt-4 border-t border-gray-200">
          <button className="flex-1 btn-secondary text-sm flex items-center justify-center gap-2">
            <Edit className="w-4 h-4" />
            Edit
          </button>
          <button className="btn-secondary text-sm p-2">
            {news.isPublished ? (
              <EyeOff className="w-4 h-4" />
            ) : (
              <Eye className="w-4 h-4" />
            )}
          </button>
          <button className="btn-secondary text-sm p-2 text-red-600 hover:bg-red-50">
            <Trash2 className="w-4 h-4" />
          </button>
        </div>
      </div>
    </div>
  )
}

function AddNewsModal({ onClose }: { onClose: () => void }) {
  const [formData, setFormData] = useState({
    title: '',
    content: '',
    image: '',
  })

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    // Handle form submission
    console.log('Add news:', formData)
    onClose()
  }

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-lg max-w-2xl w-full max-h-[90vh] overflow-y-auto">
        <div className="p-6 border-b border-gray-200">
          <h2 className="text-2xl font-bold text-gray-900">Add News Article</h2>
        </div>
        <form onSubmit={handleSubmit} className="p-6 space-y-4">
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Title
            </label>
            <input
              type="text"
              value={formData.title}
              onChange={(e) => setFormData({ ...formData, title: e.target.value })}
              className="input-field"
              required
            />
          </div>
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Content
            </label>
            <textarea
              value={formData.content}
              onChange={(e) => setFormData({ ...formData, content: e.target.value })}
              className="input-field"
              rows={6}
              required
            />
          </div>
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Image URL (optional)
            </label>
            <input
              type="url"
              value={formData.image}
              onChange={(e) => setFormData({ ...formData, image: e.target.value })}
              className="input-field"
            />
          </div>
          <div className="flex items-center justify-end gap-3 pt-4 border-t border-gray-200">
            <button
              type="button"
              onClick={onClose}
              className="btn-secondary"
            >
              Cancel
            </button>
            <button
              type="submit"
              className="btn-primary"
            >
              Publish
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}

