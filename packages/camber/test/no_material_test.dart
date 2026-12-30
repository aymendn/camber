import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lib never imports Material or Cupertino', () {
    final banned = RegExp(
      'package:(flutter/(material|cupertino)|material_ui/|cupertino_ui/)',
    );
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .toList();

    expect(files, isNotEmpty);
    expect(
      files
          .where((file) => banned.hasMatch(file.readAsStringSync()))
          .map((file) => file.path),
      isEmpty,
    );
  });
}
