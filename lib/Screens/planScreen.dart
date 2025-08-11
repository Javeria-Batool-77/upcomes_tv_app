// lib/screens/Login_Signup/planScreen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/widgets/cards/plan_card.dart';
import 'package:upcomes_tv_app/main.dart';
import 'package:upcomes_tv_app/Screens/mainScreen.dart';
import 'package:upcomes_tv_app/models/plan_model.dart';
import 'package:upcomes_tv_app/blocs/plan_bloc/plan_bloc.dart';
import 'package:upcomes_tv_app/blocs/plan_bloc/plan_event.dart';
import 'package:upcomes_tv_app/blocs/plan_bloc/plan_state.dart';
import 'package:upcomes_tv_app/services/payment_service.dart';
import 'package:upcomes_tv_app/services/auth_service/profile_service.dart';
import 'package:url_launcher/url_launcher.dart';

// Make PlanScreen a stateful widget to manage the app lifecycle listener
class PlanScreen extends StatefulWidget {
  final String userId;
  final bool checkSubscriptionOnLoad;
  const PlanScreen({super.key, required this.userId, this.checkSubscriptionOnLoad = false,});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    // Add a listener to the app's lifecycle
    WidgetsBinding.instance.addObserver(this);
    // Only check subscription when coming from Login flow
    if (widget.checkSubscriptionOnLoad) {
      _checkSubscription();
    }
  }

  @override
  void dispose() {
    // Remove the listener to prevent memory leaks
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Listen for app lifecycle changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // App has returned from the background (e.g., from a browser)
      debugPrint("✅ App resumed. Checking subscription status...");
      _checkSubscription();
    }
  }

  Future<void> _checkSubscription() async {
    try {
      final sub = await PaymentService().getActiveSubscription(widget.userId);
      final userProfile = await ProfileService().getProfile();
      final isSubscribed = userProfile?['is_subscribed'] == true;
      if (sub != null && sub['status'] == 'active' && isSubscribed) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainScreen()),
          );
        }
      } else {
        debugPrint(
            "❌ Subscription check failed. Active: ${sub?['status']}, is_subscribed: $isSubscribed");
      }
    } catch (e) {
      debugPrint("❌ Failed to check subscription: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: mq.width * 0.04),
            child: Image.asset(
              'assets/images/adaptive_logo_icon.png',
              height: mq.height * 0.06,
              width: mq.width * 0.14,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
      body: BlocProvider(
        create: (context) {
          final bloc = PlanBloc(
            paymentService: PaymentService(),
            userId: widget.userId, // Use widget.userId here
          );
          bloc.add(LoadPlans());
          return bloc;
        },
        child: BlocConsumer<PlanBloc, PlanState>(
          listener: (context, state) async {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            if (state.checkoutUrl != null) {
              final url = Uri.parse(state.checkoutUrl!);
              try {
                // ✅ We'll launch the URL and rely on the lifecycle listener
                await launchUrl(url, mode: LaunchMode.externalApplication);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        "Payment page opened. Complete payment to activate subscription."),
                  ),
                );
                // Remove the unreliable Future.delayed call
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Failed to open checkout: $e")),
                );
              }
            }
            if (state.status == PlanStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage ?? 'An error occurred.'),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.status == PlanStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == PlanStatus.failure && state.plans.isEmpty) {
              return Center(
                child: Text(
                  state.errorMessage ?? 'Failed to load plans',
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                ),
              );
            }
            if (state.plans.isEmpty) {
              return const Center(
                child: Text(
                  'No plans available',
                  style: TextStyle(fontSize: 16),
                ),
              );
            }
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: mq.width * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: mq.height * 0.02),
                  const Center(
                    child: Text(
                      'Choose a Plan That\'s Right For You',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: mq.height * 0.01),
                  const Center(
                    child: Text(
                      'Start with a Free Trial, No Credit Card Required.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                  SizedBox(height: mq.height * 0.03),
                  Column(
                    children: state.plans.asMap().entries.map((entry) {
                      int index = entry.key;
                      Plan plan = entry.value;
                      return PlanCard(
                        key: ValueKey(plan.id),
                        plan: plan,
                        isSelected: state.selectedIndex == index,
                        onTap: () {
                          context.read<PlanBloc>().add(PlanSelected(index));
                        },
                      );
                    }).toList(),
                  ),
                  SizedBox(height: mq.height * 0.03),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: SizedBox(
                      width: mq.width * 0.35,
                      height: mq.height * 0.06,
                      child: BlocBuilder<PlanBloc, PlanState>(
                        builder: (context, state) {
                          final bool isLoading = state.status == PlanStatus.loading;
                          return ElevatedButton(
                            onPressed: state.selectedIndex != null && !isLoading
                                ? () {
                                    context
                                        .read<PlanBloc>()
                                        .add(const SubscriptionConfirmed());
                                  }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(mq.width * 0.08),
                              ),
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator()
                                : const Text(
                                    'Next',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: mq.height * 0.06),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}