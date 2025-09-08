import 'package:flutter/material.dart';

/// Widget for displaying a calendar grid with selectable dates
class CalendarGrid extends StatelessWidget {
  final DateTime currentMonth;
  final List<DateTime> selectedDates;
  final Function(DateTime) onDateTap;
  final Function(DateTime)? onDateLongPress;

  const CalendarGrid({
    super.key,
    required this.currentMonth,
    required this.selectedDates,
    required this.onDateTap,
    this.onDateLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(currentMonth.year, currentMonth.month, 1);
    final lastDayOfMonth = DateTime(currentMonth.year, currentMonth.month + 1, 0);
    final firstWeekday = firstDayOfMonth.weekday;
    
    // Calculate days to show
    final startDate = firstDayOfMonth.subtract(Duration(days: firstWeekday - 1));
    final endDate = lastDayOfMonth.add(Duration(days: 7 - lastDayOfMonth.weekday));
    final totalDays = endDate.difference(startDate).inDays + 1;

    return Column(
      children: [
        // Weekday headers
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                .map((day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
        // Calendar grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1.0,
          ),
          itemCount: totalDays,
          itemBuilder: (context, index) {
            final date = startDate.add(Duration(days: index));
            final isCurrentMonth = date.month == currentMonth.month;
            final isSelected = selectedDates.any((selected) =>
                selected.year == date.year &&
                selected.month == date.month &&
                selected.day == date.day);
            final isToday = DateTime.now().year == date.year &&
                DateTime.now().month == date.month &&
                DateTime.now().day == date.day;

            return GestureDetector(
              onTap: () => onDateTap(date),
              onLongPress: onDateLongPress != null ? () => onDateLongPress!(date) : null,
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? Theme.of(context).primaryColor
                      : isToday 
                          ? Theme.of(context).primaryColor.withValues(alpha: 0.2)
                          : null,
                  borderRadius: BorderRadius.circular(8),
                  border: isToday && !isSelected
                      ? Border.all(color: Theme.of(context).primaryColor)
                      : null,
                ),
                child: Center(
                  child: Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected
                          ? Colors.white
                          : isCurrentMonth
                              ? Colors.black87
                              : Colors.grey[400],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}