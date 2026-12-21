# Releasing

Packages are published to Typst Universe via the [`typst/packages`](https://github.com/typst/packages) registry,
using the `Lipen/typst-packages` fork.

## Prerequisites

- Push access to `Lipen/typst-fitch` and `Lipen/typst-packages`.
- The `REGISTRY_TOKEN` repository secret in `Lipen/typst-fitch`, with push access to `Lipen/typst-packages`.
- The `COMMIT_SIGNING_KEY` repository secret containing an SSH private key whose public key is registered as a signing key on the GitHub account matching the release commit author (`lipen00@gmail.com`). `release.yml` signs the registry package commit with it.
- An authenticated `gh` CLI (optional, for opening the registry PR).

## Steps

1. On `master`, finalize `CHANGELOG.md` for the release:
   - Move the `[Unreleased]` entries into `## [<version>] - YYYY-MM-DD` and update the comparison links.
   - Commit and push `master`.

2. Prepare the release branch `<version>` (e.g. `0.2.0`) from `master`:
   - Bump `version` in `typst.toml`.
   - Update `@preview/frederic:<version>` imports and `v<version>` links in `README.md`, and imports in `docs/assets/example*.typ`.
   - Run `just ci`.
   - Push the branch:
     ```bash
     git switch -c release/<version>
     git push origin release/<version>
     ```
   Pushing `release/*` triggers `.github/workflows/release.yml`, which runs the tests, verifies that the branch suffix matches the `typst.toml` version, packages the library with `just package out`, fast-forwards the `Lipen/typst-packages` `main` branch to upstream `typst/packages:main`, and pushes `packages/preview/frederic/<version>` to the `frederic-<version>` branch of `Lipen/typst-packages`.

3. Open a PR to `typst/packages` from `Lipen:frederic-<version>` into `main`:
   ```bash
   gh pr create -R typst/packages \
     --head "Lipen:frederic-<version>" \
     --base main \
     --title "frederic:<version>" \
     --body "Description: Fitch-style natural deduction proofs.

   Changes: ..."
   ```
   Wait for the registry CI and maintainers to merge it.

4. Apply the release bump onto `master` without a merge commit:
   ```bash
   git switch release/<version>
   git rebase master
   git switch master
   git merge --ff-only release/<version>
   git push origin master
   ```
   Keep history linear; do not create a merge commit on `master`.

5. Tag the release and push the tag:
   ```bash
   git tag -s v<version> -m "Release <version>"
   git push origin v<version>
   ```
   Pushing a `v*` tag triggers `.github/workflows/publish-gh-release.yml`, which creates the GitHub release and an announcement discussion.
   The release body is not generated from the changelog; edit it manually after the release is created if release notes are desired.
   `v0.*` versions are marked stable (`prerelease: false`).
   If the workflow fails, run the `Publish release (manual)` workflow with the tag as input.

6. Delete the release branch:
   ```bash
   git push origin --delete release/<version>
   git branch -d release/<version>
   ```
