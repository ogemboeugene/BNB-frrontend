import 'package:flutter/foundation.dart';
import '../../../core/errors/exceptions.dart';
import '../data/models/analytics.dart';
import '../data/services/analytics_service.dart';

/// Provider for managing analytics state and operations
class AnalyticsProvider extends ChangeNotifier {
  final AnalyticsService _analyticsService;

  AnalyticsProvider({required AnalyticsService analyticsService})
      : _analyticsService = analyticsService;

  // Dashboard Analytics State
  DashboardAnalytics? _dashboardAnalytics;
  bool _isDashboardLoading = false;
  String? _dashboardError;
  AnalyticsPeriod _selectedPeriod = AnalyticsPeriod.month;

  // Property Analytics State
  final Map<int, PropertyAnalytics> _propertyAnalytics = {};
  final Set<int> _loadingPropertyIds = {};
  final Map<int, String> _propertyErrors = {};

  // Getters
  DashboardAnalytics? get dashboardAnalytics => _dashboardAnalytics;
  bool get isDashboardLoading => _isDashboardLoading;
  String? get dashboardError => _dashboardError;
  AnalyticsPeriod get selectedPeriod => _selectedPeriod;
  
  Map<int, PropertyAnalytics> get propertyAnalytics => 
      Map.unmodifiable(_propertyAnalytics);
  
  bool isPropertyLoading(int propertyId) => _loadingPropertyIds.contains(propertyId);
  String? getPropertyError(int propertyId) => _propertyErrors[propertyId];

  /// Load dashboard analytics
  Future<void> loadDashboardAnalytics({
    AnalyticsPeriod? period,
    bool refresh = false,
  }) async {
    if (_isDashboardLoading && !refresh) return;

    final targetPeriod = period ?? _selectedPeriod;
    
    if (refresh || _dashboardAnalytics == null || targetPeriod != _selectedPeriod) {
      _isDashboardLoading = true;
      _dashboardError = null;
      _selectedPeriod = targetPeriod;
      notifyListeners();

      try {
        final response = await _analyticsService.getDashboardAnalytics(
          period: targetPeriod,
        );

        if (response.success && response.data != null) {
          _dashboardAnalytics = response.data;
          _dashboardError = null;
        } else {
          _dashboardError = response.message ?? 'Failed to load dashboard analytics';
        }
      } catch (e) {
        if (e is ApiException) {
          _dashboardError = e.message;
        } else {
          _dashboardError = 'An unexpected error occurred while loading dashboard analytics';
        }
        debugPrint('Error loading dashboard analytics: $e');
      } finally {
        _isDashboardLoading = false;
        notifyListeners();
      }
    }
  }

  /// Load analytics for a specific property
  Future<void> loadPropertyAnalytics(
    int propertyId, {
    AnalyticsPeriod? period,
    bool refresh = false,
  }) async {
    if (_loadingPropertyIds.contains(propertyId) && !refresh) return;

    final targetPeriod = period ?? _selectedPeriod;

    if (refresh || !_propertyAnalytics.containsKey(propertyId)) {
      _loadingPropertyIds.add(propertyId);
      _propertyErrors.remove(propertyId);
      notifyListeners();

      try {
        final response = await _analyticsService.getPropertyAnalytics(
          propertyId,
          period: targetPeriod,
        );

        if (response.success && response.data != null) {
          _propertyAnalytics[propertyId] = response.data!;
          _propertyErrors.remove(propertyId);
        } else {
          _propertyErrors[propertyId] = response.message ?? 'Failed to load property analytics';
        }
      } catch (e) {
        if (e is ApiException) {
          _propertyErrors[propertyId] = e.message;
        } else {
          _propertyErrors[propertyId] = 'An unexpected error occurred while loading property analytics';
        }
        debugPrint('Error loading property analytics for $propertyId: $e');
      } finally {
        _loadingPropertyIds.remove(propertyId);
        notifyListeners();
      }
    }
  }

  /// Load analytics for multiple properties
  Future<void> loadBulkPropertyAnalytics(
    List<int> propertyIds, {
    AnalyticsPeriod? period,
    bool refresh = false,
  }) async {
    final targetPeriod = period ?? _selectedPeriod;
    final idsToLoad = refresh 
        ? propertyIds 
        : propertyIds.where((id) => !_propertyAnalytics.containsKey(id)).toList();

    if (idsToLoad.isEmpty) return;

    // Mark all as loading
    for (final id in idsToLoad) {
      _loadingPropertyIds.add(id);
      _propertyErrors.remove(id);
    }
    notifyListeners();

    try {
      final response = await _analyticsService.getBulkPropertyAnalytics(
        idsToLoad,
        period: targetPeriod,
      );

      if (response.success && response.data != null) {
        for (final analytics in response.data!) {
          _propertyAnalytics[analytics.propertyId] = analytics;
          _propertyErrors.remove(analytics.propertyId);
        }
      } else {
        final errorMessage = response.message ?? 'Failed to load bulk property analytics';
        for (final id in idsToLoad) {
          _propertyErrors[id] = errorMessage;
        }
      }
    } catch (e) {
      final errorMessage = e is ApiException 
          ? e.message 
          : 'An unexpected error occurred while loading bulk analytics';
      
      for (final id in idsToLoad) {
        _propertyErrors[id] = errorMessage;
      }
      debugPrint('Error loading bulk property analytics: $e');
    } finally {
      // Remove all from loading
      for (final id in idsToLoad) {
        _loadingPropertyIds.remove(id);
      }
      notifyListeners();
    }
  }

  /// Set the selected analytics period
  void setSelectedPeriod(AnalyticsPeriod period) {
    if (_selectedPeriod != period) {
      _selectedPeriod = period;
      notifyListeners();
      
      // Reload dashboard analytics with new period
      loadDashboardAnalytics(period: period, refresh: true);
    }
  }

  /// Clear property analytics for a specific property
  void clearPropertyAnalytics(int propertyId) {
    _propertyAnalytics.remove(propertyId);
    _propertyErrors.remove(propertyId);
    _loadingPropertyIds.remove(propertyId);
    notifyListeners();
  }

  /// Clear all analytics data
  void clearAllAnalytics() {
    _dashboardAnalytics = null;
    _dashboardError = null;
    _propertyAnalytics.clear();
    _propertyErrors.clear();
    _loadingPropertyIds.clear();
    _isDashboardLoading = false;
    notifyListeners();
  }

  /// Export analytics data
  Future<String?> exportAnalytics({
    List<int>? propertyIds,
    AnalyticsPeriod? period,
    String format = 'csv',
  }) async {
    try {
      final response = await _analyticsService.exportAnalytics(
        propertyIds: propertyIds,
        period: period ?? _selectedPeriod,
        format: format,
      );

      if (response.success && response.data != null) {
        return response.data;
      } else {
        debugPrint('Export failed: ${response.message}');
        return null;
      }
    } catch (e) {
      debugPrint('Error exporting analytics: $e');
      return null;
    }
  }

  /// Refresh all loaded data
  Future<void> refreshAll() async {
    final futures = <Future>[];
    
    // Refresh dashboard analytics
    futures.add(loadDashboardAnalytics(refresh: true));
    
    // Refresh property analytics
    final propertyIds = _propertyAnalytics.keys.toList();
    if (propertyIds.isNotEmpty) {
      futures.add(loadBulkPropertyAnalytics(propertyIds, refresh: true));
    }
    
    await Future.wait(futures);
  }

  /// Get analytics summary for dashboard cards
  Map<String, dynamic> get analyticsSummary {
    if (_dashboardAnalytics == null) {
      return {
        'totalProperties': 0,
        'totalViews': 0,
        'totalBookings': 0,
        'totalRevenue': 0.0,
        'averageRating': 0.0,
      };
    }

    return {
      'totalProperties': _dashboardAnalytics!.totalProperties,
      'totalViews': _dashboardAnalytics!.totalViews,
      'totalBookings': _dashboardAnalytics!.totalBookings,
      'totalRevenue': _dashboardAnalytics!.totalRevenue,
      'averageRating': _dashboardAnalytics!.averageRating,
    };
  }

  /// Check if analytics data is stale (older than 5 minutes)
  bool get isDataStale {
    // For now, always consider data potentially stale to encourage refreshing
    // In a real app, you might track last update timestamps
    return true;
  }

  @override
  void dispose() {
    super.dispose();
  }
}