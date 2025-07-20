// lib/blocs/plan_bloc/plan_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/plan_bloc/plan_event.dart';
import 'package:upcomes_tv_app/blocs/plan_bloc/plan_state.dart';
import 'package:upcomes_tv_app/models/plan_model.dart';
import 'package:upcomes_tv_app/services/payment_service.dart';

class PlanBloc extends Bloc<PlanEvent, PlanState> {
  final PaymentService paymentService;
  final String userId;

  PlanBloc({
    required this.paymentService,
    required this.userId,
  }) : super(const PlanState()) {
    // Event handlers in logical order
    on<LoadPlans>(_onLoadPlans);
    on<PlanSelected>(_onPlanSelected);
    on<SubscriptionConfirmed>(_onSubscriptionConfirmed);
  }

  // 1. Load Plans Event Handler
  Future<void> _onLoadPlans(LoadPlans event, Emitter<PlanState> emit) async {
    emit(state.copyWith(status: PlanStatus.loading));

    try {
      final data = await paymentService.getPackages(userId);
      final plans = data.map<Plan>((p) => Plan.fromJson(p)).toList();
      
      emit(state.copyWith(
        status: PlanStatus.success,
        plans: plans,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PlanStatus.failure,
        errorMessage: e.toString(),
        plans: const [],
      ));
    }
  }

  // 2. Plan Selection Event Handler
  void _onPlanSelected(PlanSelected event, Emitter<PlanState> emit) {
    emit(state.copyWith(
      selectedIndex: event.index,
      errorMessage: null,
    ));
  }

  // 3. Subscription Confirmation Event Handler
  Future<void> _onSubscriptionConfirmed(
    SubscriptionConfirmed event, 
    Emitter<PlanState> emit
  ) async {
    emit(state.copyWith(
      status: PlanStatus.loading,
      errorMessage: null,
      checkoutUrl: null,
    ));

    try {
      final idx = state.selectedIndex;
      if (idx == null) {
        throw Exception("No plan selected");
      }

      if (idx < 0 || idx >= state.plans.length) {
        throw Exception("Invalid plan selection");
      }

      final selectedPlan = state.plans[idx];
      final packageId = selectedPlan.id;
      
      final checkoutUrl = await paymentService.createCheckoutSession(
        packageId, 
        userId
      );

      emit(state.copyWith(
        status: PlanStatus.success,
        checkoutUrl: checkoutUrl,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PlanStatus.failure,
        errorMessage: e.toString(),
        checkoutUrl: null,
      ));
    }
  }
}