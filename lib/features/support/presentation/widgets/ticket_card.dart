import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/support_ticket.dart';

/// Widget for displaying a single support ticket
class TicketCard extends StatelessWidget {
  final SupportTicket ticket;
  final VoidCallback? onTap;
  final Function(int ticketId)? onClose;
  final Function(int ticketId)? onReopen;

  const TicketCard({
    super.key,
    required this.ticket,
    this.onTap,
    this.onClose,
    this.onReopen,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with ticket number and status
              _buildHeader(),
              
              const SizedBox(height: AppConstants.smallPadding),
              
              // Subject
              _buildSubject(),
              
              const SizedBox(height: AppConstants.smallPadding),
              
              // Message preview
              _buildMessagePreview(),
              
              const SizedBox(height: AppConstants.defaultPadding),
              
              // Category, Priority, and Actions
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        // Ticket number
        Expanded(
          child: Text(
            ticket.ticketNumber,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primaryPink,
            ),
          ),
        ),
        
        // Status badge
        _buildStatusBadge(),
      ],
    );
  }

  Widget _buildStatusBadge() {
    final statusColor = _getStatusColor(ticket.status);
    
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.smallPadding,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
        border: Border.all(
          color: statusColor.withValues(alpha:0.3),
          width: 1,
        ),
      ),
      child: Text(
        ticket.status.displayName,
        style: AppTextStyles.bodySmall.copyWith(
          color: statusColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSubject() {
    return Text(
      ticket.subject,
      style: AppTextStyles.bodyLarge.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.primaryText,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildMessagePreview() {
    return Text(
      ticket.message,
      style: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.secondaryText,
        height: 1.4,
      ),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      children: [
        // Category icon and name
        _buildCategoryChip(),
        
        const SizedBox(width: AppConstants.smallPadding),
        
        // Priority badge
        _buildPriorityBadge(),
        
        const Spacer(),
        
        // Time ago
        Text(
          ticket.createdAt != null 
              ? timeago.format(ticket.createdAt!)
              : 'Unknown',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.secondaryText,
          ),
        ),
        
        const SizedBox(width: AppConstants.smallPadding),
        
        // Actions menu
        _buildActionsMenu(context),
      ],
    );
  }

  Widget _buildCategoryChip() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.smallPadding,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.lightGrey.withValues(alpha:0.5),
        borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            ticket.category.icon,
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(width: 4),
          Text(
            ticket.category.displayName,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.secondaryText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityBadge() {
    final priorityColor = _getPriorityColor(ticket.priority);
    
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: priorityColor,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildActionsMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert,
        color: AppColors.secondaryText,
        size: 18,
      ),
      onSelected: (value) {
        switch (value) {
          case 'close':
            if (onClose != null && ticket.id != null) {
              onClose!(ticket.id!);
            }
            break;
          case 'reopen':
            if (onReopen != null && ticket.id != null) {
              onReopen!(ticket.id!);
            }
            break;
        }
      },
      itemBuilder: (context) => [
        if (ticket.isActive)
          const PopupMenuItem(
            value: 'close',
            child: ListTile(
              leading: Icon(Icons.close),
              title: Text('Close'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        if (ticket.status == TicketStatus.closed)
          const PopupMenuItem(
            value: 'reopen',
            child: ListTile(
              leading: Icon(Icons.refresh),
              title: Text('Reopen'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
      ],
    );
  }

  Color _getStatusColor(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return AppColors.error;
      case TicketStatus.inProgress:
        return AppColors.warning;
      case TicketStatus.resolved:
        return AppColors.primaryPink;
      case TicketStatus.closed:
        return AppColors.success;
    }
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