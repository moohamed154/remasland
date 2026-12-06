import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';

/// Unified rounded text field matching Remas Land Figma inputs in Light & Dark modes.
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.hintText,
    super.key,
    this.controller,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onFieldSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.readOnly = false,
    this.onTap,
    this.enabled = true,
  });

  final String hintText;
  final TextEditingController? controller;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      obscureText: _obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      onFieldSubmitted: widget.onFieldSubmitted,
      style: TextStyle(
        fontSize: 14,
        color: context.colorScheme.onSurface,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.isPassword
            ? IconButton(
                tooltip: context.l10n.authTogglePasswordVisibility,
                onPressed: () => setState(() => _obscureText = !_obscureText),
                icon: _obscureText
                    ? SvgPicture.asset(
                        AppAssets.icEye,
                        width: 20,
                        height: 20,
                        colorFilter: ColorFilter.mode(
                          appColors.textMuted,
                          BlendMode.srcIn,
                        ),
                      )
                    : Icon(
                        Icons.visibility_off_outlined,
                        color: appColors.textMuted,
                        size: 20,
                      ),
              )
            : widget.suffixIcon,
      ),
    );
  }
}
