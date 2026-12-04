import 'dart:io';

/// Enforces Remas Land architectural boundaries and color token rules.
///
/// Run with: `dart run tool/check_architecture.dart`
void main() {
  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    stderr.writeln('Error: lib/ directory not found.');
    exitCode = 1;
    return;
  }

  final violations = <String>[];
  final dartFiles = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !_normalize(f.path).startsWith('lib/l10n/generated/'));

  for (final file in dartFiles) {
    final path = _normalize(file.path);
    final lines = file.readAsLinesSync();

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final lineNo = i + 1;
      final trimmed = line.trim();

      if (trimmed.startsWith('import ')) {
        _checkImports(path, trimmed, lineNo, violations);
      }

      if (_shouldCheckHardcodedColors(path) &&
          !trimmed.startsWith('//') &&
          !line.contains('ignore-color-check:')) {
        _checkHardcodedColors(path, line, lineNo, violations);
      }

      if (path.startsWith('lib/features/') &&
          !trimmed.startsWith('//') &&
          !line.contains('ignore-loading-check:')) {
        _checkLoadingAndErrorConventions(path, line, lineNo, violations);
      }
    }
  }

  if (violations.isNotEmpty) {
    stderr.writeln(
      'Architecture check failed with ${violations.length} violation(s):\n',
    );
    for (final violation in violations) {
      stderr.writeln('  - $violation');
    }
    exitCode = 1;
    return;
  }

  stdout.writeln(
    'Architecture & theme token checks passed (${dartFiles.length} files scanned).',
  );
}

String _normalize(String rawPath) => rawPath.replaceAll(r'\', '/');

final RegExp _domainFeatureRegex = RegExp('^lib/features/[^/]+/domain/');
final RegExp _featureNameRegex = RegExp('^lib/features/([^/]+)/');
final RegExp _importFeatureInternalRegex = RegExp(
  'features/([^/]+)/(data|presentation)/',
);
final RegExp _hardcodedHexColorRegex = RegExp(r'\bColor\s*\(\s*0x[0-9a-fA-F]+');
final RegExp _hardcodedMaterialColorRegex = RegExp(r'\bColors\.(\w+)');
final RegExp _fullScreenSpinnerRegex = RegExp(
  r'Center\s*\(\s*child\s*:\s*(const\s+)?CircularProgressIndicator',
);
final RegExp _directSkeletonizerRegex = RegExp(
  r'\b(Skeletonizer\.sliver|Skeletonizer)\s*\(',
);
final RegExp _rawHeroTagRegex = RegExp(r'''Hero\s*\(\s*tag\s*:\s*['"]''');

void _checkImports(
  String path,
  String importLine,
  int lineNo,
  List<String> violations,
) {
  // 1. Domain layer must remain pure Dart (no Flutter, Dio, or storage packages).
  if (_domainFeatureRegex.hasMatch(path)) {
    const forbiddenInDomain = <String>[
      'package:flutter/',
      'package:material_ui/',
      'package:dio/',
      'package:shared_preferences/',
      'package:flutter_secure_storage/',
    ];
    for (final forbidden in forbiddenInDomain) {
      if (importLine.contains(forbidden)) {
        violations.add(
          '$path:$lineNo [domain-pure] Domain layer must not import "$forbidden".',
        );
      }
    }
  }

  // 2. core/ must never import app/ or features/ (strictly acyclic).
  if (path.startsWith('lib/core/')) {
    if (importLine.contains('package:remas_land/app/') ||
        importLine.contains('package:remas_land/features/') ||
        importLine.contains('/app/') ||
        importLine.contains('/features/')) {
      violations.add(
        '$path:$lineNo [core-acyclic] core/ must not import from app/ or features/: $importLine',
      );
    }
  }

  // 3. Features must never import another feature's data/ or presentation/ internals.
  final currentFeatureMatch = _featureNameRegex.firstMatch(path);
  if (currentFeatureMatch != null) {
    final currentFeature = currentFeatureMatch.group(1);
    final importedMatch = _importFeatureInternalRegex.firstMatch(importLine);
    if (importedMatch != null) {
      final importedFeature = importedMatch.group(1);
      if (importedFeature != currentFeature) {
        violations.add(
          '$path:$lineNo [feature-isolation] Feature "$currentFeature" must not '
          'import "$importedFeature" internals: $importLine',
        );
      }
    }
  }
}

bool _shouldCheckHardcodedColors(String path) =>
    path.startsWith('lib/features/') || path.startsWith('lib/core/widgets/');

void _checkHardcodedColors(
  String path,
  String line,
  int lineNo,
  List<String> violations,
) {
  if (_hardcodedHexColorRegex.hasMatch(line)) {
    violations.add(
      '$path:$lineNo [no-hardcoded-color] Use context.colorScheme or context.appColors instead of raw Color(0x...).',
    );
  }

  for (final match in _hardcodedMaterialColorRegex.allMatches(line)) {
    final colorName = match.group(1);
    if (colorName != 'transparent') {
      violations.add(
        '$path:$lineNo [no-hardcoded-color] Use context.colorScheme or context.appColors instead of Colors.$colorName.',
      );
    }
  }
}

void _checkLoadingAndErrorConventions(
  String path,
  String line,
  int lineNo,
  List<String> violations,
) {
  if (_fullScreenSpinnerRegex.hasMatch(line)) {
    violations.add(
      '$path:$lineNo [use-skeletonizer] Use AppSkeletonizer / SliverAppSkeletonizer instead of full-page Center(child: CircularProgressIndicator).',
    );
  }
  if (_directSkeletonizerRegex.hasMatch(line)) {
    violations.add(
      '$path:$lineNo [use-app-skeletonizer] Wrap UI with AppSkeletonizer / SliverAppSkeletonizer from core/widgets/ instead of raw Skeletonizer.',
    );
  }
  if (_rawHeroTagRegex.hasMatch(line)) {
    violations.add(
      '$path:$lineNo [centralized-hero-tag] Use AppHeroTags from core/constants/app_hero_tags.dart instead of a hardcoded Hero tag literal.',
    );
  }
}
