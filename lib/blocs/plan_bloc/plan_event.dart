import 'package:equatable/equatable.dart';

abstract class PlanEvent extends Equatable {
  const PlanEvent();

  @override
  List<Object?> get props => [];
}

class LoadPlans extends PlanEvent {}

class PlanSelected extends PlanEvent {
  final int index;

  const PlanSelected(this.index);

  @override
  List<Object?> get props => [index];
}

class SubscriptionConfirmed extends PlanEvent {
  const SubscriptionConfirmed();
}
