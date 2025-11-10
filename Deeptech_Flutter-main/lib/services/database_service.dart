import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

/// Database service for handling database operations
/// 
/// This service provides generic CRUD operations, query builders,
/// and real-time subscription support for Supabase database.
class DatabaseService {
  final SupabaseService _supabaseService = SupabaseService.instance;

  /// Get the Supabase client
  SupabaseClient get _client => _supabaseService.client;

  // ============================================================================
  // CREATE Operations
  // ============================================================================

  /// Insert a single record into a table
  /// 
  /// [table] - Name of the table
  /// [data] - Map of column names and values to insert
  /// 
  /// Returns the inserted record(s)
  /// Throws [PostgrestException] if insert fails
  Future<Map<String, dynamic>> insert({
    required String table,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _client
          .from(table)
          .insert(data)
          .select()
          .single();
      return response;
    } catch (e) {
      throw Exception('Insert failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Insert multiple records into a table
  /// 
  /// [table] - Name of the table
  /// [data] - List of maps containing column names and values
  /// 
  /// Returns the inserted records
  /// Throws [PostgrestException] if insert fails
  Future<List<Map<String, dynamic>>> insertMany({
    required String table,
    required List<Map<String, dynamic>> data,
  }) async {
    try {
      final response = await _client
          .from(table)
          .insert(data)
          .select();
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Bulk insert failed: ${_supabaseService.handleError(e)}');
    }
  }

  // ============================================================================
  // READ Operations
  // ============================================================================

  /// Fetch all records from a table
  /// 
  /// [table] - Name of the table
  /// [columns] - Optional list of columns to select (defaults to all)
  /// [orderBy] - Optional column to order by
  /// [ascending] - Sort order (default: true)
  /// [limit] - Optional limit on number of records
  /// 
  /// Returns list of records
  /// Throws [PostgrestException] if query fails
  Future<List<Map<String, dynamic>>> getAll({
    required String table,
    String columns = '*',
    String? orderBy,
    bool ascending = true,
    int? limit,
  }) async {
    try {
      dynamic query = _client.from(table).select(columns);
      
      if (orderBy != null) {
        query = query.order(orderBy, ascending: ascending);
      }
      
      if (limit != null) {
        query = query.limit(limit);
      }

      final response = await query;
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      throw Exception('Fetch all failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Fetch a single record by ID
  /// 
  /// [table] - Name of the table
  /// [id] - ID of the record to fetch
  /// [idColumn] - Name of the ID column (default: 'id')
  /// [columns] - Optional list of columns to select
  /// 
  /// Returns the record or null if not found
  /// Throws [PostgrestException] if query fails
  Future<Map<String, dynamic>?> getById({
    required String table,
    required dynamic id,
    String idColumn = 'id',
    String columns = '*',
  }) async {
    try {
      final response = await _client
          .from(table)
          .select(columns)
          .eq(idColumn, id)
          .maybeSingle();
      return response;
    } catch (e) {
      throw Exception('Fetch by ID failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Query records with custom filters
  /// 
  /// [table] - Name of the table
  /// [columns] - Columns to select
  /// [filters] - Map of column names to filter values (uses equality)
  /// [orderBy] - Optional column to order by
  /// [ascending] - Sort order (default: true)
  /// [limit] - Optional limit on number of records
  /// 
  /// Returns list of matching records
  /// Throws [PostgrestException] if query fails
  Future<List<Map<String, dynamic>>> query({
    required String table,
    String columns = '*',
    Map<String, dynamic>? filters,
    String? orderBy,
    bool ascending = true,
    int? limit,
  }) async {
    try {
      dynamic query = _client.from(table).select(columns);

      // Apply filters
      if (filters != null) {
        filters.forEach((column, value) {
          query = query.eq(column, value);
        });
      }

      // Apply ordering
      if (orderBy != null) {
        query = query.order(orderBy, ascending: ascending);
      }

      // Apply limit
      if (limit != null) {
        query = query.limit(limit);
      }

      final response = await query;
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      throw Exception('Query failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Search records using text search
  /// 
  /// [table] - Name of the table
  /// [column] - Column to search in
  /// [searchTerm] - Text to search for
  /// [columns] - Columns to select
  /// 
  /// Returns list of matching records
  Future<List<Map<String, dynamic>>> search({
    required String table,
    required String column,
    required String searchTerm,
    String columns = '*',
  }) async {
    try {
      final response = await _client
          .from(table)
          .select(columns)
          .ilike(column, '%$searchTerm%');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Search failed: ${_supabaseService.handleError(e)}');
    }
  }

  // ============================================================================
  // UPDATE Operations
  // ============================================================================

  /// Update a record by ID
  /// 
  /// [table] - Name of the table
  /// [id] - ID of the record to update
  /// [data] - Map of column names and new values
  /// [idColumn] - Name of the ID column (default: 'id')
  /// 
  /// Returns the updated record
  /// Throws [PostgrestException] if update fails
  Future<Map<String, dynamic>> update({
    required String table,
    required dynamic id,
    required Map<String, dynamic> data,
    String idColumn = 'id',
  }) async {
    try {
      final response = await _client
          .from(table)
          .update(data)
          .eq(idColumn, id)
          .select()
          .single();
      return response;
    } catch (e) {
      throw Exception('Update failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Update records matching filters
  /// 
  /// [table] - Name of the table
  /// [data] - Map of column names and new values
  /// [filters] - Map of column names to filter values
  /// 
  /// Returns list of updated records
  /// Throws [PostgrestException] if update fails
  Future<List<Map<String, dynamic>>> updateWhere({
    required String table,
    required Map<String, dynamic> data,
    required Map<String, dynamic> filters,
  }) async {
    try {
      var query = _client.from(table).update(data);

      // Apply filters
      filters.forEach((column, value) {
        query = query.eq(column, value);
      });

      final response = await query.select();
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Conditional update failed: ${_supabaseService.handleError(e)}');
    }
  }

  // ============================================================================
  // DELETE Operations
  // ============================================================================

  /// Delete a record by ID
  /// 
  /// [table] - Name of the table
  /// [id] - ID of the record to delete
  /// [idColumn] - Name of the ID column (default: 'id')
  /// 
  /// Throws [PostgrestException] if delete fails
  Future<void> delete({
    required String table,
    required dynamic id,
    String idColumn = 'id',
  }) async {
    try {
      await _client
          .from(table)
          .delete()
          .eq(idColumn, id);
    } catch (e) {
      throw Exception('Delete failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Delete records matching filters
  /// 
  /// [table] - Name of the table
  /// [filters] - Map of column names to filter values
  /// 
  /// Throws [PostgrestException] if delete fails
  Future<void> deleteWhere({
    required String table,
    required Map<String, dynamic> filters,
  }) async {
    try {
      var query = _client.from(table).delete();

      // Apply filters
      filters.forEach((column, value) {
        query = query.eq(column, value);
      });

      await query;
    } catch (e) {
      throw Exception('Conditional delete failed: ${_supabaseService.handleError(e)}');
    }
  }

  // ============================================================================
  // REAL-TIME Subscriptions
  // ============================================================================

  /// Subscribe to real-time changes on a table
  /// 
  /// [table] - Name of the table to subscribe to
  /// [event] - Type of event to listen for (INSERT, UPDATE, DELETE, or *)
  /// [filter] - Optional filter for the subscription
  /// [callback] - Function to call when changes occur
  /// 
  /// Returns a RealtimeChannel for managing the subscription
  /// 
  /// Example:
  /// ```dart
  /// final channel = await subscribe(
  ///   table: 'messages',
  ///   event: '*',
  ///   callback: (payload) {
  ///     print('Change detected: ${payload}');
  ///   },
  /// );
  /// 
  /// // Later, to unsubscribe:
  /// await unsubscribe(channel);
  /// ```
  RealtimeChannel subscribe({
    required String table,
    String event = '*',
    String? filter,
    required void Function(dynamic payload) callback,
  }) {
    try {
      final channel = _client.channel('public:$table');
      
      var subscription = channel.onPostgresChanges(
        event: _convertEventType(event),
        schema: 'public',
        table: table,
        filter: filter != null ? PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: filter.split('=')[0],
          value: filter.split('=')[1],
        ) : null,
        callback: callback,
      );

      subscription.subscribe();
      return channel;
    } catch (e) {
      throw Exception('Subscription failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Unsubscribe from a real-time channel
  /// 
  /// [channel] - The channel to unsubscribe from
  Future<void> unsubscribe(RealtimeChannel channel) async {
    try {
      await _client.removeChannel(channel);
    } catch (e) {
      throw Exception('Unsubscribe failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Convert string event type to PostgresChangeEvent enum
  PostgresChangeEvent _convertEventType(String event) {
    switch (event.toUpperCase()) {
      case 'INSERT':
        return PostgresChangeEvent.insert;
      case 'UPDATE':
        return PostgresChangeEvent.update;
      case 'DELETE':
        return PostgresChangeEvent.delete;
      case '*':
      case 'ALL':
        return PostgresChangeEvent.all;
      default:
        return PostgresChangeEvent.all;
    }
  }

  // ============================================================================
  // UTILITY Methods
  // ============================================================================

  /// Count records in a table
  /// 
  /// [table] - Name of the table
  /// [filters] - Optional filters to apply before counting
  /// 
  /// Returns the count of records
  Future<int> count({
    required String table,
    Map<String, dynamic>? filters,
  }) async {
    try {
      PostgrestFilterBuilder query = _client.from(table).select();

      if (filters != null) {
        filters.forEach((column, value) {
          query = query.eq(column, value);
        });
      }

      final response = await query.count(CountOption.exact);
      return response.count;
    } catch (e) {
      throw Exception('Count failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Execute a stored procedure/function
  /// 
  /// [functionName] - Name of the function to call
  /// [params] - Optional parameters to pass to the function
  /// 
  /// Returns the function result
  Future<dynamic> callFunction({
    required String functionName,
    Map<String, dynamic>? params,
  }) async {
    try {
      final response = await _client.rpc(functionName, params: params);
      return response;
    } catch (e) {
      throw Exception('Function call failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Perform a batch operation (transaction)
  /// Note: Supabase doesn't support true transactions via the client,
  /// but you can use database functions for atomic operations
  /// 
  /// [operations] - List of operations to perform
  /// 
  /// Returns results of all operations
  Future<List<dynamic>> batch(List<Future<dynamic>> operations) async {
    try {
      return await Future.wait(operations);
    } catch (e) {
      throw Exception('Batch operation failed: ${_supabaseService.handleError(e)}');
    }
  }
}
