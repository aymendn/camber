import 'dart:convert';
import 'dart:io';

/// Scores Camber agent eval submissions against static analysis, no-Material
/// checks, and behavioral Flutter widget tests.
///
/// Usage (from repo root):
/// `dart run evals/tool/score.dart <submissions-dir> [--min-pass=12]`
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln(
      'Usage: dart run evals/tool/score.dart <submissions-dir> [--min-pass=N]',
    );
    exit(64);
  }
  final submissionsDir = Directory(args.first);
  if (!submissionsDir.existsSync()) {
    stderr.writeln('Submissions directory not found: ${submissionsDir.path}');
    exit(64);
  }
  var minPass = 0;
  var verbose = false;
  String? onlyTask;
  for (final arg in args.skip(1)) {
    if (arg.startsWith('--min-pass=')) {
      minPass = int.parse(arg.substring('--min-pass='.length));
    } else if (arg == '--verbose') {
      verbose = true;
    } else if (arg.startsWith('--task=')) {
      onlyTask = arg.substring('--task='.length);
    }
  }

  final root = Directory.current.resolveSymbolicLinksSync();
  final tasksFile = File('$root/evals/tasks.json');
  final tasks = (jsonDecode(tasksFile.readAsStringSync()) as List)
      .cast<Map<String, dynamic>>()
      .where((t) => onlyTask == null || t['id'] == onlyTask)
      .toList();

  // Materialize a temporary package sharing the workspace's package_config.json
  // and package_graph.json so analysis and flutter test run offline.
  final temp = Directory.systemTemp.createTempSync('camber_eval_run_');
  try {
    final path = temp.resolveSymbolicLinksSync();
    final configFile = File('$root/.dart_tool/package_config.json');
    final config =
        jsonDecode(configFile.readAsStringSync()) as Map<String, dynamic>;
    final packages = (config['packages'] as List).cast<Map<String, dynamic>>();
    for (final pkg in packages) {
      pkg['rootUri'] = configFile.uri
          .resolve(pkg['rootUri'] as String)
          .toString();
    }
    packages.add({
      'name': 'camber_eval_run',
      'rootUri': Uri.directory(path).toString(),
      'packageUri': 'lib/',
      'languageVersion': '3.13',
    });
    File('$path/.dart_tool/package_config.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(config));

    final graphFile = File('$root/.dart_tool/package_graph.json');
    if (graphFile.existsSync()) {
      final graph =
          jsonDecode(graphFile.readAsStringSync()) as Map<String, dynamic>;
      (graph['roots'] as List).add('camber_eval_run');
      (graph['packages'] as List).add({
        'name': 'camber_eval_run',
        'version': '0.0.1',
        'dependencies': ['camber', 'flutter'],
        'devDependencies': ['flutter_test', 'very_good_analysis'],
      });
      File('$path/.dart_tool/package_graph.json')
          .writeAsStringSync(jsonEncode(graph));
    }

    File('$path/pubspec.yaml').writeAsStringSync('''
name: camber_eval_run
environment:
  sdk: ^3.13.0
dependencies:
  camber:
    path: $root/packages/camber
  flutter:
    sdk: flutter
dev_dependencies:
  flutter_test:
    sdk: flutter
  very_good_analysis: any
''');
    File('$path/analysis_options.yaml').writeAsStringSync('''
include: package:very_good_analysis/analysis_options.yaml

linter:
  rules:
    public_member_api_docs: false
    unnecessary_type_name_in_constructor: false
''');

    final forbidden = RegExp(
      r'''import\s+['"]package:flutter/(material|cupertino)\.dart['"]''',
    );

    final presentIds = <String>[];
    final noMaterialById = <String, bool>{};
    for (final task in tasks) {
      final id = task['id'] as String;
      final sub = File('${submissionsDir.path}/$id.dart');
      if (!sub.existsSync()) continue;
      presentIds.add(id);
      final source = sub.readAsStringSync();
      noMaterialById[id] = !forbidden.hasMatch(source);
      File('$path/lib/$id.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(source);
      final testTemplate = File('$root/evals/tests/${id}_test.dart.tmpl');
      File('$path/test/${id}_test.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(testTemplate.readAsStringSync());
    }

    // Batch-analyze all submitted lib files in one dart analyze pass.
    final analyzeErrors = <String, List<String>>{};
    if (presentIds.isNotEmpty) {
      final analyzeRun = await Process.run('dart', [
        'analyze',
        '--format=json',
        'lib',
      ], workingDirectory: path);
      final out = analyzeRun.stdout as String;
      final brace = out.indexOf('{');
      if (brace >= 0) {
        final report = jsonDecode(out.substring(brace)) as Map<String, dynamic>;
        for (final item
            in (report['diagnostics'] as List).cast<Map<String, dynamic>>()) {
          final severity = item['severity'] as String;
          if (severity != 'ERROR' && severity != 'WARNING') continue;
          final location = item['location'] as Map<String, dynamic>;
          final file = location['file'] as String;
          final id = file.split('/').last.replaceFirst('.dart', '');
          final line =
              (location['range'] as Map<String, dynamic>)['start']
                  as Map<String, dynamic>;
          (analyzeErrors[id] ??= []).add(
            '$severity L${line['line']}: ${item['problemMessage']}',
          );
        }
      }
    }

    // Run behavioral widget tests for every submission that compiled cleanly.
    final testPassById = <String, bool>{};
    final testNoteById = <String, String>{};
    for (final id in presentIds) {
      if (!(noMaterialById[id] ?? false) ||
          (analyzeErrors[id]?.isNotEmpty ?? false)) {
        testPassById[id] = false;
        continue;
      }
      final testRun = await Process.run('flutter', [
        'test',
        '--no-pub',
        'test/${id}_test.dart',
      ], workingDirectory: path);
      final ok = testRun.exitCode == 0;
      testPassById[id] = ok;
      if (!ok) {
        final combined = '${testRun.stdout}\n${testRun.stderr}';
        if (verbose) stdout.writeln('--- $id test output ---\n$combined');
        testNoteById[id] = _firstFailure(combined);
      }
    }

    var passed = 0;
    stdout
      ..writeln()
      ..writeln('Task                       | NoMat | Analyze | Test | Note')
      ..writeln('---------------------------+-------+---------+------+-----');
    for (final task in tasks) {
      final id = task['id'] as String;
      final present = presentIds.contains(id);
      final noMat = present && (noMaterialById[id] ?? false);
      final errs = analyzeErrors[id] ?? const [];
      final analyzeOk = present && errs.isEmpty;
      final testOk = present && (testPassById[id] ?? false);
      final note = !present
          ? 'missing file'
          : !noMat
          ? 'imports Material/Cupertino'
          : !analyzeOk
          ? errs.first
          : !testOk
          ? (testNoteById[id] ?? 'widget test failed')
          : '';
      if (noMat && analyzeOk && testOk) passed++;
      stdout.writeln(
        '${id.padRight(26)} | '
        '${noMat ? 'PASS ' : 'FAIL '} | '
        '${analyzeOk ? 'PASS   ' : 'FAIL   '} | '
        '${testOk ? 'PASS' : 'FAIL'} | $note',
      );
    }
    final pct = (passed * 100 / tasks.length).toStringAsFixed(1);
    stdout
      ..writeln()
      ..writeln('Score: $passed / ${tasks.length} ($pct%)');
    if (passed < minPass) exit(1);
  } finally {
    temp.deleteSync(recursive: true);
  }
}

String _firstFailure(String output) {
  for (final line in output.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.contains('Expected:') ||
        trimmed.contains('Actual:') ||
        trimmed.contains('Error:') ||
        trimmed.contains('Exception:')) {
      return trimmed;
    }
  }
  return 'widget test failed';
}
