import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_countries.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/utils/app_validators.dart';
import 'package:remas_land/core/widgets/app_button.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/core/widgets/app_text_field.dart';
import 'package:remas_land/features/auth/presentation/cubit/register_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/register_state.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header.dart';

/// Branded Sign Up screen matching Remas Land's Light & True AMOLED Dark system.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _nationalityController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  AppCountry? _selectedCountry;
  String? _selectedGender;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    _nationalityController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String _formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickBirthDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final existing = DateTime.tryParse(_birthDateController.text.trim());
    final initial = existing ?? DateTime(2000);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() => _birthDateController.text = _formatIsoDate(picked));
    }
  }

  Future<void> _pickCountry() async {
    FocusScope.of(context).unfocus();
    final langCode = Localizations.localeOf(context).languageCode;
    final picked = await showModalBottomSheet<AppCountry>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => _CountryPickerSheet(
        selectedCode: _selectedCountry?.code,
        languageCode: langCode,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedCountry = picked;
        _nationalityController.text = picked.displayLabel(langCode);
      });
    }
  }

  IconData _genderIcon(String? gender) {
    return switch (gender) {
      'male' => Icons.male_rounded,
      'female' => Icons.female_rounded,
      'prefer_not_to_say' => Icons.remove_circle_outline_rounded,
      _ => Icons.wc_rounded,
    };
  }

  String _composeFullPhone(String rawPhone) {
    final trimmed = rawPhone.trim();
    if (trimmed.isEmpty) return '';
    final dialCode = _selectedCountry?.dialCode;
    if (dialCode == null || trimmed.startsWith('+')) {
      return trimmed;
    }
    return '$dialCode$trimmed';
  }

  void _onSubmit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedGender == null) {
      AppFeedback.showError(context, context.l10n.authMustSelectGender);
      return;
    }
    final cubit = context.read<RegisterCubit>();
    if (!cubit.state.acceptedTerms) {
      AppFeedback.showError(context, context.l10n.authMustAcceptTerms);
      return;
    }

    final fullName =
        '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}';
    unawaited(
      cubit.register(
        name: fullName,
        email: _emailController.text,
        phone: _composeFullPhone(_phoneController.text),
        birthDate: _birthDateController.text,
        nationality: _selectedCountry?.nameEn ?? _nationalityController.text,
        gender: _selectedGender,
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final isDark = context.isDarkMode;

    return BlocListener<RegisterCubit, RegisterState>(
      listenWhen: (prev, curr) =>
          curr.status == RegisterStatus.failure && curr.failure != prev.failure,
      listener: (context, state) {
        final failure = state.failure;
        if (failure == null) return;
        AppFeedback.showFailure(context, failure);
      },
      child: Scaffold(
        body: Stack(
          children: <Widget>[
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              height: 176,
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: SvgPicture.asset(
                    isDark ? AppAssets.loginWaveDark : AppAssets.loginWaveLight,
                    fit: BoxFit.cover,
                    matchTextDirection: true,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                child: ResponsiveCenter(
                  maxWidth: 420,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        AuthBrandHeader(
                          title: l10n.authCreateAccountTitle,
                          subtitle: l10n.authCreateAccountSubtitle,
                        ),
                        // First Name & Last Name
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: AppTextField(
                                key: const Key('register_first_name_field'),
                                controller: _firstNameController,
                                hintText: l10n.authFirstNameHint,
                                textInputAction: TextInputAction.next,
                                validator: (v) =>
                                    AppValidators.requiredField(v, l10n),
                                prefixIcon: Icon(
                                  Icons.person_outline_rounded,
                                  size: 20,
                                  color: appColors.textMuted,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: AppTextField(
                                key: const Key('register_last_name_field'),
                                controller: _lastNameController,
                                hintText: l10n.authLastNameHint,
                                textInputAction: TextInputAction.next,
                                validator: (v) =>
                                    AppValidators.requiredField(v, l10n),
                                prefixIcon: Icon(
                                  Icons.person_outline_rounded,
                                  size: 20,
                                  color: appColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Email
                        AppTextField(
                          controller: _emailController,
                          hintText: l10n.authEmailHint,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: (v) => AppValidators.email(v, l10n),
                          prefixIcon: Icon(
                            Icons.email_outlined,
                            size: 20,
                            color: appColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Nationality (Country Picker — linked to Phone dial code)
                        AppTextField(
                          key: const Key('register_nationality_field'),
                          controller: _nationalityController,
                          hintText: l10n.authNationalityHint,
                          readOnly: true,
                          onTap: () => unawaited(_pickCountry()),
                          validator: (v) =>
                              AppValidators.requiredField(v, l10n),
                          prefixIcon: Icon(
                            Icons.public_outlined,
                            size: 20,
                            color: appColors.textMuted,
                          ),
                          suffixIcon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 22,
                            color: appColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Phone (auto-linked with selected country's dial code)
                        AppTextField(
                          key: const Key('register_phone_field'),
                          controller: _phoneController,
                          hintText: l10n.authPhoneHint,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          validator: (v) => AppValidators.phone(
                            _composeFullPhone(v ?? ''),
                            l10n,
                          ),
                          prefixIcon: _selectedCountry == null
                              ? Icon(
                                  Icons.phone_outlined,
                                  size: 20,
                                  color: appColors.textMuted,
                                )
                              : Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: AppSpacing.md,
                                    end: AppSpacing.sm,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        Icons.phone_outlined,
                                        size: 18,
                                        color: appColors.textMuted,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Text(
                                          _selectedCountry!.dialCode,
                                          key: const Key(
                                            'register_phone_dial_code',
                                          ),
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Container(
                                        width: 1,
                                        height: 20,
                                        color: appColors.cardBorder,
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Birth Date
                        AppTextField(
                          key: const Key('register_birth_date_field'),
                          controller: _birthDateController,
                          hintText: l10n.authBirthDateHint,
                          readOnly: true,
                          onTap: () => unawaited(_pickBirthDate()),
                          validator: (v) =>
                              AppValidators.requiredField(v, l10n),
                          prefixIcon: Icon(
                            Icons.cake_outlined,
                            size: 20,
                            color: appColors.textMuted,
                          ),
                          suffixIcon: Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: appColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Gender Dropdown (Single field: Male / Female / Prefer not to say)
                        DropdownButtonFormField<String>(
                          key: const Key('register_gender_field'),
                          initialValue: _selectedGender,
                          isExpanded: true,
                          dropdownColor: colorScheme.surface,
                          borderRadius: AppRadius.mdBorder,
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 22,
                            color: appColors.textMuted,
                          ),
                          style: TextStyle(
                            fontSize: 14,
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                          hint: Text(
                            l10n.authGenderLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: appColors.textMuted,
                            ),
                          ),
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              _genderIcon(_selectedGender),
                              size: 20,
                              color: appColors.textMuted,
                            ),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? l10n.authMustSelectGender
                              : null,
                          onChanged: (value) =>
                              setState(() => _selectedGender = value),
                          selectedItemBuilder: (context) => <Widget>[
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                l10n.authGenderMale,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                l10n.authGenderFemale,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                l10n.authGenderPreferNotToSay,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                          items: <DropdownMenuItem<String>>[
                            DropdownMenuItem<String>(
                              key: const Key('register_gender_male'),
                              value: 'male',
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.male_rounded,
                                    size: 20,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      l10n.authGenderMale,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DropdownMenuItem<String>(
                              key: const Key('register_gender_female'),
                              value: 'female',
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.female_rounded,
                                    size: 20,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      l10n.authGenderFemale,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DropdownMenuItem<String>(
                              key: const Key(
                                'register_gender_prefer_not_to_say',
                              ),
                              value: 'prefer_not_to_say',
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.remove_circle_outline_rounded,
                                    size: 20,
                                    color: appColors.textMuted,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      l10n.authGenderPreferNotToSay,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Password
                        AppTextField(
                          controller: _passwordController,
                          hintText: l10n.authPasswordHint,
                          isPassword: true,
                          textInputAction: TextInputAction.next,
                          validator: (v) => AppValidators.password(v, l10n),
                          prefixIcon: Icon(
                            Icons.lock_outline_rounded,
                            size: 20,
                            color: appColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Confirm Password
                        AppTextField(
                          controller: _confirmController,
                          hintText: l10n.authConfirmPasswordHint,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _onSubmit(),
                          validator: (v) => AppValidators.confirmPassword(
                            v,
                            _passwordController.text,
                            l10n,
                          ),
                          prefixIcon: Icon(
                            Icons.lock_reset_rounded,
                            size: 20,
                            color: appColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        // Accept Terms Checkbox
                        BlocSelector<RegisterCubit, RegisterState, bool>(
                          selector: (s) => s.acceptedTerms,
                          builder: (context, accepted) {
                            return InkWell(
                              onTap: () => context
                                  .read<RegisterCubit>()
                                  .toggleAcceptedTerms(),
                              borderRadius: AppRadius.smBorder,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 48,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      AnimatedContainer(
                                        duration: AppDurations.fast,
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: accepted
                                              ? colorScheme.primary
                                              : colorScheme.surface,
                                          borderRadius: AppRadius.xsBorder,
                                          border: Border.all(
                                            color: accepted
                                                ? colorScheme.primary
                                                : appColors.checkboxBorder,
                                          ),
                                        ),
                                        child: accepted
                                            ? Icon(
                                                Icons.check,
                                                size: 13,
                                                color: appColors.onBanner,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          l10n.authAgreeTerms,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: appColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Create Account CTA
                        BlocSelector<RegisterCubit, RegisterState, bool>(
                          selector: (s) => s.isLoading,
                          builder: (context, isLoading) {
                            return AppButton(
                              label: l10n.authCreateAccountCta,
                              isLoading: isLoading,
                              onPressed: _onSubmit,
                              trailingIcon: Icons.arrow_forward_rounded,
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        // Back to Login footer
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.xs,
                          children: <Widget>[
                            Text(
                              l10n.authAlreadyHaveAccount,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: appColors.textSecondary,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go(AppRoutes.login);
                                }
                              },
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 48),
                              ),
                              child: Text(
                                l10n.authSignIn,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  const _CountryPickerSheet({
    required this.selectedCode,
    required this.languageCode,
  });

  final String? selectedCode;
  final String languageCode;

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<AppCountry> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return appCountries;
    return appCountries
        .where(
          (c) =>
              c.nameAr.contains(q) ||
              c.nameEn.toLowerCase().contains(q) ||
              c.dialCode.contains(q) ||
              c.code.toLowerCase() == q,
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final items = _filtered;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.68,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppSpacing.md),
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  l10n.authSelectCountryTitle,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: TextField(
                  key: const Key('country_picker_search_field'),
                  controller: _searchCtrl,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: l10n.authSearchCountryHint,
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: appColors.textMuted,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: appColors.textMuted,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          l10n.authNoCountryFound,
                          style: TextStyle(
                            fontSize: 14,
                            color: appColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final country = items[index];
                          final isSelected =
                              country.code == widget.selectedCode;
                          return ListTile(
                            key: Key('country_option_${country.code}'),
                            minTileHeight: 48,
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.mdBorder,
                            ),
                            selected: isSelected,
                            selectedTileColor: appColors.tileSurface,
                            leading: Text(
                              country.flag,
                              style: const TextStyle(fontSize: 22),
                            ),
                            title: Text(
                              country.localizedName(widget.languageCode),
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    country.dialCode,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? colorScheme.primary
                                          : appColors.textMuted,
                                    ),
                                  ),
                                ),
                                if (isSelected) ...<Widget>[
                                  const SizedBox(width: AppSpacing.xs),
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: appColors.success,
                                    size: 20,
                                  ),
                                ],
                              ],
                            ),
                            onTap: () => Navigator.of(context).pop(country),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
