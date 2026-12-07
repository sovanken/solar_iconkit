# API reference

[← Back to the README](https://github.com/sovanken/solar_iconkit/blob/main/README.md)

Everything the package exports. For copy-paste usage see [recipes](recipes.md).

## SolarIcon widget

<!-- snippet: skip -->
```dart
const SolarIcon(
  String name, {
  Key? key,
  SolarIconStyle? style,            // null: nearest SolarIconTheme, then linear
  double? size,                     // null: IconTheme size, then 24
  Color? color,                     // null: IconTheme color, then Color(0xDD000000)
  double opacity = 1.0,
  String? semanticLabel,
  TextDirection? textDirection,
  bool matchTextDirection = false,
  BoxFit fit = BoxFit.contain,
  AlignmentGeometry alignment = Alignment.center,
  BlendMode blendMode = BlendMode.srcIn,
  List<Shadow>? shadows,
})
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` (positional) | `String` | required | Base icon name, for example `'home-2'`. Use [`SolarIcons`](#solaricons-constants) constants for autocomplete. Retired names are redirected. An unknown name throws a `FlutterError` in debug builds and renders as empty space in release builds (see [Troubleshooting](advanced.md#troubleshooting)). |
| `style` | `SolarIconStyle?` | `null` (nearest `SolarIconTheme`, then `linear`) | Which of the six visual styles to render. |
| `size` | `double?` | `null` (inherits from `IconTheme`, then 24) | Width and height in logical pixels. The SVG scales uniformly, so any positive value stays crisp. |
| `color` | `Color?` | `null` (inherits from `IconTheme`, then `Color(0xDD000000)`) | Fill/stroke color, applied via `ColorFilter.mode(color, blendMode)`. |
| `opacity` | `double` | `1.0` | Multiplier on top of `color`'s alpha. Combined with `IconTheme.opacity`. Asserted to be in `[0.0, 1.0]`. |
| `semanticLabel` | `String?` | `null` | Read by screen readers. When null, the icon is wrapped in `ExcludeSemantics` so decorative usages are silent. |
| `matchTextDirection` | `bool` | `false` | Mirror the icon horizontally under RTL. Set true for directional icons like arrows. |
| `textDirection` | `TextDirection?` | `null` | Explicit direction override; falls back to `Directionality.of(context)`. |
| `fit` | `BoxFit` | `BoxFit.contain` | How the SVG is inscribed in its size box. |
| `alignment` | `AlignmentGeometry` | `Alignment.center` | Alignment within the size box. |
| `blendMode` | `BlendMode` | `BlendMode.srcIn` | How `color` is composited onto the SVG. `srcIn` recolors while keeping alpha; `BlendMode.dst` disables recoloring. |
| `shadows` | `List<Shadow>?` | `null` | Drop shadows painted as blurred, offset copies under the icon, like `Icon.shadows`. Keep the list short in scrolling contexts. |
| `key` | `Key?` | `null` | Standard Flutter widget key. |

**How coloring works internally.** The widget applies `ColorFilter.mode(color, BlendMode.srcIn)` to the rendered SVG. `srcIn` keeps the source alpha (so opacity is preserved) and replaces the source color with the chosen color. This is why duotone styles — which use `opacity="0.5"` on their secondary path — retain their two-tone effect while adopting your chosen base color.

**How color and size resolve** (matches Flutter's built-in `Icon` widget):
1. If the parameter is passed explicitly on the widget, use it.
2. Otherwise read from `IconTheme.of(context)`.
3. Fall back to defaults (24 px, `Color(0xDD000000)`).

Wrap subtrees in `IconTheme` to theme every `SolarIcon` inside them at once — see [Honoring IconTheme](recipes.md#honoring-icontheme).

**Const-friendly.** `SolarIcon`'s constructor is `const`, so instances can be used in `const` contexts and will not rebuild unless their inputs change.

**Static helpers.**
- `SolarIcon.assetPath(name, style)` — the raw asset path for advanced use (custom widgets, precache).
- `SolarIcon.packageName` — the `'solar_iconkit'` string, useful when passing to `SvgAssetLoader` directly.

## SolarIconStyle enum

<!-- snippet: skip -->
```dart
enum SolarIconStyle {
  linear,       // Folder: 'linear'
  outline,      // Folder: 'outline'
  broken,       // Folder: 'broken'
  bold,         // Folder: 'bold'
  lineDuotone,  // Folder: 'line_duotone'
  boldDuotone,  // Folder: 'bold_duotone'
}
```

Each member exposes a `folderName` property that maps to the asset subdirectory:

```dart
SolarIconStyle.linear.folderName        // 'linear'
SolarIconStyle.lineDuotone.folderName   // 'line_duotone'
```

You rarely need `folderName` — the widget uses it internally to resolve the asset path.

Iterate every style:

```dart
for (final style in SolarIconStyle.values) {
  print('${style.name} -> ${style.folderName}');
}
```

## SolarIconTheme

Supplies the default style for a subtree, the way `IconTheme` supplies size and colour.

| Member | Type | Meaning |
| --- | --- | --- |
| `style` | `SolarIconStyle` | The style descendants use when they do not set one. |
| `SolarIconTheme.of(context)` | `SolarIconStyle` | Nearest theme's style, or `linear` if there is none. |
| `SolarIconTheme.maybeOf(context)` | `SolarIconStyle?` | Nearest theme's style, or null if there is none. |

```dart
SolarIconTheme(
  style: SolarIconStyle.boldDuotone,
  child: MyApp(),
)
```

Resolution order for a `SolarIcon`: the widget's own `style:`, then the nearest `SolarIconTheme`, then `SolarIconStyle.linear`.

## SolarIcons constants

Generated file: `lib/src/solar_iconkit_data.g.dart`. Exposes every base icon name as a `static const String` on the `SolarIcons` class, plus an `all` list of every name sorted alphabetically and a `legacyAliases` map of retired names.

<!-- snippet: skip -->
```dart
class SolarIcons {
  static const String home = 'home';
  static const String home2 = 'home-2';
  static const String heart = 'heart';
  static const String rocket = 'rocket';
  static const String caseIcon = 'case';       // reserved-word rename
  static const String fourK = 'four-k';        // was `4k` before Solar renamed it
  // ... 1,721 total constants

  static const List<String> all = <String>[/* every icon */];

  /// Retired name -> current name, for the 83 icons Solar has renamed.
  static const Map<String, String> legacyAliases = <String, String>{
    'magnifer': 'magnifier',
    '4k': 'four-k',
    // ...
  };
}
```

Retired names also survive as `@Deprecated` constants whose value is the
replacement, so old code keeps compiling and rendering the same glyph:

<!-- snippet: deprecated-ok -->
```dart
SolarIcons.magnifer   // == 'magnifier', flagged by the analyzer
SolarIcon('magnifer') // raw strings are redirected via legacyAliases
```

**Categories**

Solar groups its icons into 37 categories, exposed as a const map — useful for a sectioned picker:

```dart
SolarIcons.categories['Arrows']!.length;   // 76
SolarIcons.categories.keys.length;         // 37

SolarIcons.categoryOf('home-2');            // 'UI'
SolarIcons.categoryOf('magnifier');         // 'Search'
SolarIcons.categoryOf('magnifer');          // 'Search' — retired names resolve too
SolarIcons.categoryOf('not-an-icon');       // null
```

Every name in `categories` is also in `all`. The reverse is not quite true: one icon (`trellis`) is retained for backwards compatibility after upstream hid it, so it belongs to no category.

**Naming rules applied by the generator:**

| Input                   | Output identifier | Rule                                    |
| ----------------------- | ----------------- | --------------------------------------- |
| `home`                  | `home`            | plain identifier                        |
| `home-2`                | `home2`           | kebab-case to camelCase                 |
| `alt-arrow-down`        | `altArrowDown`    | multi-word camelCase                    |
| `4k`                    | `i4k`             | leading digit prefixed with `i` (now a deprecated alias of `fourK`) |
| `case`                  | `caseIcon`        | Dart reserved word suffixed with `Icon` |
| `duplicate` (colliding) | `duplicate2`      | collision resolved with numeric suffix  |

Reserved words that get the `Icon` suffix include (but are not limited to): `case`, `catch`, `class`, `const`, `continue`, `default`, `do`, `else`, `enum`, `extends`, `false`, `final`, `finally`, `for`, `if`, `in`, `is`, `new`, `null`, `rethrow`, `return`, `super`, `switch`, `this`, `throw`, `true`, `try`, `var`, `void`, `while`, `with`, plus Dart built-in identifiers and contextual keywords.

**Practical examples:**

```dart
// Direct usage
SolarIcon(SolarIcons.altArrowDown)

// Programmatic — the icon name is just a string
final String iconName = SolarIcons.rocket;
SolarIcon(iconName, style: SolarIconStyle.bold)

// Iterate every icon (e.g. for a picker)
for (final name in SolarIcons.all) {
  print(name);
}

// Look up existence
final exists = SolarIcons.all.contains('home-2');
```

`SolarIcons` is a namespace class with a private constructor — it cannot be instantiated.

## Style guide

The six Solar styles have distinct SVG structures. Understanding their character helps pick the right one for a UI role.

**Linear**
Thin 1.5 px stroke around the shape, no fill. Feels light, hairline, precise. Use for chrome, tab bars, form field decorations, and any high-density UI.

**Outline**
The same silhouette as Linear, but rendered as a filled path with `evenodd` cutouts — the outline is created by the filled shape's boundary. Corners tend to look slightly heavier than Linear at the same rendered size. Use where you want a marginally more substantial outline without going bold.

**Broken**
Same 1.5 px stroke weight as Linear, but with intentional gaps in the stroke path (like broken pen strokes). Playful and friendly, well-suited to empty states, illustrations, and casual UIs.

**Bold**
Fully filled solid shape. High contrast, strong presence. Use for active states in navigation, primary CTAs, and emphasis.

**Line Duotone**
Linear stroke with an additional path that has `opacity="0.5"` — that path acts as a light accent behind or beside the main stroke. Adds depth without going fully solid.

**Bold Duotone**
Bold filled shape with a secondary path at `opacity="0.5"` for the accent. The richest style; feels illustrative. Use for feature highlights, onboarding, and hero areas.

**Recommendation.** Default to `linear` for UI chrome, promote to `bold` for selected/active states, and reserve `boldDuotone` for feature moments.
