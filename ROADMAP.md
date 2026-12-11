# Roadmap

## Active for consumers

- Cover every file type consumers check with fixtures, and leave no consumer a copy of any rule. Consumers apply the package to `.md`, `.swift`, `.txt` and `.py` files (checked 2026-12-11), and fixtures cover only Markdown and Swift. One consumer keeps its own copy of `Dashes` for TypeScript, JavaScript, Svelte, CSS, HTML, JSON and SQL, because it wants only that rule on those files. Vale 3.30.0 turns on one rule for a file type with `HouseStyle.Dashes = YES` in its section and no `BasedOnStyles`, and `Dashes` alerts in all seven of those types; in `.py` the word rules read `#` comments but not docstrings or strings, and in `.txt` `Headings` never runs (checked 2026-12-11). Start from that copy, add a should-alert and a should-pass fixture per file type for each rule that runs on it, document in the README how a consumer turns on one rule for a file type, and have the release notes tell that consumer to replace its copy. Done when every file type in any consumer's `.vale.ini` has fixtures and no consumer holds a rule file this package also ships. Prior work: searched 2026-12-10, none found for a shared package that tests rules per file type; mui/material-ui (MIT) `.vale.ini` lines 1–30 shows the per-file-type `[CHANGELOG*.md]` section and `[formats]` mapping to learn from for the README text.

## Active in the package

- Keep the two copies of the word pattern in the `Headings` exception from drifting. The pattern lists its word kinds and the shared name list once before the slash and once after it (`HouseStyle/Headings.yml:17`); the copies match today, but a name added to one copy alone allows the name on its own and flags it after a slash, or the reverse. Done when the rule tests fail on a name present in only one copy. Prior work: searched 2026-12-10, none found; Vale's `exceptions` array (`capitalization.go` lines 22–23, 54–56) takes plain words and builds the pattern itself, which would remove the duplicated pattern if the slash case can be expressed that way, so test that first.

## Icebox

- Check Python docstrings. Without the `python` grammar, Vale 3.30.0 reads only `#` comments in `.py` files, so `Promotional` and `Filler` skip docstrings; whether `Grammars = python` changes that is not checked.
