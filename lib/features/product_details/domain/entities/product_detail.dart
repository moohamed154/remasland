import 'package:equatable/equatable.dart';

/// Compact related product item shown on the Product Details screen.
class RelatedProduct extends Equatable {
  const RelatedProduct({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.subtitleEn,
    required this.subtitleAr,
    required this.price,
    required this.rating,
    required this.imageAsset,
    this.oldPrice,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String subtitleEn;
  final String subtitleAr;
  final int price;
  final int? oldPrice;
  final double rating;
  final String imageAsset;

  String localizedName(String lang) => lang == 'ar' ? nameAr : nameEn;

  String localizedSubtitle(String lang) =>
      lang == 'ar' ? subtitleAr : subtitleEn;

  @override
  List<Object?> get props => <Object?>[
    id,
    nameEn,
    nameAr,
    subtitleEn,
    subtitleAr,
    price,
    oldPrice,
    rating,
    imageAsset,
  ];
}

/// Full dairy product details entity for the Product Details screen.
class ProductDetail extends Equatable {
  const ProductDetail({
    required this.id,
    required this.categoryKey,
    required this.productKey,
    required this.sectionKey,
    required this.nameEn,
    required this.nameAr,
    required this.subtitleEn,
    required this.subtitleAr,
    required this.descriptionEn,
    required this.descriptionAr,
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
    this.related = const <RelatedProduct>[],
  });

  final String id;
  final String categoryKey;
  final String productKey;
  final String sectionKey;
  final String nameEn;
  final String nameAr;
  final String subtitleEn;
  final String subtitleAr;
  final String descriptionEn;
  final String descriptionAr;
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
  final List<RelatedProduct> related;

  /// Lightweight placeholder rendered inside `AppSkeletonizer` while loading.
  static const ProductDetail placeholder = ProductDetail(
    id: 'placeholder',
    categoryKey: 'freshMilk',
    productKey: 'fullCreamMilk',
    sectionKey: 'milk',
    nameEn: 'Remas Full Cream Milk 1L',
    nameAr: 'حليب ريماس كامل الدسم 1 لتر',
    subtitleEn: '100% Natural Pasteurized',
    subtitleAr: 'طبيعي مبستر 100%',
    descriptionEn: 'Freshly collected daily from Remas Land farms and delivered chilled straight to your doorstep.',
    descriptionAr:
        'يُجمع طازجاً يومياً من مزارع ريماس لاند ويصلك مبرداً حتى باب بيتك.',
    price: 42,
    badgeType: 'fresh',
    rating: 4.9,
    reviewCount: 210,
    imageKey: 'catFreshMilk',
    imageAsset: 'assets/images/cat_fresh_milk.png',
    related: <RelatedProduct>[
      RelatedProduct(
        id: 'rel_1',
        nameEn: 'Fresh Buffalo Milk 1L',
        nameAr: 'حليب جاموسي طازج 1 لتر',
        subtitleEn: 'Rich natural cream',
        subtitleAr: 'غني بالقشطة الفلاحي',
        price: 48,
        rating: 4.9,
        imageAsset: 'assets/images/prod_pasteurized_milk.png',
      ),
      RelatedProduct(
        id: 'rel_2',
        nameEn: 'Skimmed Milk 1L',
        nameAr: 'حليب خالي الدسم 1 لتر',
        subtitleEn: 'High calcium',
        subtitleAr: 'عالي الكالسيوم',
        price: 40,
        rating: 4.7,
        imageAsset: 'assets/images/cat_fresh_milk.png',
      ),
    ],
  );

  String localizedName(String lang) => lang == 'ar' ? nameAr : nameEn;

  String localizedSubtitle(String lang) =>
      lang == 'ar' ? subtitleAr : subtitleEn;

  String localizedDescription(String lang) =>
      lang == 'ar' ? descriptionAr : descriptionEn;

  ProductDetail copyWith({bool? isWishlisted, int? inCartQuantity}) {
    return ProductDetail(
      id: id,
      categoryKey: categoryKey,
      productKey: productKey,
      sectionKey: sectionKey,
      nameEn: nameEn,
      nameAr: nameAr,
      subtitleEn: subtitleEn,
      subtitleAr: subtitleAr,
      descriptionEn: descriptionEn,
      descriptionAr: descriptionAr,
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
      related: related,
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
    descriptionEn,
    descriptionAr,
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
    related,
  ];
}
