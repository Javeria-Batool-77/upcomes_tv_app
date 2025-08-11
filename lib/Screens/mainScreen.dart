// lib/screens/mainscreen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/nav_bloc/nav_bloc.dart';
import 'package:upcomes_tv_app/blocs/nav_bloc/nav_event.dart';
import 'package:upcomes_tv_app/blocs/nav_bloc/nav_state.dart';
import 'package:upcomes_tv_app/common/bottomNavBar.dart';
import 'package:upcomes_tv_app/common/tabNavigator.dart';
import 'package:upcomes_tv_app/Screens/favouritesScreen.dart';
import 'package:upcomes_tv_app/Screens/Home_Page/homeScreen.dart';
import 'package:upcomes_tv_app/Screens/Search_Filter/searchScreen.dart';
import 'package:upcomes_tv_app/Screens/About_Profile/settingsScreen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  static final Map<int, GlobalKey<NavigatorState>> navigatorKeys = {
    0: GlobalKey<NavigatorState>(),
    1: GlobalKey<NavigatorState>(),
    2: GlobalKey<NavigatorState>(),
    3: GlobalKey<NavigatorState>(),
  };

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NavBloc(),
      child: BlocBuilder<NavBloc, NavState>(
        builder: (context, state) {
          return PopScope(
            canPop: state.selectedIndex == 0,
            onPopInvokedWithResult: (didPop, result) async {
              if (didPop) {
                return;
              }
              final navigator = navigatorKeys[state.selectedIndex]!.currentState;
              if (navigator != null && navigator.canPop()) {
                navigator.pop();
              } else if (state.selectedIndex != 0) {
                context.read<NavBloc>().add(TabSelected(index: 0));
              }
            },
            child: Scaffold(
              body: IndexedStack(
                index: state.selectedIndex,
                children: [
                  TabNavigator(
                    navigatorKey: navigatorKeys[0]!,
                    initialPage: const HomeScreen(),
                  ),
                  TabNavigator(
                    navigatorKey: navigatorKeys[1]!,
                    initialPage: const SearchScreen(),
                  ),
                  TabNavigator(
                    navigatorKey: navigatorKeys[2]!,
                    initialPage: const FavouritesScreen(),
                  ),
                  TabNavigator(
                    navigatorKey: navigatorKeys[3]!,
                    initialPage: const SettingScreen(),
                  ),
                ],
              ),
              bottomNavigationBar: MyBottomNavBar(
                currentIndex: state.selectedIndex,
                onTap: (index) {
                  if (index == state.selectedIndex) {
                    final navigator = navigatorKeys[index]!.currentState;
                    navigator?.popUntil((route) => route.isFirst);
                  }
                  context.read<NavBloc>().add(TabSelected(index: index));
                },
              ),
            ),
          );
        },
      ),
    );
  }
}