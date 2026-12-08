import 'package:equatable/equatable.dart';

enum NotificationType { order, offer, delivery, system }

/// Pure Dart domain entity representing a single user notification.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    required this.isRead,
    required this.createdAt,
    this.actionRoute,
  });

  final String id;
  final NotificationType type;
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;
  final String? actionRoute;
  final bool isRead;
  final DateTime createdAt;

  String localizedTitle(String languageCode) =>
      languageCode == 'ar' ? titleAr : titleEn;

  String localizedBody(String languageCode) =>
      languageCode == 'ar' ? bodyAr : bodyEn;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      type: type,
      titleEn: titleEn,
      titleAr: titleAr,
      bodyEn: bodyEn,
      bodyAr: bodyAr,
      actionRoute: actionRoute,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  /// Lightweight placeholder items used by `AppSkeletonizer` while loading.
  static List<AppNotification> get placeholders {
    final now = DateTime.now();
    return <AppNotification>[
      AppNotification(
        id: 'placeholder_1',
        type: NotificationType.order,
        titleEn: 'Your dairy order is being prepared',
        titleAr: 'جاري تجهيز طلبك من ريماس لاند',
        bodyEn: 'Fresh farm milk and artisan feta are packed for delivery.',
        bodyAr: 'تم تجهيز الحليب الطازج والجبنة الفيتا في عبوات مبردة.',
        isRead: false,
        createdAt: now.subtract(const Duration(minutes: 15)),
      ),
      AppNotification(
        id: 'placeholder_2',
        type: NotificationType.offer,
        titleEn: 'Weekly Dairy Offers — Save up to 40 EGP',
        titleAr: 'عروض الأسبوع — وفر لحد 40 ج.م',
        bodyEn: 'Enjoy fresh discounts on Family Breakfast Value Boxes.',
        bodyAr: 'استمتع بخصومات الأسبوع على كراتين التوفير ومنتجات الألبان.',
        isRead: true,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'placeholder_3',
        type: NotificationType.delivery,
        titleEn: 'Free chilled delivery over 250 EGP',
        titleAr: 'توصيل مبرد مجاني للطلبات فوق 250 ج.م',
        bodyEn:
            'Qualifying orders receive free temperature-controlled delivery.',
        bodyAr: 'الطلبات المؤهلة تحصل على توصيل مبرد مجاني لباب البيت.',
        isRead: true,
        createdAt: now.subtract(const Duration(hours: 8)),
      ),
    ];
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    type,
    titleEn,
    titleAr,
    bodyEn,
    bodyAr,
    actionRoute,
    isRead,
    createdAt,
  ];
}
