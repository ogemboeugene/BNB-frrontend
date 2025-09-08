import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/gradient_app_bar.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/widgets/error_display.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../providers/calendar_provider.dart';
import '../widgets/calendar_view_header.dart';
import '../widgets/calendar_grid.dart';
import '../widgets/calendar_filters.dart';
import '../widgets/availability_summary_card.dart';
import '../widgets/selected_dates_actions.dart';

/// Calendar management screen for BNB availability and pricing
class CalendarScreen extends StatefulWidget {
  final int bnbId;
  final String? bnbName;

  const CalendarScreen({
    super.key,
    required this.bnbId,
    this.bnbName,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadInitialData();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController.forward();
    _slideController.forward();
  }

  Future<void> _loadInitialData() async {
    final provider = context.read<CalendarProvider>();
    await provider.loadCalendar(widget.bnbId);
  }

  Future<void> _onRefresh() async {
    final provider = context.read<CalendarProvider>();
    await provider.loadCalendar(widget.bnbId, refresh: true);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: widget.bnbName != null 
            ? '${widget.bnbName} Calendar'
            : 'Calendar Management',
        actions: [
          IconButton(
            onPressed: _onRefresh,
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh Calendar',
          ),
          IconButton(
            onPressed: _showCalendarOptions,
            icon: const Icon(Icons.more_vert, color: Colors.white),
            tooltip: 'Calendar Options',
          ),
        ],
      ),
      body: Consumer<CalendarProvider>(
        builder: (context, provider, child) {
          return LoadingOverlay(
            isLoading: provider.isCalendarLoading(widget.bnbId) && 
                      provider.getCalendarData(widget.bnbId) == null,
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              color: AppColors.primary,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: _buildContent(provider),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: Consumer<CalendarProvider>(
        builder: (context, provider, child) {
          if (provider.selectedDates.isNotEmpty) {
            return FloatingActionButton.extended(
              onPressed: () => _showBulkActions(provider),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.edit_calendar),
              label: Text('${provider.selectedDates.length} Selected'),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildContent(CalendarProvider provider) {
    final error = provider.getCalendarError(widget.bnbId);
    final calendarData = provider.getCalendarData(widget.bnbId);

    if (error != null && calendarData == null) {
      return ErrorDisplay(
        message: error,
        onRetry: _loadInitialData,
      );
    }

    if (calendarData == null && !provider.isCalendarLoading(widget.bnbId)) {
      return const EmptyState(
        message: 'No calendar data available. Calendar data will appear here once loaded.',
        icon: Icons.calendar_month_outlined,
      );
    }

    return Column(
      children: [
        // Availability Summary
        if (calendarData != null)
          Padding(
            padding: const EdgeInsets.all(20),
            child: AvailabilitySummaryCard(
              bnbId: widget.bnbId,
              summary: provider.getAvailabilitySummary(widget.bnbId),
            ),
          ),

        // Calendar View Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CalendarViewHeader(
            currentMonth: provider.selectedDate,
            onPreviousMonth: () => provider.setSelectedDate(
              DateTime(provider.selectedDate.year, provider.selectedDate.month - 1, 1),
            ),
            onNextMonth: () => provider.setSelectedDate(
              DateTime(provider.selectedDate.year, provider.selectedDate.month + 1, 1),
            ),
          ),
        ),

        // Calendar Filters
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: CalendarFilters(),
        ),

        // Calendar Grid
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: CalendarGrid(
              currentMonth: provider.selectedDate,
              selectedDates: provider.selectedDates.toList(),
              onDateTap: _handleDateTap,
              onDateLongPress: _handleDateLongPress,
            ),
          ),
        ),

        // Selected Dates Actions
        if (provider.selectedDates.isNotEmpty)
          SelectedDatesActions(
            selectedDates: provider.selectedDates.toList(),
            onClearSelection: provider.clearDateSelection,
          ),

        // Error Message for partial load failures
        if (error != null && calendarData != null)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.warning.withValues(alpha:0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.warning,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Some data may be incomplete: $error',
                      style: TextStyle(
                        color: AppColors.warning.withValues(alpha:0.8),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _handleDateTap(DateTime date) {
    final provider = context.read<CalendarProvider>();
    provider.toggleDateSelection(date);
  }

  void _handleDateLongPress(DateTime date) {
    final provider = context.read<CalendarProvider>();
    provider.setSelectedDate(date);
    _showDateOptions(date);
  }

  void _showDateOptions(DateTime date) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha:0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Options for ${_formatDate(date)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildOptionTile(
                    icon: Icons.edit,
                    title: 'Edit Availability',
                    subtitle: 'Change availability and pricing',
                    onTap: () {
                      Navigator.pop(context);
                      _editSingleDate(date);
                    },
                  ),
                  _buildOptionTile(
                    icon: Icons.block,
                    title: 'Block Date',
                    subtitle: 'Make this date unavailable',
                    onTap: () {
                      Navigator.pop(context);
                      _blockSingleDate(date);
                    },
                  ),
                  _buildOptionTile(
                    icon: Icons.check_circle,
                    title: 'Make Available',
                    subtitle: 'Set this date as available',
                    onTap: () {
                      Navigator.pop(context);
                      _makeAvailable(date);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha:0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }

  void _showBulkActions(CalendarProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SelectedDatesActions(
          selectedDates: provider.selectedDates.toList(),
          onClearSelection: provider.clearDateSelection,
        ),
      ),
    );
  }

  void _showCalendarOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha:0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Calendar Options',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildOptionTile(
                    icon: Icons.date_range,
                    title: 'Block Date Range',
                    subtitle: 'Block multiple dates at once',
                    onTap: () {
                      Navigator.pop(context);
                      _showBlockDateRange();
                    },
                  ),
                  _buildOptionTile(
                    icon: Icons.attach_money,
                    title: 'Bulk Price Update',
                    subtitle: 'Update prices for multiple dates',
                    onTap: () {
                      Navigator.pop(context);
                      _showBulkPriceUpdate();
                    },
                  ),
                  _buildOptionTile(
                    icon: Icons.clear_all,
                    title: 'Clear Selection',
                    subtitle: 'Clear all selected dates',
                    onTap: () {
                      Navigator.pop(context);
                      context.read<CalendarProvider>().clearDateSelection();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editSingleDate(DateTime date) {
    // TODO: Implement single date edit dialog
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Edit date ${_formatDate(date)} - Coming soon')),
    );
  }

  void _blockSingleDate(DateTime date) {
    // TODO: Implement single date block functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Block date ${_formatDate(date)} - Coming soon')),
    );
  }

  void _makeAvailable(DateTime date) {
    // TODO: Implement make available functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Make available ${_formatDate(date)} - Coming soon')),
    );
  }

  void _showBlockDateRange() {
    // TODO: Implement block date range dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Block date range - Coming soon')),
    );
  }

  void _showBulkPriceUpdate() {
    // TODO: Implement bulk price update dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bulk price update - Coming soon')),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}