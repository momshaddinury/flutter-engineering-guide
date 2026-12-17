# Layers and who calls whom

Each layer depends only on the layer directly below it. Components of the same layer must not depend on each other.

<a id="layers-rule"></a>
## The rule

**1. A component may depend only on the layer directly below its own.** A notifier may combine several use cases, a use case several repositories, and a repository several services. No component may skip a layer.

**2. A component must not depend on another component of its own layer.** A service must not call a service, a repository a repository, a use case a use case, or a feature provider a feature provider. When two must be combined, the layer above combines them.

**One exception: application state.** Any provider may watch the session, theme, language or router state, because the whole app depends on them. The dependency runs one way: application state must not watch a feature provider. flutter_template's lint says the same, ["readable by every feature"](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/packages/flutter_guardian/lib/rules/cross_feature_import_rule.dart).

<a id="layers-map"></a>
## Who may call whom

The same rule as a table. Read across. Each row is the caller. "Several" means it may use as many as it needs.

|  | Its own notifier | Another notifier | Application state | Use case | Repository | Service |
|---|---|---|---|---|---|---|
| **Widget** | **Yes** | No | **Yes** | No | No | No |
| **Feature notifier** |  | No | **Yes** | **Several** | No | No |
| **Application state** |  | No | **Yes**, one way | **Several** | No | No |
| **Use case** |  | No | No | No | **Several** | No |
| **Repository** |  | No | No | No | No | **Several** |
| **Service** |  | No | No | No | No | No |

`core/di` stands outside the table. It builds each object, so it names every type. Start-up may also wait for a storage package to open.

<a id="layers-types"></a>
## What may cross each border

| Type | Lives in | May be seen by |
|---|---|---|
| Service and package types | data | Repositories and mappers only. They never leave the data layer. |
| Model | data | The data layer only |
| Entity | domain | Every layer, widgets too |
| `Result` and `BusinessFailure` | domain side of each repository | Use cases and notifiers. A widget sees the failure inside `AsyncValue`. |
| State class | presentation | Its notifier and its widgets |
| UI model | presentation | Notifiers and widgets |

<a id="layers-data"></a>
## Data: from a service to an entity

In these rules a model is the typed form of raw data, which in most cases is an API response.

| Step | Who does it | Rule |
|---|---|---|
| 1. Call the service | The repository. Nothing else may use a service or its types. | [layer-service-types-stay](#layer-service-types-stay) |
| 2. Give raw data a type | A model, for JSON, stored data or bytes. Skip this step if the service already returns a typed value. | [data-model-for-raw](data.md#data-model-for-raw) |
| 3. Build the entity | A pure mapper. The model never extends the entity. | [data-mapper-builds-entity](data.md#data-mapper-builds-entity) [data-separate-models](data.md#data-separate-models) |
| 4. Join several sources | The repository gets them, and one mapper combines them | [data-mapper-combines](data.md#data-mapper-combines) |
| 5. Return | The entity, inside a `Result`. Service types and models stay behind. | [layer-models-stay-in-data](#layer-models-stay-in-data) |

<a id="layers-presentation"></a>
## Presentation: what a provider returns

Start at the top and stop at the first line that fits.

| The screen | The provider returns |
|---|---|
| Only reads, and draws one good result | `AsyncValue<OrderEntity>`, or `AsyncValue<List<OrderUiModel>>` if the screen needs another shape |
| Sends something, with one good result | `AsyncValue<void>` |
| Has several good results, stages of loading, or refusals it draws as content | `AsyncValue<CheckoutState>`, where `CheckoutState` is [a sealed class with only those cases](state.md#state-class-for-variations) |
| Has state that never waits, such as the picked tool | The value or state class alone |

The state class never has a loading or error case, because `AsyncValue` has both.

<a id="layers-domain"></a>
## Domain: what an entity is

An entity is a thing the business has a name for, with the rules that are true of it alone. `order.canCancel` belongs on the order. A rule that needs a repository, or two kinds of thing, belongs in a use case.

Before you add one, go down this list.

| Question | If yes |
|---|---|
| Is there already an entity for this thing? | Use it. Add a field only if a screen or a rule reads it. [entity-search-first](data.md#entity-search-first) |
| Is it the same thing under another name, or from another endpoint? | Map both to one entity. [entity-merge-same-thing](data.md#entity-merge-same-thing) |
| Does it only look the same? | Keep two |
| Is it a part of one entity, used nowhere else? | Put it in that entity's file. When a second file needs it, move it out. [entity-own-file](data.md#entity-own-file) |
| Is it only the shape of a response? | It is a model. Keep it in the data layer. [entity-shape-from-business](data.md#entity-shape-from-business) |

<a id="layers-shared"></a>
## When two screens need the same data

A repository stream is the right answer in one case, and it is the case that causes bugs: both screens are open, and the data changes under one of them. In every other case, use something smaller.

Ask two questions. Can the data change while both screens are open? Do they show the same value, or different parts of it?

| Answer | Use | Why |
|---|---|---|
| It cannot change while both are open | **Load it again** in each screen. If the request is slow, let the repository cache the answer. | Feature providers go when their screen closes, so a new screen loads new data anyway. No stream to look after. |
| It can, and both show the same value: profile, settings, the number on the cart icon | **A stream of the value** from the repository | One copy, sent to all. Each new listener gets the value at once. |
| It can, and they show different parts: a list and its details page | **A stream that only says "changed"**. Each screen then loads its own part through its own use case. | A list with pages and filters is not the value the details page needs. Failures still come back as a `Result`, which a stream of values cannot do as simply. |
| The whole app depends on it, with or without a screen | **Application state**, which listens to the repository | The router and theme need it when no screen is open. |

**What a stream costs.** The repository now holds data that can grow old, so it must be cleared at sign-out. A stream that starts listening late misses a change, as the bad sample in [layer-share-through-repository](#layer-share-through-repository) does. And a reader must look in two places to see why a screen changed. That is why it is not the default.

| Also considered | Why not |
|---|---|
| One notifier that both screens watch | It ties the screens together, and breaks [the rule on notifiers](#layer-notifiers-apart) |
| `ref.invalidate` on the other screen's provider | The writer must know every reader. It is fine for application state, which every feature may see. |
| Passing the data in the route | It is a copy, and goes stale. A link from outside the app has no copy to pass. |
| Moving it to application state because two screens use it | It then lives for the whole session, and the folder fills with data that is not about the app |

Flutter's own [architecture guide](https://docs.flutter.dev/app-architecture/guide) also makes the repository the one source of truth, shared by several view models through streams.

<a id="layer-service-types-stay"></a>
### DON'T let a service's types leave the data layer.

Status: adopted · Checked by: `flutter_guardian/invalid_layer_import` (partly)

**A service type must never leave the data layer, and only a repository may use one.** A service speaks the language of its package or API. A repository turns that into entities. If a service type reaches a notifier, changing the package means changing screens. Pass entities and plain values up, and nothing else. A service should not show its own client even to the data layer.

**Good**

```dart
// domain/repositories/orders_repository.dart
Future<Result<OrderEntity, BusinessFailure>> order(String id);
```

**Bad**

```dart
// domain/repositories/shipping_repository.dart
import '../../data/services/location/location_service.dart';

Future<DevicePosition> currentPosition(); // a service type in the domain
```

**Exceptions:** `core/di` names every type, because it joins the layers. Start-up may wait for a storage package to open.

<a id="layer-models-stay-in-data"></a>
### DON'T let a model leave the data layer.

Status: adopted · Checked by: `flutter_guardian/invalid_layer_import`

A model copies the shape of the API. An entity says what the thing is in your app. Give screens an entity, or a UI model made from one. Then a field renamed on the server changes one mapper and no screen.

**Good**

```dart
// data/repositories
return OrderModel.fromJson(response.data).toEntity();
```

**Exceptions:** None. An entity may go all the way to a widget. Add a UI model only when the screen needs a different shape, such as ready-made text.

<a id="layer-services-apart"></a>
### DON'T let one service call another.

Status: adopted · Checked by: `flutter_guardian/cross_service_import`

Each service wraps one outside thing. Keep them apart and you can read, test and replace each one alone. When a job needs two, the repository calls both.

**Good**

```dart
final class ProfileRepositoryImpl extends Repository
    implements ProfileRepository {
  ProfileRepositoryImpl({required this.remote, required this.files});

  final RestClient remote;
  final FileService files;
}
```

**See it in flutter_template:** [the lint that checks this](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/packages/flutter_guardian/lib/rules/cross_service_import_rule.dart)

<a id="layer-repositories-apart"></a>
### DON'T let one repository call another.

Status: adopted · Checked by: `review`

Each repository owns one set of data. If one calls another, a change to the second can break the first, and two that call each other can go round in a circle. When a job needs both, the use case calls both and joins the answers. When two repositories need the same stored value or the same request, both use the service that holds it.

**Good**

```dart
final class CheckoutUseCase {
  CheckoutUseCase({required this.cart, required this.orders});

  final CartRepository cart;
  final OrdersRepository orders;
}
```

**Bad**

```dart
final class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl({required this.remote, required this.cart});

  final RestClient remote;
  final CartRepository cart;
}
```

<a id="layer-use-cases-apart"></a>
### DON'T let one use case call another.

Status: adopted · Checked by: `review`

A use case is one thing a user can do. If it calls another, a change to the second changes the first, and nothing on the page says so. Move the shared part down. A shared rule goes on an entity. A shared read or write is already on the repository.

**Good**

```dart
extension DefaultAddress on List<AddressEntity> {
  AddressEntity? get defaultAddress =>
      where((address) => address.isDefault).firstOrNull;
}

// CheckoutUseCase and GetShippingCostUseCase each load the addresses,
// then ask for defaultAddress.
```

**Bad**

```dart
CheckoutUseCase({required this.addresses, required this.orders})
  : _findDefault = FindDefaultAddressUseCase(addresses);
```

**Trade-off:** The cost is a few repeated lines: each use case makes the same call and handles its failure. If the shared steps grow past that, look for one missing method on the repository.

<a id="layer-notifiers-apart"></a>
### DON'T let one feature's notifiers read or call each other.

Status: adopted · Checked by: `review`

Two notifiers that talk are one notifier in two files. You cannot test one alone, and the order they run in matters. If they always change together, make them one. If one needs a value from the other, the widget passes it in the call. If both show the same fact, the fact belongs in a repository.

**Good**

```dart
// One notifier holds the whole draft of the order.
ref.read(orderDraftProvider.notifier).selectAddress(address);
ref.read(orderDraftProvider.notifier).place();
```

**Bad**

```dart
final addressId = ref.read(selectedAddressProvider)!.id!;
final itemIds = ref.read(cartSelectionProvider.notifier).selectedIds();
final method = ref.read(orderSummaryProvider).value!.paymentMethod;
```

**Exceptions:** A notifier may watch application state.

**Trade-off:** The hard case is a page whose tools all work on one thing, such as an editor. Move the shared values into a repository first. Do not merge the notifiers into one large one.

<a id="layer-app-state-outlives-screen"></a>
### DO put a provider in `application_state` only if the app needs it when no screen is watching.

Status: adopted · Checked by: `review`

Session, router, theme and language are the clear cases. They change the whole app. Keep them alive, and never let them read a feature's provider. Being used by two screens is not enough: that is shared data, and it has its own answer below.

**Good**

```dart
// presentation/core/application_state/
@Riverpod(keepAlive: true)
Future<SessionStatus> sessionStatus(Ref ref) async { ... }
```

**Bad**

```dart
// application_state, but it stops when its one screen closes
@riverpod
Stream<List<StoreEntity>> nearbyStores(Ref ref) { ... }
```

**See it in flutter_template:** [`sessionStatus`](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/presentation/core/application_state/session_status_provider/session_status_provider.dart)

<a id="layer-feature-provider-one-screen"></a>
### DO give each screen its own provider, and let it go when the screen closes.

Status: adopted · Checked by: `review`

A feature provider serves one screen. When two screens share one, each can change what the other shows, and neither can be deleted alone.

**Good**

```text
features/orders/order_list/riverpod/order_list_provider.dart
features/orders/order_details/riverpod/order_details_provider.dart
```

**Exceptions:** A form of several steps with one submit at the end counts as one screen, and has one notifier.

<a id="layer-ui-model-in-provider"></a>
### DO convert an entity to a UI model in the screen's provider, never in a widget.

Status: adopted · Checked by: `review`

**Only a screen's provider, or a pure presentation mapper that the provider calls, may convert an entity into a UI model. A widget must not convert or map an entity, and a use case or repository must not name a UI model.** The provider holds the UI model in its state, so the type the provider returns is the type the widget draws. The widget reads that state and nothing else. The conversion then has one place for each screen, and a test can check it without building a widget.

**Good**

```dart
// presentation/features/orders/order_list/riverpod/order_list_provider.dart
@riverpod
Future<List<OrderUiModel>> orderList(Ref ref) async {
  final result = await ref.watch(getOrdersUseCaseProvider).call();

  return switch (result) {
    Success(:final data) => [for (final order in data) order.toUiModel()],
    Error(:final error) => throw error,
  };
}

// order_list_page.dart: the widget draws what the provider returns.
final orders = ref.watch(orderListProvider);
```

**Bad**

```dart
// order_list_page.dart: the widget does the provider's work.
final orders = ref.watch(orderListProvider).value ?? [];
final rows = [for (final order in orders) order.toUiModel()];
```

**Bad**

```dart
// domain/use_cases/get_orders_use_case.dart: the domain names a UI model.
Future<Result<List<OrderUiModel>, BusinessFailure>> call();
```

**Exceptions:** None for building a UI model. A widget may still draw an entity as it is when the screen needs no other shape ([layer-models-stay-in-data](#layer-models-stay-in-data)). Formatting one value where it is drawn ([data-raw-values](data.md#data-raw-values)) is not a conversion.

<a id="layer-share-through-repository"></a>
### DO share data between screens through the repository.

Status: proposed · Checked by: `review`

The repository owns the data, so it knows when the data changes. It announces the change, and each screen hears it through a use case. The screen that made the change does not need to know who else is showing it. [Which way to share](#layers-shared) says when you need this and when you do not.

**Good**

```dart
// data/repositories: send the value now, and again on each change
final _changes = StreamController<void>.broadcast();

@override
Stream<ProfileEntity> watchProfile() => Stream.multi((listener) {
  listener.add(_profile);
  final changed = _changes.stream.listen((_) => listener.add(_profile));
  listener.onCancel = changed.cancel;
});
```

**Bad**

```dart
// A change that lands during the first read is lost.
Stream<List<OrderEntity>> watchOrders() async* {
  yield await getOrders();

  await for (final _ in _changes.stream) {
    yield await getOrders();
  }
}
```
