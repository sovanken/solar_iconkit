// End-to-end tests for `dart run solar_iconkit:subset` (bin/subset.dart).
//
// The tool keeps all of its logic private and reads the package location from
// the working directory's `.dart_tool/package_config.json`, so each test
// builds a throwaway "consumer app" in a temp directory, points its package
// config at this repository, and runs the script as a subprocess.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Absolute path of the script under test. `flutter test` runs with the
/// package root as the working directory.
final String _script = File('bin/subset.dart').absolute.path;

/// This repository, as a directory URI the tool's package lookup understands.
final String _packageRootUri = Directory.current.absolute.uri.toString();

late Directory _app;

/// Copying a whole style folder (~1,500 files) takes ~30 s on Windows,
/// right at the default per-test timeout.
const _copyAllTimeout = Timeout(Duration(minutes: 3));

/// Writes a Dart source file into the fixture app, creating parent folders.
/// [relative] always uses forward slashes; `File` accepts them on Windows too.
void _source(String relative, String contents) {
  File('${_app.path}/$relative')
    ..createSync(recursive: true)
    ..writeAsStringSync(contents);
}

Future<ProcessResult> _run(List<String> args) {
  return Process.run(
    'dart',
    [_script, ...args],
    workingDirectory: _app.path,
    // `dart` is a .bat shim on Windows, which only resolves through a shell.
    runInShell: Platform.isWindows,
  );
}

/// Names of the SVGs (without extension) in `<out>/<folder>`.
Set<String> _icons(String folder, {String out = 'assets/solar'}) {
  final dir = Directory('${_app.path}/$out/$folder');
  if (!dir.existsSync()) return {};
  return dir
      .listSync()
      .whereType<File>()
      .map((f) => f.uri.pathSegments.last)
      .where((n) => n.endsWith('.svg'))
      .map((n) => n.substring(0, n.length - '.svg'.length))
      .toSet();
}

/// Style folders present under the output directory.
Set<String> _folders({String out = 'assets/solar'}) {
  final dir = Directory('${_app.path}/$out');
  if (!dir.existsSync()) return {};
  return dir
      .listSync()
      .whereType<Directory>()
      .map((d) => d.uri.pathSegments.where((s) => s.isNotEmpty).last)
      .toSet();
}

void main() {
  setUp(() {
    _app = Directory.systemTemp.createTempSync('solar_subset_test_');
    File('${_app.path}/.dart_tool/package_config.json')
      ..createSync(recursive: true)
      ..writeAsStringSync('''
{
  "configVersion": 2,
  "packages": [
    {
      "name": "solar_iconkit",
      "rootUri": "$_packageRootUri",
      "packageUri": "lib/",
      "languageVersion": "3.6"
    }
  ]
}
''');
  });

  tearDown(() {
    if (_app.existsSync()) _app.deleteSync(recursive: true);
  });

  group('subset CLI — usage detection', () {
    test('detects SolarIcons.<name> constants', () async {
      _source('lib/main.dart', '''
const a = SolarIcon(SolarIcons.home2);
const b = SolarIcon(SolarIcons.heart, style: SolarIconStyle.bold);
''');
      final r = await _run(['--styles', 'linear']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(_icons('linear'), {'home-2', 'heart'});
      expect(r.stdout, contains('Found 2 icons used in lib.'));
      expect(r.stdout, contains('Copied 2 SVGs into assets/solar'));
    });

    test("detects SolarIcon('<name>') raw strings, single or double quoted",
        () async {
      _source('lib/a.dart', "final a = SolarIcon('bell');");
      _source('lib/nested/b.dart', 'final b = SolarIcon(\n  "home-2",\n);');
      final r = await _run(['--styles', 'linear']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(_icons('linear'), {'bell', 'home-2'});
    });

    test('ignores unknown names and non-Dart files', () async {
      _source('lib/main.dart', '''
final a = SolarIcon(SolarIcons.heart);
final b = SolarIcon('not-a-real-icon');
final c = SolarIcons.notARealIcon;
''');
      _source('lib/notes.txt', 'SolarIcons.bell');
      final r = await _run(['--styles', 'linear']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(_icons('linear'), {'heart'});
    });

    test('retired constants resolve to the shipped asset', () async {
      // `SolarIcons.accumulator` is @Deprecated and holds 'car-battery';
      // there is no accumulator.svg in the package.
      _source('lib/main.dart', '''
// ignore: deprecated_member_use
final a = SolarIcon(SolarIcons.accumulator);
''');
      final r = await _run(['--styles', 'linear']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(_icons('linear'), {'car-battery'});
    });

    test(
      "retired raw-string names resolve to the shipped asset",
      () async {
        // SolarIcon('accumulator') renders car-battery at runtime via
        // SolarIcons.legacyAliases, so the subset needs car-battery.svg.
        _source('lib/main.dart', "final a = SolarIcon('accumulator');");
        final r = await _run(['--styles', 'linear']);
        expect(r.exitCode, 0, reason: '${r.stderr}');
        expect(_icons('linear'), {'car-battery'});
      },
    );

    test('--scan limits which directories are read', () async {
      _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
      _source('src/one/a.dart', 'final a = SolarIcon(SolarIcons.bell);');
      _source('src/two/b.dart', "final b = SolarIcon('home-2');");
      final r = await _run(['--styles', 'linear', '--scan', 'src/one,src/two']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(_icons('linear'), {'bell', 'home-2'});
    });

    test('exits 1 when no icon usage is found', () async {
      _source('lib/main.dart', 'void main() {}');
      final r = await _run(['--styles', 'linear']);
      expect(r.exitCode, 1);
      expect(r.stderr, contains('No icon usage found in lib.'));
      expect(_folders(), isEmpty);
    });
  });

  group('subset CLI — output', () {
    test('--styles limits the folders written, accepting both spellings',
        () async {
      _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
      final r = await _run(['--styles', 'bold, line-duotone,boldDuotone']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(_folders(), {'bold', 'line_duotone', 'bold_duotone'});
      for (final f in ['bold', 'line_duotone', 'bold_duotone']) {
        expect(_icons(f), {'heart'}, reason: f);
      }
      expect(r.stdout, contains('    - assets/solar/bold/'));
      expect(r.stdout, isNot(contains('assets/solar/linear/')));
    });

    test('defaults to all six styles', () async {
      _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
      final r = await _run([]);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(_folders(), {
        'linear',
        'outline',
        'broken',
        'bold',
        'line_duotone',
        'bold_duotone',
      });
      expect(r.stdout, contains('Copied 6 SVGs'));
    });

    test('--out (and --opt=value form) changes the destination', () async {
      _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
      final r = await _run(['--styles=linear', '--out=build/icons']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(_icons('linear', out: 'build/icons'), {'heart'});
      expect(_folders(), isEmpty);
      expect(r.stdout, contains("SolarIcon.assetBasePath = 'build/icons';"));
    });

    test('re-running removes icons that are no longer used', () async {
      _source('lib/main.dart', '''
final a = SolarIcon(SolarIcons.heart);
final b = SolarIcon(SolarIcons.bell);
''');
      var r = await _run(['--styles', 'linear']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(_icons('linear'), {'heart', 'bell'});

      // A file the tool did not write must go too.
      File('${_app.path}/assets/solar/linear/stale.svg').writeAsStringSync('');
      _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
      r = await _run(['--styles', 'linear']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(_icons('linear'), {'heart'});
    });

    test('re-running removes folders of styles no longer selected', () async {
      _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
      var r = await _run(['--styles', 'linear,bold']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      // Anything else the app keeps in the output folder is left alone.
      File('${_app.path}/assets/solar/README.txt').writeAsStringSync('mine');
      r = await _run(['--styles', 'linear']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(_folders(), {'linear'});
      expect(File('${_app.path}/assets/solar/README.txt').existsSync(), isTrue);
    });
  });

  group('subset CLI — runtime icon names', () {
    for (final api in ['all', 'categories', 'legacyAliases']) {
      test('refuses when SolarIcons.$api is referenced', () async {
        _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
        _source('lib/browser/grid.dart', 'final names = SolarIcons.$api;');
        final r = await _run(['--styles', 'linear']);
        expect(r.exitCode, 1);
        expect(r.stderr, contains('Refusing to subset'));
        // Listed by its real path, whatever the platform separator.
        expect(
          r.stderr,
          contains(
              ['lib', 'browser', 'grid.dart'].join(Platform.pathSeparator)),
        );
        expect(_folders(), isEmpty);
      });
    }

    test('--all overrides the refusal and copies every icon', () async {
      _source('lib/main.dart', 'final names = SolarIcons.all;');
      final r = await _run(['--styles', 'linear', '--all']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      final shipped = Directory('assets/icons/linear')
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last)
          .map((n) => n.substring(0, n.length - '.svg'.length))
          .toSet();
      expect(_icons('linear'), shipped);
      expect(_folders(), {'linear'});
    }, timeout: _copyAllTimeout);

    test('--all works with no sources at all', () async {
      final r = await _run(['--styles', 'bold', '--all']);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect(r.stdout, contains('(--all)'));
      expect(_icons('bold'), contains('heart'));
    }, timeout: _copyAllTimeout);
  });

  group('subset CLI — arguments and errors', () {
    test('--help prints usage and writes nothing', () async {
      _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
      final r = await _run(['--help']);
      expect(r.exitCode, 0);
      expect(r.stdout, contains('dart run solar_iconkit:subset [options]'));
      expect(_folders(), isEmpty);
    });

    test('rejects an unknown style with exit code 2', () async {
      _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
      final r = await _run(['--styles', 'linear,thin']);
      expect(r.exitCode, 2);
      expect(r.stderr, contains("Unknown style 'thin'"));
      expect(_folders(), isEmpty);
    });

    test('rejects an unknown flag such as a --style typo', () async {
      _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
      final r = await _run(['--style', 'linear']);
      expect(r.exitCode, 2);
      expect(r.stderr, contains("Unknown argument '--style'"));
      expect(_folders(), isEmpty);
    });

    test('rejects an option given without a value', () async {
      _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
      for (final args in [
        ['--styles'],
        ['--styles', '--all'],
        ['--out='],
      ]) {
        final r = await _run(args);
        expect(r.exitCode, 2, reason: '$args');
        expect(r.stderr, contains('needs a value'), reason: '$args');
      }
      expect(_folders(), isEmpty);
    });

    test('exits 2 when solar_iconkit cannot be located', () async {
      File('${_app.path}/.dart_tool/package_config.json').deleteSync();
      _source('lib/main.dart', 'final a = SolarIcon(SolarIcons.heart);');
      final r = await _run(['--styles', 'linear']);
      expect(r.exitCode, 2);
      expect(r.stderr, contains('Could not locate solar_iconkit'));
    });
  });
}
