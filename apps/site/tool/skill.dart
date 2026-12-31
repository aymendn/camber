import 'dart:io';

import 'package:camber_site/docs/content.dart';

const _skill = '../../packages/camber/skills/camber-ui';

/// Copies the docs into the skill for coding agents. Run it from `apps/site`
/// after changing the docs or the API: `dart run tool/skill.dart`.
void main() {
  final references = Directory('$_skill/references');
  if (references.existsSync()) references.deleteSync(recursive: true);
  for (final MapEntry(key: path, value: text) in skillFiles().entries) {
    File(path)
      ..createSync(recursive: true)
      ..writeAsStringSync(text);
  }
}

/// What the files of the skill should be, by path.
Map<String, String> skillFiles() {
  final pages = Library().pages.where((page) => page.slug != 'agents');
  final slugs = {for (final page in pages) page.slug};
  final list = StringBuffer();
  String? group;
  for (final page in pages) {
    if (page.group != group) {
      group = page.group;
      list.write('\n**$group**\n\n');
    }
    list.writeln(
      '- [${page.title}](references/${page.slug}.md): ${page.description}',
    );
  }
  final skill = File('$_skill/SKILL.md');
  return {
    skill.path: skill.readAsStringSync().replaceFirst(
      RegExp('<!-- pages -->.*<!-- /pages -->', dotAll: true),
      '<!-- pages -->\n$list\n<!-- /pages -->',
    ),
    for (final page in pages)
      '$_skill/references/${page.slug}.md': page.raw.replaceAllMapped(
        // Links between the pages work without the site.
        RegExp('${RegExp.escape(origin)}docs/([a-z-]+)/'),
        (match) => slugs.contains(match[1]) ? '${match[1]}.md' : match[0]!,
      ),
  };
}
