import 'package:kit_core/kit_core.dart';

import '../entities/{{name.snakeCase()}}.dart';
import '../entities/{{name.snakeCase()}}_draft.dart';

abstract interface class {{name.pascalCase()}}Repository {
  Stream<List<{{name.pascalCase()}}>> watchAll();
  Future<Result<{{name.pascalCase()}}>> save({{name.pascalCase()}}Draft draft);
  Future<Result<void>> delete(String id);
}
