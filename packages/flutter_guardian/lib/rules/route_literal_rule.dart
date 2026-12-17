import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../src/guide_rules.dart';

/// Route paths and names exist only on the `Routes` enum. This rule flags
/// string literals handed to `GoRoute(path:/name:)`, to the named
/// navigation methods, or as a path to the location methods
/// (`context.go('/login')`) — the drift the enum exists to prevent.
class RouteLiteralRule extends AnalysisRule {
  RouteLiteralRule()
    : super(
        name: 'hardcoded_route',
        description:
            'Route paths and names come from the Routes enum, never from '
            'string literals.',
      );

  static const LintCode code = LintCode(
    'hardcoded_route',
    'Route paths and names come from the Routes enum, not string literals.',
    correctionMessage:
        'Use Routes.<member>.path for GoRoute.path and '
        'Routes.<member>.name for named navigation.'
        ' Guide: $guideUrl#nav-route-enum',
    severity: DiagnosticSeverity.WARNING,
  );

  static const _navigationMethods = {
    'pushNamed',
    'pushReplacementNamed',
    'goNamed',
    'pushNamedAndRemoveUntil',
  };

  /// The location-based methods take a path. Their names are common
  /// words (`push`, `go`), so a literal counts only when it starts with
  /// `/`, which keeps `stack.push('x')` out of the rule.
  static const _locationMethods = {'go', 'push', 'replace', 'pushReplacement'};

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this);
    registry.addInstanceCreationExpression(this, visitor);
    registry.addMethodInvocation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final RouteLiteralRule rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (node.constructorName.type.name.lexeme != 'GoRoute') return;
    for (final argument in node.argumentList.arguments) {
      if (argument is NamedArgument &&
          (argument.name.lexeme == 'path' || argument.name.lexeme == 'name') &&
          argument.argumentExpression is StringLiteral) {
        rule.reportAtNode(argument);
      }
    }
  }

  /// Whether [literal] begins with `/`, reading the text before the
  /// first `$` of an interpolated string — `'/orders/$id'` is a path,
  /// `'$id'` is not known to be one.
  bool _startsWithSlash(StringLiteral literal) {
    if (literal is StringInterpolation) {
      final first = literal.elements.first;

      return first is InterpolationString && first.value.startsWith('/');
    }

    return literal.stringValue?.startsWith('/') ?? false;
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final method = node.methodName.name;
    final named = RouteLiteralRule._navigationMethods.contains(method);
    final location = RouteLiteralRule._locationMethods.contains(method);
    if (!named && !location) return;

    final arguments = node.argumentList.arguments;
    if (arguments.isEmpty) return;
    final first = arguments.first;
    if (first is NamedArgument) return;
    final literal = first.argumentExpression;
    if (literal is! StringLiteral) return;
    if (location && !_startsWithSlash(literal)) return;

    rule.reportAtNode(first);
  }
}
