# Upgrading and versioning

[← Back to the README](https://github.com/sovanken/solar_iconkit/blob/main/README.md)

## Upgrading to 2.0

One breaking change, and most apps need no edit at all.

`SolarIcon.style` is now `SolarIconStyle?` rather than `SolarIconStyle`. It had to become nullable so the widget can tell "no style given" from "explicitly linear" — which is what lets `SolarIconTheme` supply one.

**Constructing icons is unchanged.** `SolarIcon(name)` and `SolarIcon(name, style: ...)` both compile exactly as before, and an icon with no style still renders linear.

Only code that *reads* the field needs a change:

<!-- snippet: skip -->
```dart
// before
SolarIconStyle s = icon.style;
// after
SolarIconStyle s = icon.style ?? SolarIconStyle.linear;
```

Everything else in 2.0 is additive: `SolarIconTheme`, `SolarIcons.categories`, and the `subset` tool.

## Upgrading from 1.0.x

Release 1.1.0 resynced the catalog with upstream Solar. Nothing was removed and no code changes are required to compile — but **eleven icons now render a different drawing under the same name**, because Solar redrew them upstream.

Six of them had their original drawing moved to a new name. If you want to keep exactly what 1.0.x rendered, switch to the name on the right:

| If you used | 1.0.x drawing now lives at |
| --- | --- |
| `SolarIcons.home` | `SolarIcons.house` |
| `SolarIcons.reorder` | `SolarIcons.reorder2` |
| `SolarIcons.stars` | `SolarIcons.stars2` |
| `SolarIcons.cup` | `SolarIcons.mug` |
| `SolarIcons.bill` | `SolarIcons.bill2` |
| `SolarIcons.scale` | `SolarIcons.scaling` |

Five more were redrawn with no replacement name — `phone`, `smartphone-2`, `volume-knob`, `keyboard`, and `cloud-snowfall-minimalistic`. To keep the old artwork for these, pin `solar_iconkit: 1.0.3`.

The remaining 1,236 icons are visually unchanged.

**Renamed constants.** Solar also corrected 56 misspelled names (`magnifer` → `magnifier`, `spedometer-*` → `speedometer-*`, `condicioner` → `conditioner`, and so on). Every old constant still exists and still renders the same glyph — it is marked `@Deprecated` and resolves to the new name, so the analyzer will point you at the replacement:

<!-- snippet: deprecated-ok -->
```dart
SolarIcon(SolarIcons.magnifer)   // still works, deprecation hint in the IDE
SolarIcon(SolarIcons.magnifier)  // preferred
SolarIcon('magnifer')            // raw strings are redirected too
```

See [`SolarIcons.legacyAliases`](api.md#solaricons-constants) for the full old-to-new table.

## Versioning

The package follows [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html):

| Change | Version bump |
| --- | --- |
| Fixes with no catalog or API change | Patch (`2.1.0 -> 2.1.1`) |
| Upstream sync: new icons, redraws, renames kept as `@Deprecated` aliases | Minor (`2.1.0 -> 2.2.0`) |
| Removed constants, changed widget API, changed default style | Major (`2.1.0 -> 3.0.0`) |

Upstream redraws ship in minor releases because a name never stops working, but the artwork under it can change. Each CHANGELOG entry lists every redrawn icon, so pin the previous version if you need the old drawing.

Breaking changes require coordinated upgrades across every consumer. Prefer additive changes where possible; when a break is unavoidable, document the migration path in `CHANGELOG.md`.

**Tagging discipline:** always cut a git tag for every published version (`git tag v2.1.1`). Consumers using the git dependency form should pin `ref:` to a tag, not a branch.

## Other ways to depend on the package

Most apps should use `flutter pub add solar_iconkit`. These forms are for monorepos, forks and local development.

### Path dependency

Best for a monorepo or when the package sits next to the app in a workspace. Add to each consuming project's `pubspec.yaml`:

```yaml
dependencies:
  solar_iconkit:
    path: ../solar_iconkit          # relative to the consumer's pubspec.yaml
```

Then run `flutter pub get`. Changes to the package are picked up instantly by any consumer in the workspace.

**When to use:** local development, single-repo layouts, quick iteration.


### Git dependency

Best when the package lives in its own repo and consumers pull it from Git:

```yaml
dependencies:
  solar_iconkit:
    git:
      url: git@github.com:sovanken/solar_iconkit.git
      ref: v2.1.0                 # a tag, branch, or commit SHA
```

**When to use:** package has its own repo, multiple consumers on different machines.

**Caveats:** every consumer needs SSH access (or use HTTPS + token). Use tags (not `main`) for reproducibility.

### Version pin with dependency_overrides

Best when you want to publish semver-like versions but override to local during development:

```yaml
dependencies:
  solar_iconkit: ^2.2.0

dependency_overrides:
  solar_iconkit:
    path: ../solar_iconkit
```

**When to use:** you want the safety of pinned versions in production but zero friction while making package changes locally.

**Caveats:** an override in `pubspec.yaml` applies everywhere, including CI and release builds, so it must not be committed. Put it in a `pubspec_overrides.yaml` next to `pubspec.yaml` instead (same `dependency_overrides:` key) and add that file to `.gitignore`. Pub picks it up locally, and CI resolves the pinned pub.dev version.
