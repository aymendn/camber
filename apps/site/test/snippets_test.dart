import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:camber_site/home.dart' show setupCode;
import 'package:camber_site/home/examples.dart' show themeCode;
import 'package:test/test.dart';

/// Every code sample must compile against the package, so none can go stale:
/// the docs, both READMEs, the skill, the comments in the code and the code
/// shown in the gallery.
///
/// Samples may use names they do not declare, such as `save` or `Settings`.
/// Everything that starts with a C has to exist.
void main() {
  test('all code samples compile', () async {
    final root = Directory('../..').resolveSymbolicLinksSync();
    final samples = <({String where, String code})>[
      for (final path in [
        'README.md',
        'packages/camber/README.md',
        'apps/site/content/docs',
        'packages/camber/skills/camber-ui/SKILL.md',
      ])
        for (final file in _files('$root/$path', '.md')) ..._markdown(file),
      for (final file in _files('$root/packages/camber/lib', '.dart'))
        ..._comments(file),
      for (final file in _files('$root/apps/gallery/lib', '.dart'))
        ..._gallery(file),
      (where: 'home page, theme', code: themeCode),
      (where: 'home page, setup', code: setupCode),
    ];
    expect(samples.length, greaterThan(100));

    // A project of its own, which reuses the packages of this one.
    final project = Directory.systemTemp.createTempSync('camber_snippets');
    addTearDown(() => project.deleteSync(recursive: true));
    final config = File('$root/.dart_tool/package_config.json');
    final packages = jsonDecode(config.readAsStringSync()) as Map;
    for (final package in packages['packages'] as List) {
      final map = package as Map;
      map['rootUri'] = config.uri.resolve(map['rootUri'] as String).toString();
    }
    final path = project.resolveSymbolicLinksSync();
    File('$path/.dart_tool/package_config.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(packages));
    File('$path/pubspec.yaml')
        .writeAsStringSync('name: snippets\nenvironment:\n  sdk: ^3.13.0\n');
    for (final (i, sample) in samples.indexed) {
      File('$path/sample_$i.dart').writeAsStringSync(_wrap(sample.code));
    }

    final result = await Process.run('dart', [
      'analyze',
      '--format=json',
      path,
    ]);
    final output = result.stdout as String;
    final report = jsonDecode(output.substring(output.indexOf('{'))) as Map;
    final problems = <String>[];
    final placeholders = <String>{};
    // Unknown names first.
    final items = (report['diagnostics'] as List).cast<Map<String, dynamic>>()
      ..sort((a, b) => _rank(a).compareTo(_rank(b)));
    for (final item in items) {
      final severity = item['severity'] as String;
      final message = item['problemMessage'] as String;
      final location = item['location'] as Map;
      final file = location['file'] as String;
      final start = (location['range'] as Map)['start'] as Map;
      final line = start['line'] as int;
      if (severity != 'ERROR') continue;
      // One unknown name can make the rest of its sample fail too.
      if (_isPlaceholder(message)) placeholders.add(file);
      if (placeholders.contains(file) && _followsPlaceholder(message)) continue;
      final i = int.parse(RegExp(r'sample_(\d+)').firstMatch(file)![1]!);
      final code = File(file).readAsLinesSync()[line - 1].trim();
      final where = samples[i].where.replaceFirst('$root/', '');
      problems.add('$where: $message\n    $code');
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 3)));
}

Iterable<File> _files(String path, String extension) {
  if (FileSystemEntity.isFileSync(path)) return [File(path)];
  final directory = Directory(path);
  if (!directory.existsSync()) return const [];
  return directory
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith(extension));
}

final _fence = RegExp(r'^```dart\n(.*?)^```', multiLine: true, dotAll: true);

Iterable<({String where, String code})> _markdown(File file) sync* {
  final text = file.readAsStringSync();
  for (final match in _fence.allMatches(text)) {
    final line = '\n'.allMatches(text.substring(0, match.start)).length + 1;
    yield (where: '${file.path}:$line', code: match[1]!);
  }
}

Iterable<({String where, String code})> _comments(File file) sync* {
  final lines = file.readAsLinesSync();
  final code = StringBuffer();
  int? start;
  for (final (i, line) in lines.indexed) {
    final text = line.trimLeft();
    if (text.startsWith('/// ```')) {
      if (start != null) {
        yield (where: '${file.path}:$start', code: '$code');
        start = null;
      } else if (text == '/// ```dart') {
        start = i + 1;
        code.clear();
      }
    } else if (start != null) {
      code.writeln(text.replaceFirst(RegExp('^/// ?'), ''));
    }
  }
}

Iterable<({String where, String code})> _gallery(File file) {
  final unit = parseString(
    content: file.readAsStringSync(),
    throwIfDiagnostics: false,
  );
  final finder = _CodeFinder(file.path, unit.lineInfo);
  unit.unit.accept(finder);
  return finder.found;
}

class _CodeFinder extends RecursiveAstVisitor<void> {
  new(this.path, this.lines);

  final String path;
  final LineInfo lines;
  final found = <({String where, String code})>[];

  @override
  void visitNamedExpression(NamedExpression node) {
    final value = node.expression;
    if (node.name.label.name == 'code' && value is StringLiteral) {
      final code = value.stringValue;
      if (code != null) {
        final line = lines.getLocation(node.offset).lineNumber;
        found.add((where: '$path:$line', code: code));
      }
    }
    super.visitNamedExpression(node);
  }
}

String _wrap(String code) {
  final material = RegExp(r'\b(Scaffold|MaterialApp|Theme)\b').hasMatch(code);
  final imports =
      '''
import 'dart:async';
import 'package:camber/camber.dart';
import 'package:flutter/${material ? 'material' : 'widgets'}.dart';
''';
  if (code.contains("import 'package:")) return code;
  final body = code.trim();
  final declares = RegExp(
    r'^(@\w+\s+)?(abstract |final |sealed |base )*(class|enum|extension|typedef|mixin) '
    r'|^void main\(',
    multiLine: true,
  ).hasMatch(body);
  if (declares) return '$imports$body';
  final lines = body.split('\n');
  final last = lines.lastWhere((line) => !line.trimLeft().startsWith('//'));
  final end = last.replaceFirst(RegExp(r'\s*//.*$'), '');
  if (!end.endsWith(';') && !end.endsWith('}')) {
    // One value, or several below each other.
    for (final (i, line) in lines.indexed) {
      if (line.isEmpty || RegExp(r'^[\s)\]}/]').hasMatch(line)) continue;
      if (i > 0) lines[i - 1] = _withoutComma(lines[i - 1]);
      lines[i] = '${i == 0 ? '' : '; '}final Object? _ = $line';
    }
    lines.last = _withoutComma(lines.last);
    lines.add(';');
  }
  return """
$imports
// The row of the table samples, whose members need a type.
abstract class Order {
  String get id;
  String get status;
  String get price;
  double get total;
}

abstract class _Sample extends State<StatefulWidget> {
  Future<Object?> sample() async {
${lines.join('\n')}
    return null;
  }
}""";
}

String _withoutComma(String line) => line.replaceFirst(RegExp(r',\s*$'), '');

final _undefined = RegExp(
  "(?:Undefined (?:name|class)|The (?:method|function|name)) '([^']+)'",
);

bool _isPlaceholder(String message) {
  final name = _undefined.firstMatch(message)?[1];
  if (name == null) return false;
  final own = message.contains("type '") && !message.contains("type '_Sample'");
  return !own && !RegExp('^C[A-Z]').hasMatch(name);
}

bool _followsPlaceholder(String message) =>
    _isPlaceholder(message) ||
    message.contains('constant') ||
    message.contains("context type '_'") ||
    message.contains('no context type');

int _rank(Map<String, dynamic> item) =>
    _isPlaceholder(item['problemMessage'] as String) ? 0 : 1;
