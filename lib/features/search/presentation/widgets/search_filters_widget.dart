import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/search_provider.dart';
import '../../data/models/search.dart';
import 'advanced_filters_dialog.dart';

class SearchFiltersWidget extends StatelessWidget {
  final Function(SearchCriteria) onFiltersChanged;

  const SearchFiltersWidget({
    super.key,
    required this.onFiltersChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchProvider>(
      builder: (context, provider, child) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip(
                context,
                'Dates',
                provider.currentCriteria.checkIn != null ||
                    provider.currentCriteria.checkOut != null,
                Icons.calendar_today,
                () => _showDatePicker(context, provider),
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                context,
                'Guests',
                provider.currentCriteria.guests != null,
                Icons.person,
                () => _showGuestsPicker(context, provider),
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                context,
                'Price',
                provider.currentCriteria.minPrice != null ||
                    provider.currentCriteria.maxPrice != null,
                Icons.attach_money,
                () => _showPricePicker(context, provider),
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                context,
                'Type',
                provider.currentCriteria.propertyTypes?.isNotEmpty == true,
                Icons.home,
                () => _showPropertyTypesPicker(context, provider),
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                context,
                'More',
                _hasAdvancedFilters(provider.currentCriteria),
                Icons.tune,
                () => _showAdvancedFilters(context, provider),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    bool isActive,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? Theme.of(context).primaryColor
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? Theme.of(context).primaryColor
                : Theme.of(context).dividerColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive
                  ? Colors.white
                  : Theme.of(context).textTheme.bodyMedium?.color,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive
                    ? Colors.white
                    : Theme.of(context).textTheme.bodyMedium?.color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _hasAdvancedFilters(SearchCriteria criteria) {
    return criteria.amenities?.isNotEmpty == true ||
           criteria.superHost == true ||
           criteria.instantBook == true ||
           criteria.freeCancellation == true ||
           criteria.bedrooms != null ||
           criteria.bathrooms != null;
  }

  void _showDatePicker(BuildContext context, SearchProvider provider) {
    showDialog(
      context: context,
      builder: (context) => _DatePickerDialog(
        checkIn: provider.currentCriteria.checkIn,
        checkOut: provider.currentCriteria.checkOut,
        onDatesSelected: (checkIn, checkOut) {
          final newCriteria = provider.currentCriteria.copyWith(
            checkIn: checkIn,
            checkOut: checkOut,
          );
          onFiltersChanged(newCriteria);
        },
      ),
    );
  }

  void _showGuestsPicker(BuildContext context, SearchProvider provider) {
    showDialog(
      context: context,
      builder: (context) => _GuestsPickerDialog(
        guests: provider.currentCriteria.guests ?? 1,
        onGuestsSelected: (guests) {
          final newCriteria = provider.currentCriteria.copyWith(
            guests: guests,
          );
          onFiltersChanged(newCriteria);
        },
      ),
    );
  }

  void _showPricePicker(BuildContext context, SearchProvider provider) {
    showDialog(
      context: context,
      builder: (context) => _PricePickerDialog(
        minPrice: provider.currentCriteria.minPrice,
        maxPrice: provider.currentCriteria.maxPrice,
        onPriceSelected: (minPrice, maxPrice) {
          final newCriteria = provider.currentCriteria.copyWith(
            minPrice: minPrice,
            maxPrice: maxPrice,
          );
          onFiltersChanged(newCriteria);
        },
      ),
    );
  }

  void _showPropertyTypesPicker(BuildContext context, SearchProvider provider) {
    showDialog(
      context: context,
      builder: (context) => _PropertyTypesPickerDialog(
        selectedTypes: provider.currentCriteria.propertyTypes ?? [],
        availableTypes: provider.availablePropertyTypes,
        onTypesSelected: (types) {
          final newCriteria = provider.currentCriteria.copyWith(
            propertyTypes: types,
          );
          onFiltersChanged(newCriteria);
        },
      ),
    );
  }

  void _showAdvancedFilters(BuildContext context, SearchProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AdvancedFiltersDialog(
        currentCriteria: provider.currentCriteria,
        availableAmenities: provider.availableAmenities,
        onFiltersChanged: onFiltersChanged,
      ),
    );
  }
}

class _DatePickerDialog extends StatefulWidget {
  final String? checkIn;
  final String? checkOut;
  final Function(String?, String?) onDatesSelected;

  const _DatePickerDialog({
    required this.checkIn,
    required this.checkOut,
    required this.onDatesSelected,
  });

  @override
  State<_DatePickerDialog> createState() => _DatePickerDialogState();
}

class _DatePickerDialogState extends State<_DatePickerDialog> {
  DateTime? _checkInDate;
  DateTime? _checkOutDate;

  @override
  void initState() {
    super.initState();
    if (widget.checkIn != null) {
      _checkInDate = DateTime.tryParse(widget.checkIn!);
    }
    if (widget.checkOut != null) {
      _checkOutDate = DateTime.tryParse(widget.checkOut!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Dates'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Check-in'),
            subtitle: Text(_checkInDate?.toString().split(' ')[0] ?? 'Select date'),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _checkInDate ?? DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (date != null) {
                setState(() {
                  _checkInDate = date;
                });
              }
            },
          ),
          ListTile(
            title: const Text('Check-out'),
            subtitle: Text(_checkOutDate?.toString().split(' ')[0] ?? 'Select date'),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _checkOutDate ?? 
                    (_checkInDate?.add(const Duration(days: 1)) ?? DateTime.now().add(const Duration(days: 1))),
                firstDate: _checkInDate?.add(const Duration(days: 1)) ?? DateTime.now().add(const Duration(days: 1)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (date != null) {
                setState(() {
                  _checkOutDate = date;
                });
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onDatesSelected(null, null);
            Navigator.pop(context);
          },
          child: const Text('Clear'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onDatesSelected(
              _checkInDate?.toIso8601String().split('T')[0],
              _checkOutDate?.toIso8601String().split('T')[0],
            );
            Navigator.pop(context);
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

class _GuestsPickerDialog extends StatefulWidget {
  final int guests;
  final Function(int) onGuestsSelected;

  const _GuestsPickerDialog({
    required this.guests,
    required this.onGuestsSelected,
  });

  @override
  State<_GuestsPickerDialog> createState() => _GuestsPickerDialogState();
}

class _GuestsPickerDialogState extends State<_GuestsPickerDialog> {
  late int _guests;

  @override
  void initState() {
    super.initState();
    _guests = widget.guests;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Number of Guests'),
      content: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: _guests > 1 ? () => setState(() => _guests--) : null,
            icon: const Icon(Icons.remove),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).dividerColor),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$_guests',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            onPressed: _guests < 20 ? () => setState(() => _guests++) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onGuestsSelected(_guests);
            Navigator.pop(context);
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

class _PricePickerDialog extends StatefulWidget {
  final double? minPrice;
  final double? maxPrice;
  final Function(double?, double?) onPriceSelected;

  const _PricePickerDialog({
    required this.minPrice,
    required this.maxPrice,
    required this.onPriceSelected,
  });

  @override
  State<_PricePickerDialog> createState() => _PricePickerDialogState();
}

class _PricePickerDialogState extends State<_PricePickerDialog> {
  final _minController = TextEditingController();
  final _maxController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.minPrice != null) {
      _minController.text = widget.minPrice!.toInt().toString();
    }
    if (widget.maxPrice != null) {
      _maxController.text = widget.maxPrice!.toInt().toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Price Range'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _minController,
            decoration: const InputDecoration(
              labelText: 'Minimum Price',
              prefixText: '\$ ',
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _maxController,
            decoration: const InputDecoration(
              labelText: 'Maximum Price',
              prefixText: '\$ ',
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onPriceSelected(null, null);
            Navigator.pop(context);
          },
          child: const Text('Clear'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final minPrice = double.tryParse(_minController.text);
            final maxPrice = double.tryParse(_maxController.text);
            widget.onPriceSelected(minPrice, maxPrice);
            Navigator.pop(context);
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

class _PropertyTypesPickerDialog extends StatefulWidget {
  final List<String> selectedTypes;
  final List<PropertyType> availableTypes;
  final Function(List<String>) onTypesSelected;

  const _PropertyTypesPickerDialog({
    required this.selectedTypes,
    required this.availableTypes,
    required this.onTypesSelected,
  });

  @override
  State<_PropertyTypesPickerDialog> createState() => _PropertyTypesPickerDialogState();
}

class _PropertyTypesPickerDialogState extends State<_PropertyTypesPickerDialog> {
  late List<String> _selectedTypes;

  @override
  void initState() {
    super.initState();
    _selectedTypes = List.from(widget.selectedTypes);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Property Types'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: widget.availableTypes.map((type) {
            final isSelected = _selectedTypes.contains(type.value);
            return CheckboxListTile(
              title: Text(type.displayName),
              value: isSelected,
              onChanged: (selected) {
                setState(() {
                  if (selected == true) {
                    _selectedTypes.add(type.value);
                  } else {
                    _selectedTypes.remove(type.value);
                  }
                });
              },
            );
          }).toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onTypesSelected([]);
            Navigator.pop(context);
          },
          child: const Text('Clear'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onTypesSelected(_selectedTypes);
            Navigator.pop(context);
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}