import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/models/booking.dart';

/// Card widget for displaying booking information
class BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onTap;
  final bool showQuickActions;

  const BookingCard({
    super.key,
    required this.booking,
    this.onTap,
    this.showQuickActions = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme),
              const SizedBox(height: 12.0),
              _buildPropertyInfo(theme),
              const SizedBox(height: 12.0),
              _buildBookingDetails(theme),
              const SizedBox(height: 12.0),
              _buildStatusAndPayment(theme),
              if (showQuickActions) ...[
                const SizedBox(height: 16.0),
                _buildQuickActions(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking #${booking.bookingNumber}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              DateFormat('MMM dd, yyyy \'at\' HH:mm').format(booking.createdAt),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
          decoration: BoxDecoration(
            color: _getStatusColor(booking.status).withOpacity(0.1),
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(
              color: _getStatusColor(booking.status),
              width: 1.0,
            ),
          ),
          child: Text(
            booking.statusDisplayName,
            style: theme.textTheme.bodySmall?.copyWith(
              color: _getStatusColor(booking.status),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyInfo(ThemeData theme) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8.0),
          child: Container(
            width: 60.0,
            height: 60.0,
            color: theme.colorScheme.surfaceVariant,
            child: booking.bnb?.imageUrl != null
                ? Image.network(
                    booking.bnb!.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.home,
                        color: theme.colorScheme.onSurfaceVariant,
                      );
                    },
                  )
                : Icon(
                    Icons.home,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
          ),
        ),
        const SizedBox(width: 12.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                booking.bnb?.name ?? 'Property #${booking.bnbId}',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4.0),
              if (booking.bnb != null) ...[
                Text(
                  booking.bnb!.fullAddress,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBookingDetails(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.calendar_today,
                  label: 'Check-in',
                  value: DateFormat('MMM dd').format(booking.checkInDate),
                  theme: theme,
                ),
              ),
              Container(
                width: 1.0,
                height: 24.0,
                color: theme.colorScheme.outline.withOpacity(0.3),
              ),
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.calendar_today_outlined,
                  label: 'Check-out',
                  value: DateFormat('MMM dd').format(booking.checkOutDate),
                  theme: theme,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.people,
                  label: 'Guests',
                  value: '${booking.guests}',
                  theme: theme,
                ),
              ),
              Container(
                width: 1.0,
                height: 24.0,
                color: theme.colorScheme.outline.withOpacity(0.3),
              ),
              Expanded(
                child: _buildDetailItem(
                  icon: Icons.nights_stay,
                  label: 'Nights',
                  value: '${booking.nights}',
                  theme: theme,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    required ThemeData theme,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 16.0,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8.0),
        Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusAndPayment(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Guest',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              '${booking.guestInfo.firstName} ${booking.guestInfo.lastName}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Total Amount',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              '\$${booking.totalAmount.toStringAsFixed(2)}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            Container(
              margin: const EdgeInsets.only(top: 4.0),
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
              decoration: BoxDecoration(
                color: _getPaymentStatusColor(booking.paymentStatus).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Text(
                booking.paymentStatusDisplayName,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _getPaymentStatusColor(booking.paymentStatus),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = <Widget>[];

    if (booking.canBeCancelled) {
      actions.add(
        OutlinedButton.icon(
          onPressed: () => _showCancelDialog(context),
          icon: const Icon(Icons.cancel_outlined),
          label: const Text('Cancel'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red),
          ),
        ),
      );
    }

    if (booking.canBeModified) {
      actions.add(
        OutlinedButton.icon(
          onPressed: () => _modifyBooking(context),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Modify'),
        ),
      );
    }

    if (booking.status == BookingStatus.pending) {
      actions.add(
        ElevatedButton.icon(
          onPressed: () => _confirmBooking(context),
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Confirm'),
        ),
      );
    }

    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: actions,
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Colors.orange;
      case BookingStatus.confirmed:
        return Colors.green;
      case BookingStatus.cancelled:
        return Colors.red;
      case BookingStatus.completed:
        return Colors.blue;
      case BookingStatus.noShow:
        return Colors.grey;
    }
  }

  Color _getPaymentStatusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.pending:
        return Colors.orange;
      case PaymentStatus.paid:
        return Colors.green;
      case PaymentStatus.partiallyPaid:
        return Colors.amber;
      case PaymentStatus.failed:
        return Colors.red;
      case PaymentStatus.refunded:
      case PaymentStatus.partiallyRefunded:
        return Colors.grey;
    }
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text(
          'Are you sure you want to cancel this booking? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement booking cancellation
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _confirmBooking(BuildContext context) {
    // TODO: Implement booking confirmation
  }

  void _modifyBooking(BuildContext context) {
    // TODO: Navigate to booking modification screen
  }
}
