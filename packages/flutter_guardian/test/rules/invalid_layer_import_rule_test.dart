import 'package:flutter_guardian/rules/invalid_layer_import_rule.dart';

import '../support/harness.dart';

void main() {
  ruleTest(
    'flags Flutter in the domain layer',
    rule: InvalidLayerImportRule.new,
    path: 'domain/entities/login_entity.dart',
    source: "import 'package:flutter/flutter.dart';\n",
    flags: ["import 'package:flutter/flutter.dart';"],
    packages: ['flutter'],
  );

  ruleTest(
    'flags domain reaching into data',
    rule: InvalidLayerImportRule.new,
    path: 'domain/entities/login_entity.dart',
    source: "import '../../data/models/login_model.dart';\n",
    flags: ["import '../../data/models/login_model.dart';"],
    siblings: {'data/models/login_model.dart': '// empty\n'},
  );

  ruleTest(
    'flags presentation reaching into data',
    rule: InvalidLayerImportRule.new,
    path: 'presentation/features/login/view/login_page.dart',
    source: "import '../../../../data/models/login_model.dart';\n",
    flags: ["import '../../../../data/models/login_model.dart';"],
    siblings: {'data/models/login_model.dart': '// empty\n'},
  );

  ruleTest(
    'flags data reaching into presentation',
    rule: InvalidLayerImportRule.new,
    path: 'data/repositories/login_repository_impl.dart',
    source: "import '../../presentation/core/theme/theme.dart';\n",
    flags: ["import '../../presentation/core/theme/theme.dart';"],
    siblings: {'presentation/core/theme/theme.dart': '// empty\n'},
  );

  ruleTest(
    'accepts data importing domain',
    rule: InvalidLayerImportRule.new,
    path: 'data/repositories/login_repository_impl.dart',
    source: "import '../../domain/entities/login_entity.dart';\n",
    siblings: {'domain/entities/login_entity.dart': '// empty\n'},
  );

  ruleTest(
    'accepts presentation importing Flutter',
    rule: InvalidLayerImportRule.new,
    path: 'presentation/features/login/view/login_page.dart',
    source: "import 'package:flutter/flutter.dart';\n",
    packages: ['flutter'],
  );

  ruleTest(
    'accepts a presentation folder that is only named data',
    rule: InvalidLayerImportRule.new,
    path: 'presentation/features/map/view/map_page.dart',
    source: "import '../../../core/data/series.dart';\n",
    siblings: {'presentation/core/data/series.dart': '// empty\n'},
  );

  ruleTest(
    'accepts a package that has a data folder of its own',
    rule: InvalidLayerImportRule.new,
    path: 'presentation/features/map/view/map_page.dart',
    source: "import 'package:charts/data/series.dart';\n",
    packageFiles: {'charts': 'lib/data/series.dart'},
  );

  ruleTest(
    'flags presentation reaching into data in package form',
    rule: InvalidLayerImportRule.new,
    path: 'presentation/features/login/view/login_page.dart',
    source: "import 'package:test/src/data/models/login_model.dart';\n",
    flags: ["import 'package:test/src/data/models/login_model.dart';"],
    siblings: {'data/models/login_model.dart': '// empty\n'},
  );
}
