// lib/blocs/nav_bloc/nav_event.dart

import 'package:equatable/equatable.dart';

abstract class NavEvent extends Equatable {
  const NavEvent();

  @override
  List<Object> get props => [];
}

class TabSelected extends NavEvent {
  final int index; // Changed to 'index' for consistency
  const TabSelected({required this.index});

  @override
  List<Object> get props => [index];
}