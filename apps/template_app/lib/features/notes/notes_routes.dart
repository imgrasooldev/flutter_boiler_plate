/// Every notes URL, in one place. Screens navigate with these, never with
/// hand-written strings.
abstract final class NotesRoutes {
  static const list = '/notes';
  static const editorPattern = '/note/:id';
  static const create = '/note/new';

  static String edit(String id) => '/note/$id';

  /// `new` in the path means "create".
  static String? idFromPath(String? value) => value == 'new' ? null : value;
}
