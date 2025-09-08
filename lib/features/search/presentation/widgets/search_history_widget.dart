import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../data/models/search.dart';
import '../../providers/search_provider.dart';

class SearchHistoryWidget extends StatelessWidget {
  final Function(SearchHistoryItem) onHistoryTap;
  final Function(SearchHistoryItem) onHistoryDelete;

  const SearchHistoryWidget({
    super.key,
    required this.onHistoryTap,
    required this.onHistoryDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchProvider>(
      builder: (context, provider, child) {
        if (provider.isLoadingHistory) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.searchHistory.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'No search history',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Your recent searches will appear here',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            // Clear all button
            if (provider.searchHistory.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Clear Search History'),
                        content: const Text(
                          'Are you sure you want to clear all search history?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              provider.clearSearchHistory();
                              Navigator.pop(context);
                            },
                            child: const Text('Clear All'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('Clear All'),
                ),
              ),
            
            // History list
            Expanded(
              child: ListView.builder(
                itemCount: provider.searchHistory.length,
                itemBuilder: (context, index) {
                  final historyItem = provider.searchHistory[index];
                  return _buildHistoryItem(context, historyItem);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHistoryItem(BuildContext context, SearchHistoryItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          child: Icon(
            Icons.search,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.resultCount} properties found'),
            Text(
              timeago.format(item.createdAt),
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'use',
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search),
                  SizedBox(width: 8),
                  Text('Use Search'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'use') {
              onHistoryTap(item);
            } else if (value == 'delete') {
              onHistoryDelete(item);
            }
          },
        ),
        onTap: () => onHistoryTap(item),
      ),
    );
  }
}