/// Route path constants. Use these for navigation to avoid typos and centralize changes.
abstract final class RoutePaths {
  RoutePaths._();

  static const String feed = '/';
  static const String signIn = '/sign-in';
  static const String settings = '/settings';
  static const String createPost = '/create';
  static const String postDetail = '/posts/:id';

  static String postDetailById(String id) => '/posts/$id';
}
