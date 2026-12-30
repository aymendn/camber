import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:html/dom.dart';

const _control = {
  'import', 'export', 'return', 'if', 'else', 'for', 'while', 'do', 'switch', //
  'case', 'default', 'break', 'continue', 'try', 'catch', 'finally', 'throw',
  'rethrow', 'await', 'async', 'yield', 'when', 'show', 'hide', 'as', 'in',
};
const _literals = {'true', 'false', 'null', 'this', 'super'};
final _capital = RegExp('^_*[A-Z]');

/// Wraps Dart tokens in classed spans without changing the text.
///
/// The Dart scanner handles strings, escapes and interpolation.
void highlight(Element code) {
  final source = code.text.trimRight();
  final unit = parseString(content: source, throwIfDiagnostics: false).unit;
  var offset = 0;
  code.nodes.clear();

  void write(Token token, String? kind) {
    if (token.offset < offset) return;
    if (token.offset > offset) {
      code.append(Text(source.substring(offset, token.offset)));
    }
    code.append(
      kind == null
          ? Text(token.lexeme)
          : (Element.tag('span')
              ..className = kind
              ..text = token.lexeme),
    );
    offset = token.end;
  }

  for (var token = unit.beginToken; ; token = token.next!) {
    for (Token? c = token.precedingComments; c != null; c = c.next) {
      write(c, 'comment');
    }
    if (token.isEof) break;
    if (!token.isSynthetic) write(token, _kind(token));
  }
  code.append(Text(source.substring(offset)));
}

String? _kind(Token token) {
  final text = token.lexeme;
  final next = token.next?.lexeme;
  final previous = token.previous?.lexeme;
  if (token.type.name.contains('STRING')) return 'string';
  if (const {
    TokenType.INT,
    TokenType.DOUBLE,
    TokenType.HEXADECIMAL,
  }.contains(token.type)) {
    return 'number';
  }
  if (text == '@' || previous == '@') return 'function';
  if (_capital.hasMatch(text)) return 'type';
  if (!token.isKeyword && !token.isIdentifier) return null;

  // Words such as show and hide are also ordinary member names.
  final reserved = token.keyword?.isBuiltInOrPseudo == false;
  final member = previous == '.' || previous == '?.' || previous == '..';
  final label = next == ':' && const {'(', ',', '{', '['}.contains(previous);
  if (token.isKeyword && !member && !label && (reserved || next != '(')) {
    if (_control.contains(text)) return 'control';
    return _literals.contains(text) ? 'literal' : 'keyword';
  }
  if (label) return 'label';
  if (const {'int', 'double', 'bool', 'num'}.contains(text)) return 'type';
  return next == '(' ? 'function' : null;
}
