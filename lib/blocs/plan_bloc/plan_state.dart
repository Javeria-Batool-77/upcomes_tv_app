// lib/blocs/plan_bloc/plan_state.dart
import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/models/plan_model.dart';

enum PlanStatus { initial, loading, success, failure }

class PlanState extends Equatable {
  final PlanStatus status;
  final List<Plan> plans;
  final int? selectedIndex;
  final String? errorMessage;
  final String? checkoutUrl; // new: checkout URL returned by backend

  const PlanState({
    this.status = PlanStatus.initial,
    this.plans = const [],
    this.selectedIndex,
    this.errorMessage,
    this.checkoutUrl,
  });

  PlanState copyWith({
    PlanStatus? status,
    List<Plan>? plans,
    int? selectedIndex,
    String? errorMessage,
    String? checkoutUrl,
  }) {
    return PlanState(
      status: status ?? this.status,
      plans: plans ?? this.plans,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      errorMessage: errorMessage ?? this.errorMessage,
      checkoutUrl: checkoutUrl ?? this.checkoutUrl,
    );
  }

  @override
  List<Object?> get props => [status, plans, selectedIndex, errorMessage, checkoutUrl];
}
