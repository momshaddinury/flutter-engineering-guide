import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../src/guide_rules.dart';
import '../src/paths.dart';

/// Enforces the Clean Architecture import directions: `domain/` imports
/// neither `data/` nor `presentation/` nor Flutter; `presentation/` and
/// `data/` never import each other. The domain layer is the center;
/// everything depends on it, never the reverse.
final class InvalidLayerImportRule extends AnalysisRule {
  InvalidLayerImportRule()
    : super(
        name: 'invalid_layer_import',
        description:
            'Imports must follow the layer rules: domain imports neither '
            'data nor presentation nor Flutter; presentation and data '
            'never import each other.',
      );

  static const LintCode code = LintCode(
    'invalid_layer_import',
    'This import crosses a layer boundary the architecture forbids.',
    correctionMessage:
        'Route the dependency through the domain layer or a provider.'
        ' Guide: $guideUrl#arch-layers',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addImportDirective(this, _Visitor(this, context));
  }
}

final class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final InvalidLayerImportRule rule;
  final RuleContext context;

  @override
  void visitImportDirective(ImportDirective node) {
    final path = posixPath(context);
    final uri = node.uri.stringValue;
    if (uri == null) return;

    final bool isForbidden;
    if (path.contains('/lib/src/domain/')) {
      isForbidden =
          _crossesInto(path, uri, 'data') ||
          _crossesInto(path, uri, 'presentation') ||
          uri.startsWith('package:flutter/');
    } else if (path.contains('/lib/src/presentation/')) {
      isForbidden = _crossesInto(path, uri, 'data');
    } else if (path.contains('/lib/src/data/')) {
      isForbidden = _crossesInto(path, uri, 'presentation');
    } else {
      isForbidden = false;
    }

    if (isForbidden) rule.reportAtNode(node);
  }

  /// Whether [uri], imported by the file at [path], lands in [layer].
  ///
  /// A layer is the folder directly under `lib/src/`, so a relative
  /// import is resolved first: a folder that is only named `data`, deeper
  /// in presentation or in another package, is not the data layer.
  bool _crossesInto(String path, String uri, String layer) {
    if (uri.startsWith('dart:')) return false;
    if (uri.startsWith('package:')) return uri.contains('/src/$layer/');

    return resolveRelative(path, uri).contains('/lib/src/$layer/');
  }
}
