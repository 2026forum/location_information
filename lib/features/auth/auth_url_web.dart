import 'package:web/web.dart' as web;

String get currentUrl => web.window.location.href;

String get baseUrl {
  final origin = web.window.location.origin;
  final path = web.window.location.pathname;
  if (path.endsWith('/')) return '$origin$path';
  return '$origin$path/';
}
