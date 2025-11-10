import { useState, useMemo } from 'react'
import { 
  Search, 
  CheckCircle, 
  XCircle, 
  Clock, 
  Wallet, 
  CreditCard,
  Eye,
  Check,
  X,
  Copy,
  ExternalLink,
  AlertCircle
} from 'lucide-react'
import { useRewards } from '../hooks/useRewards'
import { Reward } from '../types'
import { format } from 'date-fns'

const statusColors = {
  pending: 'bg-yellow-100 text-yellow-800 border-yellow-200',
  approved: 'bg-green-100 text-green-800 border-green-200',
  rejected: 'bg-red-100 text-red-800 border-red-200',
  processed: 'bg-blue-100 text-blue-800 border-blue-200',
}

const methodIcons = {
  crypto_wallet: Wallet,
  credit: CreditCard,
}

export default function RewardsPage() {
  const { rewards, loading, error, updateRewardStatus } = useRewards()
  const [searchTerm, setSearchTerm] = useState('')
  const [statusFilter, setStatusFilter] = useState<string>('all')
  const [methodFilter, setMethodFilter] = useState<string>('all')
  const [selectedReward, setSelectedReward] = useState<Reward | null>(null)
  const [showApprovalModal, setShowApprovalModal] = useState(false)
  const [showRejectionModal, setShowRejectionModal] = useState(false)
  const [rejectionReason, setRejectionReason] = useState('')

  const filteredRewards = useMemo(() => {
    let filtered = [...rewards]

    // Search filter
    if (searchTerm) {
      filtered = filtered.filter(reward =>
        reward.userName.toLowerCase().includes(searchTerm.toLowerCase()) ||
        reward.userEmail?.toLowerCase().includes(searchTerm.toLowerCase()) ||
        reward.userId.toLowerCase().includes(searchTerm.toLowerCase()) ||
        reward.cryptoWalletAddress?.toLowerCase().includes(searchTerm.toLowerCase())
      )
    }

    // Status filter
    if (statusFilter !== 'all') {
      filtered = filtered.filter(reward => reward.status === statusFilter)
    }

    // Method filter
    if (methodFilter !== 'all') {
      filtered = filtered.filter(reward => reward.receivingMethod === methodFilter)
    }

    // Sort by date (newest first)
    filtered.sort((a, b) => new Date(b.submittedAt).getTime() - new Date(a.submittedAt).getTime())

    return filtered
  }, [rewards, searchTerm, statusFilter, methodFilter])

  const stats = useMemo(() => {
    return {
      total: rewards.length,
      pending: rewards.filter(r => r.status === 'pending').length,
      approved: rewards.filter(r => r.status === 'approved').length,
      rejected: rewards.filter(r => r.status === 'rejected').length,
      processed: rewards.filter(r => r.status === 'processed').length,
      totalAmount: rewards.reduce((sum, r) => sum + r.amount, 0),
      pendingAmount: rewards
        .filter(r => r.status === 'pending')
        .reduce((sum, r) => sum + r.amount, 0),
    }
  }, [rewards])

  const handleApprove = (reward: Reward) => {
    setSelectedReward(reward)
    setShowApprovalModal(true)
  }

  const handleReject = (reward: Reward) => {
    setSelectedReward(reward)
    setShowRejectionModal(true)
  }

  const confirmApprove = async () => {
    if (selectedReward) {
      try {
        await updateRewardStatus(selectedReward.id, 'approved')
        alert(`Reward ${selectedReward.id} approved successfully!`)
        setShowApprovalModal(false)
        setSelectedReward(null)
      } catch (err) {
        alert('Failed to approve reward. Please try again.')
        console.error('Approve error:', err)
      }
    }
  }

  const confirmReject = async () => {
    if (selectedReward && rejectionReason.trim()) {
      try {
        await updateRewardStatus(selectedReward.id, 'rejected')
        alert(`Reward ${selectedReward.id} rejected.`)
        setShowRejectionModal(false)
        setSelectedReward(null)
        setRejectionReason('')
      } catch (err) {
        alert('Failed to reject reward. Please try again.')
        console.error('Reject error:', err)
      }
    }
  }

  const copyToClipboard = (text: string) => {
    navigator.clipboard.writeText(text)
    alert('Copied to clipboard!')
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="text-center">
          <div className="w-12 h-12 border-4 border-primary-600 border-t-transparent rounded-full animate-spin mx-auto mb-4"></div>
          <p className="text-gray-600">Loading rewards...</p>
        </div>
      </div>
    )
  }

  if (error) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="text-center">
          <AlertCircle className="w-12 h-12 text-red-500 mx-auto mb-4" />
          <p className="text-gray-900 font-semibold mb-2">Error loading rewards</p>
          <p className="text-gray-600">{error}</p>
        </div>
      </div>
    )
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-gray-900">Rewards Approval</h1>
        <p className="text-gray-600 mt-1">Review and approve user reward requests</p>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <div className="card">
          <div className="text-sm text-gray-600">Total Rewards</div>
          <div className="text-2xl font-bold text-gray-900 mt-1">{stats.total}</div>
          <div className="text-sm text-gray-500 mt-1">${stats.totalAmount.toFixed(2)}</div>
        </div>
        <div className="card">
          <div className="text-sm text-gray-600">Pending Approval</div>
          <div className="text-2xl font-bold text-yellow-600 mt-1">{stats.pending}</div>
          <div className="text-sm text-gray-500 mt-1">${stats.pendingAmount.toFixed(2)}</div>
        </div>
        <div className="card">
          <div className="text-sm text-gray-600">Approved</div>
          <div className="text-2xl font-bold text-green-600 mt-1">{stats.approved}</div>
        </div>
        <div className="card">
          <div className="text-sm text-gray-600">Rejected</div>
          <div className="text-2xl font-bold text-red-600 mt-1">{stats.rejected}</div>
        </div>
      </div>

      {/* Filters */}
      <div className="card">
        <div className="flex flex-col md:flex-row gap-4">
          <div className="flex-1 relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 w-5 h-5" />
            <input
              type="text"
              placeholder="Search by user name, email, ID, or wallet address..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="input-field pl-10"
            />
          </div>
          <select
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
            className="input-field"
          >
            <option value="all">All Status</option>
            <option value="pending">Pending</option>
            <option value="approved">Approved</option>
            <option value="rejected">Rejected</option>
            <option value="processed">Processed</option>
          </select>
          <select
            value={methodFilter}
            onChange={(e) => setMethodFilter(e.target.value)}
            className="input-field"
          >
            <option value="all">All Methods</option>
            <option value="crypto_wallet">Crypto Wallet</option>
            <option value="credit">Credit</option>
          </select>
        </div>
      </div>

      {/* Rewards List */}
      <div className="space-y-4">
        {filteredRewards.length === 0 ? (
          <div className="card text-center py-12">
            <Clock className="w-12 h-12 text-gray-400 mx-auto mb-4" />
            <p className="text-gray-600">No rewards found matching your criteria</p>
          </div>
        ) : (
          filteredRewards.map((reward) => (
            <RewardCard
              key={reward.id}
              reward={reward}
              onApprove={() => handleApprove(reward)}
              onReject={() => handleReject(reward)}
              onView={() => setSelectedReward(reward)}
            />
          ))
        )}
      </div>

      {/* Approval Modal */}
      {showApprovalModal && selectedReward && (
        <ApprovalModal
          reward={selectedReward}
          onConfirm={confirmApprove}
          onClose={() => {
            setShowApprovalModal(false)
            setSelectedReward(null)
          }}
        />
      )}

      {/* Rejection Modal */}
      {showRejectionModal && selectedReward && (
        <RejectionModal
          reward={selectedReward}
          reason={rejectionReason}
          onReasonChange={setRejectionReason}
          onConfirm={confirmReject}
          onClose={() => {
            setShowRejectionModal(false)
            setSelectedReward(null)
            setRejectionReason('')
          }}
        />
      )}

      {/* Detail Modal */}
      {selectedReward && !showApprovalModal && !showRejectionModal && (
        <RewardDetailModal
          reward={selectedReward}
          onClose={() => setSelectedReward(null)}
          onApprove={() => {
            setSelectedReward(null)
            handleApprove(selectedReward)
          }}
          onReject={() => {
            setSelectedReward(null)
            handleReject(selectedReward)
          }}
          onCopy={copyToClipboard}
        />
      )}
    </div>
  )
}

function RewardCard({ 
  reward, 
  onApprove, 
  onReject, 
  onView 
}: { 
  reward: Reward
  onApprove: () => void
  onReject: () => void
  onView: () => void
}) {
  const MethodIcon = methodIcons[reward.receivingMethod]

  return (
    <div className="card hover:shadow-md transition-shadow">
      <div className="flex flex-col md:flex-row gap-4">
        <div className="flex-1">
          <div className="flex items-start justify-between mb-3">
            <div>
              <div className="flex items-center gap-2 mb-1">
                <h3 className="text-lg font-semibold text-gray-900">{reward.userName}</h3>
                <span className={`px-2 py-1 rounded-full text-xs font-medium border ${statusColors[reward.status]}`}>
                  {reward.status}
                </span>
              </div>
              <p className="text-sm text-gray-600">{reward.userEmail || 'No email provided'}</p>
              <p className="text-xs text-gray-500 mt-1">User ID: {reward.userId}</p>
            </div>
            <div className="text-right">
              <div className="text-2xl font-bold text-primary-600">${reward.amount.toFixed(2)}</div>
              <div className="text-xs text-gray-500">{reward.currency}</div>
            </div>
          </div>

          <div className="flex items-center gap-4 text-sm text-gray-600 mb-3">
            <div className="flex items-center gap-2">
              <MethodIcon className="w-4 h-4" />
              <span className="capitalize">
                {reward.receivingMethod === 'crypto_wallet' ? 'Crypto Wallet' : 'App Credit'}
              </span>
            </div>
            {reward.cryptoNetwork && (
              <span className="px-2 py-1 bg-gray-100 rounded text-xs">{reward.cryptoNetwork}</span>
            )}
            <div className="flex items-center gap-1">
              <Clock className="w-4 h-4" />
              <span>{format(reward.submittedAt, 'MMM dd, yyyy HH:mm')}</span>
            </div>
          </div>

          {reward.cryptoWalletAddress && (
            <div className="bg-gray-50 p-3 rounded-lg mb-3">
              <div className="text-xs text-gray-500 mb-1">Wallet Address</div>
              <div className="text-sm font-mono text-gray-900 break-all">
                {reward.cryptoWalletAddress}
              </div>
            </div>
          )}

          {reward.notes && (
            <p className="text-sm text-gray-600 mb-3">{reward.notes}</p>
          )}
        </div>

        <div className="flex flex-col gap-2 md:w-48">
          {reward.status === 'pending' && (
            <>
              <button
                onClick={onApprove}
                className="btn-primary flex items-center justify-center gap-2 text-sm"
              >
                <Check className="w-4 h-4" />
                Approve
              </button>
              <button
                onClick={onReject}
                className="btn-secondary flex items-center justify-center gap-2 text-sm text-red-600 hover:bg-red-50"
              >
                <X className="w-4 h-4" />
                Reject
              </button>
            </>
          )}
          <button
            onClick={onView}
            className="btn-secondary flex items-center justify-center gap-2 text-sm"
          >
            <Eye className="w-4 h-4" />
            View Details
          </button>
        </div>
      </div>
    </div>
  )
}

function ApprovalModal({ 
  reward, 
  onConfirm, 
  onClose 
}: { 
  reward: Reward
  onConfirm: () => void
  onClose: () => void
}) {
  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-lg max-w-md w-full">
        <div className="p-6 border-b border-gray-200">
          <h2 className="text-xl font-bold text-gray-900">Approve Reward</h2>
        </div>
        <div className="p-6 space-y-4">
          <div>
            <div className="text-sm text-gray-600 mb-1">User</div>
            <div className="font-medium text-gray-900">{reward.userName}</div>
            <div className="text-sm text-gray-600">{reward.userEmail}</div>
          </div>
          <div>
            <div className="text-sm text-gray-600 mb-1">Amount</div>
            <div className="text-2xl font-bold text-primary-600">${reward.amount.toFixed(2)}</div>
          </div>
          <div>
            <div className="text-sm text-gray-600 mb-1">Receiving Method</div>
            <div className="font-medium text-gray-900 capitalize">
              {reward.receivingMethod === 'crypto_wallet' ? 'Crypto Wallet' : 'App Credit'}
            </div>
            {reward.cryptoWalletAddress && (
              <div className="text-sm text-gray-600 mt-1 font-mono break-all">
                {reward.cryptoWalletAddress}
              </div>
            )}
          </div>
          {reward.receivingMethod === 'crypto_wallet' && (
            <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-3">
              <div className="text-sm text-yellow-800">
                <strong>Note:</strong> Upon approval, the reward will be automatically credited to the user's crypto wallet address.
              </div>
            </div>
          )}
          {reward.receivingMethod === 'credit' && (
            <div className="bg-blue-50 border border-blue-200 rounded-lg p-3">
              <div className="text-sm text-blue-800">
                <strong>Note:</strong> Upon approval, the reward will be credited to the user's app wallet, from where they can redeem it.
              </div>
            </div>
          )}
        </div>
        <div className="p-6 border-t border-gray-200 flex items-center justify-end gap-3">
          <button onClick={onClose} className="btn-secondary">
            Cancel
          </button>
          <button onClick={onConfirm} className="btn-primary flex items-center gap-2">
            <CheckCircle className="w-4 h-4" />
            Confirm Approval
          </button>
        </div>
      </div>
    </div>
  )
}

function RejectionModal({ 
  reward, 
  reason, 
  onReasonChange, 
  onConfirm, 
  onClose 
}: { 
  reward: Reward
  reason: string
  onReasonChange: (reason: string) => void
  onConfirm: () => void
  onClose: () => void
}) {
  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-lg max-w-md w-full">
        <div className="p-6 border-b border-gray-200">
          <h2 className="text-xl font-bold text-gray-900">Reject Reward</h2>
        </div>
        <div className="p-6 space-y-4">
          <div>
            <div className="text-sm text-gray-600 mb-1">User</div>
            <div className="font-medium text-gray-900">{reward.userName}</div>
          </div>
          <div>
            <div className="text-sm text-gray-600 mb-1">Amount</div>
            <div className="text-xl font-bold text-gray-900">${reward.amount.toFixed(2)}</div>
          </div>
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Rejection Reason <span className="text-red-500">*</span>
            </label>
            <textarea
              value={reason}
              onChange={(e) => onReasonChange(e.target.value)}
              className="input-field"
              rows={4}
              placeholder="Please provide a reason for rejection..."
              required
            />
          </div>
        </div>
        <div className="p-6 border-t border-gray-200 flex items-center justify-end gap-3">
          <button onClick={onClose} className="btn-secondary">
            Cancel
          </button>
          <button 
            onClick={onConfirm} 
            disabled={!reason.trim()}
            className="btn-secondary text-red-600 hover:bg-red-50 disabled:opacity-50 disabled:cursor-not-allowed flex items-center gap-2"
          >
            <XCircle className="w-4 h-4" />
            Confirm Rejection
          </button>
        </div>
      </div>
    </div>
  )
}

function RewardDetailModal({ 
  reward, 
  onClose, 
  onApprove, 
  onReject,
  onCopy
}: { 
  reward: Reward
  onClose: () => void
  onApprove: () => void
  onReject: () => void
  onCopy: (text: string) => void
}) {
  const MethodIcon = methodIcons[reward.receivingMethod]

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-lg max-w-2xl w-full max-h-[90vh] overflow-y-auto">
        <div className="p-6 border-b border-gray-200 flex items-center justify-between">
          <h2 className="text-xl font-bold text-gray-900">Reward Details</h2>
          <button onClick={onClose} className="text-gray-400 hover:text-gray-600">
            <X className="w-6 h-6" />
          </button>
        </div>
        <div className="p-6 space-y-6">
          {/* User Info */}
          <div>
            <h3 className="text-sm font-medium text-gray-500 mb-3">USER INFORMATION</h3>
            <div className="space-y-2">
              <div className="flex justify-between">
                <span className="text-gray-600">Name:</span>
                <span className="font-medium text-gray-900">{reward.userName}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Email:</span>
                <span className="font-medium text-gray-900">{reward.userEmail || 'N/A'}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">User ID:</span>
                <span className="font-mono text-sm text-gray-900">{reward.userId}</span>
              </div>
            </div>
          </div>

          {/* Reward Info */}
          <div>
            <h3 className="text-sm font-medium text-gray-500 mb-3">REWARD INFORMATION</h3>
            <div className="space-y-2">
              <div className="flex justify-between">
                <span className="text-gray-600">Amount:</span>
                <span className="text-2xl font-bold text-primary-600">${reward.amount.toFixed(2)}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Currency:</span>
                <span className="font-medium text-gray-900">{reward.currency}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Status:</span>
                <span className={`px-2 py-1 rounded-full text-xs font-medium border ${statusColors[reward.status]}`}>
                  {reward.status}
                </span>
              </div>
            </div>
          </div>

          {/* Receiving Method */}
          <div>
            <h3 className="text-sm font-medium text-gray-500 mb-3">RECEIVING METHOD</h3>
            <div className="bg-gray-50 p-4 rounded-lg space-y-3">
              <div className="flex items-center gap-3">
                <MethodIcon className="w-6 h-6 text-primary-600" />
                <span className="font-medium text-gray-900 capitalize">
                  {reward.receivingMethod === 'crypto_wallet' ? 'Crypto Wallet' : 'App Credit'}
                </span>
              </div>
              {reward.cryptoWalletAddress && (
                <div>
                  <div className="text-xs text-gray-500 mb-1">Wallet Address</div>
                  <div className="flex items-center gap-2">
                    <code className="flex-1 text-sm font-mono text-gray-900 break-all bg-white p-2 rounded border">
                      {reward.cryptoWalletAddress}
                    </code>
                    <button
                      onClick={() => onCopy(reward.cryptoWalletAddress!)}
                      className="p-2 hover:bg-gray-200 rounded transition-colors"
                      title="Copy address"
                    >
                      <Copy className="w-4 h-4 text-gray-600" />
                    </button>
                  </div>
                </div>
              )}
              {reward.cryptoNetwork && (
                <div>
                  <div className="text-xs text-gray-500 mb-1">Network</div>
                  <span className="px-3 py-1 bg-white rounded border text-sm font-medium text-gray-900">
                    {reward.cryptoNetwork}
                  </span>
                </div>
              )}
            </div>
          </div>

          {/* Dates */}
          <div>
            <h3 className="text-sm font-medium text-gray-500 mb-3">TIMELINE</h3>
            <div className="space-y-2">
              <div className="flex justify-between">
                <span className="text-gray-600">Submitted:</span>
                <span className="font-medium text-gray-900">
                  {format(reward.submittedAt, 'MMM dd, yyyy HH:mm')}
                </span>
              </div>
              {reward.approvedAt && (
                <div className="flex justify-between">
                  <span className="text-gray-600">Approved/Rejected:</span>
                  <span className="font-medium text-gray-900">
                    {format(reward.approvedAt, 'MMM dd, yyyy HH:mm')}
                  </span>
                </div>
              )}
              {reward.approvedBy && (
                <div className="flex justify-between">
                  <span className="text-gray-600">By:</span>
                  <span className="font-medium text-gray-900">{reward.approvedBy}</span>
                </div>
              )}
            </div>
          </div>

          {/* Additional Info */}
          {(reward.notes || reward.rejectionReason || reward.transactionHash) && (
            <div>
              <h3 className="text-sm font-medium text-gray-500 mb-3">ADDITIONAL INFORMATION</h3>
              <div className="space-y-3">
                {reward.notes && (
                  <div>
                    <div className="text-xs text-gray-500 mb-1">Notes</div>
                    <div className="text-sm text-gray-900 bg-gray-50 p-3 rounded">{reward.notes}</div>
                  </div>
                )}
                {reward.rejectionReason && (
                  <div>
                    <div className="text-xs text-red-600 mb-1">Rejection Reason</div>
                    <div className="text-sm text-red-900 bg-red-50 p-3 rounded border border-red-200">
                      {reward.rejectionReason}
                    </div>
                  </div>
                )}
                {reward.transactionHash && (
                  <div>
                    <div className="text-xs text-gray-500 mb-1">Transaction Hash</div>
                    <div className="flex items-center gap-2">
                      <code className="flex-1 text-sm font-mono text-gray-900 break-all bg-gray-50 p-2 rounded border">
                        {reward.transactionHash}
                      </code>
                      <button
                        onClick={() => onCopy(reward.transactionHash!)}
                        className="p-2 hover:bg-gray-200 rounded transition-colors"
                        title="Copy hash"
                      >
                        <Copy className="w-4 h-4 text-gray-600" />
                      </button>
                    </div>
                  </div>
                )}
              </div>
            </div>
          )}

          {/* Related Report */}
          {reward.relatedReportId && (
            <div>
              <h3 className="text-sm font-medium text-gray-500 mb-3">RELATED REPORT</h3>
              <div className="flex items-center justify-between bg-gray-50 p-3 rounded">
                <span className="text-sm text-gray-600">Report ID: {reward.relatedReportId}</span>
                <button className="text-primary-600 hover:text-primary-700 text-sm flex items-center gap-1">
                  View Report <ExternalLink className="w-4 h-4" />
                </button>
              </div>
            </div>
          )}
        </div>
        {reward.status === 'pending' && (
          <div className="p-6 border-t border-gray-200 flex items-center justify-end gap-3">
            <button onClick={onReject} className="btn-secondary text-red-600 hover:bg-red-50 flex items-center gap-2">
              <XCircle className="w-4 h-4" />
              Reject
            </button>
            <button onClick={onApprove} className="btn-primary flex items-center gap-2">
              <CheckCircle className="w-4 h-4" />
              Approve
            </button>
          </div>
        )}
      </div>
    </div>
  )
}

