# Contributing

To question a rule or propose one, open an issue first. The owner decides which
rules the guide adopts, so a pull request for a new rule may wait for that.

A fix to a typo, a link or a sample needs no issue.

## Change a rule

1. Edit the page in `skills/flutter-engineering-guide/references/`. It is the only
   copy of the guide. [AGENTS.md](AGENTS.md) shows the format of a rule.
2. If the rule is also in
   [the short rules](skills/flutter-engineering-guide/assets/AGENTS.md), change it
   there too.
3. Add a line to [CHANGELOG.md](CHANGELOG.md) under `## Unreleased`, with the rule
   id.
4. Run the check. You need Dart.

   ```sh
   dart run tool/guide.dart
   ```

5. Open `build/site/index.html` and look at the page you changed.

## What every rule needs

- A new id. Never change or reuse an id, because projects cite it.
- A reason. Say what goes wrong without the rule.
- A good sample and a bad one, from a made-up shop app.
- The status `proposed`. Only the owner makes a rule `adopted`.

Never include names, code or links from a client or a private project.

## Publish a version

For the owner:

1. In `CHANGELOG.md`, rename `Unreleased` to the new version and date.
2. Push to `main`, and wait for the checks to pass.
3. Tag that commit and publish a release, with the changelog entry as its notes.
