# Changelog

Projects cite rules by id, so the version number says what may happen to an id.

Until 1.0, a new minor version (0.1 to 0.2) may remove a rule or change what it
asks. A patch version (0.1.0 to 0.1.1) only fixes words, samples or tools. From
1.0 on, removing a rule or reversing it needs a new major version, and a new rule
needs a minor one.

List each change under Added, Changed, Removed or Adopted (a proposed rule that
the owner has accepted), and name the rule id.

## Unreleased

### Adopted

- `nav-route-enum`: take every route path and name from the `Routes` enum.
- `nav-id-in-path`: put the id in the path.
- `name-files-folders`: name a file for its class, and use the same folder
  names in every feature. With `name-layer-suffix`, this settles `…Page` in
  `view/`, never `…Screen` in `views/`.

### Changed

- README: a section on flutter_template, the reference app.

## 0.1.0 - 2026-12-17

The first version.

- 101 rules on 28 pages: 57 adopted and 44 proposed.
- The guide as an agent skill, the short rules as a drop-in `AGENTS.md`, and
  `install.sh` to add both to a project.
- The site, built from the same Markdown.
