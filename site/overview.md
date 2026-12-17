# Flutter Engineering Guide

Rules for building Flutter apps with Riverpod, go_router and layered clean architecture. Each one gives its reason, and nearly all show good and bad code.

**Agents:** start with [the page for agents](agents.md). Do what the rules make clear, flag the rest, and wait for a person to decide.

<a id="use-it"></a>
## Use it in a project

Add the rules to the app you are in. This installs the full guide as an agent skill, which works in Claude Code, Cursor, Codex, GitHub Copilot and others.

```sh
npx skills add momshaddinury/flutter-engineering-guide
```

For the short form, copy [AGENTS.md](https://github.com/momshaddinury/flutter-engineering-guide/blob/main/skills/flutter-engineering-guide/assets/AGENTS.md) to the root of your project. The [README](https://github.com/momshaddinury/flutter-engineering-guide#readme) has a script that does both.

<a id="how-to-read"></a>
## How to read it

Each rule starts with a keyword. The format follows [Effective Dart](https://dart.dev/effective-dart).

| Keyword | Meaning |
|---|---|
| DO | Always follow it. A lint or a test should check it where one can. |
| DON'T | Almost never a good idea. |
| PREFER | Follow it unless you understand a good reason not to. |
| AVOID | Skip it unless you understand a good reason to do it. |

The label above each rule says how settled it is. **Adopted** means follow it. **Proposed** means it is open for discussion, so ask before it changes a design. **Checked by** names the lint that catches a break. The lints are in [flutter_guardian](https://github.com/momshaddinury/flutter_template/tree/template/layered-clean-architecture/packages/flutter_guardian), part of [flutter_template](https://github.com/momshaddinury/flutter_template). **Trade-off** marks what a rule costs, or where it gives way.

<a id="all-rules"></a>
## All the rules

The principles behind these rules each have [a page of their own](principles.md).

<!-- all-rules -->
