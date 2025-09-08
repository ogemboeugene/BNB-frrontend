import 'package:flutter/material.dart';
import '../../data/models/search.dart';

class AdvancedFiltersDialog extends StatefulWidget {
  final SearchCriteria currentCriteria;
  final List<AmenityType> availableAmenities;
  final Function(SearchCriteria) onFiltersChanged;

  const AdvancedFiltersDialog({
    super.key,
    required this.currentCriteria,
    required this.availableAmenities,
    required this.onFiltersChanged,
  });

  @override
  State<AdvancedFiltersDialog> createState() => _AdvancedFiltersDialogState();
}

class _AdvancedFiltersDialogState extends State<AdvancedFiltersDialog>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late SearchCriteria _criteria;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _criteria = widget.currentCriteria;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                const Text(
                  'Advanced Filters',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Tab Bar
            TabBar(
              controller: _tabController,
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor: Theme.of(context).textTheme.bodyMedium?.color,
              indicatorColor: Theme.of(context).colorScheme.primary,
              isScrollable: true,
              tabs: const [
                Tab(text: 'Property'),
                Tab(text: 'Amenities'),
                Tab(text: 'Host'),
                Tab(text: 'Booking'),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildPropertyTab(),
                  _buildAmenitiesTab(),
                  _buildHostTab(),
                  _buildBookingTab(),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Actions
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _criteria = const SearchCriteria();
                    });
                  },
                  child: const Text('Clear All'),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    widget.onFiltersChanged(_criteria);
                    Navigator.pop(context);
                  },
                  child: const Text('Apply Filters'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bedrooms
          _buildSectionTitle('Bedrooms'),
          _buildNumberSelector(
            value: _criteria.bedrooms,
            onChanged: (value) {
              setState(() {
                _criteria = _criteria.copyWith(bedrooms: value);
              });
            },
          ),
          
          const SizedBox(height: 24),
          
          // Bathrooms
          _buildSectionTitle('Bathrooms'),
          _buildNumberSelector(
            value: _criteria.bathrooms,
            onChanged: (value) {
              setState(() {
                _criteria = _criteria.copyWith(bathrooms: value);
              });
            },
          ),
          
          const SizedBox(height: 24),
          
          // Location Preferences
          _buildSectionTitle('Location Features'),
          _buildCheckboxTile(
            'Ocean View',
            _criteria.amenities?.contains('ocean_view') == true,
            (value) {
              final amenities = List<String>.from(_criteria.amenities ?? []);
              if (value == true) {
                amenities.add('ocean_view');
              } else {
                amenities.remove('ocean_view');
              }
              setState(() {
                _criteria = _criteria.copyWith(amenities: amenities);
              });
            },
          ),
          
          _buildCheckboxTile(
            'Mountain View',
            _criteria.amenities?.contains('mountain_view') == true,
            (value) {
              final amenities = List<String>.from(_criteria.amenities ?? []);
              if (value == true) {
                amenities.add('mountain_view');
              } else {
                amenities.remove('mountain_view');
              }
              setState(() {
                _criteria = _criteria.copyWith(amenities: amenities);
              });
            },
          ),
          
          _buildCheckboxTile(
            'City View',
            _criteria.amenities?.contains('city_view') == true,
            (value) {
              final amenities = List<String>.from(_criteria.amenities ?? []);
              if (value == true) {
                amenities.add('city_view');
              } else {
                amenities.remove('city_view');
              }
              setState(() {
                _criteria = _criteria.copyWith(amenities: amenities);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAmenitiesTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Essential Amenities'),
          _buildCheckboxTile(
            'WiFi',
            _criteria.wifiAvailable == true,
            (value) {
              setState(() {
                _criteria = _criteria.copyWith(wifiAvailable: value);
              });
            },
          ),
          
          _buildCheckboxTile(
            'Parking',
            _criteria.parkingAvailable == true,
            (value) {
              setState(() {
                _criteria = _criteria.copyWith(parkingAvailable: value);
              });
            },
          ),
          
          _buildCheckboxTile(
            'Kitchen',
            _criteria.amenities?.contains('kitchen') == true,
            (value) {
              final amenities = List<String>.from(_criteria.amenities ?? []);
              if (value == true) {
                amenities.add('kitchen');
              } else {
                amenities.remove('kitchen');
              }
              setState(() {
                _criteria = _criteria.copyWith(amenities: amenities);
              });
            },
          ),
          
          const SizedBox(height: 16),
          _buildSectionTitle('Comfort Amenities'),
          ...widget.availableAmenities.map((amenity) {
            return _buildCheckboxTile(
              amenity.displayName,
              _criteria.amenities?.contains(amenity.value) == true,
              (value) {
                final amenities = List<String>.from(_criteria.amenities ?? []);
                if (value == true) {
                  amenities.add(amenity.value);
                } else {
                  amenities.remove(amenity.value);
                }
                setState(() {
                  _criteria = _criteria.copyWith(amenities: amenities);
                });
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildHostTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Host Preferences'),
          _buildCheckboxTile(
            'Superhost',
            _criteria.superHost == true,
            (value) {
              setState(() {
                _criteria = _criteria.copyWith(superHost: value);
              });
            },
          ),
          
          const SizedBox(height: 24),
          
          _buildSectionTitle('Guest Preferences'),
          _buildCheckboxTile(
            'Pet Friendly',
            _criteria.petFriendly == true,
            (value) {
              setState(() {
                _criteria = _criteria.copyWith(petFriendly: value);
              });
            },
          ),
          
          _buildCheckboxTile(
            'Family Friendly',
            _criteria.familyFriendly == true,
            (value) {
              setState(() {
                _criteria = _criteria.copyWith(familyFriendly: value);
              });
            },
          ),
          
          _buildCheckboxTile(
            'Business Travel Ready',
            _criteria.businessTravelReady == true,
            (value) {
              setState(() {
                _criteria = _criteria.copyWith(businessTravelReady: value);
              });
            },
          ),
          
          _buildCheckboxTile(
            'Accessibility Features',
            _criteria.accessibilityFeatures == true,
            (value) {
              setState(() {
                _criteria = _criteria.copyWith(accessibilityFeatures: value);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBookingTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Booking Options'),
          _buildCheckboxTile(
            'Instant Book',
            _criteria.instantBook == true,
            (value) {
              setState(() {
                _criteria = _criteria.copyWith(instantBook: value);
              });
            },
          ),
          
          _buildCheckboxTile(
            'Free Cancellation',
            _criteria.freeCancellation == true,
            (value) {
              setState(() {
                _criteria = _criteria.copyWith(freeCancellation: value);
              });
            },
          ),
          
          const SizedBox(height: 24),
          
          _buildSectionTitle('Rating'),
          Slider(
            value: _criteria.ratingMin ?? 0.0,
            max: 5.0,
            divisions: 10,
            label: 'Min Rating: ${(_criteria.ratingMin ?? 0.0).toStringAsFixed(1)}',
            onChanged: (value) {
              setState(() {
                _criteria = _criteria.copyWith(ratingMin: value);
              });
            },
          ),
          
          const SizedBox(height: 16),
          
          _buildSectionTitle('Minimum Reviews'),
          _buildNumberSelector(
            value: _criteria.reviewCountMin,
            onChanged: (value) {
              setState(() {
                _criteria = _criteria.copyWith(reviewCountMin: value);
              });
            },
            maxValue: 100,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildCheckboxTile(
    String title,
    bool value,
    Function(bool?) onChanged,
  ) {
    return CheckboxListTile(
      title: Text(title),
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildNumberSelector({
    int? value,
    required Function(int?) onChanged,
    int maxValue = 10,
  }) {
    return Row(
      children: [
        ...List.generate(maxValue + 1, (index) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(index == 0 ? 'Any' : '$index'),
              selected: value == (index == 0 ? null : index),
              onSelected: (selected) {
                if (selected) {
                  onChanged(index == 0 ? null : index);
                }
              },
            ),
          );
        }),
      ],
    );
  }
}