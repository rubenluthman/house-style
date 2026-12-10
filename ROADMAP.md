# Roadmap

## Active

- Word the `Headings` message (`HouseStyle/Headings.yml:2`) and its README rules row as "American technical style guides write headings in sentence case", without naming the companies behind those guides, as the house style paragraph already does. Public text cites only open-source work. Ships in the next release.
- Tighten `Headings` from Vale's default `threshold` of 0.8 to 1.0. At 0.8, a heading of five or more words passes with one miscased word, such as `Option 2: Print / Save to PDF`. 1.0 also flags multi-word names whose later word is capitalized, so before the release, run the consumers' headings through it and have the release notes tell consumers to add a `TokenIgnores` entry for each multi-word name it flags, since the roll-out stops at a consumer whose check fails.
- Test and document the rules on more file types. One consumer applies `HouseStyle` to Python files, which no fixture covers; another keeps its own copy of `Dashes` for TypeScript, JavaScript, Svelte, CSS, HTML, JSON and SQL. Start from that copy, add a fixture per file type, and have the release notes tell that consumer to replace its copy.
- Waits on commit-checks moving its workflow template from Vale 3.26.0 to 3.29.0 or later, which anchors the list-number pattern (vale-cli/vale#1237). Then move `rules.yml` and `release.yml` to the same Vale, check that a bare `v0.3.6 release notes` passes, and drop the README advice to wrap a leading version in backticks.
