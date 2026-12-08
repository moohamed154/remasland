import 'package:equatable/equatable.dart';

/// Product belonging to a Remas Land dairy category.
class CategoryProduct extends Equatable {
  const CategoryProduct({
    required this.id,
    required this.categoryKey,
    required this.productKey,
    required this.sectionKey,
    required this.nameEn,
    required this.nameAr,
    required this.subtitleEn,
    required this.subtitleAr,
    required this.price,
    required this.badgeType,
    required this.rating,
    required this.reviewCount,
    required this.imageKey,
    required this.imageAsset,
    this.oldPrice,
    this.discountAmount,
    this.isWishlisted = false,
    this.inCartQuantity = 0,
  });

  final String id;
  final String categoryKey;
  final String productKey;
  final String sectionKey;
  final String nameEn;
  final String nameAr;
  final String subtitleEn;
  final String subtitleAr;
  final int price;
  final int? oldPrice;
  final int? discountAmount;
  final String badgeType;
  final double rating;
  final int reviewCount;
  final String imageKey;
  final String imageAsset;
  final bool isWishlisted;
  final int inCartQuantity;

  /// Lightweight placeholder used ONLY while loading inside `AppSkeletonizer`.
  static const CategoryProduct placeholder = CategoryProduct(
    id: 'placeholder',
    categoryKey: 'all',
    productKey: 'fullCreamMilk',
    sectionKey: 'milk',
    nameEn: 'Remas Full Cream Milk 1L',
    nameAr: 'حليب ريماس كامل الدسم',
    subtitleEn: '100% Natural Pasteurized',
    subtitleAr: 'طبيعي مبستر 100%',
    price: 42,
    badgeType: 'fresh',
    rating: 4.9,
    reviewCount: 120,
    imageKey: 'catFreshMilk',
    imageAsset: 'assets/images/cat_fresh_milk.png',
  );

  static const List<CategoryProduct> placeholders = <CategoryProduct>[
    placeholder,
    placeholder,
    placeholder,
    placeholder,
    placeholder,
    placeholder,
  ];

  String localizedName(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  String localizedSubtitle(String languageCode) =>
      languageCode == 'ar' ? subtitleAr : subtitleEn;

  CategoryProduct copyWith({bool? isWishlisted, int? inCartQuantity}) {
    return CategoryProduct(
      id: id,
      categoryKey: categoryKey,
      productKey: productKey,
      sectionKey: sectionKey,
      nameEn: nameEn,
      nameAr: nameAr,
      subtitleEn: subtitleEn,
      subtitleAr: subtitleAr,
      price: price,
      oldPrice: oldPrice,
      discountAmount: discountAmount,
      badgeType: badgeType,
      rating: rating,
      reviewCount: reviewCount,
      imageKey: imageKey,
      imageAsset: imageAsset,
      isWishlisted: isWishlisted ?? this.isWishlisted,
      inCartQuantity: inCartQuantity ?? this.inCartQuantity,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    categoryKey,
    productKey,
    sectionKey,
    nameEn,
    nameAr,
    subtitleEn,
    subtitleAr,
    price,
    oldPrice,
    discountAmount,
    badgeType,
    rating,
    reviewCount,
    imageKey,
    imageAsset,
    isWishlisted,
    inCartQuantity,
  ];
}
