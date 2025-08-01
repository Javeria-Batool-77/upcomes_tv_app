// lib/widgets/cards/plan_card.dart

import 'package:flutter/material.dart';
import 'package:upcomes_tv_app/models/plan_model.dart';

class PlanCard extends StatelessWidget {
  final Plan plan;
  final bool isSelected;
  final VoidCallback? onTap;

  const PlanCard({
    super.key,
    required this.plan,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Size mq = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: mq.width * 0.9,
        margin: EdgeInsets.symmetric(vertical: mq.height * 0.01),
        padding: EdgeInsets.all(mq.width * 0.05),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(15),
          border: isSelected
              ? Border.all(color: Theme.of(context).colorScheme.primary, width: 3)
              : Border.all(
                  color: Theme.of(context).colorScheme.onSurface.withAlpha((255 * 0.2).round()),
                  width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // NEW: Add a "Free Trial" label for free plans
            if (plan.isFreeTrial)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Free Trial',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            SizedBox(height: mq.height * 0.01),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // MODIFIED: Conditional text for price or free trial
                Text(
                  plan.isFreeTrial
                      ? 'Free for ${plan.trialDurationDays} Days'
                      : '\$${plan.price.toStringAsFixed(2)} ${plan.period}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: mq.width * 0.07,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isSelected)
                  Container(
                    width: mq.width * 0.05,
                    height: mq.width * 0.05,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check,
                      color: Theme.of(context).colorScheme.onPrimary,
                      size: mq.width * 0.03,
                    ),
                  ),
              ],
            ),
            SizedBox(height: mq.height * 0.005),
            Text(
              plan.description,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
                fontSize: mq.width * 0.035,
              ),
            ),
            SizedBox(height: mq.height * 0.02),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: plan.features.map((feature) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: mq.height * 0.005),
                  child: Row(
                    children: [
                      Icon(
                        Icons.play_arrow,
                        color: Theme.of(context).colorScheme.primary,
                        size: mq.width * 0.04,
                      ),
                      SizedBox(width: mq.width * 0.02),
                      Flexible(
                        child: Text(
                          feature,
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                            fontSize: mq.width * 0.04,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: mq.height * 0.03),
            Center(
              child: Container(
                width: mq.width * 0.7,
                height: mq.height * 0.06,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(mq.width * 0.08),
                ),
                child: Center(
                  child: Text(
                    // MODIFIED: Conditional text for button
                    plan.isFreeTrial ? 'Start Free Trial' : 'Continue with ${plan.period == '/mo' ? 'Monthly' : 'Yearly'}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontSize: mq.width * 0.045,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}