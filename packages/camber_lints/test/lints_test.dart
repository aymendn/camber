import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

/// Runs the plugin for real: a small app, the analysis server, every rule and
/// its fix.
///
/// The server builds the plugin first, so this takes a while and needs access
/// to pub.dev.
void main() {
  late Directory app;
  late _Server server;

  setUpAll(() async {
    app = Directory.systemTemp.createTempSync('camber_lints');
    final path = app.resolveSymbolicLinksSync();
    final root = Directory('../..').resolveSymbolicLinksSync();
    // The same packages as the workspace, so nothing has to be resolved.
    final config = File('$root/.dart_tool/package_config.json');
    final packages = jsonDecode(config.readAsStringSync()) as Map;
    for (final package in packages['packages'] as List) {
      final map = package as Map;
      map['rootUri'] = config.uri.resolve(map['rootUri'] as String).toString();
    }
    File('$path/.dart_tool/package_config.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(packages));
    File('$path/pubspec.yaml')
        .writeAsStringSync('name: app\nenvironment:\n  sdk: ^3.13.0\n');
    File('$path/analysis_options.yaml').writeAsStringSync(
      'plugins:\n  camber_lints:\n    path: ${Directory.current.path}\n',
    );
    server = await _Server.start(path);
  });

  tearDownAll(() async {
    await server.stop();
    app.deleteSync(recursive: true);
  });

  /// Checks that [rule] finds [before], and that its fix makes it [after].
  void check(
    String name,
    String rule,
    String before,
    String after, {
    String imports = "import 'package:flutter/widgets.dart';",
  }) => test(name, () async {
    String page(String code) => code.startsWith('import')
        ? "import 'package:camber/camber.dart';\n$code\nfinal text = Text('');"
        : "import 'package:camber/camber.dart';\n$imports\n"
              'final Object widget = $code;\n';
    final problems = await server.analyze(page(before));
    expect(problems.map((e) => e.code), contains(rule));
    final problem = problems.firstWhere((e) => e.code == rule);
    expect(await server.fix(problem), page(after));
    final left = await server.analyze(page(after));
    expect(left.map((e) => e.code), isNot(contains(rule)));
  });

  const material = "import 'package:flutter/material.dart' show Colors;";
  check(
    'a Material color becomes its name',
    'camber_raw_color',
    "CButton('Delete', color: Colors.red, onPressed: () {})",
    "CButton('Delete', color: .red, onPressed: () {})",
    imports: "import 'package:flutter/widgets.dart';\n$material",
  );
  check(
    'any other color is wrapped',
    'camber_raw_color',
    "CButton('Go', color: Color(0xFF123456), onPressed: () {})",
    "CButton('Go', color: .from(Color(0xFF123456)), onPressed: () {})",
  );
  check(
    'padding follows the reading direction',
    'camber_fixed_side',
    'Padding(padding: EdgeInsets.only(left: 8, top: 4))',
    'Padding(padding: EdgeInsetsDirectional.only(start: 8, top: 4))',
  );
  check(
    'padding in short syntax too',
    'camber_fixed_side',
    'Padding(padding: .only(right: 8))',
    'Padding(padding: .directional(end: 8))',
  );
  check(
    'alignment follows the reading direction',
    'camber_fixed_side',
    'Align(alignment: Alignment.centerLeft)',
    'Align(alignment: AlignmentDirectional.centerStart)',
  );
  check(
    'alignment in short syntax too',
    'camber_fixed_side',
    'Align(alignment: .topRight)',
    'Align(alignment: .topEnd)',
  );
  check(
    'text is aligned to the start',
    'camber_fixed_side',
    "Text('Hi', textAlign: .left)",
    "Text('Hi', textAlign: .start)",
  );
  check(
    'positions follow the reading direction',
    'camber_fixed_side',
    "Positioned(right: 0, child: Text('Hi'))",
    "PositionedDirectional(end: 0, child: Text('Hi'))",
  );
  check(
    'a color next to a background is removed',
    'camber_color_twice',
    "CButton('Go', color: .red, style: .new(background: .blue), "
        'onPressed: () {})',
    "CButton('Go', style: .new(background: .blue), onPressed: () {})",
  );
  check(
    'Material makes room for widgets',
    'camber_material_import',
    "import 'package:flutter/material.dart';",
    "import 'package:flutter/widgets.dart';",
  );

  test('good code is left alone', () async {
    final problems = await server.analyze('''
import 'package:camber/camber.dart';
import 'package:flutter/material.dart' show MaterialApp;
import 'package:flutter/widgets.dart';

final app = MaterialApp(
  home: Padding(
    padding: const EdgeInsets.only(left: 8, right: 8),
    child: CButton('Go', color: .red, onPressed: () {}),
  ),
);
''');
    expect(problems.where((e) => e.code.startsWith('camber_')), isEmpty);
  });
}

typedef _Problem = ({String code, int offset});

/// Talks to an analysis server about one file.
class _Server {
  new _(this._process, this._root) {
    _process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(_receive);
  }

  static Future<_Server> start(String root) async {
    final process = await Process.start(Platform.resolvedExecutable, [
      'language-server',
      '--protocol=analyzer',
    ]);
    unawaited(process.stderr.drain<void>());
    final server = _Server._(process, root);
    File(server._file).writeAsStringSync('');
    await server._send('server.setSubscriptions', {
      'subscriptions': ['STATUS'],
    });
    await server._send('analysis.setAnalysisRoots', {
      'included': [root],
      'excluded': <String>[],
    });
    return server;
  }

  final Process _process;
  final String _root;
  final Map<String, Completer<Map<String, dynamic>>> _answers = {};
  int _id = 0;
  String _code = '';

  String get _file => '$_root/main.dart';

  void _receive(String line) {
    if (!line.startsWith('{')) return;
    final message = jsonDecode(line) as Map<String, dynamic>;
    _answers.remove(message['id'])?.complete(message);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    Map<String, Object?> params,
  ) async {
    final id = '${_id++}';
    final answer = _answers[id] = Completer();
    _process.stdin.writeln(
      jsonEncode({'id': id, 'method': method, 'params': params}),
    );
    final message = await answer.future;
    if (message['error'] != null) throw StateError('${message['error']}');
    return (message['result'] as Map<String, dynamic>?) ?? {};
  }

  Future<List<_Problem>> analyze(String code) async {
    _code = code;
    await _send('analysis.updateContent', {
      'files': {
        _file: {'type': 'add', 'content': code},
      },
    });
    // Plugins answer later than the server itself, so ask until they do.
    var problems = <_Problem>[];
    for (var i = 0; i < 6; i++) {
      final fixes = [
        for (final offset in _offsets(code))
          ...((await _send('edit.getFixes', {
                'file': _file,
                'offset': offset,
              }))['fixes']
              as List),
      ];
      problems = [
        for (final fix in fixes.cast<Map<String, dynamic>>())
          if (fix['error'] case final Map<String, dynamic> error)
            (
              code: error['code'] as String,
              offset: (error['location'] as Map)['offset'] as int,
            ),
      ];
      if (problems.any((e) => e.code.startsWith('camber_'))) break;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return problems;
  }

  /// The start of every word.
  Iterable<int> _offsets(String code) =>
      RegExp(r'\b\w|\.\w').allMatches(code).map((match) => match.start);

  Future<String> fix(_Problem problem) async {
    final answer = await _send('edit.getFixes', {
      'file': _file,
      'offset': problem.offset,
    });
    final fixes = (answer['fixes'] as List).cast<Map<String, dynamic>>();
    final own = fixes.firstWhere(
      (fix) => (fix['error'] as Map)['code'] == problem.code,
    );
    final change = (own['fixes'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((change) => '${change['id']}'.startsWith('camber.'));
    var code = _code;
    for (final file in (change['edits'] as List).cast<Map<String, dynamic>>()) {
      for (final edit in (file['edits'] as List).cast<Map<String, dynamic>>()) {
        final offset = edit['offset'] as int;
        code = code.replaceRange(
          offset,
          offset + (edit['length'] as int),
          edit['replacement'] as String,
        );
      }
    }
    return code;
  }

  Future<void> stop() async {
    await _send('server.shutdown', {});
    _process.kill();
  }
}
