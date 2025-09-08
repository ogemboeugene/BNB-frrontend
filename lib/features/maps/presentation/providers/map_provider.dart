import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../../bnb/data/models/bnb.dart';
import '../../data/models/map_models.dart';
import '../../data/services/map_service.dart';
import '../../../../core/utils/error_handler.dart';

/// Provider for managing map state and data
class MapProvider with ChangeNotifier {
  final MapService _mapService = MapService.instance;

  // State properties
  bool _isLoading = false;
  String _error = '';
  List<Bnb> _nearbyBnbs = [];
  MapDataResponse? _mapData;
  MapPoint? _currentLocation;
  List<LocationSuggestion> _locationSuggestions = [];
  bool _hasLocationPermission = false;
  bool _isLocationServiceEnabled = false;

  // Map view state
  LatLng _mapCenter = const LatLng(40.7128, -74.0060); // Default to NYC
  double _mapZoom = 10.0;
  MapBounds? _mapBounds;
  
  // Filters
  NearbySearchParams? _currentSearchParams;
  double _searchRadius = 10.0;
  double? _minPrice;
  double? _maxPrice;
  int? _minGuests;
  String? _propertyType;
  List<String> _selectedAmenities = [];
  bool? _instantBooking;

  // Getters
  bool get isLoading => _isLoading;
  String get error => _error;
  List<Bnb> get nearbyBnbs => _nearbyBnbs;
  MapDataResponse? get mapData => _mapData;
  MapPoint? get currentLocation => _currentLocation;
  List<LocationSuggestion> get locationSuggestions => _locationSuggestions;
  bool get hasLocationPermission => _hasLocationPermission;
  bool get isLocationServiceEnabled => _isLocationServiceEnabled;
  
  LatLng get mapCenter => _mapCenter;
  double get mapZoom => _mapZoom;
  MapBounds? get mapBounds => _mapBounds;
  NearbySearchParams? get currentSearchParams => _currentSearchParams;
  double get searchRadius => _searchRadius;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  int? get minGuests => _minGuests;
  String? get propertyType => _propertyType;
  List<String> get selectedAmenities => _selectedAmenities;
  bool? get instantBooking => _instantBooking;

  // Computed getters
  bool get hasNearbyResults => _nearbyBnbs.isNotEmpty;
  bool get hasMapData => _mapData != null;
  bool get hasCurrentLocation => _currentLocation != null;
  int get totalNearbyResults => _nearbyBnbs.length;
  
  /// Initialize the map provider
  Future<void> initialize() async {
    await _checkLocationPermission();
    await _checkLocationService();
    
    if (_hasLocationPermission && _isLocationServiceEnabled) {
      await getCurrentLocation();
    }
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error state
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = '';
    notifyListeners();
  }

  /// Check location permission status
  Future<void> _checkLocationPermission() async {
    try {
      _hasLocationPermission = await _mapService.hasLocationPermission();
      notifyListeners();
    } catch (e) {
      _hasLocationPermission = false;
    }
  }

  /// Check if location services are enabled
  Future<void> _checkLocationService() async {
    try {
      _isLocationServiceEnabled = await _mapService.isLocationServiceEnabled();
      notifyListeners();
    } catch (e) {
      _isLocationServiceEnabled = false;
    }
  }

  /// Request location permission
  Future<bool> requestLocationPermission() async {
    try {
      final permission = await _mapService.requestLocationPermission();
      _hasLocationPermission = permission == LocationPermission.always || 
                              permission == LocationPermission.whileInUse;
      notifyListeners();
      return _hasLocationPermission;
    } catch (e) {
      _setError(ErrorHandler.getErrorMessage(e));
      return false;
    }
  }

  /// Get current device location
  Future<void> getCurrentLocation() async {
    _setLoading(true);
    clearError();

    try {
      final response = await _mapService.getCurrentLocation();
      
      if (response.success && response.data != null) {
        _currentLocation = response.data;
        _mapCenter = LatLng(response.data!.latitude, response.data!.longitude);
        notifyListeners();
        
        // Automatically search for nearby BNBs
        await searchNearbyBnbs();
      } else {
        _setError(response.message ?? 'Failed to get current location');
      }
    } catch (e) {
      _setError(ErrorHandler.getErrorMessage(e));
    } finally {
      _setLoading(false);
    }
  }

  /// Search for nearby BNBs
  Future<void> searchNearbyBnbs({
    MapPoint? location,
    double? radius,
    bool refresh = false,
  }) async {
    final searchLocation = location ?? _currentLocation;
    if (searchLocation == null) {
      _setError('Location is required for nearby search');
      return;
    }

    if (!refresh && _isLoading) return;

    _setLoading(true);
    clearError();

    try {
      final params = NearbySearchParams(
        latitude: searchLocation.latitude,
        longitude: searchLocation.longitude,
        radius: radius ?? _searchRadius,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        minGuests: _minGuests,
        propertyType: _propertyType,
        amenities: _selectedAmenities.isNotEmpty ? _selectedAmenities : null,
        instantBooking: _instantBooking,
      );

      _currentSearchParams = params;

      final response = await _mapService.getNearbyBnbs(params);
      
      if (response.success && response.data != null) {
        _nearbyBnbs = response.data!;
        notifyListeners();
      } else {
        _setError(response.message ?? 'Failed to search nearby BNBs');
      }
    } catch (e) {
      _setError(ErrorHandler.getErrorMessage(e));
    } finally {
      _setLoading(false);
    }
  }

  /// Load map data for clustering
  Future<void> loadMapData({
    MapBounds? bounds,
    int? zoom,
    bool refresh = false,
  }) async {
    if (!refresh && _isLoading) return;

    _setLoading(true);
    clearError();

    try {
      final response = await _mapService.getMapData(
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        minGuests: _minGuests,
        propertyType: _propertyType,
        amenities: _selectedAmenities.isNotEmpty ? _selectedAmenities : null,
        instantBooking: _instantBooking,
        bounds: bounds ?? _mapBounds,
        zoom: zoom ?? _mapZoom.round(),
      );
      
      if (response.success && response.data != null) {
        _mapData = response.data;
        notifyListeners();
      } else {
        _setError(response.message ?? 'Failed to load map data');
      }
    } catch (e) {
      _setError(ErrorHandler.getErrorMessage(e));
    } finally {
      _setLoading(false);
    }
  }

  /// Search for location suggestions
  Future<void> searchLocationSuggestions(String query) async {
    if (query.trim().isEmpty) {
      _locationSuggestions = [];
      notifyListeners();
      return;
    }

    try {
      final response = await _mapService.getLocationSuggestions(query);
      
      if (response.success && response.data != null) {
        _locationSuggestions = response.data!;
        notifyListeners();
      } else {
        _locationSuggestions = [];
        notifyListeners();
      }
    } catch (e) {
      _locationSuggestions = [];
      notifyListeners();
    }
  }

  /// Clear location suggestions
  void clearLocationSuggestions() {
    _locationSuggestions = [];
    notifyListeners();
  }

  /// Update map center and zoom
  void updateMapView(LatLng center, double zoom) {
    _mapCenter = center;
    _mapZoom = zoom;
    notifyListeners();
  }

  /// Update map bounds
  void updateMapBounds(MapBounds bounds) {
    _mapBounds = bounds;
    notifyListeners();
  }

  /// Set search filters
  void setSearchFilters({
    double? radius,
    double? minPrice,
    double? maxPrice,
    int? minGuests,
    String? propertyType,
    List<String>? amenities,
    bool? instantBooking,
  }) {
    _searchRadius = radius ?? _searchRadius;
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _minGuests = minGuests;
    _propertyType = propertyType;
    _selectedAmenities = amenities ?? _selectedAmenities;
    _instantBooking = instantBooking;
    notifyListeners();
  }

  /// Clear search filters
  void clearSearchFilters() {
    _searchRadius = 10.0;
    _minPrice = null;
    _maxPrice = null;
    _minGuests = null;
    _propertyType = null;
    _selectedAmenities = [];
    _instantBooking = null;
    notifyListeners();
  }

  /// Move map to specific location
  void moveToLocation(double latitude, double longitude, {double? zoom}) {
    _mapCenter = LatLng(latitude, longitude);
    if (zoom != null) {
      _mapZoom = zoom;
    }
    notifyListeners();
  }

  /// Move map to BNB location
  void moveToBnb(Bnb bnb) {
    moveToLocation(bnb.latitude, bnb.longitude, zoom: 15.0);
  }

  /// Calculate distance from current location to a point
  double? calculateDistanceFromCurrent(double latitude, double longitude) {
    if (_currentLocation == null) return null;
    
    return _mapService.calculateDistance(
      _currentLocation!.latitude,
      _currentLocation!.longitude,
      latitude,
      longitude,
    );
  }

  /// Open location settings
  Future<void> openLocationSettings() async {
    try {
      await _mapService.openLocationSettings();
    } catch (e) {
      _setError(ErrorHandler.getErrorMessage(e));
    }
  }

  /// Open app settings
  Future<void> openAppSettings() async {
    try {
      await _mapService.openAppSettings();
    } catch (e) {
      _setError(ErrorHandler.getErrorMessage(e));
    }
  }

  /// Refresh all data
  Future<void> refresh() async {
    await _checkLocationPermission();
    await _checkLocationService();
    
    if (_hasLocationPermission && _isLocationServiceEnabled) {
      if (_currentLocation != null) {
        await searchNearbyBnbs(refresh: true);
      }
      await loadMapData(refresh: true);
    }
  }

  /// Dispose resources
  @override
  void dispose() {
    // Clean up any resources if needed
    super.dispose();
  }
}