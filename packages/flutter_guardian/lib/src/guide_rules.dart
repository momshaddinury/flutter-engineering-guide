/// The link between this package and the Flutter Engineering Guide.
///
/// The guide and the lints ship from one repository under one tag, and
/// this file is the single list of which lint checks which guide rule.
/// `test/guide_sync_test.dart` fails when it and the guide's
/// `Checked by:` lines disagree, so neither side can change alone.
library;

/// Where the guide is published. A rule id is an anchor on this page.
const guideUrl = 'https://momshaddinury.github.io/flutter-engineering-guide/';

/// One guide rule a lint checks.
class Checks {
  const Checks(this.ruleId, {this.partly = false});

  /// The rule's id in the guide, such as `nav-route-enum`.
  final String ruleId;

  /// True when the lint catches only some breaches of the rule, so
  /// review still has to look for the rest. The guide then says
  /// `(partly)` after the lint's name.
  final bool partly;
}

/// Every lint in the package, by name, with the guide rules it checks.
///
/// An empty list means the lint enforces a convention of the template
/// that the guide does not state as a rule.
const guideRules = <String, List<Checks>>{
  'invalid_layer_import': [
    Checks('arch-layers', partly: true),
    Checks('arch-domain-owns-contract', partly: true),
    Checks('layer-service-types-stay', partly: true),
    Checks('layer-models-stay-in-data'),
  ],
  'cross_feature_import': [Checks('arch-no-cross-feature')],
  'cross_service_import': [Checks('layer-services-apart')],
  'invalid_di_lifetime': [
    Checks('state-use-case-auto-dispose'),
    Checks('state-lifetime-follows-owner'),
  ],
  'invalid_repository_name': [Checks('name-layer-suffix', partly: true)],
  'invalid_use_case_name': [Checks('name-layer-suffix', partly: true)],
  'invalid_service_name': [Checks('name-layer-suffix', partly: true)],
  'hardcoded_route': [Checks('nav-route-enum')],
  'direct_dio_call': [Checks('arch-wrap-packages', partly: true)],
  'widget_returning_helper': [Checks('ui-widget-classes')],
  'hardcoded_design_value': [Checks('ui-tokens', partly: true)],
  'text_style_outside_typography': [Checks('ui-tokens', partly: true)],
  'hardcoded_text': [],
  'svg_outside_svg_icon': [],
};
