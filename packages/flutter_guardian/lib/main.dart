import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';

import 'rules/cross_feature_import_rule.dart';
import 'rules/cross_service_import_rule.dart';
import 'rules/di_lifetime_rule.dart';
import 'rules/di_naming_rule.dart';
import 'rules/direct_dio_rule.dart';
import 'rules/hardcoded_design_value_rule.dart';
import 'rules/hardcoded_text_rule.dart';
import 'rules/layer_import_rule.dart';
import 'rules/route_literal_rule.dart';
import 'rules/svg_icon_rule.dart';
import 'rules/text_style_rule.dart';
import 'rules/widget_helper_rule.dart';

/// The entry point the Dart analysis server looks for: a top-level
/// variable named [plugin].
final plugin = FlutterGuardianPlugin();

/// Every lint the plugin registers. The sync test reads this list, so a
/// lint added here without an entry in `guideRules` fails the build.
List<AnalysisRule> guardianRules() => [
  RepositoryNamingRule(),
  UseCaseNamingRule(),
  ServiceNamingRule(),
  LayerImportRule(),
  DiLifetimeRule(),
  RouteLiteralRule(),
  DirectDioRule(),
  WidgetHelperRule(),
  HardcodedTextRule(),
  HardcodedDesignValueRule(),
  CrossFeatureImportRule(),
  CrossServiceImportRule(),
  SvgIconRule(),
  TextStyleRule(),
];

/// The lints that check the Flutter Engineering Guide's rules.
/// Registered as warning rules so they are enabled by default —
/// `dart analyze` treats warnings as fatal, which is what makes the
/// rules gate builds without any consumer configuration.
class FlutterGuardianPlugin extends Plugin {
  @override
  String get name => 'flutter_guardian';

  @override
  void register(PluginRegistry registry) {
    guardianRules().forEach(registry.registerWarningRule);
  }
}
