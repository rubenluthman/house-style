# Development and releases

## Development

Run `scripts/install-hooks.sh` once after cloning to install the Git hooks. `verify_commit.sh` needs `vale`, `jq` and `gitleaks`.

```bash
./scripts/test_rules.sh      # fixture tests; needs vale and jq
./scripts/verify_commit.sh   # rule tests plus shared commit checks
./scripts/build_release.sh   # writes dist/HouseStyle.zip from tracked files
./scripts/test_archive.sh    # loads dist/HouseStyle.zip with vale sync and checks two rules alert
```

The pre-push hook and CI run the rule tests, so a broken rule fails before it can be tagged.

Fixtures in `tests/` use the placeholder `@@EMDASH@@`, which the script replaces with U+2014 in a temporary copy, so the repository never contains an em dash.

## Releasing

1. Update `CHANGELOG.md` with a `## [X.Y.Z]` section and the pinned version in the `Packages` example under "Use in a repository" in the README, run `verify_commit.sh`, and commit.
2. Create an annotated tag with `git tag -a vX.Y.Z` and push `main` and the tag together. Pushing the tag is the release decision: the `release` workflow builds `dist/HouseStyle.zip` from tracked files and publishes the GitHub release with that CHANGELOG section as its notes.

Before publishing, the workflow runs the rule tests, rejects a lightweight tag, checks the archive layout, scans the archive, and loads it with `vale sync` to check that two rules alert. It also fails if the CHANGELOG has no section for the tag or if the release already exists. Run it by hand (`gh workflow run release.yml`) to test it: it runs every step except publishing and uploads the zip as a workflow artifact.

The archive holds one top-level `HouseStyle/` folder, as Vale's [packages documentation](https://docs.vale.sh/keys/packages) requires.
