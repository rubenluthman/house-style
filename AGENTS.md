# AGENTS.md

Vale style package (`HouseStyle/`) loaded by older pins through Vale's `Packages` key. The rules now live in commit-checks (`commit_checks/styles/HouseStyle/`); change them there, not here.

- Word lists live only in `HouseStyle/*.yml`. Every rule needs a `message` stating its reason.
- The house style paragraph lives only in `README.md`, between the `house-style-paragraph` markers.
- Never write a literal em dash in any file; fixtures use `@@EMDASH@@`.
- This repository is public. Never name the owner's private projects or repositories, their paths, or their decision records in files, commit messages, tags, or release notes. A name one project uses belongs in that project's `TokenIgnores`.
- Verify with `./scripts/verify_commit.sh` (needs `vale`, `jq`, `gitleaks`). Run `scripts/install-hooks.sh` once after cloning; the test and release steps are in `docs/development.md`; generic commit checks come from the shared commit-checks package at the release pinned in `.commit-checks.json`. Release zip: `./scripts/build_release.sh`.
- Tags are immutable; repositories pin them. Add words by releasing a new tag.
- Releases reach consumers through the shared commit-checks roll-out; never edit a consumer or file an item there.
