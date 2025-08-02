// lib/widgets/filter_bottom_sheet.dart

import 'package:flutter/material.dart';

// Dummy Data for Filters (can be replaced with actual data from an API/model later)
final List<String> _contentTypes = ['All', 'Movies', 'Series'];
final List<String> _movieCategories = [
  'JUST RELEASED Hollywood',
  'JUST RELEASED Bollywood',
  'English Movies 2024',
  'Cam result Movies',
  'EN 4K MOVIES',
  'NETFLIX Movies',
  'ACTION MOVIES',
  'ADVENTURE MOVIES',
  'ANIMATED / KIDS MOVIES',
  'CRIME',
  'COMEDY',
  'Classic Movies',
  'Christmas Movies',
  'DRAMA MOVIES',
  'DOCUMENTARY MOVIES'
];

class FilterBottomSheet extends StatefulWidget {
  final String initialContentType;
  final List<String> initialCategories;

  const FilterBottomSheet({
    super.key,
    this.initialContentType = 'All', // Default selected content type
    this.initialCategories = const [], // Default selected categories
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late String _selectedContentType;
  late List<String> _selectedMovieCategories;

  @override
  void initState() {
    super.initState();
    _selectedContentType = widget.initialContentType;
    // Create a mutable copy of the initial list to allow modifications
    _selectedMovieCategories = List.from(widget.initialCategories);
  }

  // Helper widget to build the content type selection chips
  Widget _buildContentTypeChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8.0, // Space between chips
        children: _contentTypes.map((type) {
          final bool isSelected = _selectedContentType == type;
          return ChoiceChip(
            label: Text(type),
            selected: isSelected,
            // Use theme's primary color when selected
            selectedColor: Theme.of(context).colorScheme.primary, // REPLACED HARDCODED COLOR
            // Use a subtle background color based on theme for unselected
            backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), // REPLACED HARDCODED COLOR
            labelStyle: TextStyle(
              // Use theme's onPrimary color when selected, otherwise theme's onSurface
              color: isSelected
                  ? Theme.of(context).colorScheme.onPrimary // Text on primary (e.g., green)
                  : Theme.of(context).colorScheme.onSurface, // Text on unselected chip background
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            onSelected: (selected) {
              setState(() {
                if (selected) {
                  _selectedContentType = type;
                }
              });
            },
          );
        }).toList(),
      ),
    );
  }

  // Helper widget to build the movie categories selection chips
  Widget _buildMovieCategoryChips() {
    return Wrap(
      spacing: 8.0, // Horizontal space between chips
      runSpacing: 8.0, // Vertical space between lines of chips
      children: _movieCategories.map((category) {
        final bool isSelected = _selectedMovieCategories.contains(category);
        return FilterChip(
          label: Text(category),
          selected: isSelected,
          // Use theme's primary color when selected
          selectedColor: Theme.of(context).colorScheme.primary, // REPLACED HARDCODED COLOR
          // Use a subtle background color based on theme for unselected
          backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), // REPLACED HARDCODED COLOR
          labelStyle: TextStyle(
            // Use theme's onPrimary color when selected, otherwise theme's onSurface
            color: isSelected
                ? Theme.of(context).colorScheme.onPrimary // Text on primary (e.g., green)
                : Theme.of(context).colorScheme.onSurface, // Text on unselected chip background
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedMovieCategories.add(category);
              } else {
                _selectedMovieCategories.remove(category);
              }
            });
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine height dynamically, ensuring it doesn't exceed a certain fraction
    final screenHeight = MediaQuery.of(context).size.height;
    final preferredHeight = screenHeight * 0.7; // 70% of screen height

    return Container(
      height: preferredHeight, // Set maximum height
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
      decoration: BoxDecoration(
        // Use theme's surface color for the bottom sheet background
        color: Theme.of(context).colorScheme.surface, // REPLACED HARDCODED COLOR
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Make column take minimum required height
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Title and Close Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filters',
                // Use theme's onSurface color for titles
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface, // REPLACED HARDCODED COLOR
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                // Use theme's icon color
                icon: Icon(Icons.close, color: Theme.of(context).iconTheme.color), // REPLACED HARDCODED COLOR
                onPressed: () => Navigator.pop(context), // Close without applying filters
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Content Type Section
          Text(
            'Content Type',
            // Use theme's text color for subtitles (e.g., titleMedium or a slightly muted onSurface)
            style: TextStyle(
              color: Theme.of(context).textTheme.titleMedium?.color, // REPLACED HARDCODED COLOR
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          _buildContentTypeChips(),
          const SizedBox(height: 20),

          // Movie Categories Section
          Text(
            'Movie Categories',
            // Use theme's text color for subtitles
            style: TextStyle(
              color: Theme.of(context).textTheme.titleMedium?.color, // REPLACED HARDCODED COLOR
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            // Expanded makes the categories scrollable if they overflow
            child: SingleChildScrollView(
              child: _buildMovieCategoryChips(),
            ),
          ),
          const SizedBox(height: 20),

          // Reset and Apply Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _selectedContentType = 'All'; // Reset content type to default
                      _selectedMovieCategories = []; // Clear all selected categories
                    });
                  },
                  // Removed hardcoded style properties, now using theme
                  child: const Text('Reset', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // Return the selected filters back to the calling screen
                    Navigator.pop(
                      context,
                      {
                        'contentType': _selectedContentType,
                        'categories': _selectedMovieCategories,
                      },
                    );
                  },
                  // Removed hardcoded style properties, now using theme
                  child: const Text('Apply', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}