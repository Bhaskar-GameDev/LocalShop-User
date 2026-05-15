const List<Map<String, dynamic>> mockOrderData = [
  {
    'id': 'LS-2048',
    'vendorId': 'vendor_1',
    'items': [
      {'productId': 'product_3', 'quantity': 2},
      {'productId': 'product_13', 'quantity': 1},
    ],
    'subtotal': 797,
    'savings': 58,
    'deliveryFee': 0,
    'status': 'outForDelivery',
    'placedAt': '2026-05-14T19:10:00',
    'etaMinutes': 11,
    'addressLabel': 'Home',
    'paymentLabel': 'UPI *** 6132',
  },
  {
    'id': 'LS-2036',
    'vendorId': 'vendor_3',
    'items': [
      {'productId': 'product_6', 'quantity': 1},
    ],
    'subtotal': 399,
    'savings': 50,
    'deliveryFee': 39,
    'status': 'delivered',
    'placedAt': '2026-05-13T11:42:00',
    'etaMinutes': 0,
    'addressLabel': 'Office',
    'paymentLabel': 'Cash on delivery',
  },
];
