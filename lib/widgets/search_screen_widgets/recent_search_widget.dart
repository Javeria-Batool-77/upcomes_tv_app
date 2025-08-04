// lib/widgets/search_screen_widgets/recent_search_widget.dart

import 'package:flutter/material.dart';

class RecentSearchHeader extends StatelessWidget {
  final VoidCallback onClearAll;

  const RecentSearchHeader({
    super.key,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Recent Searches',
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        GestureDetector(
          onTap: onClearAll,
          child: Text(
            'Clear All',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class RecentSearchList extends StatelessWidget {
  /// List of recent search items. Each item is a map: { "id": String, "query": String }
  final List<Map<String, dynamic>> recentSearches;

  /// Called when a search term is tapped.
  final Function(String term) onSearchTermTap;

  /// Called when the remove button ('X') is pressed.
  final Function(Map<String, dynamic> historyItem) onRemoveTerm;

  final double mqHeight;

  const RecentSearchList({
    super.key,
    required this.recentSearches,
    required this.onSearchTermTap,
    required this.onRemoveTerm,
    required this.mqHeight,
  });

  @override
  Widget build(BuildContext context) {
    if (recentSearches.isEmpty) {
      return Center(
        child: Text(
          'No recent searches yet.',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium?.color,
            fontSize: 16,
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: recentSearches.length,
      separatorBuilder: (context, index) => Divider(
        color:
            Theme.of(context).colorScheme.onSurface.withAlpha((255 * 0.1).round()),
        height: 0.001,
        thickness: 0.001,
        indent: MediaQuery.of(context).size.width * 0.08,
        endIndent: MediaQuery.of(context).size.width * 0.04,
      ),
      itemBuilder: (context, index) {
        final item = recentSearches[index];
        final searchTerm = item['query']?.toString() ?? 'Unknown';

        return GestureDetector(
          onTap: () => onSearchTermTap(searchTerm),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: mqHeight * 0.005),
            child: Row(
              children: [
                Icon(
                  Icons.history,
                  color: Theme.of(context)
                      .iconTheme
                      .color
                      ?.withAlpha((255 * 0.7).round()),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    searchTerm,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 18,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: Theme.of(context)
                        .iconTheme
                        .color
                        ?.withAlpha((255 * 0.7).round()),
                    size: 20,
                  ),
                  onPressed: () => onRemoveTerm(item),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
