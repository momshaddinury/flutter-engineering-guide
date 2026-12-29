# Changelog

Projects cite rules by id, so the version number says what may happen to an id.

Until 1.0, a new minor version (0.1 to 0.2) may remove a rule or change what it asks. A patch version (0.1.0 to 0.1.1) only fixes words, samples or tools. From 1.0 on, removing a rule or reversing it needs a new major version, and a new rule needs a minor one.

List each change under Added, Changed, Removed or Adopted (a proposed rule that the owner has accepted), and name the rule id.

## 0.5.1 - 2026-12-29

### Added

- Two commands for the Claude Code plugin, `pr-review` and `codebase-review`. Each is a pointer to its part of the review page and holds no method of its own.

### Changed

- Reviewing an existing app: a new part on reviewing one change, `review-change` (proposed). It gives five facts about what a pull request review is for, and eight steps that follow from them: read what was asked before the diff, name the source and the reader of each new branch, try the cases the tests do not, ask what can be deleted, check each rule by its reason, give each finding a fix and say who decides it, step back and name an earlier decision that forces the change into a bad shape, and open the report with the plain picture. It adds no rule ids.
- SKILL.md: a review of one pull request starts at that part.
- `test-thin-services`: the title now says business logic. The rule places logic by asking what would have to change for the code to change, so what the device, the package or the server does stays with the service.

## 0.5.0 - 2026-12-18

### Added

- A page on reviewing an existing app (proposed). It gives the order of a review: the modules from what the user does, the sources to read before the code, shared code before features, one row for every rule, steps that list their files, and a run of the app after each module. It adds no rule ids.
- For agents: `agent-claims`, state the result of a check with who ran it, on which commit, and when.
- `style-part-generated-only` (proposed): do not use `part` for code you write. Keep it for generated files.

### Changed

- SKILL.md: a review or a refactor of code that exists needs every page, and starts with the new page.
- For agents: do not ask when the API contract, a document or the design answers it.
- `test-service-recorded`: a recording says where and when it was recorded.
- `test-widget-logic`: do not check a widget's position or size unless the layout is the promise.

## 0.4.0 - 2026-12-17

### Added

- `flutter_guardian`, the lints that check these rules, now lives in this repo at `packages/flutter_guardian` and has the guide's version. A project loads it by git ref and path. One list says which lint checks which rule, and a test fails when the list and the `Checked by` lines disagree.
- Each lint's message ends with a link to its rule.
- `ui-name-before-tree` (proposed): name a value before the widget tree when it takes more than one step to work out.

### Changed

- `nav-route-enum`: the lint now also flags a literal path given to `go`, `push`, `replace` and `pushReplacement`, so the rule's own bad sample fails.
- `Checked by` now says `(partly)` when a lint catches only some breaks, on `arch-layers`, `arch-domain-owns-contract`, `layer-service-types-stay`, `name-layer-suffix`, `arch-wrap-packages` and `ui-tokens`.
- `name-layer-suffix` names all three lints that check it.
- The page and the script for lessons say "press Create", as GitHub's button does.

## 0.3.0 - 2026-12-17

### Added

- A page on how to contribute a lesson from a project, with an issue form and a script that stops names and data from the project. The skill and the short rules tell an agent to note lessons and to offer to share one at most once a week.
- Files to install the guide as a Claude Code plugin, a Gemini CLI extension and a GitHub Copilot plugin.

### Adopted

- `nav-route-enum`: take every route path and name from the `Routes` enum.
- `nav-id-in-path`: put the id in the path.
- `name-files-folders`: name a file for its class, and use the same folder names in every feature. With `name-layer-suffix`, this settles `…Page` in `view/`, never `…Screen` in `views/`.

### Changed

- README: a section on flutter_template, the reference app.

## 0.2.0 - 2026-12-17

### Added

- A testing page, with seven facts and the rules that follow from them: `test-fail-first`, `test-seams`, `test-thin-services`, `test-fakes`, `test-cheapest`, `test-provider-states`, `test-repository`, `test-widget-logic`, `test-service-recorded`, `test-few-journeys` and `test-coverage`. It ends with its sources.

### Changed

- `test-can-fail` and `test-with-the-change` moved from the workflow page to the testing page. Their ids are the same.
- The sample of `test-can-fail` uses a fake, not a mock.

### Adopted

- `test-with-the-change`

## 0.1.0 - 2026-12-17

The first version.

- 101 rules on 28 pages: 57 adopted and 44 proposed.
- The guide as an agent skill, the short rules as a drop-in `AGENTS.md`, and `install.sh` to add both to a project.
- The site, built from the same Markdown.
