import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/session/session_cubit.dart';
import 'package:remas_land/core/storage/secure_storage.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';
import 'package:remas_land/features/profile/domain/repositories/profile_repository.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_state.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

class _MockSecureStorage extends Mock implements SecureStorage;

void main() {
  late _MockProfileRepository repository;
  late _MockSecureStorage secureStorage;
  late SessionCubit sessionCubit;

  setUp(() async {
    repository = _MockProfileRepository();
    secureStorage = _MockSecureStorage();
    when(() => secureStorage.readAccessToken())
        .thenAnswer((_) async => 'token');
    when(() => secureStorage.clearAll()).thenAnswer((_) async {});
    sessionCubit = SessionCubit(secureStorage);
    await sessionCubit.checkSession();
  });

  tearDown(() async {
    await sessionCubit.close();
  });

  test(
    'ProfileCubit loads profile, updates name, and signs out cleanly',
    () async {
      const initial = UserProfile(
        id: 1,
        name: 'Mohamed Ahmed',
        email: 'demo@remasland.com',
        phone: '01012345678',
        points: 350,
        ordersCount: 2,
        wishlistCount: 5,
        addressLabel: 'Home',
        addressLine: 'New Cairo',
      );
      const updated = UserProfile(
        id: 1,
        name: 'Ahmed Ali',
        email: 'demo@remasland.com',
        phone: '01099999999',
        points: 350,
        ordersCount: 2,
        wishlistCount: 5,
        addressLabel: 'Home',
        addressLine: 'New Cairo',
      );

      when(
        () => repository.fetchProfile(cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) async => const Success<UserProfile>(initial));

      when(
        () => repository.updateProfile(
          name: 'Ahmed Ali',
          phone: '01099999999',
          addressLabel: any(named: 'addressLabel'),
          addressLine: any(named: 'addressLine'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => const Success<UserProfile>(updated));

      when(() => repository.logout())
          .thenAnswer((_) async => const Success<void>(null));

      final cubit = ProfileCubit(
        repository: repository,
        sessionCubit: sessionCubit,
      );
      addTearDown(cubit.close);

      await cubit.loadProfile();
      expect(cubit.state.status, ProfileStatus.success);
      expect(cubit.state.profile?.name, 'Mohamed Ahmed');

      final ok = await cubit.updateProfile(
        name: 'Ahmed Ali',
        phone: '01099999999',
      );
      expect(ok, isTrue);
      expect(cubit.state.profile?.name, 'Ahmed Ali');

      await cubit.signOut();
      expect(sessionCubit.state.isAuthenticated, isFalse);
    },
  );

  test(
    'ProfileCubit updates and removes profile avatarBase64 cleanly',
    () async {
      const withAvatar = UserProfile(
        id: 1,
        name: 'Mohamed Ahmed',
        email: 'demo@remasland.com',
        phone: '01012345678',
        points: 350,
        ordersCount: 2,
        wishlistCount: 5,
        addressLabel: 'Home',
        addressLine: 'New Cairo',
        avatarBase64: 'ZmFrZV9pbWFnZV9ieXRlcw==',
      );
      const cleared = UserProfile(
        id: 1,
        name: 'Mohamed Ahmed',
        email: 'demo@remasland.com',
        phone: '01012345678',
        points: 350,
        ordersCount: 2,
        wishlistCount: 5,
        addressLabel: 'Home',
        addressLine: 'New Cairo',
      );

      when(
        () => repository.updateProfile(
          avatarBase64: 'ZmFrZV9pbWFnZV9ieXRlcw==',
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => const Success<UserProfile>(withAvatar));

      when(
        () => repository.updateProfile(
          removeAvatar: true,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => const Success<UserProfile>(cleared));

      final cubit = ProfileCubit(
        repository: repository,
        sessionCubit: sessionCubit,
      );
      addTearDown(cubit.close);

      final added = await cubit.updateProfile(
        avatarBase64: 'ZmFrZV9pbWFnZV9ieXRlcw==',
      );
      expect(added, isTrue);
      expect(cubit.state.profile?.hasAvatar, isTrue);

      final removed = await cubit.updateProfile(removeAvatar: true);
      expect(removed, isTrue);
      expect(cubit.state.profile?.hasAvatar, isFalse);
    },
  );

  test('ProfileCubit forwards updated email to repository', () async {
    const updated = UserProfile(
      id: 1,
      name: 'Mohamed Ahmed',
      email: 'mostafa@remasland.com',
      phone: '01012345678',
      points: 350,
      ordersCount: 2,
      wishlistCount: 5,
      addressLabel: 'Home',
      addressLine: 'New Cairo',
    );

    when(
      () => repository.updateProfile(
        email: 'mostafa@remasland.com',
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => const Success<UserProfile>(updated));

    final cubit = ProfileCubit(
      repository: repository,
      sessionCubit: sessionCubit,
    );
    addTearDown(cubit.close);

    final ok = await cubit.updateProfile(email: 'mostafa@remasland.com');
    expect(ok, isTrue);
    expect(cubit.state.profile?.email, 'mostafa@remasland.com');
  });

  test('ProfileCubit forwards gender and birthDate to repository', () async {
    const updated = UserProfile(
      id: 1,
      name: 'Mostafa Tarek',
      email: 'mostafa@remasland.com',
      phone: '01012345678',
      points: 350,
      ordersCount: 2,
      wishlistCount: 5,
      addressLabel: 'Home',
      addressLine: 'New Cairo',
      gender: ProfileGender.male,
      birthDate: '1999-04-12',
    );

    when(
      () => repository.updateProfile(
        name: 'Mostafa Tarek',
        phone: '01012345678',
        email: 'mostafa@remasland.com',
        addressLine: 'New Cairo',
        gender: ProfileGender.male,
        birthDate: '1999-04-12',
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => const Success<UserProfile>(updated));

    final cubit = ProfileCubit(
      repository: repository,
      sessionCubit: sessionCubit,
    );
    addTearDown(cubit.close);

    final ok = await cubit.updateProfile(
      name: 'Mostafa Tarek',
      phone: '01012345678',
      email: 'mostafa@remasland.com',
      addressLine: 'New Cairo',
      gender: ProfileGender.male,
      birthDate: '1999-04-12',
    );
    expect(ok, isTrue);
    expect(cubit.state.profile?.gender, ProfileGender.male);
    expect(cubit.state.profile?.birthDate, '1999-04-12');
  });
}
