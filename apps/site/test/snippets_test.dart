import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:camber_site/home.dart' show setupCode;
import 'package:camber_site/home/examples.dart' show themeCode;
import 'package:test/test.dart';

import 'snippets.dart';

/// Every code sample must compile against the package, so none can go stale:
/// the docs, both READMEs, the skill, the comments in the code and the code
/// shown in the gallery.
///
/// Samples may use names they do not declare, such as `save` or `Settings`.
/// Everything that starts with a C has to exist.
void main() {
  test('all code samples compile', () async {
    final root = Directory('../..').resolveSymbolicLinksSync();
    final samples = <Sample>[
      for (final path in [
        'README.md',
        'packages/camber/README.md',
        'packages/camber_ai/README.md',
        'apps/site/content/docs',
        'packages/camber/skills/camber-ui/SKILL.md',
      ])
        for (final file in _files('$root/$path', '.md')) ..._markdown(file),
      for (final package in ['camber', 'camber_ai'])
        for (final file in _files('$root/packages/$package/lib', '.dart'))
          ..._comments(file),
      for (final file in _files('$root/apps/gallery/lib', '.dart'))
        ..._gallery(file),
      (where: 'home page, theme', code: themeCode),
      (where: 'home page, setup', code: setupCode),
    ];
    expect(samples.length, greaterThan(100));

    final problems = await findProblems(samples, root);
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

Iterable<Sample> _markdown(File file) sync* {
  final text = file.readAsStringSync();
  for (final match in _fence.allMatches(text)) {
    final line = '\n'.allMatches(text.substring(0, match.start)).length + 1;
    yield (where: '${file.path}:$line', code: match[1]!);
  }
}

Iterable<Sample> _comments(File file) sync* {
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

Iterable<Sample> _gallery(File file) {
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
  final found = <Sample>[];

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
