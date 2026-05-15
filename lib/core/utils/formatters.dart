import 'package:intl/intl.dart';

import '../constants/app_constants.dart';
import '../../shared/models/order_model.dart';

abstract final class AppFormatters {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 0,
  );

  static String currency(num value) => _currency.format(value);

  static String distance(double km) => '${km.toStringAsFixed(1)} km';

  static String minutes(int minutes) => '$minutes mins';

  static String countdown(DateTime endsAt, DateTime now) {
    final remaining = endsAt.difference(now);
    if (remaining.isNegative) {
      return 'Ends soon';
    }
    final hours = remaining.inHours;
    final mins = remaining.inMinutes.remainder(60);
    return '${hours}h ${mins}m left';
  }

  static String dayMonth(DateTime date) => DateFormat('dd MMM').format(date);

  static String placedAt(DateTime date) =>
      DateFormat('dd MMM, hh:mm a').format(date);

  static String orderStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.orderPlaced:
        return 'Order placed';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.outForDelivery:
        return 'Out for delivery';
      case OrderStatus.delivered:
        return 'Delivered';
    }
  }
}
