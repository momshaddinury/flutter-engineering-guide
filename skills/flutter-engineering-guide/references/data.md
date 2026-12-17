# Data and models

Turning what the server sends into facts the app can trust.

<a id="entity-shape-from-business"></a>
### DO shape an entity from what the app needs, not from the API response.

Status: proposed · Checked by: `review`

An entity is a thing the business has a name for, with the rules that are true of it alone. An API response is whatever one endpoint sends. Copy the response into the entity and every field the server adds arrives in your domain, most of them nullable, and nobody knows which ones matter. Add a field when a screen or a rule reads it. The model may hold the rest.

**Good**

```dart
class OrderEntity {
  final String id;
  final OrderStatus status;
  final AddressEntity deliveryAddress;
  final PriceEntity price;

  bool get canCancel => status == OrderStatus.pending;
}
```

**Bad**

```dart
class OrderEntity {
  final String id;
  final String? status;
  final String? address;
  final String? city;
  final String? zipCode;
  final String? warehouseCode;
  final bool? isGift;
  // and twenty more, all nullable
}
```

**Trade-off:** A poor API is only part of the cause. If the models extend the entities, the app lets that shape through, because the two must have the same fields.

<a id="entity-search-first"></a>
### DO look for an existing entity before you add one.

Status: adopted · Checked by: `review`

Search for the idea and for its main fields, not only the name you have in mind. Then choose: use the one you found, add a field to it, or write a new one and say why. An agent must ask before it adds an entity that overlaps one you have.

**Good**

```sh
rg "class .*Entity" lib/src/domain/entities
rg "latitude" lib/src/domain/entities
```

**Bad**

```dart
// domain/entities/coordinates.dart
class Coordinates { ... }       // latitude, longitude

// domain/entities/customer_entity.dart
class CoordinateEntity { ... }  // latitude, longitude
```

<a id="entity-own-file"></a>
### DO give an entity its own file once a second file uses it.

Status: adopted · Checked by: `review`

A class inside another entity's file says it is a part of that entity. Once an order and a store use it too, that is no longer true, and nobody looks for an address in the customer file. A part that only its parent uses may stay where it is.

**Good**

```text
domain/entities/
  address_entity.dart
  coordinate_entity.dart
  customer_entity.dart
  store_entity.dart
```

**Bad**

```dart
// domain/entities/customer_entity.dart
class CustomerEntity { ... }
class AddressEntity { ... }     // orders use it too
class CoordinateEntity { ... }  // stores use it too
```

<a id="entity-merge-same-thing"></a>
### DO merge two entities only when they are the same thing to the business.

Status: proposed · Checked by: `review`

Matching fields prove nothing. Ask what the business calls each one, and whether one can change without the other. If both answers match, merge them. If not, keep two, even when the fields are the same today. The sign of a bad merge is an entity where each source fills a different few fields and leaves the rest null.

**Good**

```dart
// The same two fields (code, name), and two different things. Keep both.
class CountryEntity { ... }
class CurrencyEntity { ... }
```

**Bad**

```dart
// One user, described twice.
class UserEntity { ... }
class UserProfileEntity { ... }  // mostly the same facts
```

**Trade-off:** Merging alone does not stop entities from growing. It makes fewer but larger entities. Cut the fields nobody reads first, and then merge what is left if it is the same thing.

<a id="data-separate-models"></a>
### DO keep models and entities as separate classes, with a mapper between.

Status: adopted · Checked by: `review`

A model has the shape of the JSON. An entity has the shape of the business. If the model extends the entity, a renamed field on the server changes your business object. A mapper gives that change one place to land.

**Good**

```dart
extension LoginMapper on LoginResponseModel {
  LoginResponseEntity toEntity() =>
      LoginResponseEntity(userId: id, name: fullName);
}
```

**Bad**

```dart
class LoginResponseModel extends LoginResponseEntity { ... }
```

**See it in flutter_template:** [`LoginMapper`](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/data/mappers/login_mapper.dart)

<a id="data-model-for-raw"></a>
### DO write a model only for raw data: JSON, stored data or bytes.

Status: adopted · Checked by: `review`

Raw data has no type, so something must give it one, and that is the model. In most cases it is an API response. A location or Bluetooth service already returns a typed value. A model there would repeat the same fields and add a step that does nothing, so pass that value straight to a mapper.

**Good**

```dart
// Raw: JSON becomes a model, and the model becomes an entity.
OrderModel.fromJson(response.data).toEntity();

// Already typed: the service's DevicePosition becomes an entity.
position.toEntity();
```

**Bad**

```dart
// Repeats DevicePosition field by field, and is used once.
class PositionModel {
  final double latitude;
  final double longitude;
}
```

**Exceptions:** A repository may also keep a model in memory or on the device, such as a saved session.

<a id="data-mapper-builds-entity"></a>
### DO build an entity from outside data only in a mapper, and keep the mapper pure.

Status: adopted · Checked by: `review`

With one place to build it, there is one place to look when a field is wrong. Pure means that the same input always gives the same entity: the mapper sends no request, reads no storage and does not ask for the time. If it needs the time, pass it in. Then a test needs no fakes.

**Good**

```dart
extension CouponMapper on CouponModel {
  CouponEntity toEntity(DateTime now) =>
      CouponEntity(code: code, timeLeft: expiresAt.difference(now));
}
```

**Bad**

```dart
extension CouponMapper on CouponModel {
  CouponEntity toEntity() => CouponEntity(
    code: code,
    timeLeft: expiresAt.difference(DateTime.now()),
  );
}
```

**Exceptions:** A use case or notifier may still make a new entity from one it holds, with `copyWith`.

<a id="data-mapper-combines"></a>
### DO let one mapper combine the sources when an entity needs several.

Status: adopted · Checked by: `review`

The repository gets each source, because getting is its job. One mapper then joins them, because building the entity is the mapper's job. If the sources belong to different repositories, a use case joins their entities instead.

**Good**

```dart
final (product, stock) = await (
  _fetchProduct(id),
  _fetchStock(id),
).wait;

return ProductDetailsMapper.toEntity(product: product, stock: stock);
```

**Bad**

```dart
// The repository builds the entity by hand.
return ProductDetailsEntity(
  name: product.name,
  price: product.price,
  unitsLeft: stock.onHand - stock.reserved,
);
```

<a id="data-one-owner"></a>
### DO give each fact one owner.

Status: adopted · Checked by: `review`

Two copies of a fact agree until the day one is updated without the other. Keep one, and work the rest out from it.

**Good**

```dart
int get itemCount => items.length;
```

**Bad**

```dart
final List<CartItem> items;
final int itemCount; // must be kept in step by hand
```

**Exceptions:** A value that is slow to work out may be cached, next to its owner and cleared by its owner.

<a id="data-sealed-outcomes"></a>
### DO model separate outcomes with a sealed type or an enum.

Status: adopted · Checked by: `review`

Two bools make four states, and often only three are real. A sealed type lists only the real ones. When you add a case, the compiler shows you every `switch` that must change.

**Good**

```dart
sealed class ReceiptDownload {}
final class ReceiptSaved extends ReceiptDownload { ... }
final class ReceiptNotSaved extends ReceiptDownload { ... }
```

**Bad**

```dart
class ReceiptDownload {
  final bool isSuccess;
  final String? path;   // null when it failed?
  final String? error;  // null when it worked?
}
```

<a id="data-raw-values"></a>
### DO store raw values and format them only for display.

Status: adopted · Checked by: `review`

You can make text from a date. You cannot safely make a date from text. Once formatted, a value cannot be sorted, added up or shown in another language.

**Good**

```dart
final DateTime createdAt;

// In the widget
Text(order.createdAt.toShortDate(context))
```

**Bad**

```dart
final String createdAt; // "2 Oct, 4:15 PM"
```

<a id="data-no-impossible-guards"></a>
### DON'T guard against a value that cannot occur.

Status: adopted · Checked by: `review`

A needless `?? ''` turns missing data into a blank line on the screen, and nobody hears of it. If the field is required, let the mapper fail. After the mapper, trust the type.

**Good**

```dart
// Mapper: the one place that checks
if (id == null) throw const FormatException('product id missing');

// Everywhere else
Text(product.name)
```

**Bad**

```dart
Text(product?.name ?? '')
```

**Trade-off:** "Cannot occur" must come from a contract, not from hope. If the server has sent a null before, it can occur.

<a id="data-clean-once"></a>
### DO clean server data once, in the model hook or the mapper.

Status: proposed · Checked by: `review`

If each screen trims, filters and drops blanks for itself, two screens will show different lists. Do it where the data enters, and everything after can rely on it.

**Good**

```dart
addresses: model.addresses
    .where((a) => a.street.isNotEmpty)
    .map((a) => a.toEntity())
    .toList(),
```

**Bad**

```dart
// Repeated in three widgets
addresses.where((a) => a.street.trim().isNotEmpty)
```

<a id="data-unknown-enum"></a>
### PREFER failing on an unknown enum value, unless you can name a safe one.

Status: proposed · Checked by: `review`

A new server value reaches old apps, so this will happen. Ask what a wrong guess costs. For access, "least access" is safe, so fall back to it. For a payment status no guess is safe, so fail and report it.

**Good**

```dart
UserRole toRole(String raw) => switch (raw) {
  'admin' => UserRole.admin,
  'editor' => UserRole.editor,
  _ => UserRole.viewer, // least access: safe
};
```

**Bad**

```dart
PaymentStatus toStatus(String raw) => switch (raw) {
  'paid' => PaymentStatus.paid,
  _ => PaymentStatus.pending, // a guess about money
};
```

<a id="data-trust-server"></a>
### DO trust the server for facts it owns.

Status: proposed · Checked by: `review`

Only the server knows whether the money arrived or the cart is valid. If the app works it out, it will sometimes be wrong, and the user will believe it.

**Good**

```dart
final order = await ref.watch(getOrderUseCaseProvider).call(orderId);
// Show order.paymentStatus as the server states it.
```

**Bad**

```dart
// The deep link says success=true, so mark it paid.
if (uri.queryParameters['success'] == 'true') markPaid();
```
