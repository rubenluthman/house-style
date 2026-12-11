# Roadmap

## Active for consumers

## Active in the package

- Keep the two copies of the word pattern in the `Headings` exception from drifting. The pattern lists its word kinds and the shared name list once before the slash and once after it (`HouseStyle/Headings.yml:17`); the copies match today, but a name added to one copy alone allows the name on its own and flags it after a slash, or the reverse. Done when the rule tests fail on a name present in only one copy. Prior work: searched 2026-12-10, none found; Vale's `exceptions` array (`capitalization.go` lines 22–23, 54–56) takes plain words and builds the pattern itself, which would remove the duplicated pattern if the slash case can be expressed that way, so test that first.
- Read Python files with the `python` grammar. Without it, Vale 3.30.0 finds comments by their delimiters: `Promotional` and `Filler` read `#` comments and multi-line docstrings, skip one-line docstrings, and after a one-line docstring can skip comments or read code as comment text (checked 2026-12-11). Whether `Grammars = python` fixes that is not checked. Done when a fixture with a one-line docstring followed by a `#` comment that holds a flagged word alerts on that comment, and no line of code is checked as prose.
