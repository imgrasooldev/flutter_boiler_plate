import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_data/kit_data.dart';

import '../data/backup_files.dart';

enum BackupStatus { idle, working, exported, restored, failed }

class BackupState extends Equatable {
  const new({this.status = BackupStatus.idle, this.summary, this.failure});

  final BackupStatus status;
  final BackupSummary? summary;
  final Failure? failure;

  bool get isWorking => status == BackupStatus.working;

  @override
  List<Object?> get props => [status, summary, failure];
}

/// Export the whole database to a file, or replace it from one.
class BackupCubit extends Cubit<BackupState> {
  new({required this._backup, required this._files, required this._clock})
    : super(const BackupState());

  final DatabaseBackup _backup;
  final BackupFiles _files;
  final Clock _clock;

  Future<void> export() => _run(() async {
    final now = _clock.nowUtc();
    final stamp = now
        .toLocal()
        .toIso8601String()
        .substring(0, 16)
        .replaceAll(':', '');
    await _files.save('backup-$stamp.json', await _backup.exportJson(now: now));
    return const BackupState(status: BackupStatus.exported);
  });

  Future<void> restore() => _run(() async {
    final contents = await _files.open();
    if (contents == null) return const BackupState();
    return switch (await _backup.restoreJson(contents)) {
      Ok(value: final summary) => BackupState(
        status: BackupStatus.restored,
        summary: summary,
      ),
      Err(:final failure) => BackupState(
        status: BackupStatus.failed,
        failure: failure,
      ),
    };
  });

  Future<void> _run(Future<BackupState> Function() work) async {
    if (state.isWorking) return;
    emit(const BackupState(status: BackupStatus.working));
    final result = await guard(work);
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => BackupState(
        status: BackupStatus.failed,
        failure: failure,
      ),
    });
  }
}
