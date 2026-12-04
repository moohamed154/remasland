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
import 'package:remas_land/features/auth/presentation/cubit/login_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/login_state.dart';
import 'package:remas_land/features/auth/presentation/widgets/remas_land_logo.dart';
import 'package:remas_land/features/auth/presentation/widgets/social_login_button.dart';

/// Branded Login Screen matching Figma `1:3163` (Light) & `1:2433` (Dark).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    unawaited(
      context.read<LoginCubit>().login(
        identifier: _identifierController.text,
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

    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (prev, curr) =>
          curr.status == LoginStatus.failure && curr.failure != prev.failure,
      listener: (context, state) {
        final failure = state.failure;
        if (failure == null) return;
        AppFeedback.showFailure(context, failure);
      },
      child: Scaffold(
        body: Stack(
          children: <Widget>[
            // Top decorative wave SVG (isolated via RepaintBoundary, RTL-mirrored)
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pagePadding,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: ResponsiveCenter(
                        maxWidth: 420,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              const SizedBox(height: AppSpacing.xxl),
                              // Branded Logo + Dual Divider Dashes
                              const Center(child: RemasLandLogo()),
                              const SizedBox(height: AppSpacing.xs),
                              ExcludeSemantics(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    _DividerDash(color: appColors.dividerDash),
                                    const SizedBox(width: AppSpacing.sm),
                                    _DividerDash(color: appColors.dividerDash),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              // Title & Subtitle
                              Text(
                                l10n.authWelcomeBack,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 24,
                                  height: 1.33,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.6,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                l10n.authSignInSubtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.43,
                                  color: appColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              // Email or Phone Field
                              AppTextField(
                                controller: _identifierController,
                                hintText: l10n.authEmailOrPhoneHint,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                validator: (v) =>
                                    AppValidators.emailOrPhone(v, l10n),
                                prefixIcon: _FieldPrefixIcon(
                                  assetPath: AppAssets.icUser,
                                  color: appColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md + 2),
                              // Password Field
                              AppTextField(
                                controller: _passwordController,
                                hintText: l10n.authPasswordHint,
                                isPassword: true,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submit(),
                                validator: (v) =>
                                    AppValidators.password(v, l10n),
                                prefixIcon: _FieldPrefixIcon(
                                  assetPath: AppAssets.icLock,
                                  color: appColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              // Remember Me & Forgot Password Row
                              _RememberAndForgotRow(
                                onForgotPassword: () {
                                  unawaited(
                                    context.push(AppRoutes.forgotPassword),
                                  );
                                },
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              // Primary Login Button
                              BlocSelector<LoginCubit, LoginState, bool>(
                                selector: (state) => state.isLoading,
                                builder: (context, isLoading) {
                                  return AppButton(
                                    label: l10n.authLogin,
                                    isLoading: isLoading,
                                    trailing: SvgPicture.asset(
                                      AppAssets.icArrowForward,
                                      width: 18,
                                      height: 18,
                                      matchTextDirection: true,
                                      colorFilter: ColorFilter.mode(
                                        appColors.onBanner,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    onPressed: _submit,
                                  );
                                },
                              ),
                              const SizedBox(height: AppSpacing.lg + 4),
                              // Or continue with
                              Text(
                                l10n.authOrContinueWith,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: appColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg + 4),
                              // Social Login Buttons
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: AppSpacing.md + 2,
                                runSpacing: AppSpacing.sm,
                                children: <Widget>[
                                  SocialLoginButton(
                                    assetPath: AppAssets.icGoogle,
                                    semanticLabel: l10n.authContinueWithGoogle,
                                    onPressed: () {
                                      // TODO: Wire Google Sign-In
                                    },
                                  ),
                                  SocialLoginButton(
                                    assetPath: isDark
                                        ? AppAssets.icAppleDark
                                        : AppAssets.icAppleLight,
                                    semanticLabel: l10n.authContinueWithApple,
                                    onPressed: () {
                                      // TODO: Wire Apple Sign-In
                                    },
                                  ),
                                  SocialLoginButton(
                                    assetPath: AppAssets.icFacebook,
                                    semanticLabel:
                                        l10n.authContinueWithFacebook,
                                    onPressed: () {
                                      // TODO: Wire Facebook Sign-In
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              // Sign Up Footer
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: AppSpacing.xs,
                                children: <Widget>[
                                  Text(
                                    l10n.authDontHaveAccount,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: appColors.textSecondary,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      unawaited(
                                        context.push(AppRoutes.register),
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(48, 48),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.xs,
                                      ),
                                      tapTargetSize:
                                          MaterialTapTargetSize.padded,
                                    ),
                                    child: Text(
                                      l10n.authSignUp,
                                      style: TextStyle(
                                        fontSize: 12,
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

class _DividerDash extends StatelessWidget {
  const _DividerDash({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 1.5,
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadius.pillBorder,
      ),
    );
  }
}

class _FieldPrefixIcon extends StatelessWidget {
  const _FieldPrefixIcon({required this.assetPath, required this.color});

  final String assetPath;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.lg,
        end: AppSpacing.md,
      ),
      child: SvgPicture.asset(
        assetPath,
        width: 20,
        height: 20,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      ),
    );
  }
}

class _RememberAndForgotRow extends StatelessWidget {
  const _RememberAndForgotRow({required this.onForgotPassword});

  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Flexible(
          child: BlocSelector<LoginCubit, LoginState, bool>(
            selector: (state) => state.rememberMe,
            builder: (context, rememberMe) {
              return InkWell(
                onTap: () => context.read<LoginCubit>().toggleRememberMe(),
                borderRadius: AppRadius.smBorder,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AnimatedContainer(
                          duration: AppDurations.fast,
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: rememberMe
                                ? colorScheme.primary
                                : colorScheme.surface,
                            borderRadius: AppRadius.xsBorder,
                            border: Border.all(
                              color: rememberMe
                                  ? colorScheme.primary
                                  : appColors.checkboxBorder,
                            ),
                          ),
                          child: rememberMe
                              ? Icon(
                                  Icons.check,
                                  size: 12,
                                  color: colorScheme.onPrimary,
                                )
                              : null,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            l10n.authRememberMe,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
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
        ),
        TextButton(
          onPressed: onForgotPassword,
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          ),
          child: Text(
            l10n.authForgotPassword,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
