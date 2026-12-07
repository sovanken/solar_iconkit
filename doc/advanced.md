# Advanced

[← Back to the README](https://github.com/sovanken/solar_iconkit/blob/main/README.md)

## Building an icon picker

The `example/` app contains a full picker; the core loop is:

```dart
class IconPicker extends StatefulWidget {
  const IconPicker({super.key, required this.onPicked});
  final ValueChanged<String> onPicked;

  @override
  State<IconPicker> createState() => _IconPickerState();
}

class _IconPickerState extends State<IconPicker> {
  String _query = '';
  SolarIconStyle _style = SolarIconStyle.linear;

  List<String> get _matches {
    final all = List<String>.from(SolarIcons.all);
    if (_query.isEmpty) return all;
    final q = _query.toLowerCase();
    return <String>[
      for (final n in all) if (n.contains(q)) n,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(onChanged: (v) => setState(() => _query = v)),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 96,
            ),
            itemCount: _matches.length,
            itemBuilder: (context, i) {
              final name = _matches[i];
              return InkWell(
                onTap: () => widget.onPicked(name),
                child: SolarIcon(name, style: _style, size: 36),
              );
            },
          ),
        ),
      ],
    );
  }
}
```

## Precaching for smooth scrolling

`flutter_svg` decodes each SVG the first time it is rendered. In a long list, initial decoding can cause single-frame jank. Precache the icons you know will appear:

```dart
import 'package:flutter_svg/flutter_svg.dart';

Future<void> precacheSolarIcons(
  BuildContext context,
  List<String> names,
  SolarIconStyle style,
) {
  return Future.wait([
    for (final name in names)
      SvgAssetLoader(
        SolarIcon.assetPath(name, style),
        packageName: SolarIcon.assetPackage,
      ).loadBytes(context), // stores the bytes in flutter_svg's cache
  ]);
}
```

Using `SolarIcon.assetPath` and `SolarIcon.assetPackage` keeps this working after you [reduce the bundle size](https://github.com/sovanken/solar_iconkit/blob/main/README.md#reducing-bundle-size). This is the one place you import `flutter_svg` directly, so add it to your own `dependencies` (`flutter pub add flutter_svg`) to satisfy the `depend_on_referenced_packages` lint.

Call from an `initState` or a route enter callback for icons visible in the first few screens.

## Performance notes

**Startup cost is effectively zero.** SVG files are read only when the corresponding `SolarIcon` widget first mounts. Package assets are bundled into the app's asset bundle but not decoded eagerly.

**Per-icon decode cost.** `flutter_svg` parses the SVG (a few hundred bytes) and rasterises to a `Picture` the first time an icon renders — typically well under 1 ms. Subsequent instances of the same icon (same path, same size) reuse the cached picture.

**In lists, first scroll is the bottleneck.** As new cards appear on screen, each unique icon decodes once. To avoid single-frame jank on long lists, precache (see [Precaching](#precaching-for-smooth-scrolling)).

**Widget rebuilds are cheap.** `SolarIcon` is a `const` constructor and `SvgPicture.asset` is efficient to rebuild — the widget layer does not re-decode the SVG.

**Bundle size**: the full set ships every style by default. See [Reducing bundle size](https://github.com/sovanken/solar_iconkit/blob/main/README.md#reducing-bundle-size) for the current figure and how to trim it.

**Do not** put an icon's size in a value that changes every frame (for example a raw animation controller value) — that forces layout recalculation. If you need to animate size, do so with `TweenAnimationBuilder` at reasonable durations, or animate the container's scale via `Transform.scale`.

## Troubleshooting

**`SolarIcon received an unknown icon name` (debug), or an empty space (release).**

The name is not in the catalog. In debug builds `SolarIcon` throws a `FlutterError` that points at the call site; release builds strip that check, so a bad name renders as empty space. Prefer `SolarIcons.<name>` constants, which the analyzer checks. Retired names are fine: they are redirected via `SolarIcons.legacyAliases`. Names that arrive at runtime (from a server, say) should be validated first:

```dart
if (!SolarIcons.all.contains(name)) {
  throw ArgumentError('Unknown icon: $name');
}
```

**`Unable to load asset: assets/icons/linear/xxx.svg` at runtime.**

The base name exists in one style but not another (very rare upstream, but possible). Confirm by inspecting the file system under `packages/solar_iconkit/assets/icons/{style}/`. If the file is genuinely missing, please open an issue.

**Icons look pixelated.**

SVGs do not pixelate. If you observe blurriness, check for parent widgets applying non-integer `Transform.scale` or `FilterQuality.none`.

**Icon color does not update on theme change.**

Verify you are passing a color from `Theme.of(context)` (a rebuild-tracked source), not a captured constant. `SolarIcon` rebuilds when its `color` prop changes; the surrounding widget must also rebuild when the theme changes.

**`flutter_svg` version conflict with another package.**

`solar_iconkit` pins `flutter_svg: ^2.0.10`. If a peer package pins a lower version, run `flutter pub upgrade flutter_svg`. If two packages pin incompatible ranges, use `dependency_overrides` to force a single version.
