// lib/blocs/nav_bloc/nav_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/nav_bloc/nav_event.dart';
import 'package:upcomes_tv_app/blocs/nav_bloc/nav_state.dart';

class NavBloc extends Bloc<NavEvent, NavState> {
  NavBloc() : super(const NavState()) {
    on<TabSelected>((event, emit) {
      emit(state.copyWith(selectedIndex: event.index));
    });
  }
}