<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/sovanken/solar_iconkit/main/media/logo-dark.png">
    <img src="https://raw.githubusercontent.com/sovanken/solar_iconkit/main/media/logo-light.png" alt="solar_iconkit" width="420">
  </picture>
</p>

[![CI](https://github.com/sovanken/solar_iconkit/actions/workflows/ci.yml/badge.svg)](https://github.com/sovanken/solar_iconkit/actions/workflows/ci.yml)
[![codecov](https://codecov.io/gh/sovanken/solar_iconkit/branch/main/graph/badge.svg)](https://codecov.io/gh/sovanken/solar_iconkit)
[![Flutter](https://img.shields.io/badge/Flutter-%E2%89%A53.27-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![pub points](https://img.shields.io/pub/points/solar_iconkit?logo=dart&color=0175C2)](https://pub.dev/packages/solar_iconkit/score)
[![license](https://img.shields.io/badge/license-MIT%20%2B%20CC%20BY%204.0%20icons-blue.svg)](#license-and-attribution)
[![Ko-fi](https://img.shields.io/badge/Support-Ko--fi-FF5E5B?logo=ko-fi&logoColor=white)](https://ko-fi.com/sovanken)

Every [Solar](https://www.figma.com/community/file/1166831539721848736) icon for Flutter: **1,721 icons in 6 native styles**, behind one type-safe widget. Offline, no setup, and it follows your `IconTheme`.

- **Browse and search all icons** (search by meaning, copy the Flutter code): <https://solar-icons-web.vercel.app>
- **Docs with live previews**: <https://solar-icons-web.vercel.app/docs>
- **MCP server**, so AI coding tools can find the right icon: <https://solar-icons-web.vercel.app/mcp>
- **pub.dev**: <https://pub.dev/packages/solar_iconkit>
- **Issues**: <https://github.com/sovanken/solar_iconkit/issues>

## Install and use it in 60 seconds

```bash
flutter pub add solar_iconkit
```

```dart
import 'package:solar_iconkit/solar_iconkit.dart';

SolarIcon(SolarIcons.home2)                              // 24 px, theme colour
SolarIcon(SolarIcons.heart, style: SolarIconStyle.bold)  // pick a style
SolarIcon(SolarIcons.rocket, size: 32, color: Colors.indigo)
```

Set a house style once, and every icon below follows it:

```dart
SolarIconTheme(
  style: SolarIconStyle.boldDuotone,
  child: MyApp(),
)
```

That is the whole API for most apps.

## Why solar_iconkit

- **The whole set, counted honestly.** 1,721 icons × 6 styles = 10,326 SVGs. Packages that advertise "7,000+ Solar icons" are counting the same set by style.
- **Real duotone.** `lineDuotone` and `boldDuotone` are two-tone SVGs. The accent layer keeps its 50% opacity under any colour you pick, which a single-colour icon font cannot do.
- **Upgrades never break your build.** When Solar renames an icon, the old name stays as a `@Deprecated` constant and raw strings are redirected. 83 retired names still compile and render today.
- **Kept in sync, with nothing hidden.** A weekly job compares the package with upstream Solar. Every release lists each new, renamed and *redrawn* icon in the [CHANGELOG](https://github.com/sovanken/solar_iconkit/blob/main/CHANGELOG.md), found by a pixel diff.
- **Ship only what you use.** `dart run solar_iconkit:subset` cuts the ~7.8 MB bundle to what your app references. See [below](#reducing-bundle-size).
- **Built to be depended on.** Verified publisher, 160/160 pub points, CI on Linux, macOS and Windows plus the oldest supported Flutter, and every code example in these docs is compiled in CI.

## Choosing a style

| Style | Looks like | Good for |
| --- | --- | --- |
| `linear` (default) | 1.5 px stroke, no fill | UI chrome, tab bars, dense screens |
| `outline` | Linear's silhouette as a filled outline | A slightly heavier outline |
| `broken` | Linear with deliberate gaps in the stroke | Friendly, casual UIs and empty states |
| `bold` | Solid fill | Selected and active states, primary actions |
| `lineDuotone` | Stroke plus a 50% accent | Depth without going solid |
| `boldDuotone` | Fill plus a 50% accent | Feature highlights, onboarding, hero areas |

A good default: `linear` for chrome, `bold` for the selected state, `boldDuotone` for feature moments.

## Theming

`SolarIcon` reads size, colour and opacity from the nearest `IconTheme`, exactly like Flutter's `Icon`, so `ThemeData.iconTheme` themes every icon in the app. The style comes from the nearest `SolarIconTheme`:

```dart
SolarIconTheme(
  style: SolarIconStyle.linear,
  child: Column(
    children: [
      SolarIcon(SolarIcons.home2),                              // linear, from the theme
      SolarIcon(SolarIcons.home2, style: SolarIconStyle.bold),  // bold, explicit wins
    ],
  ),
)
```

With no theme, icons are `linear`, 24 px, in the ambient icon colour.

## Reducing bundle size

The full asset bundle is about **7.8 MB of actual SVG bytes** (10,326 SVGs across six styles, individually minified). Flutter's tree-shaker cannot remove any of it, because `SolarIcon` resolves asset paths at runtime — so by default the whole set ships whether you use 20 icons or 1,200.

Generate a trimmed set instead:

```bash
dart run solar_iconkit:subset --styles linear,bold
```

It scans your Dart sources for `SolarIcons.<name>` and `SolarIcon('<name>')`, copies just those SVGs into your app, and prints the two lines of setup:

```dart
void main() {
  SolarIcon.assetBasePath = 'assets/solar';
  SolarIcon.assetPackage = null;   // load from the app, not the package
  runApp(const MyApp());
}
```

An app using 20 icons in two styles ships roughly **40 KB instead of 7.8 MB**.

| Flag | Meaning |
| --- | --- |
| `--styles <list>` | Styles to include. Default: all six. |
| `--scan <dirs>` | Directories to scan. Default: `lib` |
| `--out <dir>` | Where to write. Default: `assets/solar` |
| `--all` | Skip scanning, include every icon (still drops unused styles). |

**It refuses to run if your app builds icon names at runtime.** Code that reads `SolarIcons.all`, `SolarIcons.categories` or `SolarIcons.legacyAliases` needs the whole set, and no source scan can tell which icons that is — a subset there would ship blank squares. Use `--all` in that case, which still removes the styles you do not use (six styles down to two is a two-thirds cut on its own).

Re-run it whenever you add icons. Each run rewrites the style folders it manages, and removes styles you no longer select, so dropped icons do not linger. Retired names (`SolarIcon('magnifer')`) are picked up too, and a mistyped flag is an error rather than a silent fallback.

## Accessibility

Screen readers treat unlabeled decorative icons as skippable. Provide a `semanticLabel` on any icon that carries meaning without a visible text label:

```dart
IconButton(
  onPressed: _delete,
  icon: SolarIcon(
    SolarIcons.trashBinTrash,
    semanticLabel: 'Delete this item',
  ),
)
```

Do **not** set `semanticLabel` on icons that sit next to visible descriptive text — the label would be announced twice.

## Upgrading

Upgrades within 2.x need no code changes. Renamed icons keep their old constants, and the analyzer points you at the new name. Redrawn icons are listed in each [CHANGELOG](https://github.com/sovanken/solar_iconkit/blob/main/CHANGELOG.md) entry, so you can pin the previous version if you need an old drawing. Coming from 1.x, see [Upgrading and versioning](https://github.com/sovanken/solar_iconkit/blob/main/doc/migration.md).

## More documentation

- [Recipes](https://github.com/sovanken/solar_iconkit/blob/main/doc/recipes.md): buttons, text fields, lists, navigation, cards, dialogs, animation.
- [API reference](https://github.com/sovanken/solar_iconkit/blob/main/doc/api.md): every `SolarIcon` parameter, constants, naming rules, categories, and the style guide.
- [Advanced](https://github.com/sovanken/solar_iconkit/blob/main/doc/advanced.md): building an icon picker, precaching, performance, troubleshooting.
- [Upgrading and versioning](https://github.com/sovanken/solar_iconkit/blob/main/doc/migration.md): migration notes, the versioning policy, and path, git and override dependencies.
- [Example app](https://github.com/sovanken/solar_iconkit/blob/main/example/lib/main.dart): an interactive icon browser you can run locally.
- API docs on [pub.dev](https://pub.dev/documentation/solar_iconkit/latest/).

Requires Flutter 3.27 or later. Runs on Android, iOS, macOS, Windows, Linux and web.

## License and attribution

- **Icons.** The Solar icon set is by [480 Design](https://www.figma.com/community/file/1166831539721848736), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Commercial use is allowed; attribution is required. This package redistributes the drawings unaltered, minified with SVGO and split into one file per icon and style. See `NOTICE`.
- **Package code.** MIT License. See `LICENSE`.

When shipping an application that uses `solar_iconkit`, credit the icons somewhere users can see it, such as your licenses or about screen:

> Icons: [Solar](https://www.figma.com/community/file/1166831539721848736) by 480 Design, licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

The package adds the Solar CC BY 4.0 notice to Flutter's license registry the first time a `SolarIcon` builds, so `showLicensePage()` lists it under `solar_iconkit` with no extra work.

## Support

`solar_iconkit` is free and open source, and always will be. If it saved you time in your Flutter project, a coffee helps me keep it updated, add features to the [icon browser](https://solar-icons-web.vercel.app), and build more open-source tools for the Flutter community.

[![Support on Ko-fi](https://img.shields.io/badge/Support%20on-Ko--fi-FF5E5B?logo=ko-fi&logoColor=white)](https://ko-fi.com/sovanken)

- Sponsor: <https://ko-fi.com/sovanken>
- Browse icons: <https://solar-icons-web.vercel.app>
- Docs: <https://solar-icons-web.vercel.app/docs>
- MCP server: <https://solar-icons-web.vercel.app/mcp>
- pub.dev: <https://pub.dev/packages/solar_iconkit>
