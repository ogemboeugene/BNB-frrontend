import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../../../shared/widgets/error_dialog.dart';
import '../providers/bill_provider.dart';
import '../widgets/bill_summary_card.dart';
import '../widgets/bill_filters.dart';
import '../widgets/bill_list_item.dart';
import '../../data/models/bill.dart';

/// Bills screen displaying user bills and payment management
class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BillProvider>();
      provider.loadBills(refresh: true);
      provider.loadSummary();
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
      context.read<BillProvider>().loadBills();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bills & Payments'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<BillProvider>().loadBills(refresh: true);
            },
          ),
        ],
      ),
      body: Consumer<BillProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.bills.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return LoadingOverlay(
            isLoading: provider.isLoading,
            child: RefreshIndicator(
              onRefresh: () => provider.loadBills(refresh: true),
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // Summary Section
                  if (provider.summary != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: BillSummaryCard(summary: provider.summary!),
                      ),
                    ),

                  // Filters Section
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: BillFilters(),
                    ),
                  ),

                  // Bills List
                  if (provider.bills.isEmpty && !provider.isLoading)
                    SliverFillRemaining(
                      child: _buildEmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.all(20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index < provider.bills.length) {
                              return BillListItem(
                                bill: provider.bills[index],
                                onPayPressed: (bill) => _payBill(bill),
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
                          childCount: provider.bills.length + 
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
            Icons.receipt_long_outlined,
            size: 64,
            color: AppColors.textSecondary.withValues(alpha:0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No bills found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your bills and payments will appear here',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Refresh',
            onPressed: () {
              context.read<BillProvider>().loadBills(refresh: true);
            },
            style: CustomButtonStyle.outline,
          ),
        ],
      ),
    );
  }

  Future<void> _payBill(Bill bill) async {
    final paymentMethod = await _showPaymentMethodDialog();
    if (paymentMethod == null) return;

    if (!mounted) return;
    final success = await context.read<BillProvider>().payBill(
      bill.id,
      paymentMethod: paymentMethod,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment successful for ${bill.title}'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        final error = context.read<BillProvider>().error;
        ErrorDialog.show(
          context,
          title: 'Payment Failed',
          message: error ?? 'Payment failed',
        );
      }
    }
  }

  Future<String?> _showPaymentMethodDialog() async {
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Payment Method'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.credit_card, color: AppColors.primary),
                title: const Text('Credit Card'),
                onTap: () => Navigator.pop(context, 'credit_card'),
              ),
              ListTile(
                leading: const Icon(Icons.account_balance, color: AppColors.info),
                title: const Text('Bank Transfer'),
                onTap: () => Navigator.pop(context, 'bank_transfer'),
              ),
              ListTile(
                leading: const Icon(Icons.payment, color: AppColors.secondary),
                title: const Text('Digital Wallet'),
                onTap: () => Navigator.pop(context, 'digital_wallet'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }
}
