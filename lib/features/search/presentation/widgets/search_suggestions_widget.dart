import 'package:flutter/material.dart';
import '../../data/models/search.dart';

class SearchSuggestionsWidget extends StatelessWidget {
  final String query;
  final List<SearchSuggestion> suggestions;
  final List<String> recentQueries;
  final Function(SearchSuggestion) onSuggestionTap;

  const SearchSuggestionsWidget({
    super.key,
    required this.query,
    required this.suggestions,
    required this.recentQueries,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Recent Queries
        if (query.isEmpty && recentQueries.isNotEmpty) ...[
          _buildSectionHeader('Recent Searches'),
          ...recentQueries.map((recentQuery) {
            return ListTile(
              leading: const Icon(Icons.history),
              title: Text(recentQuery),
              onTap: () {
                onSuggestionTap(SearchSuggestion(
                  id: recentQuery,
                  title: recentQuery,
                  subtitle: 'Recent search',
                  type: SearchSuggestionType.recent,
                ));
              },
            );
          }),
          const SizedBox(height: 16),
        ],
        
        // Search Suggestions
        if (suggestions.isNotEmpty) ...[
          _buildSectionHeader('Suggestions'),
          ...suggestions.map((suggestion) {
            return ListTile(
              leading: Icon(suggestion.type.icon),
              title: Text(suggestion.title),
              subtitle: Text(suggestion.subtitle),
              trailing: Text(
                suggestion.type.displayName,
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontSize: 12,
                ),
              ),
              onTap: () => onSuggestionTap(suggestion),
            );
          }),
        ],
        
        // No suggestions
        if (query.isNotEmpty && suggestions.isEmpty) ...[
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.search,
                    size: 48,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No suggestions found',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }
}