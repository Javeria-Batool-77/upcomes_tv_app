// lib/screens/subscriptionDetailScreen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:upcomes_tv_app/blocs/subscription_bloc/subscription_bloc.dart';
import 'package:upcomes_tv_app/screens/planScreen.dart';
import 'package:upcomes_tv_app/screens/Login_Signup/loginScreen.dart';
import 'package:upcomes_tv_app/services/auth_service/auth_service.dart';

class SubscriptionDetailScreen extends StatelessWidget {
  const SubscriptionDetailScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Subscription"),
        leading: const BackButton(),
      ),
      body: BlocConsumer<SubscriptionBloc, SubscriptionState>(
        listener: (context, state) async {
          print('Listener received state: $state');
          if (state is SubscriptionCancelled) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            // Reset SubscriptionBloc after logout
            context.read<SubscriptionBloc>().add(SubscriptionReset());
            await AuthService().logout();
            Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          } else if (state is SubscriptionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          print('Builder is building for state: $state');
          if (state is SubscriptionLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SubscriptionError) {
            print('Displaying SubscriptionError: ${state.error}');
            return Center(child: Text(state.error));
          }

          if (state is SubscriptionLoaded) {
            print('SubscriptionLoaded state. Subscription data: ${state.subscription}');
            final sub = state.subscription;
            final plan = sub["package"] ?? {};
            final status = sub["status"] ?? "unknown";
            final startDate = _parseDate(sub["start_date"]);
            final endDate = _parseDate(sub["end_date"]);
            final isTrial = (plan["interval"] == "trial");

            int remainingDays = 0;
            if (isTrial && endDate != null) {
              remainingDays = endDate.difference(DateTime.now()).inDays + 1;
            }

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: mq.width * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: mq.height * 0.02),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(mq.width * 0.06),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isTrial
                            ? [
                                Theme.of(context).colorScheme.primary,
                                Theme.of(context).colorScheme.primary.withOpacity(0.8),
                              ]
                            : [
                                Theme.of(context).cardTheme.color!,
                                Theme.of(context).cardTheme.color!,
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTrial ? "Free Trial Active" : "Current Plan",
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: isTrial
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        SizedBox(height: mq.height * 0.01),
                        isTrial
                            ? Text(
                                "Your trial ends in $remainingDays days.",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: Theme.of(context).colorScheme.onPrimary,
                                    ),
                              )
                            : Text(
                                endDate != null
                                    ? "Your plan will renew on ${DateFormat('MMM dd, yyyy').format(endDate)}"
                                    : "Your plan is active",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                              ),
                      ],
                    ),
                  ),
                  SizedBox(height: mq.height * 0.04),
                  Text("Plan Details",
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  SizedBox(height: mq.height * 0.02),
                  Container(
                    padding: EdgeInsets.all(mq.width * 0.05),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow(
                          context,
                          "Plan Name",
                          plan["name"] ?? "N/A",
                        ),
                        _buildDetailRow(
                          context,
                          "Amount",
                          plan["price"] != null
                              ? "\$${plan["price"]}"
                              : (isTrial ? "Free" : "N/A"),
                        ),
                        if (startDate != null)
                          _buildDetailRow(
                            context,
                            "Start Date",
                            DateFormat('MMM dd, yyyy').format(startDate),
                          ),
                        if (endDate != null)
                          _buildDetailRow(
                            context,
                            isTrial ? "Trial End Date" : "Renewal Date",
                            DateFormat('MMM dd, yyyy').format(endDate),
                          ),
                        _buildDetailRow(
                          context,
                          "Status",
                          status,
                          valueColor: status == "active"
                              ? Colors.green
                              : Colors.redAccent,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: mq.height * 0.04),
                  Row(
                    children: [
                      if (!isTrial)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _showCancelSubscriptionDialog(
                              context,
                              sub["_id"],
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                              side: const BorderSide(color: Colors.redAccent),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text("Cancel Subscription"),
                          ),
                        ),
                      if (!isTrial) SizedBox(width: mq.width * 0.04),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final userId =
                                context.read<SubscriptionBloc>().userId;

                            if (userId != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PlanScreen(
                                    userId: userId,
                                  ),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "User ID not available. Please reload.",
                                  ),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                          ),
                          child: Text(
                            isTrial ? "Upgrade Now" : "Update Plan",
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }

          if (state is SubscriptionEmpty) {
            print('Displaying SubscriptionEmpty state.');
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "You do not have an active subscription.",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      final userId = context.read<SubscriptionBloc>().userId;
                      if (userId != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlanScreen(
                              userId: userId,
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text("Browse Plans"),
                  ),
                ],
              ),
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text(value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: valueColor ??
                      Theme.of(context).textTheme.bodyLarge?.color)),
        ],
      ),
    );
  }

  void _showCancelSubscriptionDialog(BuildContext context, String subId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Cancel Subscription"),
        content: const Text(
            "Are you sure you want to cancel your subscription? This cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("No"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<SubscriptionBloc>().add(CancelSubscription(subId));
            },
            child: const Text("Yes, Cancel"),
          ),
        ],
      ),
    );
  }

  DateTime? _parseDate(dynamic dateStr) {
    if (dateStr == null) return null;
    try {
      return DateTime.parse(dateStr).toLocal();
    } catch (_) {
      return null;
    }
  }
}
