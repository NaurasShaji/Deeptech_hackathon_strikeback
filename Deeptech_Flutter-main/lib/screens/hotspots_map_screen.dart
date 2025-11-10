import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'report_detail_page.dart';

/// Enhanced Hotspots Map Screen with real report locations
/// 
/// Features:
/// - Display all reports on Google Maps
/// - Color-coded markers by severity
/// - Info windows showing report preview
/// - Filter by status and severity
/// - Center on user's location
class HotspotsMapScreen extends StatefulWidget {
  const HotspotsMapScreen({super.key});

  @override
  State<HotspotsMapScreen> createState() => _HotspotsMapScreenState();
}

class _HotspotsMapScreenState extends State<HotspotsMapScreen> {
  final _supabase = Supabase.instance.client;
  GoogleMapController? _mapController;
  
  final Set<Marker> _markers = {};
  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = true;
  String _statusFilter = 'all';
  String _severityFilter = 'all';
  
  // Default location (can be updated to user's location)
  static const LatLng _defaultCenter = LatLng(40.7128, -74.0060); // New York

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);
    
    try {
      var query = _supabase
          .from('drug_reports')
          .select()
          .not('latitude', 'is', null)
          .not('longitude', 'is', null);
      
      // Apply filters
      if (_statusFilter != 'all') {
        query = query.eq('status', _statusFilter) as dynamic;
      }
      if (_severityFilter != 'all') {
        query = query.eq('severity', _severityFilter) as dynamic;
      }
      
      final response = await query;
      _reports = List<Map<String, dynamic>>.from(response as List);
      
      await _createMarkers();
      
      setState(() => _isLoading = false);
    } catch (e) {
      print('Error loading reports: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading reports: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _createMarkers() async {
    _markers.clear();
    
    for (final report in _reports) {
      final lat = report['latitude'] as double?;
      final lng = report['longitude'] as double?;
      
      if (lat == null || lng == null) continue;
      
      final severity = report['severity'] ?? 'medium';
      final status = report['status'] ?? 'pending';
      final title = report['title'] ?? 'Untitled Report';
      
      _markers.add(
        Marker(
          markerId: MarkerId(report['id'].toString()),
          position: LatLng(lat, lng),
          icon: await _getMarkerIcon(severity, status),
          infoWindow: InfoWindow(
            title: title,
            snippet: 'Status: ${status.toUpperCase()}\nSeverity: ${severity.toUpperCase()}',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReportDetailPage(reportId: report['id'].toString()),
                ),
              );
            },
          ),
        ),
      );
    }
    
    setState(() {});
  }

  Future<BitmapDescriptor> _getMarkerIcon(String severity, String status) async {
    // Color based on severity
    double hue = BitmapDescriptor.hueRed;
    
    switch (severity.toLowerCase()) {
      case 'low':
        hue = BitmapDescriptor.hueGreen;
        break;
      case 'medium':
        hue = BitmapDescriptor.hueOrange;
        break;
      case 'high':
        hue = BitmapDescriptor.hueRed;
        break;
      case 'critical':
        hue = BitmapDescriptor.hueViolet;
        break;
    }
    
    // Use different opacity for resolved reports
    if (status == 'resolved' || status == 'closed') {
      hue = BitmapDescriptor.hueAzure;
    }
    
    return BitmapDescriptor.defaultMarkerWithHue(hue);
  }

  void _centerOnReports() {
    if (_reports.isEmpty || _mapController == null) return;
    
    double minLat = _reports.first['latitude'];
    double maxLat = _reports.first['latitude'];
    double minLng = _reports.first['longitude'];
    double maxLng = _reports.first['longitude'];
    
    for (final report in _reports) {
      final lat = report['latitude'] as double?;
      final lng = report['longitude'] as double?;
      if (lat == null || lng == null) continue;
      
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lng < minLng) minLng = lng;
      if (lng > maxLng) maxLng = lng;
    }
    
    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
    
    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 50),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFFFEB3B),
        elevation: 0,
        title: const Text('Hotspots Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReports,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: _defaultCenter,
              zoom: 12,
            ),
            markers: _markers,
            onMapCreated: (controller) {
              _mapController = controller;
              _centerOnReports();
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),
          
          // Loading Indicator
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFFFEB3B),
                ),
              ),
            ),
          
          // Stats Card
          if (!_isLoading)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.red),
                      const SizedBox(width: 8),
                      Text(
                        '${_reports.length} reports found',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      if (_statusFilter != 'all' || _severityFilter != 'all')
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEB3B),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'FILTERED',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          
          // Legend
          Positioned(
            bottom: 80,
            left: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Legend',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildLegendItem(Colors.red, 'High/Critical'),
                    _buildLegendItem(Colors.orange, 'Medium'),
                    _buildLegendItem(Colors.green, 'Low'),
                    _buildLegendItem(Colors.blue, 'Resolved'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: 2,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.black,
          selectedItemColor: const Color(0xFFFFEB3B),
          unselectedItemColor: Colors.grey.shade400,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.article_outlined),
              activeIcon: Icon(Icons.article),
              label: 'Reports',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.location_on_outlined),
              activeIcon: Icon(Icons.location_on),
              label: 'Maps',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
          onTap: (index) {
            if (index == 0) {
              Navigator.pushReplacementNamed(context, '/home');
            } else if (index == 1) {
              Navigator.pushNamed(context, '/reports');
            } else if (index == 3) {
              Navigator.pushNamed(context, '/profile');
            }
          },
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Reports'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Status',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            DropdownButton<String>(
              value: _statusFilter,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All Status')),
                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                DropdownMenuItem(value: 'investigating', child: Text('Investigating')),
                DropdownMenuItem(value: 'resolved', child: Text('Resolved')),
                DropdownMenuItem(value: 'closed', child: Text('Closed')),
              ],
              onChanged: (value) {
                setState(() => _statusFilter = value!);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Severity',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            DropdownButton<String>(
              value: _severityFilter,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All Severity')),
                DropdownMenuItem(value: 'low', child: Text('Low')),
                DropdownMenuItem(value: 'medium', child: Text('Medium')),
                DropdownMenuItem(value: 'high', child: Text('High')),
                DropdownMenuItem(value: 'critical', child: Text('Critical')),
              ],
              onChanged: (value) {
                setState(() => _severityFilter = value!);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _statusFilter = 'all';
                _severityFilter = 'all';
              });
              Navigator.pop(context);
              _loadReports();
            },
            child: const Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _loadReports();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFEB3B),
              foregroundColor: Colors.black,
            ),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }
}