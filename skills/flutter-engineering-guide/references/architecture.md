# Architecture

Where code lives, and which way it may call.

<a id="arch-layers"></a>
### DO split by layer first, and by feature only inside presentation.

Status: adopted · Checked by: `flutter_guardian/invalid_layer_import` (partly)

A business rule changes when the business changes. A package, an API or a screen changes for other reasons. Keep them in separate places and one change stays in one place. The domain imports nothing outside itself, so you can test a rule with no device, server or widget.

**Good**

```text
lib/src/
  core/          // wiring, logging, base types
  domain/        // entities, use cases, repository interfaces
  data/          // models, mappers, repositories, services
  presentation/
    core/        // design system, router
    features/    // one folder per feature
```

**Bad**

```dart
// domain/use_cases/get_orders_use_case.dart
import 'package:dio/dio.dart';
import '../../data/models/order_model.dart';
```

**Trade-off:** Layer-first spreads one feature over four folders. That is a fair price while features share entities. If two features share nothing, ask whether they should be two packages.

<a id="arch-domain-owns-contract"></a>
### DO let the domain own the repository interface, and the data layer implement it.

Status: adopted · Checked by: `flutter_guardian/invalid_layer_import` (partly)

This is dependency inversion. The use case says what it needs, in its own words, and the data layer meets that need. So the arrow points inward: data imports domain, and domain imports neither data nor Flutter. You can change the API, the database or the package without touching a rule, and test a rule with a fake.

**Good**

```dart
// domain/repositories/orders_repository.dart
abstract interface class OrdersRepository {
  Future<Result<List<OrderEntity>, BusinessFailure>> orders();
}

// data/repositories/orders_repository_impl.dart
final class OrdersRepositoryImpl extends Repository
    implements OrdersRepository { ... }

// core/di: the one place that knows both
@Riverpod(keepAlive: true)
OrdersRepository ordersRepository(Ref ref) => OrdersRepositoryImpl(...);
```

**Bad**

```dart
// domain/repositories/orders_repository.dart
import '../../data/models/order_model.dart';

abstract interface class OrdersRepository {
  Future<OrderModel> orders(); // the server's shape, inside the domain
}
```

**Exceptions:** A service interface lives in the data layer beside its implementation, because only repositories call it.

**See it in flutter_template:** [`AuthenticationRepository`](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/domain/repositories/authentication_repository.dart)

<a id="arch-one-path"></a>
### DO send every request along one path.

Status: adopted · Checked by: `review`

The path is widget, notifier, use case, repository, service. With one path you always know where to look, and a test can stand in for any step. When a widget can also call a use case, two places start the same work, and only one of them gets the fix.

**Good**

```dart
onPressed: () => ref.read(ordersProvider.notifier).cancel(order.id)
```

**Bad**

```dart
// A widget reaching past its notifier.
onPressed: () => ref.read(cancelOrderUseCaseProvider).call(order.id)
```

<a id="arch-always-use-case"></a>
### DO add a use case for every request, even one that only forwards.

Status: adopted · Checked by: `review`

A rule always has a place to go, and every feature has the same shape. That matters more with agents, because an agent copies the closest example. Two shapes in one repo means it will sometimes copy the wrong one.

**Good**

```dart
// No rule yet, so it only forwards. That is fine.
final class GetOrdersUseCase {
  GetOrdersUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Result<List<OrderEntity>, BusinessFailure>> call() {
    return _repository.orders();
  }
}
```

**Bad**

```dart
// The use case forwards while the notifier holds the rule.
void add(CartItem item) {
  if (state.length >= maxItems) return;
  ref.read(saveCartItemUseCaseProvider).call(item);
}
```

**Exceptions:** None. A use case that only forwards is wrong when its rule sits somewhere else, not because it is short.

**Trade-off:** The closest example cuts both ways. If most use cases in a repo only forward, that is what an agent will copy, and then the rule lands in the notifier. Point agents at a use case that holds a rule.

**See it in flutter_template:** [the authentication use cases](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/domain/use_cases/authentication_use_case.dart)

<a id="arch-no-cross-feature"></a>
### DON'T import another feature's presentation code.

Status: adopted · Checked by: `flutter_guardian/cross_feature_import`

A feature should be safe to change, or delete, on its own. When checkout reads the cart screen's provider, a change to that screen can break checkout. Share the fact through a repository or use case instead; both features then depend on the domain and not on each other.

**Good**

```dart
// features/checkout/riverpod/checkout_provider.dart
final cart = await ref.watch(getCartUseCaseProvider).call();
```

**Bad**

```dart
import '../../cart/riverpod/cart_provider.dart';
```

**Exceptions:** None for features. See [the full table of who may call whom](layers.md).

**See it in flutter_template:** [the lint that checks this](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/packages/flutter_guardian/lib/rules/cross_feature_import_rule.dart)

<a id="arch-rules-in-domain"></a>
### DO put business rules in use cases and entities.

Status: adopted · Checked by: `review`

A rule in a widget is tied to that screen. The next screen that needs it gets a copy, and the copies drift apart. If the rule needs one entity, put it on the entity. If it needs a repository or two entities, put it in the use case. A notifier keeps screen state: what is loading, selected or being dragged. To tell them apart, ask if the rule would still hold with a different screen.

**Good**

```dart
class OrderEntity {
  bool get canCancel =>
      status == OrderStatus.pending && shippedAt == null;
}

// In the widget
if (order.canCancel) const CancelButton(),
```

**Bad**

```dart
// In the widget
if (order.status == OrderStatus.pending && order.shippedAt == null)
  const CancelButton(),
```

<a id="arch-validate-in-ui"></a>
### DO check the shape of input in the form, and keep business rules in the domain.

Status: adopted · Checked by: `review`

A form check needs a `BuildContext`, a translated message and an answer on each keystroke, so it belongs in a validator. It sends no request, so it needs no use case. A business rule is different: it must hold even when the value did not come from that form. Put the rule in an entity, let the validator read it, and let the use case enforce it before it sends the request.

**Good**

```dart
// domain: the rule
class CustomerEntity {
  static const minimumAge = 18;

  static bool isOldEnough(DateTime birth, DateTime today) =>
      !DateTime(birth.year + minimumAge, birth.month, birth.day)
          .isAfter(today);
}

// presentation: the shape
validator: context.validator.apply([
  RequiredValidation(),
  EmailValidation(),
]),
```

**Bad**

```dart
// The age rule lives only in a date picker.
showDatePicker(
  context: context,
  firstDate: DateTime(1900),
  lastDate: now.copyWith(year: now.year - 18),
);
```

**Exceptions:** On a login form, check only that the fields are filled. A length check there locks out people with older passwords when you raise the minimum.

**Trade-off:** The app cannot have the last word. Someone can call the server without it, so the server must check each rule too.

<a id="arch-plain-values"></a>
### PREFER plain values over request objects when calling a use case.

Status: adopted · Checked by: `review`

A request object follows the shape of an API body. Pass it through the domain and the domain changes each time the API does. Plain values keep the two apart.

**Good**

```dart
ref.read(loginUseCaseProvider).call(
  email: email,
  password: password,
);
```

**Bad**

```dart
ref.read(loginUseCaseProvider).call(
  LoginRequestModel(email: email, password: password),
);
```

**Exceptions:** When the values already form one thing in the business, such as an address, pass that entity.

**Trade-off:** Two strings are easy to swap and the compiler will not notice. Always name the parameters.

<a id="arch-one-class-per-use-case"></a>
### PREFER one class for each use case.

Status: proposed · Checked by: `review`

Each class then needs only the repositories it uses, so a test sets up less. The file list also tells you what the app can do.

**Good**

```dart
final class LogoutUseCase {
  LogoutUseCase(this.repository);

  final AuthenticationRepository repository;

  Future<Result<Unit, BusinessFailure>> call() => repository.logout();
}
```

**Bad**

```dart
class AuthUseCase {
  Future<void> login() async {}
  Future<void> logout() async {}
  Future<void> resetPassword() async {}
}
```

<a id="arch-wrap-packages"></a>
### PREFER hiding a package behind a service of your own.

Status: proposed · Checked by: `flutter_guardian/direct_dio_call` (partly: Dio only)

A package has its own release plan and you have yours. Behind a service, swapping it touches one file, and a test can replace it.

**Good**

```dart
abstract interface class ShareService {
  Future<void> shareFile(String path);
}
```

**Bad**

```dart
// In a widget
await Share.shareXFiles([XFile(path)]);
```

**Exceptions:** A package that is itself a widget with a controller, such as a map or a video player. A wrapper there copies every method and hides nothing.

<a id="arch-unneeded-options"></a>
### AVOID adding a layer, option or parameter that nobody needs yet.

Status: adopted · Checked by: `review`

Every option tells the reader that the value may change. They must then think about a case that does not exist. Add it when the second case arrives; by then you know its shape.

**Good**

```dart
const SectionCard({required this.child});
```

**Bad**

```dart
const SectionCard({
  required this.child,
  this.elevation = 2,       // never set by any caller
  this.clip = Clip.none,    // never set by any caller
});
```

**Exceptions:** Use cases. Keep one for every request: see [arch-always-use-case](#arch-always-use-case).
