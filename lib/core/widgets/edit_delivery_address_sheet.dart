import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';

/// Opens a polished, RTL-safe bottom sheet for editing the delivery address.
///
/// Owns and disposes its [TextEditingController]s inside a [StatefulWidget]
/// so dismiss animations never read disposed controllers.
Future<bool?> showEditDeliveryAddressSheet(
  BuildContext context, {
  required String initialLabel,
  required String initialLine,
  required Future<bool> Function(String label, String line) onSave,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: context.colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) => _EditDeliveryAddressSheetBody(
      initialLabel: initialLabel,
      initialLine: initialLine,
      onSave: onSave,
    ),
  );
}

class _EditDeliveryAddressSheetBody extends StatefulWidget {
  const _EditDeliveryAddressSheetBody({
    required this.initialLabel,
    required this.initialLine,
    required this.onSave,
  });

  final String initialLabel;
  final String initialLine;
  final Future<bool> Function(String label, String line) onSave;

  @override
  State<_EditDeliveryAddressSheetBody> createState() =>
      _EditDeliveryAddressSheetBodyState();
}

class _EditDeliveryAddressSheetBodyState
    extends State<_EditDeliveryAddressSheetBody> {
  late final TextEditingController _labelCtrl;
  late final TextEditingController _lineCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _labelCtrl = TextEditingController(text: widget.initialLabel);
    _lineCtrl = TextEditingController(text: widget.initialLine);
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _lineCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    final fieldBorder = OutlineInputBorder(
      borderRadius: AppRadius.mdBorder,
      borderSide: BorderSide(color: appColors.cardBorder),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: AppRadius.mdBorder,
      borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.md,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Top drag handle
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
            // Sheet Header
            Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: appColors.tileSurface,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.location_on_outlined,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Expanded(
                  child: Text(
                    l10n.paymentEditAddressTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.of(context).pop(false),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: appColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            // Address Label Field
            Text(
              l10n.paymentAddressLabelField,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: appColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs + 2),
            TextField(
              key: const Key('edit_address_label_field'),
              controller: _labelCtrl,
              textInputAction: TextInputAction.next,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                hintText: l10n.paymentAddressLabelField,
                prefixIcon: Icon(
                  Icons.bookmark_outline_rounded,
                  size: 20,
                  color: appColors.textMuted,
                ),
                contentPadding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                border: fieldBorder,
                enabledBorder: fieldBorder,
                focusedBorder: focusedBorder,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // Full Address Details Field
            Text(
              l10n.paymentAddressLineField,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: appColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs + 2),
            TextField(
              key: const Key('edit_address_line_field'),
              controller: _lineCtrl,
              minLines: 2,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                hintText: l10n.paymentAddressLineField,
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Icon(
                    Icons.map_outlined,
                    size: 20,
                    color: appColors.textMuted,
                  ),
                ),
                contentPadding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                border: fieldBorder,
                enabledBorder: fieldBorder,
                focusedBorder: focusedBorder,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            // Save CTA
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                key: const Key('edit_address_save_btn'),
                style: FilledButton.styleFrom(
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.mdBorder,
                  ),
                ),
                onPressed: _isSaving
                    ? null
                    : () async {
                        setState(() => _isSaving = true);
                        final ok = await widget.onSave(
                          _labelCtrl.text.trim(),
                          _lineCtrl.text.trim(),
                        );
                        if (!context.mounted) return;
                        if (ok) {
                          Navigator.of(context).pop(true);
                        } else {
                          setState(() => _isSaving = false);
                        }
                      },
                icon: _isSaving
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: appColors.onBanner,
                        ),
                      )
                    : const Icon(Icons.check_rounded, size: 19),
                label: Text(
                  l10n.paymentSaveAddress,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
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
