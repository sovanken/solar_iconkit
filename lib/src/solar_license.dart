import 'package:flutter/foundation.dart';

/// The Solar icons' licence notice, as shown on Flutter's licenses page.
///
/// The icons are CC BY 4.0, which asks apps to credit them. Flutter builds
/// `showLicensePage()` from each dependency's `LICENSE` file, but that file
/// stays plain MIT (it covers the package code, and pub.dev only recognises
/// a licence file that holds a single licence). So the icon notice is added
/// to the [LicenseRegistry] here instead, the first time a `SolarIcon` builds.
const String solarIconsLicenseNotice = '''
Solar icons (assets/icons/ in solar_iconkit)

The icons are the Solar icon set by 480 Design
(https://www.figma.com/community/file/1166831539721848736), licensed under
the Creative Commons Attribution 4.0 International License (CC BY 4.0):
https://creativecommons.org/licenses/by/4.0/

Changes made: the SVGs were taken from the Iconify collection
(@iconify-json/solar), written as one file per icon and style, and minified
with SVGO. The drawings themselves are not altered. No endorsement by
480 Design is implied.

The solar_iconkit package code is licensed separately under the MIT License.''';

bool _registered = false;

/// Adds [solarIconsLicenseNotice] to the [LicenseRegistry] once per process.
/// Cheap after the first call, so the widget calls it on every build.
void ensureSolarLicenseRegistered() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(
    () => Stream<LicenseEntry>.value(
      const LicenseEntryWithLineBreaks(<String>[
        'solar_iconkit',
      ], solarIconsLicenseNotice),
    ),
  );
}
