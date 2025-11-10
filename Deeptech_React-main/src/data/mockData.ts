import { Report, Vehicle, News, Reward } from '../types'

export const mockReports: Report[] = [
  {
    id: '1',
    date: new Date('2024-01-15T10:30:00'),
    location: {
      address: '123 Main Street, Downtown District',
      latitude: 40.7128,
      longitude: -74.0060
    },
    image: 'https://images.unsplash.com/photo-1582719471384-894fbb16e074?w=800',
    description: 'Suspicious activity observed near the park. Multiple individuals seen exchanging items. Request immediate investigation.',
    status: 'pending',
    priority: 'high',
    category: 'Suspicious Activity'
  },
  {
    id: '2',
    date: new Date('2024-01-14T15:45:00'),
    location: {
      address: '456 Oak Avenue, Residential Area',
      latitude: 40.7580,
      longitude: -73.9855
    },
    image: 'https://images.unsplash.com/photo-1554224155-6726b3ff858f?w=800',
    description: 'Found discarded drug paraphernalia in the alley behind the building. Please send cleanup crew.',
    status: 'reviewed',
    priority: 'medium',
    category: 'Drug Paraphernalia'
  },
  {
    id: '3',
    date: new Date('2024-01-13T09:20:00'),
    location: {
      address: '789 Elm Street, Commercial Zone',
      latitude: 40.7505,
      longitude: -73.9934
    },
    description: 'Reported drug dealing activity in the parking lot. Vehicle with license plate ABC-1234 involved.',
    status: 'resolved',
    priority: 'urgent',
    category: 'Drug Dealing'
  },
  {
    id: '4',
    date: new Date('2024-01-12T14:10:00'),
    location: {
      address: '321 Pine Road, Industrial District',
      latitude: 40.7282,
      longitude: -74.0776
    },
    image: 'https://images.unsplash.com/photo-1513475382585-d06e58bcb0e0?w=800',
    description: 'Large gathering with suspicious behavior. Possible drug transaction happening.',
    status: 'pending',
    priority: 'high',
    category: 'Suspicious Activity'
  },
  {
    id: '5',
    date: new Date('2024-01-11T11:00:00'),
    location: {
      address: '654 Maple Drive, Suburban Area',
      latitude: 40.7614,
      longitude: -73.9776
    },
    description: 'Anonymous tip about drug activity in the area. Need surveillance.',
    status: 'archived',
    priority: 'low',
    category: 'Tip'
  }
]

export const mockVehicles: Vehicle[] = [
  {
    id: '1',
    licensePlate: 'ABC-1234',
    vehicleType: 'Sedan',
    lastSeen: new Date('2024-01-15T08:30:00'),
    location: {
      address: '123 Main Street, Downtown District',
      latitude: 40.7128,
      longitude: -74.0060
    },
    status: 'active',
    notes: 'Vehicle of interest in multiple reports'
  },
  {
    id: '2',
    licensePlate: 'XYZ-5678',
    vehicleType: 'SUV',
    lastSeen: new Date('2024-01-14T16:20:00'),
    location: {
      address: '456 Oak Avenue, Residential Area',
      latitude: 40.7580,
      longitude: -73.9855
    },
    status: 'active',
    notes: 'Suspected involvement in drug dealing'
  },
  {
    id: '3',
    licensePlate: 'DEF-9012',
    vehicleType: 'Pickup Truck',
    lastSeen: new Date('2024-01-13T10:15:00'),
    location: {
      address: '789 Elm Street, Commercial Zone',
      latitude: 40.7505,
      longitude: -73.9934
    },
    status: 'inactive',
    notes: 'No recent sightings'
  }
]

export const mockNews: News[] = [
  {
    id: '1',
    title: 'New Reporting System Launched',
    content: 'We are excited to announce the launch of our new anonymous reporting platform. This system allows citizens to report suspicious activities safely and securely.',
    author: 'Admin',
    publishedAt: new Date('2024-01-10T09:00:00'),
    isPublished: true,
    image: 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=800'
  },
  {
    id: '2',
    title: 'Community Safety Initiative',
    content: 'Join us in making our community safer. Report any suspicious activities you observe. Your reports help us take action quickly.',
    author: 'Admin',
    publishedAt: new Date('2024-01-08T14:30:00'),
    isPublished: true
  },
  {
    id: '3',
    title: 'Tips for Effective Reporting',
    content: 'When submitting a report, please include as much detail as possible: location, time, description, and any relevant images. This helps our team respond more effectively.',
    author: 'Admin',
    publishedAt: new Date('2024-01-05T11:00:00'),
    isPublished: true
  }
]

export const mockRewards: Reward[] = [
  {
    id: '1',
    userId: 'user_001',
    userName: 'John Doe',
    userEmail: 'john.doe@example.com',
    amount: 50,
    currency: 'USD',
    receivingMethod: 'crypto_wallet',
    cryptoWalletAddress: '0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb',
    cryptoNetwork: 'Ethereum',
    status: 'pending',
    submittedAt: new Date('2024-01-15T14:30:00'),
    relatedReportId: '1',
    notes: 'Reward for submitting high-priority report'
  },
  {
    id: '2',
    userId: 'user_002',
    userName: 'Jane Smith',
    userEmail: 'jane.smith@example.com',
    amount: 25,
    currency: 'USD',
    receivingMethod: 'credit',
    status: 'pending',
    submittedAt: new Date('2024-01-15T10:15:00'),
    relatedReportId: '2',
    notes: 'Reward for reporting drug paraphernalia'
  },
  {
    id: '3',
    userId: 'user_003',
    userName: 'Mike Johnson',
    userEmail: 'mike.j@example.com',
    amount: 100,
    currency: 'USD',
    receivingMethod: 'crypto_wallet',
    cryptoWalletAddress: 'bc1qxy2kgdygjrsqtzq2n0yrf2493p83kkfjhx0wlh',
    cryptoNetwork: 'Bitcoin',
    status: 'approved',
    submittedAt: new Date('2024-01-14T09:20:00'),
    approvedAt: new Date('2024-01-14T11:30:00'),
    approvedBy: 'admin1',
    relatedReportId: '3',
    transactionHash: '0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef'
  },
  {
    id: '4',
    userId: 'user_004',
    userName: 'Sarah Williams',
    userEmail: 'sarah.w@example.com',
    amount: 30,
    currency: 'USD',
    receivingMethod: 'credit',
    status: 'approved',
    submittedAt: new Date('2024-01-13T16:45:00'),
    approvedAt: new Date('2024-01-13T17:00:00'),
    approvedBy: 'admin2',
    relatedReportId: '4'
  },
  {
    id: '5',
    userId: 'user_005',
    userName: 'David Brown',
    userEmail: 'david.b@example.com',
    amount: 75,
    currency: 'USD',
    receivingMethod: 'crypto_wallet',
    cryptoWalletAddress: '0x8ba1f109551bD432803012645Hac136c22C1729',
    cryptoNetwork: 'Polygon',
    status: 'rejected',
    submittedAt: new Date('2024-01-12T12:00:00'),
    approvedAt: new Date('2024-01-12T14:30:00'),
    approvedBy: 'admin1',
    rejectionReason: 'Invalid wallet address format',
    relatedReportId: '5'
  },
  {
    id: '6',
    userId: 'user_006',
    userName: 'Emily Davis',
    userEmail: 'emily.d@example.com',
    amount: 40,
    currency: 'USD',
    receivingMethod: 'credit',
    status: 'processed',
    submittedAt: new Date('2024-01-11T08:20:00'),
    approvedAt: new Date('2024-01-11T09:00:00'),
    approvedBy: 'superadmin',
    relatedReportId: '1'
  }
]
