import 'dart:convert';
import 'dart:io';

/// A code sample, and the file or page it is from.
typedef Sample = ({String where, String code});

/// What is wrong with the [samples] when they are compiled against the
/// packages of the repository at [root].
///
/// Samples may use names they do not declare, such as `save` or `Settings`.
/// Everything that starts with a C has to exist.
Future<List<String>> findProblems(List<Sample> samples, String root) async {
  // A project of its own, which reuses the packages of this one.
  final project = Directory.systemTemp.createTempSync('camber_snippets');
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

  final result = await Process.run('dart', ['analyze', '--format=json', path]);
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
  project.deleteSync(recursive: true);
  return problems;
}

String _wrap(String code) {
  final material = RegExp(r'\b(Scaffold|MaterialApp|Theme)\b').hasMatch(code);
  final imports =
      '''
import 'dart:async';
import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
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
