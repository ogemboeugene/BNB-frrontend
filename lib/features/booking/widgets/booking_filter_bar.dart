import 'package:flutter/material.dart';
import '../data/models/booking.dart';

/// Filter bar widget for booking filters
class BookingFilterBar extends StatelessWidget {
  final BookingFilter filter;
  final Function(BookingFilter) onFilterChanged;
  final VoidCallback onClearFilter;

  const BookingFilterBar({
    super.key,
    required this.filter,
    required this.onFilterChanged,
    required this.onClearFilter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (!filter.hasActiveFilters) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Active Filters',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextButton(
                onPressed: onClearFilter,
                child: const Text('Clear All'),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Wrap(
            spacing: 8.0,
            runSpacing: 4.0,
            children: _buildFilterChips(context),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFilterChips(BuildContext context) {
    final chips = <Widget>[];

    if (filter.status != null) {
      chips.add(
        _buildFilterChip(
          context,
          label: 'Status: ${filter.status!.displayName}',
          onRemove: () => onFilterChanged(filter.copyWith(status: null)),
        ),
      );
    }

    if (filter.paymentStatus != null) {
      chips.add(
        _buildFilterChip(
          context,
          label: 'Payment: ${filter.paymentStatus!.displayName}',
          onRemove: () => onFilterChanged(filter.copyWith(paymentStatus: null)),
        ),
      );
    }

    if (filter.startDate != null) {
      chips.add(
        _buildFilterChip(
          context,
          label: 'From: ${_formatDate(filter.startDate!)}',
          onRemove: () => onFilterChanged(filter.copyWith(startDate: null)),
        ),
      );
    }

    if (filter.endDate != null) {
      chips.add(
        _buildFilterChip(
          context,
          label: 'To: ${_formatDate(filter.endDate!)}',
          onRemove: () => onFilterChanged(filter.copyWith(endDate: null)),
        ),
      );
    }

    if (filter.bnbName != null && filter.bnbName!.isNotEmpty) {
      chips.add(
        _buildFilterChip(
          context,
          label: 'Property: ${filter.bnbName}',
          onRemove: () => onFilterChanged(filter.copyWith(bnbName: null)),
        ),
      );
    }

    if (filter.guestName != null && filter.guestName!.isNotEmpty) {
      chips.add(
        _buildFilterChip(
          context,
          label: 'Guest: ${filter.guestName}',
          onRemove: () => onFilterChanged(filter.copyWith(guestName: null)),
        ),
      );
    }

    return chips;
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required VoidCallback onRemove,
  }) {
    return Chip(
      label: Text(label),
      onDeleted: onRemove,
      deleteIcon: const Icon(Icons.close, size: 18.0),
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: Theme.of(context).colorScheme.onPrimaryContainer,
        fontSize: 12.0,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
           '${date.month.toString().padLeft(2, '0')}/'
           '${date.year}';
  }
}
