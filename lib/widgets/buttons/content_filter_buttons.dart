import 'package:flutter/material.dart';
import '../../models/content_models/basic_content_model.dart';

class ContentFilterButtons extends StatelessWidget {
  final ContentFilter initialFilter;
  final Function(ContentFilter) onFilterSelected;

  const ContentFilterButtons({
    super.key,
    required this.initialFilter,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      child: SingleChildScrollView( // Allows horizontal scrolling
        scrollDirection: Axis.horizontal,
        child: Row( // Forces children onto a single horizontal line
          mainAxisAlignment: MainAxisAlignment.start, // Optional: Align buttons to the start
          spacing: 8.0, // horizontal spacing
          children: ContentFilter.values.map((filter) {
            final isSelected = filter == initialFilter;
            return Padding( // Add padding to act as the spacing between chips
              padding: const EdgeInsets.only(right: 8.0),
              child: FilterChip(
                label: Text(
                  _getFilterName(filter),
                  style: TextStyle(
                    color: isSelected ? Colors.black : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) onFilterSelected(filter);
                },
                backgroundColor: Theme.of(context).cardColor,
                selectedColor: Theme.of(context).colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide.none,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  String _getFilterName(ContentFilter filter) {
    switch (filter) {
      case ContentFilter.all:
        return 'All';
      case ContentFilter.movies:
        return 'Movies';
      case ContentFilter.series:
        return 'Series';
      case ContentFilter.liveChannels:
        return 'Live TV';
    }
  }
}