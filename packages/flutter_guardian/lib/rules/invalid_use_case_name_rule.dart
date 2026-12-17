import 'package:analyzer/error/error.dart';

import '../src/guide_rules.dart';
import 'di_naming_rule.dart';

/// Every name in the use-case DI file carries "UseCase".
final class InvalidUseCaseNameRule extends DiNamingRule {
  InvalidUseCaseNameRule()
    : super(
        name: 'invalid_use_case_name',
        description: 'Names in the use-case DI file must include "UseCase".',
        pathSuffix: 'di/parts/use_cases.dart',
        requiredSubstring: 'UseCase',
      );

  static const LintCode code = LintCode(
    'invalid_use_case_name',
    'Names in a use case file must include "UseCase".',
    correctionMessage:
        'Try renaming to include "UseCase".'
        ' Guide: $guideUrl#name-layer-suffix',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;
}
