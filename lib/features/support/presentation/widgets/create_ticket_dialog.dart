import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../providers/support_ticket_provider.dart';
import '../../data/models/support_ticket.dart';

/// Dialog for creating a new support ticket
class CreateTicketDialog extends StatefulWidget {
  const CreateTicketDialog({super.key});

  @override
  State<CreateTicketDialog> createState() => _CreateTicketDialogState();
}

class _CreateTicketDialogState extends State<CreateTicketDialog> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  
  TicketPriority _selectedPriority = TicketPriority.medium;
  TicketCategory _selectedCategory = TicketCategory.general;
  final List<String> _attachments = [];

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitTicket() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final request = SupportTicketRequest(
      subject: _subjectController.text.trim(),
      message: _messageController.text.trim(),
      priority: _selectedPriority,
      category: _selectedCategory,
      attachments: _attachments.isNotEmpty ? _attachments : null,
    );

    final provider = context.read<SupportTicketProvider>();
    final success = await provider.createTicket(request);

    if (success && mounted) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Support ticket created successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.createError ?? 'Failed to create ticket'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SupportTicketProvider>(
      builder: (context, provider, child) {
        return LoadingOverlay(
          isLoading: provider.isCreatingTicket,
          child: AlertDialog(
            title: Text(
              'Create Support Ticket',
              style: AppTextStyles.h5,
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category selection
                      Text(
                        'Category *',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallPadding),
                      _buildCategorySelector(),
                      const SizedBox(height: AppConstants.defaultPadding),

                      // Priority selection
                      Text(
                        'Priority *',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallPadding),
                      _buildPrioritySelector(),
                      const SizedBox(height: AppConstants.defaultPadding),

                      // Subject field
                      CustomTextField(
                        controller: _subjectController,
                        label: 'Subject',
                        hint: 'Brief description of your issue',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a subject';
                          }
                          if (value.length > 255) {
                            return 'Subject must not exceed 255 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),

                      // Message field
                      CustomTextField(
                        controller: _messageController,
                        label: 'Message',
                        hint: 'Detailed description of your issue...',
                        maxLines: 6,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a message';
                          }
                          if (value.length > 2000) {
                            return 'Message must not exceed 2000 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),

                      // Character count
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Message: ${_messageController.text.length}/2000',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.secondaryText,
                            ),
                          ),
                          Text(
                            'Subject: ${_subjectController.text.length}/255',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ),
              CustomButton(
                text: 'Create Ticket',
                onPressed: _submitTicket,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategorySelector() {
    return Wrap(
      spacing: AppConstants.smallPadding,
      runSpacing: AppConstants.smallPadding,
      children: TicketCategory.values.map((category) {
        final isSelected = _selectedCategory == category;
        
        return FilterChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                category.icon,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(width: 4),
              Text(category.displayName),
            ],
          ),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) {
              setState(() {
                _selectedCategory = category;
              });
            }
          },
          backgroundColor: AppColors.lightGrey,
          selectedColor: AppColors.primaryPink.withValues(alpha:0.2),
          checkmarkColor: AppColors.primaryPink,
          labelStyle: AppTextStyles.bodySmall.copyWith(
            color: isSelected ? AppColors.primaryPink : AppColors.secondaryText,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPrioritySelector() {
    return Column(
      children: TicketPriority.values.map((priority) {
        return RadioListTile<TicketPriority>(
          title: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _getPriorityColor(priority),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppConstants.smallPadding),
              Text(
                priority.displayName,
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
          value: priority,
          groupValue: _selectedPriority,
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedPriority = value;
              });
            }
          },
          activeColor: AppColors.primaryPink,
          contentPadding: EdgeInsets.zero,
        );
      }).toList(),
    );
  }

  Color _getPriorityColor(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.low:
        return AppColors.success;
      case TicketPriority.medium:
        return AppColors.warning;
      case TicketPriority.high:
        return const Color(0xFFFF8C00); // Dark orange
      case TicketPriority.urgent:
        return AppColors.error;
    }
  }
}