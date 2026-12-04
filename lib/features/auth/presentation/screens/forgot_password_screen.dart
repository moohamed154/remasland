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
import 'package:remas_land/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:remas_land/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:remas_land/features/auth/presentation/widgets/remas_land_logo.dart';

/// 2-step Forgot & Reset Password screen matching Remas Land's Light & AMOLED Dark system.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _requestFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onRequestCode() {
    FocusScope.of(context).unfocus();
    if (!(_requestFormKey.currentState?.validate() ?? false)) return;
    unawaited(
      context.read<ForgotPasswordCubit>().requestCode(
        _identifierController.text,
      ),
    );
  }

  void _onResetPassword() {
    FocusScope.of(context).unfocus();
    if (!(_resetFormKey.currentState?.validate() ?? false)) return;
    unawaited(
      context.read<ForgotPasswordCubit>().resetPassword(
        code: _codeController.text,
        newPassword: _newPasswordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final isDark = context.isDarkMode;

    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (prev, curr) =>
          prev.failure != curr.failure ||
          prev.step != curr.step ||
          prev.demoCode != curr.demoCode,
      listener: (context, state) {
        if (state.failure != null) {
          AppFeedback.showFailure(context, state.failure!);
          return;
        }
        if (state.step == ForgotPasswordStep.verifyAndReset &&
            state.demoCode != null &&
            state.demoCode!.isNotEmpty &&
            _codeController.text.isEmpty) {
          _codeController.text = state.demoCode!;
        }
        if (state.step == ForgotPasswordStep.completed) {
          AppFeedback.showSuccess(context, l10n.authPasswordResetSuccess);
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.login);
          }
        }
      },
      builder: (context, state) {
        final isVerifyStep = state.step == ForgotPasswordStep.verifyAndReset;

        return Scaffold(
          body: Stack(
            children: <Widget>[
              PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: SvgPicture.asset(
                      isDark
                          ? AppAssets.loginWaveDark
                          : AppAssets.loginWaveLight,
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
                                      if (isVerifyStep) {
                                        context
                                            .read<ForgotPasswordCubit>()
                                            .backToRequestStep();
                                      } else if (context.canPop()) {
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
                              const SizedBox(height: AppSpacing.md),
                              const Center(child: RemasLandLogo(height: 112)),
                              const SizedBox(height: AppSpacing.lg),
                              AnimatedSwitcher(
                                duration: AppDurations.normal,
                                child: isVerifyStep
                                    ? _buildVerifyAndResetForm(
                                        context,
                                        state: state,
                                      )
                                    : _buildRequestCodeForm(
                                        context,
                                        state: state,
                                      ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Center(
                                child: TextButton.icon(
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
                                  icon: Icon(
                                    Icons.arrow_back_rounded,
                                    size: 16,
                                    color: appColors.linkAccent,
                                  ),
                                  label: Text(
                                    l10n.authBackToLogin,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: appColors.linkAccent,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRequestCodeForm(
    BuildContext context, {
    required ForgotPasswordState state,
  }) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Form(
      key: _requestFormKey,
      child: Column(
        key: const ValueKey<String>('request_code_step'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.authForgotTitle,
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
            l10n.authForgotSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: appColors.textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            controller: _identifierController,
            hintText: l10n.authEmailOrPhoneHint,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _onRequestCode(),
            validator: (v) => AppValidators.emailOrPhone(v, l10n),
            prefixIcon: Icon(
              Icons.mail_outline_rounded,
              size: 20,
              color: appColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.authSendResetCode,
            isLoading: state.isLoading,
            onPressed: _onRequestCode,
            trailingIcon: Icons.send_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyAndResetForm(
    BuildContext context, {
    required ForgotPasswordState state,
  }) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Form(
      key: _resetFormKey,
      child: Column(
        key: const ValueKey<String>('verify_reset_step'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.authResetStepTitle,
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
            l10n.authResetStepSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: appColors.textMuted,
              height: 1.45,
            ),
          ),
          if (state.demoCode != null && state.demoCode!.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + 2,
              ),
              decoration: BoxDecoration(
                color: appColors.tileSurface,
                borderRadius: AppRadius.mdBorder,
                border: Border.all(color: appColors.cardBorder),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.authDemoCodeBanner(state.demoCode!),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            controller: _codeController,
            hintText: l10n.authVerificationCodeHint,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            validator: (v) => AppValidators.requiredField(v, l10n),
            prefixIcon: Icon(
              Icons.pin_outlined,
              size: 20,
              color: appColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _newPasswordController,
            hintText: l10n.authNewPasswordHint,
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
          AppTextField(
            controller: _confirmPasswordController,
            hintText: l10n.authConfirmPasswordHint,
            isPassword: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _onResetPassword(),
            validator: (v) => AppValidators.confirmPassword(
              v,
              _newPasswordController.text,
              l10n,
            ),
            prefixIcon: Icon(
              Icons.lock_reset_rounded,
              size: 20,
              color: appColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.authResetPasswordCta,
            isLoading: state.isLoading,
            onPressed: _onResetPassword,
            trailingIcon: Icons.check_rounded,
          ),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: TextButton(
              onPressed: () {
                _codeController.clear();
                context.read<ForgotPasswordCubit>().backToRequestStep();
              },
              child: Text(
                l10n.authChangeIdentifier,
                style: TextStyle(
                  fontSize: 12.5,
                  color: appColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
