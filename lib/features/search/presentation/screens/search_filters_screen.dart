import 'package:flutter/material.dart';
import '../../../bnb/data/models/bnb.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';

/// Advanced search and filtering screen for BNBs
class SearchFiltersScreen extends StatefulWidget {
  final BnbFilters? initialFilters;
  final Function(BnbFilters) onFiltersApplied;

  const SearchFiltersScreen({
    super.key,
    this.initialFilters,
    required this.onFiltersApplied,
  });

  @override
  State<SearchFiltersScreen> createState() => _SearchFiltersScreenState();
}

class _SearchFiltersScreenState extends State<SearchFiltersScreen> {
  late BnbFilters _filters;
  final _locationController = TextEditingController();
  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();

  // Amenity options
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
    'Wheelchair Accessible',
    'Breakfast Included',
    'Hot Tub',
    'Fireplace',
    'Balcony',
    'Garden',
  ];

  // Property type options
  final List<String> _propertyTypes = [
    'Apartment',
    'House',
    'Villa',
    'Condo',
    'Studio',
    'Loft',
    'Cabin',
    'Cottage',
    'Townhouse',
  ];

  @override
  void initState() {
    super.initState();
    _filters = widget.initialFilters?.copyWith() ?? BnbFilters();
    
    // Initialize text controllers
    _locationController.text = _filters.location ?? '';
    _minPriceController.text = _filters.minPrice?.toString() ?? '';
    _maxPriceController.text = _filters.maxPrice?.toString() ?? '';
  }

  @override
  void dispose() {
    _locationController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _filters = BnbFilters();
      _locationController.clear();
      _minPriceController.clear();
      _maxPriceController.clear();
    });
  }

  void _applyFilters() {
    // Update filters from text controllers
    _filters = _filters.copyWith(
      location: _locationController.text.isEmpty ? null : _locationController.text,
      minPrice: _minPriceController.text.isEmpty 
          ? null 
          : double.tryParse(_minPriceController.text),
      maxPrice: _maxPriceController.text.isEmpty 
          ? null 
          : double.tryParse(_maxPriceController.text),
    );

    widget.onFiltersApplied(_filters);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Filters'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _clearFilters,
            child: const Text(
              'Clear All',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Location Search
            _buildSectionTitle('Location'),
            CustomTextField(
              controller: _locationController,
              label: 'Enter city, address, or landmark',
              prefixIcon: Icons.location_on,
              onChanged: (value) {
                setState(() {
                  _filters = _filters.copyWith(location: value.isEmpty ? null : value);
                });
              },
            ),
            const SizedBox(height: 24),

            // Price Range
            _buildSectionTitle('Price Range (per night)'),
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

            // Property Type
            _buildSectionTitle('Property Type'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _propertyTypes.map((type) {
                final isSelected = _filters.propertyType == type;
                return FilterChip(
                  label: Text(type),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _filters = _filters.copyWith(
                        propertyType: selected ? type : null,
                      );
                    });
                  },
                  selectedColor: AppColors.primary.withValues(alpha:0.2),
                  checkmarkColor: AppColors.primary,
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Guests
            _buildSectionTitle('Number of Guests'),
            Row(
              children: [
                IconButton(
                  onPressed: _filters.guests > 1 ? () {
                    setState(() {
                      _filters = _filters.copyWith(guests: _filters.guests - 1);
                    });
                  } : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.textSecondary.withValues(alpha:0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_filters.guests} guest${_filters.guests != 1 ? 's' : ''}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _filters = _filters.copyWith(guests: _filters.guests + 1);
                    });
                  },
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Bedrooms
            _buildSectionTitle('Bedrooms'),
            Row(
              children: [
                IconButton(
                  onPressed: _filters.bedrooms > 0 ? () {
                    setState(() {
                      _filters = _filters.copyWith(bedrooms: _filters.bedrooms - 1);
                    });
                  } : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.textSecondary.withValues(alpha:0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_filters.bedrooms} bedroom${_filters.bedrooms != 1 ? 's' : ''}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _filters = _filters.copyWith(bedrooms: _filters.bedrooms + 1);
                    });
                  },
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Bathrooms
            _buildSectionTitle('Bathrooms'),
            Row(
              children: [
                IconButton(
                  onPressed: _filters.bathrooms > 0 ? () {
                    setState(() {
                      _filters = _filters.copyWith(bathrooms: _filters.bathrooms - 1);
                    });
                  } : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.textSecondary.withValues(alpha:0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_filters.bathrooms} bathroom${_filters.bathrooms != 1 ? 's' : ''}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _filters = _filters.copyWith(bathrooms: _filters.bathrooms + 1);
                    });
                  },
                  icon: const Icon(Icons.add_circle_outline),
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
                final isSelected = _filters.amenities?.contains(amenity) ?? false;
                return FilterChip(
                  label: Text(amenity),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _filters = _filters.copyWith(
                          amenities: [...(_filters.amenities ?? []), amenity],
                        );
                      } else {
                        _filters = _filters.copyWith(
                          amenities: (_filters.amenities ?? []).where((a) => a != amenity).toList(),
                        );
                      }
                    });
                  },
                  selectedColor: AppColors.primary.withValues(alpha:0.2),
                  checkmarkColor: AppColors.primary,
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Instant Book
            _buildSectionTitle('Booking Options'),
            CheckboxListTile(
              title: const Text('Instant Book'),
              subtitle: const Text('Book without waiting for host approval'),
              value: _filters.instantBook,
              onChanged: (value) {
                setState(() {
                  _filters = _filters.copyWith(instantBook: value ?? false);
                });
              },
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha:0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: CustomButton(
          text: 'Apply Filters',
          onPressed: _applyFilters,
          isFullWidth: true,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

/// Quick search suggestions widget
class SearchSuggestions extends StatelessWidget {
  final List<String> suggestions;
  final Function(String) onSuggestionTap;

  const SearchSuggestions({
    super.key,
    required this.suggestions,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: suggestions.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];
          return ListTile(
            leading: const Icon(Icons.location_on, color: AppColors.textSecondary),
            title: Text(suggestion),
            onTap: () => onSuggestionTap(suggestion),
          );
        },
      ),
    );
  }
}

/// Search history widget
class SearchHistory extends StatelessWidget {
  final List<String> history;
  final Function(String) onHistoryTap;
  final VoidCallback onClearHistory;

  const SearchHistory({
    super.key,
    required this.history,
    required this.onHistoryTap,
    required this.onClearHistory,
  });

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Searches',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: onClearHistory,
              child: const Text(
                'Clear',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: history.take(5).map((query) {
            return GestureDetector(
              onTap: () => onHistoryTap(query),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.textSecondary.withValues(alpha:0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.history,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      query,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
