import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/booking_provider.dart';
import '../data/models/booking.dart';
import '../widgets/booking_card.dart';
import '../widgets/booking_filter_bar.dart';
import '../widgets/booking_stats_card.dart';
import '../../../shared/widgets/error_message.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/empty_state.dart';



/// Screen for displaying and managing bookings
class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _scrollController.addListener(_onScroll);
    
    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BookingProvider>();
      provider.loadBookings(refresh: true);
      provider.loadUpcomingBookings();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<BookingProvider>().loadMoreBookings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All Bookings'),
            Tab(text: 'Upcoming'),
            Tab(text: 'History'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<BookingProvider>().refresh(),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAllBookingsTab(),
          _buildUpcomingBookingsTab(),
          _buildHistoryTab(),
        ],
      ),
    );
  }

  Widget _buildAllBookingsTab() {
    return Consumer<BookingProvider>(
      builder: (context, provider, child) {
        return RefreshIndicator(
          onRefresh: () => provider.loadBookings(refresh: true),
          child: Column(
            children: [
              // Stats cards
              if (provider.hasBookings) ...[
                Container(
                  padding: const EdgeInsets.all(16.0),
                  child: BookingStatsCard(
                    totalBookings: provider.totalBookings,
                    confirmedBookings: provider.confirmedBookings,
                    pendingBookings: provider.pendingBookings,
                    cancelledBookings: provider.cancelledBookings,
                    totalRevenue: provider.totalRevenue,
                  ),
                ),
              ],
              
              // Search and filter bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    SearchBar(
                      controller: _searchController,
                      hintText: 'Search by guest name...',
                      onChanged: _onSearchChanged,
                    ),
                    const SizedBox(height: 8.0),
                    BookingFilterBar(
                      filter: provider.filter,
                      onFilterChanged: provider.applyFilter,
                      onClearFilter: provider.clearFilter,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16.0),
              
              // Bookings list
              Expanded(
                child: _buildBookingsList(provider.filteredBookings, provider),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUpcomingBookingsTab() {
    return Consumer<BookingProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && !provider.hasUpcomingBookings) {
          return const LoadingIndicator();
        }

        if (provider.error != null) {
          return ErrorMessage(
            message: provider.error!,
            onRetry: provider.loadUpcomingBookings,
          );
        }

        if (!provider.hasUpcomingBookings) {
          return const EmptyState(
            icon: Icons.event_available,
            message: 'You have no upcoming bookings at the moment.',
          );
        }

        return RefreshIndicator(
          onRefresh: provider.loadUpcomingBookings,
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: provider.upcomingBookings.length,
            itemBuilder: (context, index) {
              final booking = provider.upcomingBookings[index];
              return BookingCard(
                booking: booking,
                onTap: () => _viewBookingDetails(booking),
                showQuickActions: true,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHistoryTab() {
    return Consumer<BookingProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && !provider.hasBookingHistory) {
          return const LoadingIndicator();
        }

        if (provider.error != null) {
          return ErrorMessage(
            message: provider.error!,
            onRetry: () => provider.loadBookingHistory(),
          );
        }

        if (!provider.hasBookingHistory) {
          return const EmptyState(
            icon: Icons.history,
            message: 'You have no past bookings to display.',
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadBookingHistory(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: provider.bookingHistory.length,
            itemBuilder: (context, index) {
              final booking = provider.bookingHistory[index];
              return BookingCard(
                booking: booking,
                onTap: () => _viewBookingDetails(booking),
                showQuickActions: false,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildBookingsList(List<Booking> bookings, BookingProvider provider) {
    if (provider.isLoadingBookings && bookings.isEmpty) {
      return const LoadingIndicator();
    }

    if (provider.error != null && bookings.isEmpty) {
      return ErrorMessage(
        message: provider.error!,
        onRetry: () => provider.loadBookings(refresh: true),
      );
    }

    if (bookings.isEmpty) {
      return const EmptyState(
        icon: Icons.book_online,
        message: 'No bookings match your current filters.',
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      itemCount: bookings.length + (provider.hasMorePages ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == bookings.length) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: LoadingIndicator(),
          );
        }

        final booking = bookings[index];
        return BookingCard(
          booking: booking,
          onTap: () => _viewBookingDetails(booking),
          showQuickActions: true,
        );
      },
    );
  }

  void _onSearchChanged(String query) {
    final provider = context.read<BookingProvider>();
    final currentFilter = provider.filter;
    
    provider.applyFilter(
      currentFilter.copyWith(guestName: query.isEmpty ? null : query),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const BookingFilterDialog(),
    );
  }

  void _viewBookingDetails(Booking booking) {
    Navigator.pushNamed(
      context,
      '/booking-details',
      arguments: booking.id,
    );
  }
}

/// Dialog for filtering bookings
class BookingFilterDialog extends StatefulWidget {
  const BookingFilterDialog({super.key});

  @override
  State<BookingFilterDialog> createState() => _BookingFilterDialogState();
}

class _BookingFilterDialogState extends State<BookingFilterDialog> {
  late BookingFilter _filter;
  final _bnbNameController = TextEditingController();
  final _guestNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final provider = context.read<BookingProvider>();
    _filter = provider.filter;
    
    if (_filter.bnbName != null) {
      _bnbNameController.text = _filter.bnbName!;
    }
    if (_filter.guestName != null) {
      _guestNameController.text = _filter.guestName!;
    }
  }

  @override
  void dispose() {
    _bnbNameController.dispose();
    _guestNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Bookings',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          
          const SizedBox(height: 24.0),
          
          // Booking Status
          Text(
            'Booking Status',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8.0),
          Wrap(
            spacing: 8.0,
            children: BookingStatus.values.map((status) {
              return FilterChip(
                label: Text(status.displayName),
                selected: _filter.status == status,
                onSelected: (selected) {
                  setState(() {
                    _filter = _filter.copyWith(
                      status: selected ? status : null,
                    );
                  });
                },
              );
            }).toList(),
          ),
          
          const SizedBox(height: 24.0),
          
          // Payment Status
          Text(
            'Payment Status',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8.0),
          Wrap(
            spacing: 8.0,
            children: PaymentStatus.values.map((status) {
              return FilterChip(
                label: Text(status.displayName),
                selected: _filter.paymentStatus == status,
                onSelected: (selected) {
                  setState(() {
                    _filter = _filter.copyWith(
                      paymentStatus: selected ? status : null,
                    );
                  });
                },
              );
            }).toList(),
          ),
          
          const SizedBox(height: 24.0),
          
          // Date Range
          Text(
            'Date Range',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _selectDate(true),
                  child: Text(
                    _filter.startDate != null
                        ? DateFormat('MMM dd, yyyy').format(_filter.startDate!)
                        : 'Start Date',
                  ),
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _selectDate(false),
                  child: Text(
                    _filter.endDate != null
                        ? DateFormat('MMM dd, yyyy').format(_filter.endDate!)
                        : 'End Date',
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24.0),
          
          // Search Fields
          TextField(
            controller: _bnbNameController,
            decoration: const InputDecoration(
              labelText: 'BNB Name',
              hintText: 'Search by property name',
              prefixIcon: Icon(Icons.home),
            ),
            onChanged: (value) {
              _filter = _filter.copyWith(bnbName: value.isEmpty ? null : value);
            },
          ),
          
          const SizedBox(height: 16.0),
          
          TextField(
            controller: _guestNameController,
            decoration: const InputDecoration(
              labelText: 'Guest Name',
              hintText: 'Search by guest name',
              prefixIcon: Icon(Icons.person),
            ),
            onChanged: (value) {
              _filter = _filter.copyWith(guestName: value.isEmpty ? null : value);
            },
          ),
          
          const SizedBox(height: 32.0),
          
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _clearFilters,
                  child: const Text('Clear All'),
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: ElevatedButton(
                  onPressed: _applyFilters,
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
          
          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }

  Future<void> _selectDate(bool isStartDate) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        if (isStartDate) {
          _filter = _filter.copyWith(startDate: date);
        } else {
          _filter = _filter.copyWith(endDate: date);
        }
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _filter = const BookingFilter();
      _bnbNameController.clear();
      _guestNameController.clear();
    });
  }

  void _applyFilters() {
    context.read<BookingProvider>().applyFilter(_filter);
    Navigator.pop(context);
  }
}