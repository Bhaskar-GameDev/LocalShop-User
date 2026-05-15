const Map<String, dynamic> mockUserProfileData = {
  'id': 'user_1',
  'name': 'Aarav Mehta',
  'phone': '+91 98765 43210',
  'email': 'aarav.m@example.com',
  'city': 'Bengaluru',
  'loyaltyTier': 'Gold Resident',
  'rewardPoints': 1840,
  'addresses': [
    {
      'id': 'addr_home',
      'label': 'Home',
      'line1': '12th Main Road, Indiranagar',
      'landmark': 'Near CMH Metro',
      'isPrimary': true,
    },
    {
      'id': 'addr_office',
      'label': 'Office',
      'line1': 'Embassy Golf Links, Domlur',
      'landmark': 'Tower B reception',
      'isPrimary': false,
    },
  ],
  'paymentMethods': [
    {
      'id': 'pay_upi',
      'label': 'UPI',
      'subtitle': '*** 6132',
      'isDefault': true,
    },
    {
      'id': 'pay_cod',
      'label': 'Cash on delivery',
      'subtitle': 'Pay at doorstep',
      'isDefault': false,
    },
  ],
  'favoriteVendorIds': ['vendor_1', 'vendor_3', 'vendor_4'],
  'notificationPreferences': {
    'offers': true,
    'orders': true,
    'restocks': true,
    'nearbyDeals': false,
  },
  'selectedAddressId': 'addr_home',
  'selectedPaymentId': 'pay_upi',
};
