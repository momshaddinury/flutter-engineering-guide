# Flutter Engineering Guide

A coding agent copies the code nearest to it, and guesses where nothing tells it what to do. This guide writes down how a Flutter app is built and why, so people and agents build it the same way.

**Agents:** start with [the page for agents](agents.md). Do what the rules make clear, flag the rest, and wait for a person to decide.

<a id="the-problem"></a>
## The problem

Code that runs is easy to get now. Code that fits the app around it is not.

- **The nearest example wins.** An agent copies what it finds next to the task, as a new teammate does. One shortcut becomes the pattern for the next ten screens.
- **A guess looks like a decision.** Where nothing settles a question, an agent picks the likely answer and carries on. The guess gets built on, and the next agent copies it as if it were the rule.
- **The reasons are not written down.** How a team builds its apps lives in people's heads and in old review comments. A new session starts without any of it, and review finds the gap after the code is written.

So this guide does three things. It gives [the reason](principles.md) with every rule, so a reader can handle a case the rule does not name. It says [when to stop and ask](agents.md#agent-triggers) and not guess. And where a machine can check a rule, a lint checks it.

Nobody has measured yet how much this changes what an agent writes. Each rule shows its reason so you can judge it yourself, and [question it](https://github.com/momshaddinury/flutter-engineering-guide/issues/new?template=question-a-rule.yml) if it does not hold.

<a id="one-rule"></a>
## One rule, from reason to lint

Say a task adds a link to the registration screen, and the screen next to it typed its route by hand. Copying it gives this:

**Bad**

```dart
context.push('/registration');
```

It runs. It also breaks without a word on the day someone renames the path. The guide has a rule for it, [nav-route-enum](navigation.md#nav-route-enum), and the rule gives its reason:

> A route typed by hand fails only when someone taps it. An enum member fails when you compile.

**Good**

```dart
context.pushNamed(Routes.registration.name);
```

Three things hold that rule in place. The guide states it, with the reason. The lint `hardcoded_route` marks the bad line in the editor, and `dart analyze` fails on it in CI. The template has [the `Routes` enum](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/presentation/core/router/routes.dart), so the nearest example is a sound one.

<a id="the-parts"></a>
## Three parts that work together

- [**The guide**](https://github.com/momshaddinury/flutter-engineering-guide): The rules. Each has an id, a reason, and nearly always good and bad code. It installs as a skill for your coding agent.
- [**flutter_guardian**](https://github.com/momshaddinury/flutter-engineering-guide/tree/main/packages/flutter_guardian): The lints. They check the rules a machine can check, in the editor and in CI. Review checks the rest, which is most of them.
- [**flutter_template**](https://github.com/momshaddinury/flutter_template): The reference app. It follows the rules and loads the lints, so a new app starts with sound code to copy.

They move together. A rule and its lint change in one pull request, and a test fails when the two disagree. The template names the version of the guide it follows.

<a id="use-it"></a>
## Use it in a project

**In an app you have.** Add the rules to it. This installs the full guide as an agent skill, which works in Claude Code, Cursor, Codex, GitHub Copilot and others.

```sh
npx skills add momshaddinury/flutter-engineering-guide
```

For the short form, copy [AGENTS.md](https://github.com/momshaddinury/flutter-engineering-guide/blob/main/skills/flutter-engineering-guide/assets/AGENTS.md) to the root of your project. The [README](https://github.com/momshaddinury/flutter-engineering-guide#readme) has a script that does both. To add the lints, follow [the flutter_guardian README](https://github.com/momshaddinury/flutter-engineering-guide/tree/main/packages/flutter_guardian#use-it). They find each layer by its path, so they need the guide's folder layout.

**In a new app.** Start from [flutter_template](https://github.com/momshaddinury/flutter_template). You get the code, the lints and these rules together.

<a id="how-to-read"></a>
## How to read it

Each rule starts with a keyword. The format follows [Effective Dart](https://dart.dev/effective-dart).

| Keyword | Meaning |
|---|---|
| DO | Always follow it. A lint or a test should check it where one can. |
| DON'T | Almost never a good idea. |
| PREFER | Follow it unless you understand a good reason not to. |
| AVOID | Skip it unless you understand a good reason to do it. |

The label above each rule says how settled it is. **Adopted** means follow it. **Proposed** means it is open for discussion, so ask before it changes a design. **Checked by** names the lint that catches a break, or says that only review does. **Trade-off** marks what a rule costs, or where it gives way.

<a id="all-rules"></a>
## All the rules

The principles behind these rules each have [a page of their own](principles.md).

<!-- all-rules -->
