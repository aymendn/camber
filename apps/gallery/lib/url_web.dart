import 'dart:js_interop';

@JS('history.state')
external JSAny? get _state;

@JS('history.replaceState')
external void _replaceState(JSAny? state, String title, String url);

/// Shows the open page in the address bar, to share or reload it.
void showInUrl(String page) {
  final url = Uri.base.replace(
    queryParameters: {...Uri.base.queryParameters, 'c': page},
  );
  // Keeps the state, which Flutter uses for the back button.
  _replaceState(_state, '', '$url');
}
