// lib/blocs/subscription_bloc/subscription_event.dart

part of 'subscription_bloc.dart';

abstract class SubscriptionEvent extends Equatable {
  const SubscriptionEvent(); 
  @override
  List<Object?> get props => [];
}

class LoadSubscription extends SubscriptionEvent {}

class CancelSubscription extends SubscriptionEvent {
  final String subscriptionId;

  const CancelSubscription(this.subscriptionId);

  @override
  List<Object?> get props => [subscriptionId];
}

class UpdateSubscription extends SubscriptionEvent {
  final String subscriptionId;
  final String newPackageId;

  const UpdateSubscription(this.subscriptionId, this.newPackageId);

  @override
  List<Object?> get props => [subscriptionId, newPackageId];
}


class SetUserId extends SubscriptionEvent {
  final String userId;
  const SetUserId(this.userId);

  @override
  List<Object?> get props => [userId];
}

class SubscriptionReset extends SubscriptionEvent {}