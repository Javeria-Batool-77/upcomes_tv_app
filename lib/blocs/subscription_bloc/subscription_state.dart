// lib/blocs/subscription_bloc/subscription_state.dart

part of 'subscription_bloc.dart';

abstract class SubscriptionState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SubscriptionInitial extends SubscriptionState {}

class SubscriptionLoading extends SubscriptionState {}

class SubscriptionEmpty extends SubscriptionState {}

class SubscriptionLoaded extends SubscriptionState {
  final Map<String, dynamic> subscription;
  SubscriptionLoaded(this.subscription);

  @override
  List<Object?> get props => [subscription];
}

class SubscriptionCancelled extends SubscriptionState {
  final String message;
  SubscriptionCancelled(this.message);

  @override
  List<Object?> get props => [message];
}

class SubscriptionUpdated extends SubscriptionState {
  final String message;
  SubscriptionUpdated(this.message);

  @override
  List<Object?> get props => [message];
}

class SubscriptionError extends SubscriptionState {
  final String error;
  SubscriptionError(this.error);

  @override
  List<Object?> get props => [error];
}
