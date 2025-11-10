export interface Report {
  id: string
  date: Date
  location: {
    address: string
    latitude: number
    longitude: number
  }
  image?: string
  description: string
  status: 'pending' | 'reviewed' | 'resolved' | 'archived'
  priority: 'low' | 'medium' | 'high' | 'urgent'
  category?: string
}

export interface Vehicle {
  id: string
  licensePlate: string
  vehicleType: string
  lastSeen: Date
  location: {
    address: string
    latitude: number
    longitude: number
  }
  status: 'active' | 'inactive'
  notes?: string
}

export interface News {
  id: string
  title: string
  content: string
  author: string
  publishedAt: Date
  isPublished: boolean
  image?: string
}

export interface Analytics {
  totalReports: number
  pendingReports: number
  resolvedReports: number
  reportsByCategory: Record<string, number>
  reportsByPriority: Record<string, number>
  reportsByDate: Array<{ date: string; count: number }>
}

export interface Reward {
  id: string
  userId: string
  userName: string
  userEmail?: string
  amount: number
  currency: 'USD' | 'CRYPTO'
  receivingMethod: 'crypto_wallet' | 'credit'
  cryptoWalletAddress?: string
  cryptoNetwork?: string
  status: 'pending' | 'approved' | 'rejected' | 'processed'
  submittedAt: Date
  approvedAt?: Date
  approvedBy?: string
  rejectionReason?: string
  transactionHash?: string
  notes?: string
  relatedReportId?: string
}
