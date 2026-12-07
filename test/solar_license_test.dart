import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solar_iconkit/solar_iconkit.dart';

void main() {
  testWidgets(
      'building a SolarIcon puts the CC BY 4.0 notice on the '
      'licenses page', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: SolarIcon(SolarIcons.home)),
      ),
    );

    final entries = await LicenseRegistry.licenses.toList();
    final solar = entries.where((e) => e.packages.contains('solar_iconkit'));
    expect(solar, hasLength(1), reason: 'registered once, under the package');

    final text = solar.single.paragraphs.map((p) => p.text).join('\n');
    expect(text, contains('480 Design'));
    expect(text, contains('CC BY 4.0'));
    expect(text, contains('https://creativecommons.org/licenses/by/4.0/'));

    // A second build does not register a duplicate.
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: SolarIcon(SolarIcons.home2)),
      ),
    );
    final again = await LicenseRegistry.licenses.toList();
    expect(
      again.where((e) => e.packages.contains('solar_iconkit')),
      hasLength(1),
    );
  });
}
