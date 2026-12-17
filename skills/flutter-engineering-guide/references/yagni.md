# You are not going to need it

Build for the need you have. The one you imagine is usually wrong.

_Stands apart: it keeps the other principles from being used too much._

<a id="yagni-idea"></a>
## The idea

Code for a need that may come costs you four times. You build it, it delays what is wanted now, every reader carries it, and you repair it if you guessed wrong. When the need does come, you will know its shape, and you will build it better.

It pairs with [DRY](dry.md). DRY says when to join code that exists. This one says not to write code that nobody has asked for.

<a id="yagni-origin"></a>
## Where it comes from

Extreme Programming. Martin Fowler [traces the phrase](https://www.martinfowler.com/bliki/Yagni.html) to Kent Beck and Chet Hendrickson on one early project. Chet would list what the system would soon need, and Kent would answer that they were not going to need it.

<a id="yagni-picture"></a>
## A way to picture it

> You buy a van with nine seats because you might have a big family. For years you pay for the fuel and look for a wide parking space.

<a id="yagni-stack"></a>
## In your Flutter stack

- **Parameters:** add one when a caller needs to pass it. A default that no caller changes is a constant.
- **Interfaces and generics:** wait for the second case. One implementation behind a generic framework is a guess.
- **Config flags:** a flag doubles the states to test, and the off side is seldom run.
- **Use cases:** these are not a guess. See the next part.
- **Agents:** they like to add layers, options and fallbacks nobody asked for, because it looks thorough. Tell them not to, and cut it in review.

**Good**

```dart
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order});

  final OrderEntity order;
}
```

**Bad**

```dart
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    this.hasShadow = false,      // no caller sets it
    this.layoutStrategy,         // one strategy exists
  });
}
```

<a id="yagni-use-cases"></a>
## Why use cases are not a breach

A use case that only forwards looks like code for a need that has not come. The difference is price and odds. It is one small class in a place everyone has agreed on, and a rule often does turn up there. It also gives agents one shape to copy today, which is a need you have now.

The target here is the dear guess: an extra abstraction, a config flag, a generic framework, a plug-in point. Those cost a lot, and they fix a shape before anyone knows it.

The agreement covers the use case for a request the app makes. It does not cover one that nothing calls. Delete those.

<a id="yagni-rules"></a>
## Do and don't
- [DON'T build for a need nobody has yet.](#yagni-wait-for-need)
- [DO delete unused code in the same change that makes it unused.](style.md#style-delete-unused)
- [AVOID adding a layer, option or parameter that nobody needs yet.](architecture.md#arch-unneeded-options)

<a id="yagni-limit"></a>
## Where it stops

It is no excuse for a mess. Clear names, tests and small parts make later change cheap, so they are needed now. And some things are hard to add later, such as a database key or a public API. Think those through at the start.

<a id="yagni-wait-for-need"></a>
### DON'T build for a need nobody has yet.

Status: adopted · Checked by: `review`

Ask which caller needs it today. If the answer starts with "later we might", leave it out and write the idea in a ticket. An agent should name the caller in the PR for each new option, interface or flag.

**Good**

```dart
Future<void> share(ProductEntity product);
```

**Bad**

```dart
Future<void> share(
  ProductEntity product, {
  ShareTarget target = ShareTarget.system, // the only target
  bool retry = false,                      // nobody passes it
});
```

**Exceptions:** The use case for every request: [arch-always-use-case](architecture.md#arch-always-use-case).
