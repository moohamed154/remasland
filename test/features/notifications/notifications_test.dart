import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/notification_badge_cubit.dart';
import 'package:remas_land/core/theme/app_theme.dart';
import 'package:remas_land/features/notifications/domain/entities/app_notification.dart';
import 'package:remas_land/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:remas_land/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:remas_land/features/notifications/presentation/cubit/notifications_state.dart';
import 'package:remas_land/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

class _MockNotificationsRepository extends Mock
    implements NotificationsRepository;

void main() {
  late _MockNotificationsRepository repository;
  late NotificationBadgeCubit badgeCubit;

  final sampleNotifications = <AppNotification>[
    AppNotification(
      id: 'n1',
      type: NotificationType.order,
      titleEn: 'Order confirmed',
      titleAr: 'تم تأكيد طلبك',
      bodyEn: 'Your milk is on the way.',
      bodyAr: 'حليب ريماس في الطريق إليك.',
      actionRoute: '/profile/orders',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    AppNotification(
      id: 'n2',
      type: NotificationType.offer,
      titleEn: 'Weekly offers',
      titleAr: 'عروض الأسبوع',
      bodyEn: 'Save up to 40 EGP.',
      bodyAr: 'وفر لحد 40 ج.م.',
      actionRoute: '/categories/offers',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  setUp(() {
    repository = _MockNotificationsRepository();
    badgeCubit = NotificationBadgeCubit();
  });

  tearDown(() async {
    await badgeCubit.close();
  });

  test('NotificationsCubit loads, filters, marks read, deletes, and syncs live badge count', () async {
    when(
      () => repository.fetchNotifications(
        forceRefresh: any(named: 'forceRefresh'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => Success<({List<AppNotification> items, int unreadCount})>((
        items: sampleNotifications,
        unreadCount: 1,
      )),
    );
    when(() => repository.markAsRead('n1'))
        .thenAnswer((_) async => const Success<int>(0));
    when(() => repository.deleteNotification('n2'))
        .thenAnswer((_) async => const Success<int>(0));

    final cubit = NotificationsCubit(
      repository: repository,
      badgeCubit: badgeCubit,
    );
    addTearDown(cubit.close);

    await cubit.loadNotifications();
    expect(cubit.state.status, NotificationsStatus.success);
    expect(cubit.state.items.length, 2);
    expect(badgeCubit.state, 1);

    cubit.setFilter(NotificationsFilter.unread);
    expect(cubit.state.visibleItems.length, 1);

    await cubit.markAsRead('n1');
    expect(cubit.state.unreadCount, 0);
    expect(badgeCubit.state, 0);
    expect(cubit.state.visibleItems, isEmpty);

    cubit.setFilter(NotificationsFilter.all);
    await cubit.deleteNotification('n2');
    expect(cubit.state.items.length, 1);
  });

  test('NotificationsCubit supports multi-select, markSelectedAsRead, and deleteSelected', () async {
    when(
      () => repository.fetchNotifications(
        forceRefresh: any(named: 'forceRefresh'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => Success<({List<AppNotification> items, int unreadCount})>((
        items: sampleNotifications,
        unreadCount: 1,
      )),
    );
    when(() => repository.markAsRead('n1'))
        .thenAnswer((_) async => const Success<int>(0));
    when(() => repository.deleteNotification(any()))
        .thenAnswer((_) async => const Success<int>(0));

    final cubit = NotificationsCubit(
      repository: repository,
      badgeCubit: badgeCubit,
    );
    addTearDown(cubit.close);

    await cubit.loadNotifications();
    cubit.toggleSelect('n1');
    expect(cubit.state.isSelectionMode, isTrue);
    expect(cubit.state.selectedIds, <String>{'n1'});

    await cubit.markSelectedAsRead();
    expect(cubit.state.isSelectionMode, isFalse);
    expect(cubit.state.unreadCount, 0);
    expect(badgeCubit.state, 0);

    cubit.toggleSelectAllVisible();
    expect(cubit.state.selectedIds.length, 2);
    await cubit.deleteSelected();
    expect(cubit.state.items, isEmpty);
  });

  testWidgets(
    'NotificationsScreen renders in Dark AR (RTL) and marks all read cleanly',
    (tester) async {
      when(
        () => repository.fetchNotifications(
          forceRefresh: any(named: 'forceRefresh'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => Success<({List<AppNotification> items, int unreadCount})>((
          items: sampleNotifications,
          unreadCount: 1,
        )),
      );
      when(() => repository.markAllAsRead())
          .thenAnswer((_) async => const Success<int>(0));

      final cubit = NotificationsCubit(
        repository: repository,
        badgeCubit: badgeCubit,
      );
      addTearDown(cubit.close);
      await cubit.loadNotifications();

      await tester.pumpWidget(
        BlocProvider<NotificationsCubit>.value(
          value: cubit,
          child: MaterialApp(
            locale: const Locale('ar'),
            themeMode: ThemeMode.dark,
            theme: AppTheme.light(const Locale('ar')),
            darkTheme: AppTheme.dark(const Locale('ar')),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: const NotificationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الإشعارات'), findsOneWidget);
      expect(find.text('تم تأكيد طلبك'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('notifications_mark_all_read_btn')),
      );
      await tester.pumpAndSettle();
      expect(badgeCubit.state, 0);
    },
  );
}
