# Flutter Engineering Guide

114 rules for building Flutter apps with Riverpod, go_router and layered clean
architecture. Each rule has an id, a reason, and nearly all have good and bad
samples. People and coding agents read the same text.

## See the rules in code

[flutter_template](https://github.com/momshaddinury/flutter_template) is the
reference app for this guide. It follows these rules, and the lints in this repo
([flutter_guardian](packages/flutter_guardian)) check the ones a machine can
check. Many rules end with a **See it in
flutter_template** link to the code that shows them. Start a new app from the
template to get the code, the lints and these rules together.

## Add it to your project

**As a skill.** An agent then opens the page it needs, when it needs it. This
works in Claude Code, Cursor, Codex, GitHub Copilot, Gemini CLI and
[others](https://github.com/vercel-labs/skills/blob/main/docs/agents.md).

```sh
npx skills add momshaddinury/flutter-engineering-guide
```

**As a skill, with the short rules in `AGENTS.md`.** An agent reads `AGENTS.md`
at the start of every session, so it knows the rules before it looks anything up.
Run this from the root of your project:

```sh
curl -fsSL https://raw.githubusercontent.com/momshaddinury/flutter-engineering-guide/main/install.sh | bash
```

Run it again to update. It writes between two marker lines in `AGENTS.md` and
leaves the rest of the file alone.

**As a Claude Code plugin.** In a session, run:

```text
/plugin install flutter-engineering-guide --marketplace momshaddinury/flutter-engineering-guide
```

The plugin adds two commands: `/flutter-engineering-guide:pr-review` for one pull
request, and `/flutter-engineering-guide:codebase-review` for an app that exists.
Each one opens its part of the review page.

**As a Gemini CLI extension.**

```sh
gemini extensions install https://github.com/momshaddinury/flutter-engineering-guide
```

**By hand.** Copy
[AGENTS.md](skills/flutter-engineering-guide/assets/AGENTS.md) to the root of
your project. Claude Code reads it when the project has no `CLAUDE.md`. If it has
one, add the line `@AGENTS.md` to it.

### Pin a version

The commands above install the latest rules. To stay on one version until you
choose to move, name its tag:

```sh
npx skills add momshaddinury/flutter-engineering-guide@v0.5.0
```

```sh
curl -fsSL https://raw.githubusercontent.com/momshaddinury/flutter-engineering-guide/v0.5.0/install.sh | bash -s -- . v0.5.0
```

[CHANGELOG.md](CHANGELOG.md) lists what each version changed.

## Read it

Start with [first principles](skills/flutter-engineering-guide/references/principles.md)
for the reasons, or go to the page you need:

| Page | What it covers |
|---|---|
| [For agents](skills/flutter-engineering-guide/references/agents.md) | When to follow a rule, and when to stop and ask |
| [Reviewing an existing app](skills/flutter-engineering-guide/references/review.md) | How to review or refactor code that exists: facts first, then every rule |
| [Contribute a lesson](skills/flutter-engineering-guide/references/contribute.md) | How to share what a project taught you, and keep the project out of it |
| [Architecture](skills/flutter-engineering-guide/references/architecture.md) | Where code lives, and which way it may call |
| [Layers](skills/flutter-engineering-guide/references/layers.md) | Who may call whom, and what may cross each border |
| [Composition](skills/flutter-engineering-guide/references/composition.md) | Inheritance, mixins, slots and class modifiers |
| [State](skills/flutter-engineering-guide/references/state.md) | Riverpod providers, lifetimes and notifiers |
| [Errors](skills/flutter-engineering-guide/references/errors.md) | `Result`, refusals, and bugs |
| [Data](skills/flutter-engineering-guide/references/data.md) | Entities, models and mappers |
| [Navigation](skills/flutter-engineering-guide/references/navigation.md) | Routes, sign-in and start-up |
| [Widgets](skills/flutter-engineering-guide/references/ui.md) | Screens and the design system |
| [Naming](skills/flutter-engineering-guide/references/naming.md) | Suffixes, verbs, and Figma names to refuse |
| [Style](skills/flutter-engineering-guide/references/style.md) | Comments and imports |
| [Testing](skills/flutter-engineering-guide/references/testing.md) | Which test to write, and what makes one worth keeping |
| [Workflow](skills/flutter-engineering-guide/references/workflow.md) | Commits, lints and generated files |

The site has the same text with search. To build it, you need Dart:

```sh
dart run tool/guide.dart
```

Then open `build/site/index.html`. The build also writes `llms.txt` and
`llms-full.txt`, for agents that read the site.

## Contribute from your project

You can improve this guide without opening a pull request. When a project
teaches you something, [fill in an issue](https://github.com/momshaddinury/flutter-engineering-guide/issues/new?template=share-a-lesson.yml).
If it holds up, the author commits it in your name, which makes you a
contributor.

Your coding agent can help. With the skill installed, it notes lessons in
`.flutter-guide/`, a folder that git ignores, and offers to share one at most
once a week. It writes the lesson new, with a made-up shop example. A script on
your computer looks for names and data from your project. You read the text and
submit it yourself. To stop the offers, add the line `Guide lessons: off` to your
`AGENTS.md`. [Contribute a lesson](skills/flutter-engineering-guide/references/contribute.md)
has the details, and says what the script cannot catch.

## Change it

[CONTRIBUTING.md](CONTRIBUTING.md) says how to question a rule, propose one or fix
one.

Edit the Markdown in `skills/flutter-engineering-guide/references/`. There is no
second copy. [AGENTS.md](AGENTS.md) has the format of a rule. The command above
also checks the guide: it fails on a broken link, a repeated id, or an id in the
short rules that the guide does not have.

A rule that changes the template's code lands here first. Then a pull request
in flutter_template brings the code in line and moves its pinned version.
