/// Centralized asset paths matching downloaded Figma assets.
/// Never hardcode raw asset strings inside UI widgets.
abstract final class AppAssets {
  // Brand & Product Images
  static const String logo = 'assets/images/remas_land_logo.png';
  static const String catHeroDairy = 'assets/images/cat_hero_dairy.png';
  static const String catFreshMilk = 'assets/images/cat_fresh_milk.png';
  static const String catYogurt = 'assets/images/cat_yogurt.png';
  static const String catButterGhee = 'assets/images/cat_butter_ghee.png';
  static const String catJuices = 'assets/images/cat_juices.png';
  static const String prodFetaCheese = 'assets/images/prod_feta_cheese.png';
  static const String prodBaladiButter = 'assets/images/prod_baladi_butter.png';
  static const String prodBaramiliCheese =
      'assets/images/prod_baramili_cheese.png';
  static const String prodPasteurizedMilk =
      'assets/images/prod_pasteurized_milk.png';
  static const String prodBaladiGhee = 'assets/images/prod_baladi_ghee.png';
  static const String prodNaturalYogurt =
      'assets/images/prod_natural_yogurt.png';
  static const String prodBaladiCream = 'assets/images/prod_baladi_cream.png';

  // Brand & Background SVGs
  static const String splashUnderlineLight =
      'assets/icons/splash_underline_light.svg';
  static const String splashUnderlineDark =
      'assets/icons/splash_underline_dark.svg';
  static const String loginWaveLight = 'assets/icons/login_wave_light.svg';
  static const String loginWaveDark = 'assets/icons/login_wave_dark.svg';

  // Form & Common Action Icons (SVG)
  static const String icUser = 'assets/icons/ic_user.svg';
  static const String icLock = 'assets/icons/ic_lock.svg';
  static const String icEye = 'assets/icons/ic_eye.svg';
  static const String icArrowForward = 'assets/icons/ic_arrow_forward.svg';
  static const String icBell = 'assets/icons/ic_bell.svg';
  static const String icSearch = 'assets/icons/ic_search.svg';
  static const String icFilter = 'assets/icons/ic_filter.svg';
  static const String icLeaf = 'assets/icons/ic_leaf.svg';

  // Social Brand Icons (SVG)
  static const String icGoogle = 'assets/icons/ic_google.svg';
  static const String icAppleLight = 'assets/icons/ic_apple_light.svg';
  static const String icAppleDark = 'assets/icons/ic_apple_dark.svg';
  static const String icFacebook = 'assets/icons/ic_facebook.svg';

  // Home Quick Actions & Delivery Icons (SVG)
  static const String icQaFreshDaily = 'assets/icons/ic_qa_fresh_daily.svg';
  static const String icQaOffers = 'assets/icons/ic_qa_offers.svg';
  static const String icQaTopRated = 'assets/icons/ic_qa_top_rated.svg';
  static const String icQaBox = 'assets/icons/ic_qa_box.svg';
  static const String icDeliveryTruck = 'assets/icons/ic_delivery_truck.svg';

  // Home Category Tiles (SVG)
  static const String icTileMilk = 'assets/icons/ic_tile_milk.svg';
  static const String icTileCheese = 'assets/icons/ic_tile_cheese.svg';
  static const String icTileButter = 'assets/icons/ic_tile_butter.svg';
  static const String icTileYogurt = 'assets/icons/ic_tile_yogurt.svg';

  // Categories Grid Icons (SVG)
  static const String icCatMilkDrop = 'assets/icons/ic_cat_milk_drop.svg';
  static const String icCatCheese = 'assets/icons/ic_cat_cheese.svg';
  static const String icCatYogurtBowl = 'assets/icons/ic_cat_yogurt_bowl.svg';
  static const String icCatCream = 'assets/icons/ic_cat_cream.svg';
  static const String icCatJuices = 'assets/icons/ic_cat_juices.svg';
  static const String icCatSavings = 'assets/icons/ic_cat_savings.svg';

  // Bottom Navigation Icons (SVG)
  static const String icNavHome = 'assets/icons/ic_nav_home.svg';
  static const String icNavCategories = 'assets/icons/ic_nav_categories.svg';
  static const String icNavCart = 'assets/icons/ic_nav_cart.svg';
  static const String icNavChatbot = 'assets/icons/ic_nav_chatbot.svg';
  static const String icNavWishlist = 'assets/icons/ic_nav_wishlist.svg';
  static const String icNavProfile = 'assets/icons/ic_nav_profile.svg';

  /// Maps API asset keys (`catFreshMilk`, `icCatCheese`, etc.) to local asset paths.
  static String? resolveKey(String? key) {
    return switch (key) {
      'catHeroDairy' => catHeroDairy,
      'catFreshMilk' => catFreshMilk,
      'catYogurt' => catYogurt,
      'catButterGhee' => catButterGhee,
      'catJuices' => catJuices,
      'prodFetaCheese' => prodFetaCheese,
      'prodBaladiButter' => prodBaladiButter,
      'prodBaramiliCheese' => prodBaramiliCheese,
      'prodPasteurizedMilk' => prodPasteurizedMilk,
      'prodBaladiGhee' => prodBaladiGhee,
      'prodNaturalYogurt' => prodNaturalYogurt,
      'prodBaladiCream' => prodBaladiCream,
      'icCatMilkDrop' => icCatMilkDrop,
      'icCatCheese' => icCatCheese,
      'icCatYogurtBowl' => icCatYogurtBowl,
      'icCatCream' => icCatCream,
      'icCatJuices' => icCatJuices,
      'icCatSavings' => icCatSavings,
      _ => null,
    };
  }
}
