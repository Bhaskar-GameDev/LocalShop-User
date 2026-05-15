import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../shared/models/order_model.dart';
import '../components/section_panel.dart';

class OrderTimelineCard extends StatelessWidget {
  const OrderTimelineCard({
    super.key,
    required this.status,
    this.showConnector = true,
  });

  final OrderStatus status;
  final bool showConnector;

  static const List<OrderStatus> _statuses = [
    OrderStatus.orderPlaced,
    OrderStatus.accepted,
    OrderStatus.preparing,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    final activeIndex = _statuses.indexOf(status);
    return SectionPanel(
      child: Column(
        children: [
          for (var i = 0; i < _statuses.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: i <= activeIndex ? AppColors.brand : AppColors.border,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (i != _statuses.length - 1 && showConnector)
                      Container(
                        width: 2,
                        height: 34,
                        color: i < activeIndex ? AppColors.brand : AppColors.border,
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Text(
                      AppFormatters.orderStatus(_statuses[i]),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: i <= activeIndex ? AppColors.ink : AppColors.muted,
                            fontWeight: i == activeIndex ? FontWeight.w700 : FontWeight.w500,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
