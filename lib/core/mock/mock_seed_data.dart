import '../../shared/models/app_notification.dart';
import '../../shared/models/category.dart';
import '../../shared/models/commerce_offer.dart';
import '../../shared/models/order_model.dart';
import '../../shared/models/product.dart';
import '../../shared/models/profile.dart';
import '../../shared/models/vendor.dart';
import 'mock_categories.dart';
import 'mock_notifications.dart';
import 'mock_offers.dart';
import 'mock_orders.dart';
import 'mock_products.dart';
import 'mock_profile.dart';
import 'mock_vendors.dart';

final List<Category> mockCategories = mockCategoryData
    .map((item) => Category.fromJson(item))
    .toList(growable: false);

final List<Vendor> mockVendors = mockVendorData
    .map((item) => Vendor.fromJson(item))
    .toList(growable: false);

final List<Product> mockProducts = mockProductData
    .map((item) => Product.fromJson(item))
    .toList(growable: false);

final List<CommerceOffer> mockOffers = mockOfferData
    .map((item) => CommerceOffer.fromJson(item))
    .toList(growable: false);

final List<OrderModel> mockOrders = mockOrderData
    .map((item) => OrderModel.fromJson(item))
    .toList(growable: false);

final List<AppNotificationModel> mockNotifications = mockNotificationData
    .map((item) => AppNotificationModel.fromJson(item))
    .toList(growable: false);

final UserProfile mockUserProfile = UserProfile.fromJson(mockUserProfileData);
