// lib/common/bottomNavBar.dart

import 'package:flutter/material.dart';

class MyBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const MyBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.black.withOpacity(0.95), // Or your theme color
      selectedItemColor: Theme.of(context).colorScheme.primary,
      unselectedItemColor: Theme.of(context).colorScheme.onBackground,
      currentIndex: currentIndex,
      onTap: onTap, // Pass the onTap function here
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home", tooltip: "Home"),
        BottomNavigationBarItem(
            icon: Icon(Icons.search), label: "Search", tooltip: "Search"),
        BottomNavigationBarItem(
            icon: Icon(Icons.favorite), label: "Favourites", tooltip: "Favourites"),
        BottomNavigationBarItem(
            icon: Icon(Icons.settings), label: "Settings", tooltip: "Settings"),
      ],
    );
  }
}