# Publishing solar_iconkit to pub.dev

Maintainer notes. End users do not need to read this.

Publishing is driven entirely by a git tag. Nothing is published from a
developer machine, and no pub.dev credential is stored anywhere: the
release workflow authenticates with a short-lived GitHub OIDC token.

## One-time setup (already done)

- pub.dev → `solar_iconkit` → Admin → **Automated publishing**: GitHub
  Actions enabled for `sovanken/solar_iconkit` with tag pattern
  `v{{version}}`.
- The package is owned by the verified publisher `sovanken.com`.

## Every release

1. **Sync icons if needed.** Follow "How the maintainer syncs the catalog"
   in [CONTRIBUTING.md](CONTRIBUTING.md): `python tool/fetch_icons.py`, the
   SVGO pass, then the redraw pixel diff.
2. **Bump `version:`** in `pubspec.yaml` (see the Versioning section of the
   README) and **add the matching `CHANGELOG.md` section**.
3. **Merge through a PR.** CI must be green, including the pana gate
   (160/160).
4. **Tag the merged commit and push the tag:**
   ```bash
   git checkout main && git pull
   git tag -a v2.2.0 -m "2.2.0 - <summary>"
   git push origin v2.2.0
   ```

`.github/workflows/release.yml` then checks that the tag matches
`pubspec.yaml` and that the CHANGELOG has a section for it. It reruns the
full gate, publishes to pub.dev, and creates the GitHub Release from the
CHANGELOG section. If any check fails, nothing is published.

## After publishing

- Confirm the version and its 160/160 score on
  <https://pub.dev/packages/solar_iconkit/score> (scoring takes a few
  minutes).
- If the icon count changed, update the GitHub repository description,
  which repeats it.
- Close the `upstream-sync` issue if the weekly check has not already.

## Fixing a bad release

pub.dev never deletes a version. Publish a fixed patch release. If the bad
version is harmful, also retract it from the package's Admin page on pub.dev
within 7 days of publishing. Retracted
versions stay resolvable for existing lockfiles but are no longer chosen
for new ones.
