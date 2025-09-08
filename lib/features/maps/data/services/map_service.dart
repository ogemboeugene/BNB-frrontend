import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/utils/http_service.dart';
import '../../../../core/utils/api_response.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../bnb/data/models/bnb.dart';
import '../models/map_models.dart';

/// Service for handling map-related API calls and location services
class MapService {
  static MapService? _instance;
  static MapService get instance => _instance ??= MapService._internal();

  final HttpService _httpService = HttpService.instance;

  MapService._internal();

  /// Get current user location
  Future<ApiResponse<MapPoint>> getCurrentLocation() async {
    try {
      final permission = await Permission.location.request();
      if (permission != PermissionStatus.granted) {
        throw const ApiException(message: 'Location permission denied');
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final mapPoint = MapPoint(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      return ApiResponse.success(
        data: mapPoint,
        message: 'Location retrieved successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to get location: ${e.toString()}');
    }
  }

  /// Check if location permission is granted
  Future<bool> hasLocationPermission() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always || 
           permission == LocationPermission.whileInUse;
  }

  /// Request location permission
  Future<bool> requestLocationPermission() async {
    final permission = await Geolocator.requestPermission();
    return permission == LocationPermission.always || 
           permission == LocationPermission.whileInUse;
  }

  /// Get nearby BNBs with parameters
  Future<ApiResponse<List<Bnb>>> getNearbyBnbs(NearbySearchParams params) async {
    try {
      final queryParams = {
        'lat': params.latitude.toString(),
        'lng': params.longitude.toString(),
        'radius': params.radius.toString(),
      };

      if (params.minPrice != null) {
        queryParams['min_price'] = params.minPrice.toString();
      }
      if (params.maxPrice != null) {
        queryParams['max_price'] = params.maxPrice.toString();
      }
      if (params.minGuests != null) {
        queryParams['min_guests'] = params.minGuests.toString();
      }
      if (params.propertyType != null) {
        queryParams['property_type'] = params.propertyType!;
      }
      if (params.amenities != null && params.amenities!.isNotEmpty) {
        queryParams['amenities'] = params.amenities!.join(',');
      }
      if (params.instantBooking != null) {
        queryParams['instant_booking'] = params.instantBooking.toString();
      }

      final response = await _httpService.get(
        '/api/maps/nearby-bnbs',
        queryParameters: queryParams,
      );

      final bnbs = (response['data'] as List)
          .map((json) => Bnb.fromJson(json))
          .toList();

      return ApiResponse.success(
        data: bnbs,
        message: 'Nearby BNBs retrieved successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to get nearby BNBs: ${e.toString()}');
    }
  }

  /// Get map data for clustering
  Future<ApiResponse<MapDataResponse>> getMapData({
    double? minPrice,
    double? maxPrice,
    int? minGuests,
    String? propertyType,
    List<String>? amenities,
    bool? instantBooking,
    MapBounds? bounds,
    int? zoom,
  }) async {
    try {
      final queryParams = <String, String>{};

      if (minPrice != null) {
        queryParams['min_price'] = minPrice.toString();
      }
      if (maxPrice != null) {
        queryParams['max_price'] = maxPrice.toString();
      }
      if (minGuests != null) {
        queryParams['min_guests'] = minGuests.toString();
      }
      if (propertyType != null) {
        queryParams['property_type'] = propertyType;
      }
      if (amenities != null && amenities.isNotEmpty) {
        queryParams['amenities'] = amenities.join(',');
      }
      if (instantBooking != null) {
        queryParams['instant_booking'] = instantBooking.toString();
      }
      if (bounds != null) {
        queryParams['north'] = bounds.northLat.toString();
        queryParams['south'] = bounds.southLat.toString();
        queryParams['east'] = bounds.eastLng.toString();
        queryParams['west'] = bounds.westLng.toString();
      }
      if (zoom != null) {
        queryParams['zoom'] = zoom.toString();
      }

      final response = await _httpService.get(
        '/maps/map-data',
        queryParameters: queryParams,
      );

      final mapData = MapDataResponse.fromJson(response['data']);
      return ApiResponse.success(
        data: mapData,
        message: 'Map data retrieved successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to get map data: ${e.toString()}');
    }
  }

  /// Get location suggestions for autocomplete
  Future<ApiResponse<List<LocationSuggestion>>> getLocationSuggestions(String query) async {
    try {
      final queryParams = {
        'query': query,
      };

      final response = await _httpService.get(
        '/api/maps/location-suggestions',
        queryParameters: queryParams,
      );

      final suggestions = (response['data'] as List)
          .map((json) => LocationSuggestion.fromJson(json))
          .toList();

      return ApiResponse.success(
        data: suggestions,
        message: 'Location suggestions retrieved successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to get location suggestions: ${e.toString()}');
    }
  }

  /// Calculate distance between two points in kilometers
  double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    ) / 1000; // Convert meters to kilometers
  }

  /// Open device location settings
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  /// Open app settings
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  /// Search for places using Google Places API
  Future<ApiResponse<List<PlaceSearchResult>>> searchPlaces({
    required String query,
    Position? location,
    int radius = 5000,
  }) async {
    try {
      final queryParams = {
        'query': query,
        'radius': radius.toString(),
      };

      if (location != null) {
        queryParams['lat'] = location.latitude.toString();
        queryParams['lng'] = location.longitude.toString();
      }

      final response = await _httpService.get(
        '/api/maps/search-places',
        queryParameters: queryParams,
      );

      final places = (response['data'] as List)
          .map((json) => PlaceSearchResult.fromJson(json))
          .toList();

      return ApiResponse.success(
        data: places,
        message: 'Places retrieved successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to search places: ${e.toString()}');
    }
  }

  /// Get nearby BNBs (legacy method for backwards compatibility)
  Future<ApiResponse<List<Bnb>>> getNearbyBnbsLegacy({
    required double latitude,
    required double longitude,
    double radius = 10.0,
    int? limit,
  }) async {
    final params = NearbySearchParams(
      latitude: latitude,
      longitude: longitude,
      radius: radius,
    );
    return getNearbyBnbs(params);
  }

  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Get location permission status
  Future<LocationPermission> getLocationPermission() async {
    return await Geolocator.checkPermission();
  }
}
