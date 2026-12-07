# Recipes

[← Back to the README](https://github.com/sovanken/solar_iconkit/blob/main/README.md)

Copy-paste patterns for common Flutter widgets. Every example here is analyzed in CI.

## Basic display

```dart
SolarIcon(SolarIcons.home2)                                    // default linear
SolarIcon(SolarIcons.heart, style: SolarIconStyle.bold)        // filled
SolarIcon(SolarIcons.rocket, style: SolarIconStyle.boldDuotone)// duotone
```

## Coloring

Four progressively more integrated approaches:

```dart
// 1. Explicit
SolarIcon(SolarIcons.heart, color: Colors.red)

// 2. Inherit from an ambient IconTheme (matches Flutter's Icon widget)
IconTheme(
  data: const IconThemeData(color: Colors.blueAccent),
  child: SolarIcon(SolarIcons.star),
)

// 3. Theme-driven
SolarIcon(
  SolarIcons.settings,
  color: Theme.of(context).colorScheme.primary,
)

// 4. Duotone keeps its opacity variation while adopting the base color
SolarIcon(
  SolarIcons.rocket,
  style: SolarIconStyle.boldDuotone,
  color: Colors.deepPurple,
)
```

## Sizing

`size` sets both width and height. All Solar icons ship with a 24 × 24 viewBox and scale uniformly.

```dart
SolarIcon(SolarIcons.home2, size: 16)   // dense UI, tables
SolarIcon(SolarIcons.home2, size: 20)   // buttons
SolarIcon(SolarIcons.home2, size: 24)   // default
SolarIcon(SolarIcons.home2, size: 32)   // toolbars
SolarIcon(SolarIcons.home2, size: 48)   // section headers
SolarIcon(SolarIcons.home2, size: 64)   // feature callouts
SolarIcon(SolarIcons.home2, size: 96)   // hero
```

For responsive sizing, drive `size` from `MediaQuery`:

```dart
Builder(builder: (context) {
  final scale = MediaQuery.textScalerOf(context).scale(1);
  return SolarIcon(SolarIcons.home2, size: 24 * scale);
})
```

## In buttons

Icon-only:

```dart
IconButton(
  onPressed: onDelete,
  icon: SolarIcon(SolarIcons.trashBinTrash),
  tooltip: 'Delete',
)
```

Leading icon on a text button:

```dart
FilledButton.icon(
  onPressed: onDownload,
  icon: SolarIcon(SolarIcons.download, size: 18, color: Colors.white),
  label: const Text('Download'),
)

OutlinedButton.icon(
  onPressed: onShare,
  icon: SolarIcon(SolarIcons.share, size: 18),
  label: const Text('Share'),
)
```

Segmented button:

```dart
SegmentedButton<int>(
  segments: [
    ButtonSegment(
      value: 0,
      icon: SolarIcon(SolarIcons.listCheck, size: 16),
      label: const Text('List'),
    ),
    ButtonSegment(
      value: 1,
      icon: SolarIcon(SolarIcons.widget5, size: 16),
      label: const Text('Grid'),
    ),
  ],
  selected: {selectedView},
  onSelectionChanged: (s) => setState(() => selectedView = s.first),
)
```

## In text fields

```dart
TextField(
  decoration: InputDecoration(
    prefixIcon: Padding(
      padding: const EdgeInsets.all(12),
      child: SolarIcon(SolarIcons.magnifier, size: 18),
    ),
    suffixIcon: IconButton(
      icon: SolarIcon(SolarIcons.closeCircle, size: 18),
      onPressed: _clear,
    ),
    hintText: 'Search...',
    border: const OutlineInputBorder(),
  ),
)
```

Note: `prefixIcon` and `suffixIcon` respect a fixed size by default; wrap in `Padding` or set an explicit `prefixIconConstraints` if you need custom sizing.

## In lists and tiles

```dart
ListTile(
  leading: SolarIcon(
    SolarIcons.folder,
    style: SolarIconStyle.boldDuotone,
    color: Colors.amber,
  ),
  title: const Text('Documents'),
  subtitle: const Text('12 files'),
  trailing: SolarIcon(SolarIcons.altArrowRight, size: 18),
  onTap: () {},
)
```

In a `Drawer`:

```dart
Drawer(
  child: ListView(
    children: [
      const DrawerHeader(child: Text('Menu')),
      ListTile(
        leading: SolarIcon(SolarIcons.home2),
        title: const Text('Home'),
        onTap: () {},
      ),
      ListTile(
        leading: SolarIcon(SolarIcons.settings),
        title: const Text('Settings'),
        onTap: () {},
      ),
      ListTile(
        leading: SolarIcon(SolarIcons.logout),
        title: const Text('Sign out'),
        onTap: () {},
      ),
    ],
  ),
)
```

## In app bars and navigation

Bottom navigation bar with active state style switching:

```dart
NavigationBar(
  selectedIndex: _index,
  onDestinationSelected: (i) => setState(() => _index = i),
  destinations: [
    for (final (i, entry) in const [
      ('Home', SolarIcons.home2),
      ('Search', SolarIcons.magnifier),
      ('Profile', SolarIcons.user),
    ].indexed)
      NavigationDestination(
        icon: SolarIcon(entry.$2),
        selectedIcon: SolarIcon(entry.$2, style: SolarIconStyle.bold),
        label: entry.$1,
      ),
  ],
)
```

`NavigationRail` follows the same pattern with `icon` / `selectedIcon`.

`AppBar` leading and actions:

```dart
AppBar(
  leading: IconButton(
    icon: SolarIcon(SolarIcons.hamburgerMenu),
    onPressed: () => Scaffold.of(context).openDrawer(),
  ),
  title: const Text('Solar'),
  actions: [
    IconButton(icon: SolarIcon(SolarIcons.bell), onPressed: () {}),
    IconButton(icon: SolarIcon(SolarIcons.settings), onPressed: () {}),
  ],
)
```

`TabBar`:

```dart
TabBar(
  tabs: [
    Tab(icon: SolarIcon(SolarIcons.gallery)),
    Tab(icon: SolarIcon(SolarIcons.videoLibrary)),
    Tab(icon: SolarIcon(SolarIcons.musicLibrary2)),
  ],
)
```

## In cards and dialogs

```dart
Card(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        SolarIcon(
          SolarIcons.rocket,
          style: SolarIconStyle.boldDuotone,
          size: 40,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 16),
        const Expanded(child: Text('Deploy to production')),
      ],
    ),
  ),
)

AlertDialog(
  icon: SolarIcon(
    SolarIcons.dangerTriangle,
    style: SolarIconStyle.boldDuotone,
    size: 40,
    color: Colors.orange,
  ),
  title: const Text('Delete this item?'),
  content: const Text('This action cannot be undone.'),
  actions: [
    TextButton(onPressed: () {}, child: const Text('Cancel')),
    FilledButton(onPressed: () {}, child: const Text('Delete')),
  ],
)
```

## Animated style transitions

Cross-fade between two styles (for example when a nav item becomes selected):

```dart
AnimatedSwitcher(
  duration: const Duration(milliseconds: 200),
  child: SolarIcon(
    SolarIcons.heart,
    key: ValueKey(_liked ? 'bold' : 'linear'),
    style: _liked ? SolarIconStyle.bold : SolarIconStyle.linear,
    color: _liked ? Colors.red : null,
  ),
)
```

Animate size with a tween:

```dart
TweenAnimationBuilder<double>(
  tween: Tween(begin: 24, end: _big ? 48 : 24),
  duration: const Duration(milliseconds: 250),
  curve: Curves.easeOutCubic,
  builder: (context, size, _) => SolarIcon(SolarIcons.home2, size: size),
)
```

## Honoring IconTheme

`SolarIcon` reads `IconTheme.of(context)` for both size and color when those parameters are left null on the widget. This is the same convention as Flutter's built-in `Icon` widget, so `IconTheme` scoping "just works":

```dart
IconTheme(
  data: const IconThemeData(color: Colors.indigo, size: 20),
  child: Row(children: [
    SolarIcon(SolarIcons.home2),   // picks up indigo + size 20
    SolarIcon(SolarIcons.heart),   // same
  ]),
)
```

Under a `MaterialApp`, `IconTheme.of(context)` returns `Theme.of(context).iconTheme`, so setting `iconTheme:` on your `ThemeData` themes every `SolarIcon` in the app:

```dart
MaterialApp(
  theme: ThemeData(
    iconTheme: IconThemeData(color: Colors.black87, size: 24, opacity: 0.9),
  ),
  home: MyApp(),
)
```

The widget also combines its own `opacity` parameter with `IconTheme.opacity`, so both compose predictably.

## Setting a default style for a subtree

`SolarIcon` reads its size, colour and opacity from the ambient `IconTheme`. Style works the same way through `SolarIconTheme`:

```dart
SolarIconTheme(
  style: SolarIconStyle.boldDuotone,
  child: MyApp(),
)
```

Every `SolarIcon` below renders bold-duotone without repeating `style:`. The rules match `IconTheme`:

```dart
SolarIconTheme(
  style: SolarIconStyle.linear,
  child: Column(
    children: [
      SolarIcon(SolarIcons.home2),                              // linear, from the theme
      SolarIcon(SolarIcons.home2, style: SolarIconStyle.bold),  // bold, explicit wins
      SolarIconTheme(
        style: SolarIconStyle.broken,
        child: SolarIcon(SolarIcons.home2),                     // broken, nearest wins
      ),
    ],
  ),
)
```

With no enclosing theme the default is `SolarIconStyle.linear`, so adding one is never required.

Read the resolved style yourself with `SolarIconTheme.of(context)`, or `SolarIconTheme.maybeOf(context)` when you need to tell "no theme" from "a theme that happens to be linear".

For a project-wide primitive that also fixes size and colour, wrap it once:

```dart
class AppIcon extends StatelessWidget {
  const AppIcon(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => SolarIcon(
        name,
        size: 24,
        color: Theme.of(context).colorScheme.onSurface,
      );
}
```

Leave `style` unset there so `SolarIconTheme` still governs it.
