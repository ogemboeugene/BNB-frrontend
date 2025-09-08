import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../providers/map_provider.dart';
import '../widgets/map_bnb_marker.dart';
import '../widgets/map_filter_bar.dart';
import '../widgets/bnb_map_popup.dart';
import '../../../bnb/data/models/bnb.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../../../shared/widgets/error_screens.dart';
import '../../../../shared/widgets/gradient_app_bar.dart';

/// Map screen for visualizing BNBs with filtering
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  bool _showFilters = false;
  Bnb? _selectedBnb;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MapProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        title: 'Map View',
        actions: [],
      ),
      body: Consumer<MapProvider>(
        builder: (context, mapProvider, child) {
          if (mapProvider.isLoading && !mapProvider.hasNearbyResults) {
            return const Center(child: CircularProgressIndicator());
          }

          if (mapProvider.error.isNotEmpty && !mapProvider.hasNearbyResults) {
            return ErrorScreen(
              title: 'Map Error',
              message: mapProvider.error,
              onAction: () => mapProvider.refresh(),
            );
          }

          return LoadingOverlay(
            isLoading: mapProvider.isLoading,
            child: Stack(
              children: [
                // Map
                _buildMap(mapProvider),
                
                // Filter bar
                if (_showFilters)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: MapFilterBar(
                      onClose: () {
                        setState(() {
                          _showFilters = false;
                        });
                      },
                    ),
                  ),
                
                // Controls
                _buildMapControls(mapProvider),
                
                // BNB popup
                if (_selectedBnb != null)
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: BnbMapPopup(
                      bnb: _selectedBnb!,
                      onClose: () {
                        setState(() {
                          _selectedBnb = null;
                        });
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMap(MapProvider mapProvider) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: mapProvider.mapCenter,
        initialZoom: mapProvider.mapZoom,
        minZoom: 3.0,
        maxZoom: 18.0,
        onMapReady: () {
          mapProvider.loadMapData();
        },
        onPositionChanged: (position, hasGesture) {
          if (hasGesture) {
            mapProvider.updateMapView(position.center, position.zoom);
          }
        },
        onTap: (tapPosition, point) {
          setState(() {
            _selectedBnb = null;
          });
        },
      ),
      children: [
        // Base map tiles
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.willinghost.bnb_frontend',
          maxNativeZoom: 19,
        ),
        
        // BNB Markers
        if (mapProvider.hasNearbyResults)
          MarkerLayer(
            markers: _buildMarkers(mapProvider),
          ),
        
        // Current location marker
        if (mapProvider.hasCurrentLocation)
          MarkerLayer(
            markers: [
              Marker(
                width: 20,
                height: 20,
                point: LatLng(
                  mapProvider.currentLocation!.latitude,
                  mapProvider.currentLocation!.longitude,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha:0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  List<Marker> _buildMarkers(MapProvider mapProvider) {
    return mapProvider.nearbyBnbs.map((bnb) {
      return Marker(
        width: 40,
        height: 40,
        point: LatLng(bnb.latitude, bnb.longitude),
        child: MapBnbMarker(
          bnb: bnb,
          onTap: () {
            setState(() {
              _selectedBnb = bnb;
            });
          },
        ),
      );
    }).toList();
  }

  Widget _buildMapControls(MapProvider mapProvider) {
    return Positioned(
      top: 16,
      right: 16,
      child: Column(
        children: [
          // Filter toggle
          FloatingActionButton.small(
            heroTag: 'filter',
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
            backgroundColor: _showFilters ? AppColors.primary : Colors.white,
            child: Icon(
              Icons.tune,
              color: _showFilters ? Colors.white : AppColors.primary,
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Current location
          FloatingActionButton.small(
            heroTag: 'location',
            onPressed: mapProvider.hasLocationPermission
                ? () async {
                    await mapProvider.getCurrentLocation();
                    if (mapProvider.hasCurrentLocation) {
                      _mapController.move(
                        LatLng(
                          mapProvider.currentLocation!.latitude,
                          mapProvider.currentLocation!.longitude,
                        ),
                        15.0,
                      );
                    }
                  }
                : () async {
                    final granted = await mapProvider.requestLocationPermission();
                    if (granted) {
                      await mapProvider.getCurrentLocation();
                    }
                  },
            backgroundColor: Colors.white,
            child: Icon(
              mapProvider.hasLocationPermission 
                  ? Icons.my_location 
                  : Icons.location_disabled,
              color: AppColors.primary,
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Refresh
          FloatingActionButton.small(
            heroTag: 'refresh',
            onPressed: () => mapProvider.refresh(),
            backgroundColor: Colors.white,
            child: Icon(
              Icons.refresh,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}