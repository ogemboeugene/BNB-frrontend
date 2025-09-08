import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/simple_bnb_provider.dart';

/// Dialog for filtering BNB search results
class BnbFilterDialog extends StatefulWidget {
  const BnbFilterDialog({super.key});

  @override
  State<BnbFilterDialog> createState() => _BnbFilterDialogState();
}

class _BnbFilterDialogState extends State<BnbFilterDialog> {
  late bool? _availability;
  late String _location;
  late double _minPrice;
  late double _maxPrice;
  late String _sortBy;
  late String _sortDirection;

  final TextEditingController _locationController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    final provider = context.read<SimpleBnbProvider>();
    
    _availability = provider.availabilityFilter;
    _location = provider.locationFilter ?? '';
    _minPrice = provider.minPriceFilter ?? 0;
    _maxPrice = provider.maxPriceFilter ?? 1000;
    _sortBy = provider.sortBy;
    _sortDirection = provider.sortDirection;
    
    _locationController.text = _location;
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.filter_list,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Filter Properties',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Availability filter
                    _buildSectionTitle('Availability'),
                    _buildAvailabilityFilter(),

                    const SizedBox(height: 24),

                    // Location filter
                    _buildSectionTitle('Location'),
                    _buildLocationFilter(),

                    const SizedBox(height: 24),

                    // Price range filter
                    _buildSectionTitle('Price Range'),
                    _buildPriceRangeFilter(),

                    const SizedBox(height: 24),

                    // Sorting options
                    _buildSectionTitle('Sort By'),
                    _buildSortingOptions(),
                  ],
                ),
              ),
            ),

            // Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppColors.lightGrey.withValues(alpha: 0.3),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _onClearFilters,
                      child: const Text('Clear All'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _onApplyFilters,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Apply Filters'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.dark,
      ),
    );
  }

  Widget _buildAvailabilityFilter() {
    return Column(
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Radio<bool?>(
                    value: null,
                    groupValue: _availability,
                    onChanged: (value) {
                      setState(() {
                        _availability = value;
                      });
                    },
                  ),
                  const Text('All'),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Radio<bool?>(
                    value: true,
                    groupValue: _availability,
                    onChanged: (value) {
                      setState(() {
                        _availability = value;
                      });
                    },
                  ),
                  const Text('Available'),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Radio<bool?>(
                    value: false,
                    groupValue: _availability,
                    onChanged: (value) {
                      setState(() {
                        _availability = value;
                      });
                    },
                  ),
                  const Text('Unavailable'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationFilter() {
    return Column(
      children: [
        const SizedBox(height: 8),
        TextField(
          controller: _locationController,
          decoration: const InputDecoration(
            hintText: 'Enter location (e.g., Kilimani, Westlands)',
            prefixIcon: Icon(Icons.location_on_outlined),
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            setState(() {
              _location = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildPriceRangeFilter() {
    return Column(
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              '\$${_minPrice.round()}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            Text(
              '\$${_maxPrice.round()}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        RangeSlider(
          values: RangeValues(_minPrice, _maxPrice),
          min: 0,
          max: 2000,
          divisions: 40,
          labels: RangeLabels(
            '\$${_minPrice.round()}',
            '\$${_maxPrice.round()}',
          ),
          onChanged: (values) {
            setState(() {
              _minPrice = values.start;
              _maxPrice = values.end;
            });
          },
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'Min Price',
                  prefixText: '\$',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final price = double.tryParse(value);
                  if (price != null && price >= 0 && price <= _maxPrice) {
                    setState(() {
                      _minPrice = price;
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'Max Price',
                  prefixText: '\$',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final price = double.tryParse(value);
                  if (price != null && price >= _minPrice && price <= 2000) {
                    setState(() {
                      _maxPrice = price;
                    });
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSortingOptions() {
    final sortOptions = [
      {'value': 'created_at', 'label': 'Date Listed'},
      {'value': 'name', 'label': 'Name'},
      {'value': 'price_per_night', 'label': 'Price'},
      {'value': 'location', 'label': 'Location'},
    ];

    return Column(
      children: [
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _sortBy,
          decoration: const InputDecoration(
            labelText: 'Sort by',
            border: OutlineInputBorder(),
          ),
          items: sortOptions.map((option) {
            return DropdownMenuItem<String>(
              value: option['value'],
              child: Text(option['label']!),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _sortBy = value;
              });
            }
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Radio<String>(
                    value: 'asc',
                    groupValue: _sortDirection,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _sortDirection = value;
                        });
                      }
                    },
                  ),
                  const Text('Ascending'),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Radio<String>(
                    value: 'desc',
                    groupValue: _sortDirection,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _sortDirection = value;
                        });
                      }
                    },
                  ),
                  const Text('Descending'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _onClearFilters() {
    setState(() {
      _availability = null;
      _location = '';
      _minPrice = 0;
      _maxPrice = 1000;
      _sortBy = 'created_at';
      _sortDirection = 'desc';
      _locationController.clear();
    });
  }

  void _onApplyFilters() {
    final provider = context.read<SimpleBnbProvider>();
    
    // Apply filters
    provider.setFilters(
      availability: _availability,
      location: _location.isEmpty ? null : _location,
      minPrice: _minPrice == 0 ? null : _minPrice,
      maxPrice: _maxPrice == 1000 ? null : _maxPrice,
    );

    // Apply sorting
    provider.setSorting(
      sortBy: _sortBy,
      sortDirection: _sortDirection,
    );

    Navigator.pop(context);
  }
}