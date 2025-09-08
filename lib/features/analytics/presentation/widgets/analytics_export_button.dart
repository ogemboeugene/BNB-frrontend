import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../providers/analytics_provider.dart';

/// Widget for exporting analytics data
class AnalyticsExportButton extends StatefulWidget {
  const AnalyticsExportButton({super.key});

  @override
  State<AnalyticsExportButton> createState() => _AnalyticsExportButtonState();
}

class _AnalyticsExportButtonState extends State<AnalyticsExportButton> {
  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: _handleExport,
      enabled: !_isExporting,
      icon: _isExporting
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Icon(Icons.file_download, color: Colors.white),
      tooltip: 'Export Analytics',
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'csv',
          child: Row(
            children: [
              Icon(Icons.table_chart, size: 20),
              SizedBox(width: 12),
              Text('Export as CSV'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'pdf',
          child: Row(
            children: [
              Icon(Icons.picture_as_pdf, size: 20),
              SizedBox(width: 12),
              Text('Export as PDF'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'excel',
          child: Row(
            children: [
              Icon(Icons.file_present, size: 20),
              SizedBox(width: 12),
              Text('Export as Excel'),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleExport(String format) async {
    if (_isExporting) return;

    setState(() {
      _isExporting = true;
    });

    try {
      final provider = context.read<AnalyticsProvider>();
      final downloadUrl = await provider.exportAnalytics(
        format: format,
        period: provider.selectedPeriod,
      );

      if (mounted) {
        if (downloadUrl != null) {
          _showExportSuccess(format, downloadUrl);
        } else {
          _showExportError('Failed to generate export file');
        }
      }
    } catch (e) {
      if (mounted) {
        _showExportError('Export failed: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  void _showExportSuccess(String format, String downloadUrl) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: AppColors.success,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Export Ready',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.surface,
                    ),
                  ),
                  Text(
                    'Your ${format.toUpperCase()} file is ready for download',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.surface.withValues(alpha:0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Download',
          textColor: Colors.white,
          onPressed: () {
            // In a real app, this would trigger the download
            // For now, we'll just show a message
            _showDownloadDialog(downloadUrl);
          },
        ),
      ),
    );
  }

  void _showExportError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showDownloadDialog(String downloadUrl) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Download Ready'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your analytics export is ready for download.'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.link,
                    color: AppColors.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      downloadUrl,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontFamily: 'monospace',
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // In a real app, this would open the download URL
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Download started...'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Download'),
          ),
        ],
      ),
    );
  }
}