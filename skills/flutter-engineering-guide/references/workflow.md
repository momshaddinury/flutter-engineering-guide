# Tests and workflow

Keeping the rules true after the first week.

<a id="test-can-fail"></a>
### DO write tests that fail when the code breaks.

Status: adopted · Checked by: `review`

A test that cannot fail still costs time to run and read, and it makes you feel safe when you are not. Break the code on purpose once. If the test stays green, delete it.

**Good**

```dart
test('refuses a label another address has', () async {
  final result = await rename(office, ' Home ');

  expect(result, isA<Error>());
  verifyNever(() => repository.renameAddress(any(), any()));
});
```

**Bad**

```dart
test('creates the use case', () {
  expect(RenameAddressUseCase(repository), isNotNull);
});
```

<a id="test-with-the-change"></a>
### DO change the tests in the same PR as the rule.

Status: proposed · Checked by: `review`

Use cases, notifiers and mappers hold the decisions, so test those first. A test written weeks later tends to record what the code does, not what it should do.

<a id="flow-small-prs"></a>
### DO keep each commit and PR to one purpose.

Status: adopted · Checked by: `review`

A reviewer can hold one idea at a time. A change with one purpose can also be undone without losing something else.

**Good**

```text
fix: refuse a duplicate address label
```

**Bad**

```text
fix address label, update theme, bump packages
```

<a id="flow-lint-over-prose"></a>
### DO turn a rule into a lint once a machine can check it.

Status: adopted · Checked by: `review`

People forget, and reviewers get tired. A lint says the same thing every time, and it saves the review for questions that need thought.

**Good**

```yaml
# analysis_options.yaml
plugins:
  flutter_guardian:
    path: packages/flutter_guardian
```

**Trade-off:** A lint that does not run is worse than none, because you think you are covered. Test each lint against a file that breaks it.

<a id="flow-generated-out-of-git"></a>
### PREFER keeping generated files out of git.

Status: proposed · Checked by: `.gitignore`

Generated code has an owner already: the source it came from. A committed copy brings merge conflicts and can be out of date.

**Good**

```text
# .gitignore
*.g.dart
*.freezed.dart
```

**Exceptions:** Files a fresh checkout cannot make with one command, such as Pigeon output in a plugin.
