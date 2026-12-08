/// Centralized API endpoint paths. Never scatter raw URL strings in features.
abstract final class ApiEndpoints {
  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String profile = '/auth/me';

  // Home & Catalog
  static const String homeFeatured = '/home/featured';
  static const String categories = '/categories';
  static String categoryProducts(String key) => '/categories/$key/products';
  static String productDetails(String id) => '/products/$id';

  // Cart
  static const String cart = '/cart';
  static const String cartItems = '/cart/items';
  static String cartItem(String id) => '/cart/items/$id';

  // Wishlist
  static const String wishlist = '/wishlist';
  static const String wishlistToggle = '/wishlist/toggle';
  static String wishlistItem(String id) => '/wishlist/$id';
  static const String wishlistMoveAllToCart = '/wishlist/move-all-to-cart';

  // Orders & Checkout
  static const String orders = '/orders';
  static String orderById(String id) => '/orders/$id';
  static const String validateCoupon = '/orders/validate-coupon';

  // User Profile
  static const String userProfile = '/profile';

  // Notifications
  static const String notifications = '/notifications';
  static const String notificationsReadAll = '/notifications/read-all';
  static String notificationMarkRead(String id) => '/notifications/$id/read';
  static String notificationById(String id) => '/notifications/$id';

  // Chatbot
  static const String chatbotMessages = '/chatbot/messages';

  /// Endpoints excluded from automatic 401 session-expiration interception.
  static const Set<String> authExcludedPaths = <String>{
    login,
    register,
    forgotPassword,
    resetPassword,
    refreshToken,
  };
}
