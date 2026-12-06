import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_countries.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';

/// Opens the searchable country/nationality picker modal bottom sheet.
Future<AppCountry?> showCountryPickerSheet(
  BuildContext context, {
  String? selectedCode,
}) {
  final langCode = Localizations.localeOf(context).languageCode;
  return showModalBottomSheet<AppCountry>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: context.colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) =>
        _CountryPickerSheet(selectedCode: selectedCode, languageCode: langCode),
  );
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
