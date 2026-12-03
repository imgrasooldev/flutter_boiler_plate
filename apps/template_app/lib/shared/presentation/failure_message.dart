import 'package:kit_core/kit_core.dart';

import '../../l10n/l10n.dart';

/// One translated, human sentence for every kind of [Failure].
///
/// Because `Failure` is sealed, adding a new failure type makes this switch
/// fail to compile until a message is written for it.
extension FailureMessageX on Failure {
  String localized(AppLocalizations l10n) => switch (this) {
    NetworkFailure(kind: NetworkFailureKind.offline) => l10n.errorOffline,
    NetworkFailure(kind: NetworkFailureKind.timeout) => l10n.errorTimeout,
    NetworkFailure() => l10n.errorServer,
    AuthFailure() => l10n.errorSession,
    NotFoundFailure() => l10n.errorNotFound,
    ConflictFailure() => l10n.errorConflict,
    StorageFailure() => l10n.errorStorage,
    ValidationFailure() => l10n.errorValidation,
    UnexpectedFailure() => l10n.errorGeneric,
  };
}
