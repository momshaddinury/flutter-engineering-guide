# Comments and imports

Say only what the code cannot.

<a id="style-comment-why"></a>
### DO write a comment only for what the code cannot say.

Status: proposed · Checked by: `review`

The code already says what it does. A comment that repeats it must be kept in step, and will not be. Write down the reason, the limit or the odd case. Leave history to git.

**Good**

```dart
// WHY: top level, not under the Account tab. Home and Account both open it,
// and a route inside one tab's branch would switch the shell to that tab.
```

**Bad**

```dart
// Add the item to the cart
cart.add(item);

// Changed in v2.3 to fix the crash
```

**Trade-off:** A sweep that strips every inline comment also strips the reasons. Keep the `// WHY:` notes.

<a id="style-delete-unused"></a>
### DO delete unused code in the same change that makes it unused.

Status: adopted · Checked by: `review`

Dead code looks alive. People read it, fix it and copy it. Git keeps it if you want it back.

**Bad**

```dart
// final oldPaymentService = ...  (kept just in case)
```

<a id="style-relative-imports"></a>
### DO use relative imports inside `src`.

Status: adopted · Checked by: `dart/prefer_relative_imports`

Dart treats a package import and a relative import of the same file as one library, so this is about order and not safety. One form keeps the import list short and survives a package rename.

**Good**

```dart
import '../../domain/entities/order_entity.dart';
```

**Bad**

```dart
import 'package:my_app/src/domain/entities/order_entity.dart';
```

<a id="style-private-globals"></a>
### AVOID private global variables.

Status: proposed · Checked by: `review`

A global has no clear owner and no clear end. Tests share it without meaning to. Put the value on the class that uses it.

**Good**

```dart
class _CartBadgeState extends State<CartBadge> {
  static const _margin = 12.0;
}
```

**Bad**

```dart
var _lastPosition = Offset.zero;
```
