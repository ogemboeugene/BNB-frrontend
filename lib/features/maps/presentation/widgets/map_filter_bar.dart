import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';

/// Filter bar widget for map search filters
class MapFilterBar extends StatefulWidget {
  final VoidCallback onClose;

  const MapFilterBar({
    super.key,
    required this.onClose,
  });

  @override
  State<MapFilterBar> createState() => _MapFilterBarState();
}

class _MapFilterBarState extends State<MapFilterBar> {
  final TextEditingController _radiusController = TextEditingController();
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();
  final TextEditingController _minGuestsController = TextEditingController();
  
  String? _selectedPropertyType;
  final List<String> _selectedAmenities = [];
  bool? _instantBooking;

  final List<String> _propertyTypes = [
    'Apartment',
    'House',
    'Condo',
    'Villa',
    'Studio',
    'Loft',
    'Townhouse',
  ];

  final List<String> _amenityOptions = [
    'WiFi',
    'Swimming Pool',
    'Gym',
    'Parking',
    'Air Conditioning',
    'Kitchen',
    'Washing Machine',
    'TV',
    'Pet Friendly',
    'Balcony',
    'Garden',
    'BBQ Grill',
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentFilters();
  }

  void _loadCurrentFilters() {
    final mapProvider = context.read<MapProvider>();
    
    _radiusController.text = mapProvider.searchRadius.toString();
    _minPriceController.text = mapProvider.minPrice?.toString() ?? '';
    _maxPriceController.text = mapProvider.maxPrice?.toString() ?? '';
    _minGuestsController.text = mapProvider.minGuests?.toString() ?? '';
    _selectedPropertyType = mapProvider.propertyType;
    _selectedAmenities.clear();
    _selectedAmenities.addAll(mapProvider.selectedAmenities);
    _instantBooking = mapProvider.instantBooking;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  'Map Filters',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: widget.onClose,
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          
          // Content
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search radius
                _buildSectionTitle('Search Radius'),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _radiusController,
                        label: 'Radius (km)',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text('${_radiusController.text} km'),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Price range
                _buildSectionTitle('Price Range'),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _minPriceController,
                        label: 'Min Price',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.attach_money,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomTextField(
                        controller: _maxPriceController,
                        label: 'Max Price',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.attach_money,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Guests and property type
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _minGuestsController,
                        label: 'Min Guests',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.people,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedPropertyType,
                        decoration: const InputDecoration(
                          labelText: 'Property Type',
                          border: OutlineInputBorder(),
                        ),
                        items: _propertyTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedPropertyType = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Amenities
                _buildSectionTitle('Amenities'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _amenityOptions.map((amenity) {
                    final isSelected = _selectedAmenities.contains(amenity);
                    return FilterChip(
                      label: Text(amenity),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedAmenities.add(amenity);
                          } else {
                            _selectedAmenities.remove(amenity);
                          }
                        });
                      },
                      selectedColor: AppColors.primary.withValues(alpha:0.2),
                      checkmarkColor: AppColors.primary,
                    );
                  }).toList(),
                ),
                
                const SizedBox(height: 24),
                
                // Instant booking
                CheckboxListTile(
                  title: const Text('Instant Book Only'),
                  subtitle: const Text('Properties that can be booked instantly'),
                  value: _instantBooking ?? false,
                  onChanged: (value) {
                    setState(() {
                      _instantBooking = value;
                    });
                  },
                  activeColor: AppColors.primary,
                ),
                
                const SizedBox(height: 24),
                
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Clear Filters',
                        onPressed: _clearFilters,
                        style: CustomButtonStyle.outline,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomButton(
                        text: 'Apply Filters',
                        onPressed: _applyFilters,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _radiusController.text = '10.0';
      _minPriceController.clear();
      _maxPriceController.clear();
      _minGuestsController.clear();
      _selectedPropertyType = null;
      _selectedAmenities.clear();
      _instantBooking = null;
    });
    
    context.read<MapProvider>().clearSearchFilters();
    context.read<MapProvider>().searchNearbyBnbs(refresh: true);
    widget.onClose();
  }

  void _applyFilters() {
    final mapProvider = context.read<MapProvider>();
    
    mapProvider.setSearchFilters(
      radius: double.tryParse(_radiusController.text),
      minPrice: double.tryParse(_minPriceController.text),
      maxPrice: double.tryParse(_maxPriceController.text),
      minGuests: int.tryParse(_minGuestsController.text),
      propertyType: _selectedPropertyType,
      amenities: _selectedAmenities,
      instantBooking: _instantBooking,
    );
    
    mapProvider.searchNearbyBnbs(refresh: true);
    widget.onClose();
  }

  @override
  void dispose() {
    _radiusController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _minGuestsController.dispose();
    super.dispose();
  }
}