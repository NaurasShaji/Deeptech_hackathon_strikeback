import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'report_detail_page.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/common_navigation_bar.dart';

class ReportsListPage extends StatefulWidget {
  const ReportsListPage({super.key});

  @override
  _ReportsListPageState createState() => _ReportsListPageState();
}

class _ReportsListPageState extends State<ReportsListPage> {
  final _supabase = Supabase.instance.client;
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _filteredReports = [];
  
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String _selectedFilter = 'All';
  
  static const int _pageSize = 20;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _loadReports();
    _searchController.addListener(_filterReports);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore && _selectedFilter == 'All' && _searchController.text.isEmpty) {
        _loadMoreReports();
      }
    }
  }

  Future<void> _loadReports() async {
    setState(() {
      _isLoading = true;
      _currentPage = 0;
      _hasMore = true;
    });
    
    try {
      final response = await _supabase.from('drug_reports').select().order('created_at', ascending: false).range(0, _pageSize - 1);
      
      setState(() {
        _reports = List<Map<String, dynamic>>.from(response as List);
        _hasMore = _reports.length >= _pageSize;
        _isLoading = false;
      });
      _filterReports();
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading reports'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _loadMoreReports() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);
    
    try {
      _currentPage++;
      final start = _currentPage * _pageSize;
      final end = start + _pageSize - 1;
      final response = await _supabase.from('drug_reports').select().order('created_at', ascending: false).range(start, end);
      final newReports = List<Map<String, dynamic>>.from(response as List);
      
      setState(() {
        _reports.addAll(newReports);
        _hasMore = newReports.length >= _pageSize;
        _isLoadingMore = false;
      });
      _filterReports();
    } catch (e) {
      setState(() => _isLoadingMore = false);
    }
  }

  void _filterReports() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredReports = _reports.where((report) {
        if (_selectedFilter != 'All' && report['status']?.toLowerCase() != _selectedFilter.toLowerCase()) return false;
        if (query.isNotEmpty) {
          final title = (report['title'] ?? '').toString().toLowerCase();
          final description = (report['description'] ?? '').toString().toLowerCase();
          final address = (report['address'] ?? '').toString().toLowerCase();
          return title.contains(query) || description.contains(query) || address.contains(query);
        }
        return true;
      }).toList();
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.orange;
      case 'investigating': return Colors.blue;
      case 'resolved': return Colors.green;
      case 'closed': return Colors.grey;
      default: return Colors.grey;
    }
  }

  Color _getSeverityColor(String? severity) {
    switch (severity?.toLowerCase()) {
      case 'low': return Colors.green;
      case 'medium': return Colors.orange;
      case 'high': return Colors.red;
      case 'critical': return Colors.purple;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Reports'), backgroundColor: Colors.black, foregroundColor: const Color(0xFFFFEB3B), actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loadReports)]),
      body: Stack(children: [
        Column(children: [
        Container(padding: const EdgeInsets.all(16), color: Colors.grey[100], child: Column(children: [
          TextField(controller: _searchController, decoration: InputDecoration(hintText: 'Search reports...', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none), filled: true, fillColor: Colors.white)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: _selectedFilter, decoration: InputDecoration(labelText: 'Filter by Status', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none), filled: true, fillColor: Colors.white), items: const [DropdownMenuItem(value: 'All', child: Text('All')), DropdownMenuItem(value: 'Pending', child: Text('Pending')), DropdownMenuItem(value: 'Investigating', child: Text('Investigating')), DropdownMenuItem(value: 'Resolved', child: Text('Resolved')), DropdownMenuItem(value: 'Closed', child: Text('Closed'))], onChanged: (value) { setState(() { _selectedFilter = value!; _filterReports(); }); }),
        ])),
        if (!_isLoading) Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Text('${_filteredReports.length} reports found', style: const TextStyle(color: Colors.grey))),
        Expanded(child: _isLoading ? ListView.builder(itemCount: 5, itemBuilder: (context, index) => const ReportCardShimmer()) : _filteredReports.isEmpty ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.article_outlined, size: 64, color: Colors.grey[300]), const SizedBox(height: 16), Text('No reports found', style: TextStyle(fontSize: 18, color: Colors.grey[600])), const SizedBox(height: 8), TextButton(onPressed: () { _searchController.clear(); setState(() => _selectedFilter = 'All'); _loadReports(); }, child: const Text('Clear Filters'))])) : RefreshIndicator(onRefresh: _loadReports, child: ListView.builder(controller: _scrollController, padding: const EdgeInsets.only(bottom: 16), itemCount: _filteredReports.length + (_isLoadingMore ? 1 : 0), itemBuilder: (context, index) { if (index == _filteredReports.length) return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())); return _buildReportCard(_filteredReports[index]); }))),
        ]),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: CommonNavigationBar(currentIndex: 1),
        ),
      ]),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> report) {
    final status = report['status'] ?? 'pending';
    final severity = report['severity'];
    final title = report['title'] ?? 'Untitled Report';
    final description = report['description'] ?? '';
    final address = report['address'] ?? 'No location';
    final createdAt = DateTime.tryParse(report['created_at'] ?? '');
    
    return Card(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), child: InkWell(borderRadius: BorderRadius.circular(12), onTap: () { Navigator.push(context, MaterialPageRoute(builder: (context) => ReportDetailPage(reportId: report['id'].toString()))); }, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: _getStatusColor(status).withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: _getStatusColor(status))), child: Text(status.toUpperCase(), style: TextStyle(color: _getStatusColor(status), fontSize: 11, fontWeight: FontWeight.bold))), if (severity != null) ...[const SizedBox(width: 8), Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: _getSeverityColor(severity).withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: _getSeverityColor(severity))), child: Text(severity.toUpperCase(), style: TextStyle(color: _getSeverityColor(severity), fontSize: 11, fontWeight: FontWeight.bold)))], const Spacer(), if (createdAt != null) Text(DateFormat('MMM dd, yyyy').format(createdAt), style: TextStyle(color: Colors.grey[600], fontSize: 12))]),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
      const SizedBox(height: 8),
      Text(description, style: TextStyle(color: Colors.grey[700], fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
      const SizedBox(height: 12),
      Row(children: [Icon(Icons.location_on, size: 16, color: Colors.grey[600]), const SizedBox(width: 4), Expanded(child: Text(address, style: TextStyle(color: Colors.grey[600], fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)), const SizedBox(width: 16), Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400])])
    ]))));
  }
}
