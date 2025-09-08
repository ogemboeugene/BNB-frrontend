import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../providers/support_ticket_provider.dart';
import '../widgets/ticket_card.dart';
import '../widgets/ticket_filter_bar.dart';
import '../widgets/create_ticket_dialog.dart';
import '../../data/models/support_ticket.dart';

/// Screen for displaying and managing support tickets
class SupportTicketsScreen extends StatefulWidget {
  const SupportTicketsScreen({super.key});

  @override
  State<SupportTicketsScreen> createState() => _SupportTicketsScreenState();
}

class _SupportTicketsScreenState extends State<SupportTicketsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    
    // Load tickets when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadInitialData() {
    final provider = context.read<SupportTicketProvider>();
    provider.loadUserTickets(refresh: true);
    provider.loadTicketStats();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      final provider = context.read<SupportTicketProvider>();
      if (!provider.isLoading && provider.hasMorePages) {
        provider.loadUserTickets();
      }
    }
  }

  void _showCreateTicketDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const CreateTicketDialog(),
    );

    if (result == true) {
      // Refresh tickets after creating new one
      final provider = context.read<SupportTicketProvider>();
      provider.loadUserTickets(refresh: true);
      provider.loadTicketStats();
    }
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      // Handle tab change logic here
      // For now, just refresh the tickets when tab changes
      final provider = context.read<SupportTicketProvider>();
      provider.loadUserTickets(refresh: true);
      // TODO: Implement filtering by status when filterByStatus method is available
      // switch (_tabController.index) {
      //   case 0: // All tickets
      //   case 1: // Open tickets  
      //   case 2: // In progress tickets
      //   case 3: // Closed tickets
      // }
    }
  }

  void _onSearch(String query) {
    final provider = context.read<SupportTicketProvider>();
    if (query.trim().isEmpty) {
      provider.clearSearch();
    } else {
      provider.searchTickets(query.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: CustomAppBar(
        title: 'Support Tickets',
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateTicketDialog,
            tooltip: 'Create Ticket',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter section
          Container(
            color: Colors.white,
            child: Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search tickets...',
                      prefixIcon: Icon(Icons.search, color: AppColors.secondaryText),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: AppColors.secondaryText),
                              onPressed: () {
                                _searchController.clear();
                                _onSearch('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.lightGrey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.primaryPink),
                      ),
                    ),
                    onChanged: _onSearch,
                  ),
                ),
              ],
            ),
          ),
          // Main content area
          Expanded(
            child: Consumer<SupportTicketProvider>(
              builder: (context, provider, child) {
              if (provider.isLoading && provider.tickets.isEmpty) {
                return const LoadingOverlay(
                  isLoading: true,
                  child: SizedBox.expand(),
                );
              }

              if (provider.error != null && provider.tickets.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),
                      Text(
                        'Error loading tickets',
                        style: AppTextStyles.h6,
                      ),
                      const SizedBox(height: AppConstants.smallPadding),
                      Text(
                        provider.error!,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.secondaryText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),
                      CustomButton(
                        text: 'Retry',
                        onPressed: _loadInitialData,
                      ),
                    ],
                  ),
                );
              }

              if (provider.tickets.isEmpty) {
                return EmptyState(
                  icon: Icons.support_agent,
                  message: provider.searchQuery != null
                      ? 'No tickets match your search criteria.'
                      : 'You haven\'t created any support tickets yet.',
                  actionText: provider.searchQuery != null
                      ? 'Clear Search'
                      : 'Create Ticket',
                  onAction: provider.searchQuery != null
                      ? () => provider.clearSearch()
                      : _showCreateTicketDialog,
                );
              }

              return Column(
                children: [
                  // Filter bar
                  TicketFilterBar(provider: provider),
                  
                  // Tickets list
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        await provider.loadUserTickets(refresh: true);
                        await provider.loadTicketStats();
                      },
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(AppConstants.defaultPadding),
                        itemCount: provider.tickets.length + 
                            (provider.hasMorePages && provider.searchQuery == null ? 1 : 0),
                        itemBuilder: (context, index) {
                      if (index < provider.tickets.length) {
                        return TicketCard(
                          ticket: provider.tickets[index],
                          onTap: () => _navigateToTicketDetail(provider.tickets[index]),
                          onClose: (ticketId) => _closeTicket(ticketId),
                          onReopen: (ticketId) => _reopenTicket(ticketId),
                        );
                      } else {
                        // Loading indicator for pagination
                        return const Padding(
                          padding: EdgeInsets.all(AppConstants.defaultPadding),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                        },
                      ),
                    ),
                  ),
                ],
              );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateTicketDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Ticket'),
        backgroundColor: AppColors.primaryPink,
        foregroundColor: AppColors.white,
      ),
    );
  }

  void _navigateToTicketDetail(SupportTicket ticket) {
    Navigator.pushNamed(
      context,
      '/support/ticket/${ticket.id}',
      arguments: ticket,
    );
  }

  Future<void> _closeTicket(int ticketId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Ticket'),
        content: const Text('Are you sure you want to close this ticket?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Close'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final provider = context.read<SupportTicketProvider>();
      final success = await provider.closeTicket(ticketId);
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Ticket closed successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.updateError ?? 'Failed to close ticket'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _reopenTicket(int ticketId) async {
    final provider = context.read<SupportTicketProvider>();
    final success = await provider.reopenTicket(ticketId);
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Ticket reopened successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.updateError ?? 'Failed to reopen ticket'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}