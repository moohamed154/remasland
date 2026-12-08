/// Centralized GoRouter route paths.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/';
  static const String categories = '/categories';
  static const String categoryProducts = '/categories/:categoryKey';
  static const String productDetails = '/product/:productId';
  static const String cart = '/cart';
  static const String chatbot = '/chatbot';
  static const String wishlist = '/wishlist';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String myOrders = '/profile/orders';
  static const String deliveryAddresses = '/profile/addresses';
  static const String paymentMethods = '/profile/payment-methods';
  static const String helpSupport = '/profile/help-support';
  static const String notifications = '/notifications';
  static const String payment = '/payment';
  static const String orderSuccess = '/order-success/:orderId';

  static String categoryProductsPath(String categoryKey) =>
      '/categories/$categoryKey';
  static String productDetailsPath(String productId) => '/product/$productId';
  static String orderSuccessPath(String orderId) => '/order-success/$orderId';
}
