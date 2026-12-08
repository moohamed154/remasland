import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_countries.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_back_button.dart';
import 'package:remas_land/core/widgets/app_button.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/core/widgets/country_picker_sheet.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_state.dart';

enum _EditPhotoAction { view, gallery, camera, remove }

/// Full-screen account customization & profile editing page.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  bool _hydrated = false;
  String? _draftAvatar;
  bool _avatarChanged = false;
  String? _nationalityCode;
  String? _birthDate;
  ProfileGender? _gender;
  bool _isSaving = false;
  String? _inlinePhotoError;

  @override
  void initState() {
    super.initState();
    final initial = context.read<ProfileCubit>().state.profile;
    if (initial != null) {
      _hydrateFrom(initial);
    }
  }

  void _hydrateFrom(UserProfile profile) {
    if (_hydrated) return;
    _hydrated = true;
    _nameCtrl.text = profile.name;
    _phoneCtrl.text = profile.phone;
    _emailCtrl.text = profile.email;
    _addressCtrl.text = profile.addressLine;
    _draftAvatar = profile.avatarBase64;
    _nationalityCode = profile.nationality;
    _birthDate = profile.birthDate;
    _gender = profile.gender;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  bool get _hasDraftPhoto => _draftAvatar != null && _draftAvatar!.isNotEmpty;

  Future<({String? base64, String? error})> _pickAvatarBase64(
    ImageSource source,
  ) async {
    final l10n = context.l10n;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 78,
      );
      if (picked == null) return (base64: null, error: null);
      final bytes = await picked.readAsBytes();
      if (bytes.isEmpty) {
        return (base64: null, error: l10n.profilePhotoPickFailed);
      }
      return (base64: base64Encode(bytes), error: null);
    } on MissingPluginException {
      return (base64: null, error: l10n.profilePhotoPickFailed);
    } on PlatformException {
      return (base64: null, error: l10n.profilePhotoPickFailed);
    } on Exception {
      return (base64: null, error: l10n.profilePhotoPickFailed);
    }
  }

  Future<void> _showPhotoPreview(String initials) {
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;
    Uint8List? bytes;
    if (_hasDraftPhoto) {
      try {
        bytes = base64Decode(_draftAvatar!);
      } on FormatException {
        bytes = null;
      }
    }

    return showDialog<void>(
      context: context,
      barrierColor: colorScheme.scrim.withValues(alpha: 0.85),
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(AppSpacing.lg),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 420,
                  maxHeight: 520,
                ),
                child: ClipRRect(
                  borderRadius: AppRadius.xlBorder,
                  child: ColoredBox(
                    color: colorScheme.surface,
                    child: bytes != null
                        ? InteractiveViewer(
                            maxScale: 4,
                            child: Image.memory(
                              bytes,
                              fit: BoxFit.contain,
                              gaplessPlayback: true,
                              errorBuilder: (_, _, _) => Padding(
                                padding: const EdgeInsets.all(AppSpacing.xxl),
                                child: _EditAvatarCircle(
                                  initials: initials,
                                  borderColor: colorScheme.primary,
                                  size: 140,
                                ),
                              ),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(AppSpacing.xxl),
                            child: _EditAvatarCircle(
                              initials: initials,
                              borderColor: colorScheme.primary,
                              size: 140,
                            ),
                          ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: AppSpacing.sm,
                end: AppSpacing.sm,
                child: Semantics(
                  button: true,
                  label: l10n.profileCancel,
                  child: Material(
                    color: colorScheme.surface.withValues(alpha: 0.9),
                    shape: const CircleBorder(),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: IconButton(
                        onPressed: () => Navigator.of(dialogCtx).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<_EditPhotoAction?> _showPhotoSourcePicker() {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return showModalBottomSheet<_EditPhotoAction>(
      context: context,
      useRootNavigator: true,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: appColors.cardBorder,
                      borderRadius: AppRadius.pillBorder,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _hasDraftPhoto
                      ? l10n.profileChangePhoto
                      : l10n.profileAddPhoto,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (_hasDraftPhoto)
                  ListTile(
                    leading: Icon(
                      Icons.visibility_outlined,
                      color: colorScheme.primary,
                    ),
                    title: Text(l10n.profileViewPhoto),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.mdBorder,
                    ),
                    onTap: () =>
                        Navigator.of(sheetCtx).pop(_EditPhotoAction.view),
                  ),
                ListTile(
                  leading: Icon(
                    Icons.photo_library_outlined,
                    color: colorScheme.primary,
                  ),
                  title: Text(l10n.profilePickGallery),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.mdBorder,
                  ),
                  onTap: () =>
                      Navigator.of(sheetCtx).pop(_EditPhotoAction.gallery),
                ),
                ListTile(
                  leading: Icon(
                    Icons.camera_alt_outlined,
                    color: colorScheme.primary,
                  ),
                  title: Text(l10n.profilePickCamera),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.mdBorder,
                  ),
                  onTap: () =>
                      Navigator.of(sheetCtx).pop(_EditPhotoAction.camera),
                ),
                if (_hasDraftPhoto)
                  ListTile(
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: colorScheme.error,
                    ),
                    title: Text(
                      l10n.profileRemovePhoto,
                      style: TextStyle(color: colorScheme.error),
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.mdBorder,
                    ),
                    onTap: () =>
                        Navigator.of(sheetCtx).pop(_EditPhotoAction.remove),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _choosePhoto(String initials) async {
    final action = await _showPhotoSourcePicker();
    if (action == null || !mounted) return;

    if (action == _EditPhotoAction.view && _hasDraftPhoto) {
      await _showPhotoPreview(initials);
      return;
    }

    if (action == _EditPhotoAction.remove) {
      setState(() {
        _draftAvatar = null;
        _avatarChanged = true;
        _inlinePhotoError = null;
      });
      return;
    }

    final source = action == _EditPhotoAction.camera
        ? ImageSource.camera
        : ImageSource.gallery;
    final result = await _pickAvatarBase64(source);
    if (!mounted) return;
    if (result.error != null) {
      setState(() => _inlinePhotoError = result.error);
      return;
    }
    if (result.base64 != null) {
      setState(() {
        _draftAvatar = result.base64;
        _avatarChanged = true;
        _inlinePhotoError = null;
      });
    }
  }

  Future<void> _pickNationality() async {
    final selected = await showCountryPickerSheet(
      context,
      selectedCode: _nationalityCode,
    );
    if (selected != null && mounted) {
      setState(() => _nationalityCode = selected.code);
    }
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    var initialDate = DateTime(now.year - 24, now.month, now.day);
    final raw = _birthDate;
    if (raw != null && raw.isNotEmpty) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) initialDate = parsed;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1930),
      lastDate: now,
    );
    if (picked != null && mounted) {
      final y = picked.year.toString().padLeft(4, '0');
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      setState(() => _birthDate = '$y-$m-$d');
    }
  }

  Future<void> _save(UserProfile profile) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final trimmedEmail = _emailCtrl.text.trim();
    final ok = await context.read<ProfileCubit>().updateProfile(
      name: _nameCtrl.text,
      phone: _phoneCtrl.text,
      email: trimmedEmail.isNotEmpty && trimmedEmail != profile.email
          ? trimmedEmail
          : null,
      addressLine: _addressCtrl.text.trim(),
      nationality: _nationalityCode,
      birthDate: _birthDate,
      gender: _gender,
      avatarBase64: _avatarChanged && _hasDraftPhoto ? _draftAvatar : null,
      removeAvatar: _avatarChanged && !_hasDraftPhoto,
    );
    if (!mounted) return;
    if (ok) {
      AppFeedback.showSuccess(context, context.l10n.profileUpdated);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.profile);
      }
    } else {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listenWhen: (prev, curr) =>
            prev.profile != curr.profile || prev.failure != curr.failure,
        listener: (context, state) {
          final loaded = state.profile;
          if (loaded != null && !_hydrated) {
            setState(() => _hydrateFrom(loaded));
          }
          final failure = state.failure;
          if (failure != null) {
            AppFeedback.showFailure(context, failure);
          }
        },
        builder: (context, state) {
          final isLoading =
              state.profile == null &&
              (state.status == ProfileStatus.initial ||
                  state.status == ProfileStatus.loading);
          final profile =
              state.profile ??
              const UserProfile(
                id: 0,
                name: 'Mohamed Ahmed',
                email: 'demo@remasland.com',
                phone: '01012345678',
                points: 350,
                ordersCount: 0,
                wishlistCount: 0,
                addressLabel: 'Home',
                addressLine: '5th Settlement, Al Narges, Villa 14, New Cairo',
              );

          final country = findCountryByValue(_nationalityCode);

          return Column(
            children: <Widget>[
              // Top Curved Brand Header with Back Button & Avatar Editor
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  MediaQuery.paddingOf(context).top + AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[appColors.bannerStart, appColors.bannerEnd],
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        AppBackButton(
                          key: const Key('edit_profile_back_btn'),
                          elevated: true,
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.profile);
                            }
                          },
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            l10n.profileEditTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: appColors.onBanner,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        _EditAvatarCircle(
                          initials: profile.initials,
                          avatarBase64: _draftAvatar,
                          size: 96,
                          borderColor: appColors.onBanner.withValues(
                            alpha: 0.45,
                          ),
                          onTap: () =>
                              unawaited(_choosePhoto(profile.initials)),
                        ),
                        PositionedDirectional(
                          bottom: 0,
                          end: 0,
                          child: Material(
                            color: colorScheme.primary,
                            shape: CircleBorder(
                              side: BorderSide(
                                color: appColors.onBanner,
                                width: 2,
                              ),
                            ),
                            child: InkWell(
                              key: const Key('edit_sheet_photo_badge'),
                              customBorder: const CircleBorder(),
                              onTap: () =>
                                  unawaited(_choosePhoto(profile.initials)),
                              child: SizedBox(
                                width: 32,
                                height: 32,
                                child: Icon(
                                  Icons.camera_alt_outlined,
                                  size: 16,
                                  color: appColors.onBanner,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: <Widget>[
                        if (_hasDraftPhoto)
                          _HeaderPhotoChip(
                            key: const Key('edit_sheet_view_photo_btn'),
                            icon: Icons.visibility_outlined,
                            label: l10n.profileViewPhoto,
                            onTap: () =>
                                unawaited(_showPhotoPreview(profile.initials)),
                          ),
                        _HeaderPhotoChip(
                          key: const Key('edit_sheet_change_photo_btn'),
                          icon: Icons.photo_camera_outlined,
                          label: _hasDraftPhoto
                              ? l10n.profileChangePhoto
                              : l10n.profileAddPhoto,
                          onTap: () =>
                              unawaited(_choosePhoto(profile.initials)),
                        ),
                        if (_hasDraftPhoto)
                          _HeaderPhotoChip(
                            key: const Key('edit_sheet_remove_photo_btn'),
                            icon: Icons.delete_outline_rounded,
                            label: l10n.profileRemovePhoto,
                            isDestructive: true,
                            onTap: () {
                              setState(() {
                                _draftAvatar = null;
                                _avatarChanged = true;
                                _inlinePhotoError = null;
                              });
                            },
                          ),
                      ],
                    ),
                    if (_inlinePhotoError != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _inlinePhotoError!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.errorContainer,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Scrollable Account Customization Form
              Expanded(
                child: AppSkeletonizer(
                  enabled: isLoading,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    child: ResponsiveCenter(
                      maxWidth: 640,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          // Basic Info Card
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: AppRadius.lgBorder,
                              border: Border.all(color: appColors.cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Text(
                                  l10n.profileAccountDetails,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextField(
                                  key: const Key('edit_sheet_name_field'),
                                  controller: _nameCtrl,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: l10n.profileNameLabel,
                                    prefixIcon: const Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextField(
                                  key: const Key('edit_profile_phone_field'),
                                  controller: _phoneCtrl,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: l10n.profilePhoneLabel,
                                    prefixIcon: const Icon(
                                      Icons.phone_outlined,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextField(
                                  key: const Key('edit_sheet_email_field'),
                                  controller: _emailCtrl,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: l10n.profileEmailLabel,
                                    prefixIcon: const Icon(
                                      Icons.email_outlined,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextField(
                                  key: const Key('edit_profile_address_field'),
                                  controller: _addressCtrl,
                                  minLines: 2,
                                  maxLines: 3,
                                  decoration: InputDecoration(
                                    labelText: l10n.profileAddressLabel,
                                    prefixIcon: const Icon(
                                      Icons.location_on_outlined,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Personalization Card (Nationality, Birth Date, Gender)
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: AppRadius.lgBorder,
                              border: Border.all(color: appColors.cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                InkWell(
                                  key: const Key(
                                    'edit_sheet_nationality_field',
                                  ),
                                  onTap: _pickNationality,
                                  borderRadius: AppRadius.mdBorder,
                                  child: InputDecorator(
                                    decoration: InputDecoration(
                                      labelText: l10n.profileNationalityLabel,
                                      prefixIcon: const Icon(
                                        Icons.public_rounded,
                                      ),
                                      suffixIcon: const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                      ),
                                    ),
                                    child: Text(
                                      country != null
                                          ? '${country.flag} ${country.localizedName(lang)}'
                                          : l10n.profileNationalityHint,
                                      style: TextStyle(
                                        color: country != null
                                            ? colorScheme.onSurface
                                            : appColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                InkWell(
                                  onTap: _pickBirthDate,
                                  borderRadius: AppRadius.mdBorder,
                                  child: InputDecorator(
                                    decoration: InputDecoration(
                                      labelText: l10n.profileBirthDateLabel,
                                      prefixIcon: const Icon(
                                        Icons.cake_outlined,
                                      ),
                                      suffixIcon: const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 18,
                                      ),
                                    ),
                                    child: Text(
                                      _birthDate != null &&
                                              _birthDate!.isNotEmpty
                                          ? _birthDate!
                                          : l10n.profileBirthDateHint,
                                      style: TextStyle(
                                        color:
                                            _birthDate != null &&
                                                _birthDate!.isNotEmpty
                                            ? colorScheme.onSurface
                                            : appColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  l10n.profileGenderLabel,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: appColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.sm,
                                  children:
                                      <(ProfileGender, String)>[
                                        (
                                          ProfileGender.male,
                                          l10n.profileGenderMale,
                                        ),
                                        (
                                          ProfileGender.female,
                                          l10n.profileGenderFemale,
                                        ),
                                        (
                                          ProfileGender.preferNotToSay,
                                          l10n.profileGenderPreferNotToSay,
                                        ),
                                      ].map((entry) {
                                        final selected = _gender == entry.$1;
                                        return ChoiceChip(
                                          label: Text(entry.$2),
                                          selected: selected,
                                          onSelected: (_) => setState(
                                            () => _gender = entry.$1,
                                          ),
                                          selectedColor: colorScheme.primary,
                                          labelStyle: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: selected
                                                ? appColors.onBanner
                                                : colorScheme.onSurface,
                                          ),
                                          side: BorderSide(
                                            color: selected
                                                ? colorScheme.primary
                                                : appColors.cardBorder,
                                          ),
                                          backgroundColor:
                                              appColors.tileSurface,
                                          showCheckmark: false,
                                        );
                                      }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Sticky Bottom Save CTA
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  border: Border(top: BorderSide(color: appColors.cardBorder)),
                ),
                child: SafeArea(
                  top: false,
                  child: ResponsiveCenter(
                    maxWidth: 640,
                    child: AppButton(
                      key: const Key('edit_profile_save_btn'),
                      label: l10n.profileSave,
                      isLoading: _isSaving,
                      onPressed: isLoading
                          ? null
                          : () => unawaited(_save(profile)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeaderPhotoChip extends StatelessWidget {
  const _HeaderPhotoChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final fg = isDestructive ? colorScheme.errorContainer : appColors.onBanner;

    return Material(
      color: appColors.onBanner.withValues(alpha: 0.14),
      borderRadius: AppRadius.pillBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 7,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditAvatarCircle extends StatelessWidget {
  const _EditAvatarCircle({
    required this.initials,
    required this.borderColor,
    this.avatarBase64,
    this.size = 96,
    this.onTap,
  });

  final String initials;
  final String? avatarBase64;
  final Color borderColor;
  final double size;
  final VoidCallback? onTap;

  Uint8List? _decodeBytes() {
    final raw = avatarBase64;
    if (raw == null || raw.isEmpty) return null;
    try {
      return base64Decode(raw);
    } on FormatException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final bytes = _decodeBytes();

    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: appColors.tileSurface,
        border: Border.all(color: borderColor, width: 4),
      ),
      alignment: Alignment.center,
      child: bytes != null
          ? ClipOval(
              child: Image.memory(
                bytes,
                width: size - 8,
                height: size - 8,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => Text(
                  initials,
                  style: TextStyle(
                    fontSize: size * 0.34,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            )
          : Text(
              initials,
              style: TextStyle(
                fontSize: size * 0.34,
                fontWeight: FontWeight.w800,
                color: colorScheme.primary,
              ),
            ),
    );

    if (onTap == null) return circle;
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: circle,
      ),
    );
  }
}
