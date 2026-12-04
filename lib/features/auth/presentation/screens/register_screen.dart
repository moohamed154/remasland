import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_assets.dart';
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
import 'package:remas_land/features/auth/presentation/widgets/remas_land_logo.dart';

/// Branded Sign Up screen matching Remas Land's Light & True AMOLED Dark system.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final cubit = context.read<RegisterCubit>();
    if (!cubit.state.acceptedTerms) {
      AppFeedback.showError(context, context.l10n.authMustAcceptTerms);
      return;
    }

    unawaited(
      cubit.register(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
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
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: SvgPicture.asset(
                    isDark ? AppAssets.loginWaveDark : AppAssets.loginWaveLight,
                    fit: BoxFit.fill,
                    height: 150,
                    matchTextDirection: true,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: ResponsiveCenter(
                        maxWidth: 460,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.pagePadding,
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              const SizedBox(height: AppSpacing.sm),
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: IconButton(
                                    onPressed: () {
                                      if (context.canPop()) {
                                        context.pop();
                                      } else {
                                        context.go(AppRoutes.login);
                                      }
                                    },
                                    style: IconButton.styleFrom(
                                      backgroundColor: appColors.tileSurfaceAlt,
                                    ),
                                    icon: Icon(
                                      Icons.arrow_back_rounded,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                              const Center(child: RemasLandLogo(height: 112)),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                l10n.authCreateAccountTitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.5,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                l10n.authCreateAccountSubtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: appColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              // Full Name
                              AppTextField(
                                controller: _nameController,
                                hintText: l10n.authFullNameHint,
                                textInputAction: TextInputAction.next,
                                validator: (v) =>
                                    AppValidators.requiredField(v, l10n),
                                prefixIcon: Icon(
                                  Icons.person_outline_rounded,
                                  size: 20,
                                  color: appColors.textMuted,
                                ),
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
                              // Phone (Optional)
                              AppTextField(
                                controller: _phoneController,
                                hintText: l10n.authPhoneOptionalHint,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                prefixIcon: Icon(
                                  Icons.phone_outlined,
                                  size: 20,
                                  color: appColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              // Password
                              AppTextField(
                                controller: _passwordController,
                                hintText: l10n.authPasswordHint,
                                isPassword: true,
                                textInputAction: TextInputAction.next,
                                validator: (v) =>
                                    AppValidators.password(v, l10n),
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
                                                borderRadius:
                                                    AppRadius.xsBorder,
                                                border: Border.all(
                                                  color: accepted
                                                      ? colorScheme.primary
                                                      : appColors
                                                            .checkboxBorder,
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
                                            const SizedBox(
                                              width: AppSpacing.sm,
                                            ),
                                            Expanded(
                                              child: Text(
                                                l10n.authAgreeTerms,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color:
                                                      appColors.textSecondary,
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
