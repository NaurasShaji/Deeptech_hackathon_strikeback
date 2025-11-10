import { useState } from 'react'
import { Search, MapPin, Calendar, Car, Plus, Eye } from 'lucide-react'
import { mockVehicles } from '../data/mockData'
import { Vehicle } from '../types'
import { format } from 'date-fns'

// Note: This page still uses mock data as vehicles table is not yet implemented in Supabase
export default function VehicleTrackingPage() {
  const [searchTerm, setSearchTerm] = useState('')

  const filteredVehicles = mockVehicles.filter(vehicle =>
    vehicle.licensePlate.toLowerCase().includes(searchTerm.toLowerCase()) ||
    vehicle.vehicleType.toLowerCase().includes(searchTerm.toLowerCase()) ||
    vehicle.location.address.toLowerCase().includes(searchTerm.toLowerCase())
  )

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-gray-900">Vehicle Tracking</h1>
          <p className="text-gray-600 mt-1">Monitor and track vehicles of interest</p>
        </div>
        <button className="btn-primary flex items-center gap-2">
          <Plus className="w-4 h-4" />
          Add Vehicle
        </button>
      </div>

      {/* Search */}
      <div className="card">
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 w-5 h-5" />
          <input
            type="text"
            placeholder="Search by license plate, vehicle type, or location..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="input-field pl-10"
          />
        </div>
      </div>

      {/* Vehicles Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {filteredVehicles.map((vehicle) => (
          <VehicleCard key={vehicle.id} vehicle={vehicle} />
        ))}
      </div>

      {filteredVehicles.length === 0 && (
        <div className="card text-center py-12">
          <Car className="w-12 h-12 text-gray-400 mx-auto mb-4" />
          <p className="text-gray-600">No vehicles found</p>
        </div>
      )}
    </div>
  )
}

function VehicleCard({ vehicle }: { vehicle: Vehicle }) {
  return (
    <div className="card hover:shadow-md transition-shadow">
      <div className="flex items-start justify-between mb-4">
        <div>
          <div className="text-2xl font-bold text-gray-900 mb-1">{vehicle.licensePlate}</div>
          <div className="text-sm text-gray-600">{vehicle.vehicleType}</div>
        </div>
        <span className={`px-2 py-1 rounded-full text-xs font-medium ${
          vehicle.status === 'active' 
            ? 'bg-green-100 text-green-800' 
            : 'bg-gray-100 text-gray-800'
        }`}>
          {vehicle.status}
        </span>
      </div>

      <div className="space-y-3 mb-4">
        <div className="flex items-start gap-2 text-sm">
          <MapPin className="w-4 h-4 text-gray-400 mt-0.5 flex-shrink-0" />
          <span className="text-gray-700 line-clamp-2">{vehicle.location.address}</span>
        </div>
        <div className="flex items-center gap-2 text-sm text-gray-600">
          <Calendar className="w-4 h-4" />
          <span>Last seen: {format(vehicle.lastSeen, 'MMM dd, yyyy HH:mm')}</span>
        </div>
        {vehicle.notes && (
          <div className="text-sm text-gray-700 bg-gray-50 p-3 rounded-lg">
            <div className="font-medium mb-1">Notes:</div>
            <div>{vehicle.notes}</div>
          </div>
        )}
      </div>

      <div className="flex items-center gap-2 pt-4 border-t border-gray-200">
        <button className="flex-1 btn-secondary text-sm flex items-center justify-center gap-2">
          <Eye className="w-4 h-4" />
          View Details
        </button>
        <a
          href={`https://www.google.com/maps?q=${vehicle.location.latitude},${vehicle.location.longitude}`}
          target="_blank"
          rel="noopener noreferrer"
          className="btn-primary text-sm flex items-center justify-center gap-2"
        >
          <MapPin className="w-4 h-4" />
          Map
        </a>
      </div>
    </div>
  )
}

