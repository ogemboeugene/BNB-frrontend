import 'package:flutter/material.dart';

class SelectedDatesActions extends StatelessWidget {
  final List<DateTime> selectedDates;
  final VoidCallback? onSetAvailable;
  final VoidCallback? onSetUnavailable;
  final VoidCallback? onClearSelection;

  const SelectedDatesActions({
    super.key,
    required this.selectedDates,
    this.onSetAvailable,
    this.onSetUnavailable,
    this.onClearSelection,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedDates.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${selectedDates.length} date${selectedDates.length == 1 ? '' : 's'} selected',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onSetAvailable,
                  icon: const Icon(Icons.check_circle, size: 18),
                  label: const Text('Set Available'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onSetUnavailable,
                  icon: const Icon(Icons.cancel, size: 18),
                  label: const Text('Set Unavailable'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onClearSelection,
                icon: const Icon(Icons.clear),
                tooltip: 'Clear selection',
              ),
            ],
          ),
        ],
      ),
    );
  }
}