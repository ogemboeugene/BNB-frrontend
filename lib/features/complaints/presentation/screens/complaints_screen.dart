import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../providers/complaint_provider.dart';
import '../widgets/complaint_stats_card.dart';
import '../widgets/complaint_filters.dart';
import '../widgets/complaint_list_item.dart';
import '../../data/models/complaint_models.dart';

/// Complaints screen displaying user complaints and submission
class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ComplaintProvider>();
      provider.loadComplaints(refresh: true);
      provider.loadStats();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.95) {
      context.read<ComplaintProvider>().loadComplaints();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaints & Support'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ComplaintProvider>().loadComplaints(refresh: true);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/submit-complaint');
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Submit Complaint',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Consumer<ComplaintProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.complaints.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return LoadingOverlay(
            isLoading: provider.isLoading,
            child: RefreshIndicator(
              onRefresh: () => provider.loadComplaints(refresh: true),
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // Stats Section
                  if (provider.stats != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: ComplaintStatsCard(stats: provider.stats!),
                      ),
                    ),

                  // Filters Section
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: ComplaintFilters(),
                    ),
                  ),

                  // Complaints List
                  if (provider.complaints.isEmpty && !provider.isLoading)
                    SliverFillRemaining(
                      child: _buildEmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index < provider.complaints.length) {
                              return ComplaintListItem(
                                complaint: provider.complaints[index],
                                onTap: (complaint) => _viewComplaint(complaint),
                              );
                            } else if (provider.hasMorePages) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            return null;
                          },
                          childCount: provider.complaints.length + 
                              (provider.hasMorePages ? 1 : 0),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.support_agent_outlined,
            size: 64,
            color: AppColors.textSecondary.withValues(alpha:0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No complaints found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your complaints and support requests will appear here',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomButton(
                text: 'Submit Complaint',
                onPressed: () {
                  Navigator.pushNamed(context, '/submit-complaint');
                },
              ),
              const SizedBox(width: 12),
              CustomButton(
                text: 'Refresh',
                onPressed: () {
                  context.read<ComplaintProvider>().loadComplaints(refresh: true);
                },
                style: CustomButtonStyle.outline,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _viewComplaint(Complaint complaint) {
    Navigator.pushNamed(
      context,
      '/complaint-details',
      arguments: complaint.id,
    );
  }
}
