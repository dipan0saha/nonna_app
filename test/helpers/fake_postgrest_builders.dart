import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Helper method to create a base PostgrestBuilder for testing purposes
PostgrestBuilder<List<Map<String, dynamic>>, List<Map<String, dynamic>>,
    List<Map<String, dynamic>>> _createBaseBuilder() {
  final client = SupabaseClient('http://localhost', 'fake-key');
  // Call select() to get a PostgrestFilterBuilder which extends PostgrestBuilder
  return client.from('fake_table').select();
}

/// Helper method to create a single result base PostgrestBuilder for testing purposes
PostgrestBuilder<Map<String, dynamic>, Map<String, dynamic>,
    Map<String, dynamic>> _createSingleBaseBuilder() {
  final client = SupabaseClient('http://localhost', 'fake-key');
  // Call select() and single() to get the proper type
  return client.from('fake_table').select().single();
}

/// Helper method to create a maybe single result base PostgrestBuilder for testing purposes
PostgrestBuilder<Map<String, dynamic>?, Map<String, dynamic>?,
    Map<String, dynamic>?> _createMaybeSingleBaseBuilder() {
  final client = SupabaseClient('http://localhost', 'fake-key');
  // Call select() and maybeSingle() to get the proper type
  return client.from('fake_table').select().maybeSingle();
}

/// Fake Postgrest Builder for testing
///
/// This builder implements the PostgrestFilterBuilder interface
/// to allow for proper type checking in tests.
///
/// ## Usage
///
/// ```dart
/// // Return data from a mock select
/// when(mockDatabase.select(any))
///   .thenAnswer((_) => FakePostgrestBuilder([{'id': '1', 'name': 'Test'}]));
///
/// // Simulate an error
/// when(mockDatabase.select(any))
///   .thenAnswer((_) => FakePostgrestBuilder.withError(Exception('Test error')));
///
/// // Simulate a delayed response
/// when(mockDatabase.select(any))
///   .thenAnswer((_) => FakePostgrestBuilder.withDelay(
///     [{'id': '1'}],
///     delay: Duration(seconds: 1),
///   ));
/// ```
class FakePostgrestBuilder
    extends PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  final List<Map<String, dynamic>> _data;
  final Exception? _error;
  final Duration? _delay;
  String? _orderColumn;
  bool _ascending = false;

  FakePostgrestBuilder(this._data, {Exception? error, Duration? delay})
      : _error = error,
        _delay = delay,
        super(_createBaseBuilder());

  /// Create a builder that will throw an error
  factory FakePostgrestBuilder.withError(Exception error) {
    return FakePostgrestBuilder([], error: error);
  }

  /// Create a builder that will delay before returning data
  factory FakePostgrestBuilder.withDelay(
    List<Map<String, dynamic>> data, {
    required Duration delay,
  }) {
    return FakePostgrestBuilder(data, delay: delay);
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> neq(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> gt(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> gte(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> lt(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> lte(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> like(
    String column,
    String pattern,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> ilike(
    String column,
    String pattern,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> isFilter(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> inFilter(
    String column,
    List<dynamic> values,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> contains(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> containedBy(
    String column,
    Object value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeLt(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeGt(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeGte(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeLte(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeAdjacent(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> overlaps(
    String column,
    Object value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> textSearch(
    String column,
    String query, {
    TextSearchType? type,
    String? config,
  }) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> match(
    Map<String, dynamic> query,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> not(
    String column,
    String operator,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> or(
    String filters, {
    String? referencedTable,
  }) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> filter(
    String column,
    String operator,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    _orderColumn = column;
    _ascending = ascending;
    return this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> limit(
    int count, {
    String? referencedTable,
  }) =>
      this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> range(
    int from,
    int to, {
    String? referencedTable,
  }) =>
      this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

  @override
  PostgrestTransformBuilder<Map<String, dynamic>> single() {
    return FakeSinglePostgrestBuilder(_data, _error, _delay);
  }

  @override
  PostgrestTransformBuilder<Map<String, dynamic>?> maybeSingle() {
    return FakeMaybeSinglePostgrestBuilder(_data, _error, _delay);
  }

  @override
  PostgrestTransformBuilder<String> csv() =>
      this as PostgrestTransformBuilder<String>;

  @override
  ResponsePostgrestBuilder<Map<String, dynamic>, Map<String, dynamic>,
          Map<String, dynamic>>
      geojson() => this as ResponsePostgrestBuilder<Map<String, dynamic>,
          Map<String, dynamic>, Map<String, dynamic>>;

  @override
  PostgrestBuilder<String, String, String> explain({
    bool analyze = false,
    bool verbose = false,
    bool settings = false,
    bool buffers = false,
    bool wal = false,
  }) =>
      this as PostgrestBuilder<String, String, String>;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> select([
    String columns = '*',
  ]) =>
      this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(List<Map<String, dynamic>> value) onValue, {
    Function? onError,
  }) async {
    if (_delay != null) {
      await Future.delayed(_delay);
    }

    if (_error != null) {
      if (onError != null) {
        return onError(_error, StackTrace.current);
      }
      throw _error;
    }

    // Apply sorting if order() was called
    final sortedData = _applySorting(_data);
    return onValue(sortedData);
  }

  /// Apply sorting to the data based on order column and direction
  List<Map<String, dynamic>> _applySorting(List<Map<String, dynamic>> data) {
    if (_orderColumn == null) return data;

    final sortedData = List<Map<String, dynamic>>.from(data);
    sortedData.sort((a, b) {
      final aValue = a[_orderColumn];
      final bValue = b[_orderColumn];

      if (aValue == null && bValue == null) return 0;
      if (aValue == null) return _ascending ? 1 : -1;
      if (bValue == null) return _ascending ? -1 : 1;

      // Handle DateTime objects
      if (aValue is DateTime && bValue is DateTime) {
        final comparison = aValue.compareTo(bValue);
        return _ascending ? comparison : -comparison;
      }

      // Handle Comparable objects (String, int, etc.)
      if (aValue is Comparable && bValue is Comparable) {
        final comparison = (aValue).compareTo(bValue);
        return _ascending ? comparison : -comparison;
      }

      return 0;
    });

    return sortedData;
  }
}

/// Fake Postgrest Update Builder for testing
class FakePostgrestUpdateBuilder
    extends PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  final Map<String, dynamic>? _data;

  FakePostgrestUpdateBuilder([this._data]) : super(_createBaseBuilder());

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> neq(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> gt(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> gte(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> lt(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> lte(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> like(
    String column,
    String pattern,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> ilike(
    String column,
    String pattern,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> isFilter(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> inFilter(
    String column,
    List<dynamic> values,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> contains(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> containedBy(
    String column,
    Object value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeLt(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeGt(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeGte(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeLte(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeAdjacent(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> overlaps(
    String column,
    Object value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> textSearch(
    String column,
    String query, {
    TextSearchType? type,
    String? config,
  }) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> match(
    Map<String, dynamic> query,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> not(
    String column,
    String operator,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> or(
    String filters, {
    String? referencedTable,
  }) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> filter(
    String column,
    String operator,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) =>
      this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> limit(
    int count, {
    String? referencedTable,
  }) =>
      this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> range(
    int from,
    int to, {
    String? referencedTable,
  }) =>
      this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

  @override
  PostgrestTransformBuilder<Map<String, dynamic>> single() =>
      FakeSinglePostgrestBuilder(_data != null ? [_data] : [], null, null);

  @override
  PostgrestTransformBuilder<Map<String, dynamic>?> maybeSingle() =>
      FakeMaybeSinglePostgrestBuilder(_data != null ? [_data] : [], null, null);

  @override
  PostgrestTransformBuilder<String> csv() =>
      this as PostgrestTransformBuilder<String>;

  @override
  ResponsePostgrestBuilder<Map<String, dynamic>, Map<String, dynamic>,
          Map<String, dynamic>>
      geojson() => this as ResponsePostgrestBuilder<Map<String, dynamic>,
          Map<String, dynamic>, Map<String, dynamic>>;

  @override
  PostgrestBuilder<String, String, String> explain({
    bool analyze = false,
    bool verbose = false,
    bool settings = false,
    bool buffers = false,
    bool wal = false,
  }) =>
      this as PostgrestBuilder<String, String, String>;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> select([
    String columns = '*',
  ]) =>
      this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(List<Map<String, dynamic>> value) onValue, {
    Function? onError,
  }) async {
    return onValue(_data != null ? [_data] : []);
  }
}

/// Fake Postgrest Delete Builder for testing
class FakePostgrestDeleteBuilder
    extends PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  FakePostgrestDeleteBuilder() : super(_createBaseBuilder());

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> neq(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> gt(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> gte(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> lt(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> lte(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> like(
    String column,
    String pattern,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> ilike(
    String column,
    String pattern,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> isFilter(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> inFilter(
    String column,
    List<dynamic> values,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> contains(
    String column,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> containedBy(
    String column,
    Object value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeLt(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeGt(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeGte(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeLte(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> rangeAdjacent(
    String column,
    String range,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> overlaps(
    String column,
    Object value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> textSearch(
    String column,
    String query, {
    TextSearchType? type,
    String? config,
  }) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> match(
    Map<String, dynamic> query,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> not(
    String column,
    String operator,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> or(
    String filters, {
    String? referencedTable,
  }) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> filter(
    String column,
    String operator,
    dynamic value,
  ) =>
      this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) =>
      this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> limit(
    int count, {
    String? referencedTable,
  }) =>
      this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> range(
    int from,
    int to, {
    String? referencedTable,
  }) =>
      this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

  @override
  PostgrestTransformBuilder<Map<String, dynamic>> single() =>
      FakeSinglePostgrestBuilder([], null, null);

  @override
  PostgrestTransformBuilder<Map<String, dynamic>?> maybeSingle() =>
      FakeMaybeSinglePostgrestBuilder([], null, null);

  @override
  PostgrestTransformBuilder<String> csv() =>
      this as PostgrestTransformBuilder<String>;

  @override
  ResponsePostgrestBuilder<Map<String, dynamic>, Map<String, dynamic>,
          Map<String, dynamic>>
      geojson() => this as ResponsePostgrestBuilder<Map<String, dynamic>,
          Map<String, dynamic>, Map<String, dynamic>>;

  @override
  PostgrestBuilder<String, String, String> explain({
    bool analyze = false,
    bool verbose = false,
    bool settings = false,
    bool buffers = false,
    bool wal = false,
  }) =>
      this as PostgrestBuilder<String, String, String>;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> select([
    String columns = '*',
  ]) =>
      this as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(List<Map<String, dynamic>> value) onValue, {
    Function? onError,
  }) async {
    return onValue([]);
  }
}

/// Fake Postgrest Insert Builder for testing
class FakePostgrestInsertBuilder {
  final List<Map<String, dynamic>> _data;

  FakePostgrestInsertBuilder(this._data);

  FakePostgrestInsertBuilder select([String columns = '*']) => this;

  Future<List<Map<String, dynamic>>> then<R>(
    FutureOr<R> Function(List<Map<String, dynamic>> value) onValue, {
    Function? onError,
  }) async {
    return _data;
  }
}

/// Fake single result builder that properly implements PostgrestTransformBuilder with `Map<String, dynamic>`
class FakeSinglePostgrestBuilder
    extends PostgrestTransformBuilder<Map<String, dynamic>> {
  final List<Map<String, dynamic>> _data;
  final Exception? _error;
  final Duration? _delay;

  FakeSinglePostgrestBuilder(this._data, this._error, this._delay)
      : super(_createSingleBaseBuilder());

  @override
  Future<U> then<U>(
    FutureOr<U> Function(Map<String, dynamic> value) onValue, {
    Function? onError,
  }) async {
    if (_delay != null) {
      await Future.delayed(_delay);
    }

    if (_error != null) {
      if (onError != null) {
        return onError(_error, StackTrace.current);
      }
      throw _error;
    }

    if (_data.isEmpty) {
      throw Exception('No data found for single()');
    }

    return onValue(_data.first);
  }
}

/// Fake maybe single result builder that properly implements PostgrestTransformBuilder with `Map<String, dynamic>?`
class FakeMaybeSinglePostgrestBuilder
    extends PostgrestTransformBuilder<Map<String, dynamic>?> {
  final List<Map<String, dynamic>> _data;
  final Exception? _error;
  final Duration? _delay;

  FakeMaybeSinglePostgrestBuilder(this._data, this._error, this._delay)
      : super(_createMaybeSingleBaseBuilder());

  @override
  Future<U> then<U>(
    FutureOr<U> Function(Map<String, dynamic>? value) onValue, {
    Function? onError,
  }) async {
    if (_delay != null) {
      await Future.delayed(_delay);
    }

    if (_error != null) {
      if (onError != null) {
        return onError(_error, StackTrace.current);
      }
      throw _error;
    }

    final result = _data.isEmpty ? null : _data.first;
    return onValue(result);
  }
}
