# Roadmap

## Active for consumers

## Active in the package

- Keep the two copies of the word pattern in the `Headings` exception from drifting. The pattern lists its word kinds and the shared name list once before the slash and once after it (the `exceptions` entry in `HouseStyle/Headings.yml`); the copies match today, but a name added to one copy alone allows the name on its own and flags it after a slash, or the reverse. Done when the rule tests fail on a name present in only one copy. Prior work: searched 2026-12-10, none found; Vale's `exceptions` array (`capitalization.go` lines 22–23, 54–56) takes plain words and builds the pattern itself, which would remove the duplicated pattern if the slash case can be expressed that way, so test that first. Rechecked 2026-12-16 with `find-existing --github` (log 366eee): none found.
