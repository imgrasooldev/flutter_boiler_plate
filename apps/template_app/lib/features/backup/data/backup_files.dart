import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Moves backup files in and out of the app: the system share sheet to save
/// one (Drive, e-mail, Files…), the file picker to bring one back.
///
/// An interface so tests never touch platform plugins.
abstract interface class BackupFiles {
  Future<void> save(String fileName, String contents);

  /// `null` when the user cancels.
  Future<String?> open();
}

class PlatformBackupFiles implements BackupFiles {
  const new();

  @override
  Future<void> save(String fileName, String contents) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(contents, flush: true);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }

  @override
  Future<String?> open() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    return picked == null ? null : await picked.xFile.readAsString();
  }
}
