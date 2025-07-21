// lib/blocs/subscription_bloc/subscription_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:upcomes_tv_app/services/payment_service.dart';
part 'subscription_event.dart';
part 'subscription_state.dart';

class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  final PaymentService paymentService;

  String? _userId;

  SubscriptionBloc({required this.paymentService})
      : super(SubscriptionInitial()) {
    on<LoadSubscription>(_onLoadSubscription);
    on<CancelSubscription>(_onCancelSubscription);
    on<UpdateSubscription>(_onUpdateSubscription);
    on<SetUserId>(_onSetUserId);
    on<SubscriptionReset>(_onReset);
  }

  void _onSetUserId(SetUserId event, Emitter<SubscriptionState> emit) {
    _userId = event.userId;
    print("✅ [SubscriptionBloc] UserId set to: $_userId");
  }

  Future<void> _onLoadSubscription(
    LoadSubscription event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    try {
      if (_userId == null) {
        emit(SubscriptionError("UserId is missing. Please log in again."));
        return;
      }

      print("📡 [SubscriptionBloc] Loading subscription for userId: $_userId");
      final subscription = await paymentService.getActiveSubscription(_userId!);

      if (subscription == null || subscription.isEmpty) {
        emit(SubscriptionEmpty());
      } else {
        print("✅ [SubscriptionBloc] Subscription loaded: $subscription");
        emit(SubscriptionLoaded(subscription));
      }
    } catch (e, st) {
      print("❌ [SubscriptionBloc] Error loading subscription: $e\n$st");
      emit(SubscriptionError("Failed to load subscription: $e"));
    }
  }

  Future<void> _onCancelSubscription(
    CancelSubscription event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    try {
      if (_userId == null) {
        emit(SubscriptionError("Missing userId. Please log in again."));
        return;
      }

      print("📡 [SubscriptionBloc] Cancelling subscription for userId: $_userId, subscriptionId: ${event.subscriptionId}");
      final message = await paymentService.cancelSubscription(
        _userId!,
        event.subscriptionId,
      );

      emit(SubscriptionCancelled(message));
    } catch (e, st) {
      print("❌ [SubscriptionBloc] Error cancelling subscription: $e\n$st");
      emit(SubscriptionError("Failed to cancel subscription: $e"));
    }
  }

  Future<void> _onUpdateSubscription(
    UpdateSubscription event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    try {
      if (_userId == null) {
        emit(SubscriptionError("Missing userId. Please log in again."));
        return;
      }

      print("📡 [SubscriptionBloc] Updating subscription for userId: $_userId, subscriptionId: ${event.subscriptionId}, newPackageId: ${event.newPackageId}");
      final message = await paymentService.updateSubscription(
        _userId!,
        event.subscriptionId,
        event.newPackageId,
      );

      emit(SubscriptionUpdated(message));
    } catch (e, st) {
      print("❌ [SubscriptionBloc] Error updating subscription: $e\n$st");
      emit(SubscriptionError("Failed to update subscription: $e"));
    }
  }

  void _onReset(SubscriptionReset event, Emitter<SubscriptionState> emit) {
    _userId = null;
    emit(SubscriptionInitial());
    print("🔄 [SubscriptionBloc] Reset done, userId cleared.");
  }

  String? get userId => _userId;
}
