import 'package:dio/dio.dart';

/// One file in a multipart upload (`ApiClient.upload`).
///
/// Use [UploadFile.bytes] on every platform (web included); [UploadFile.path]
/// streams from disk without loading the file into memory (not on web).
class UploadFile {
  /// [field] is the form field name the backend reads (`file`, `avatar`…).
  const new bytes(
    this.field,
    List<int> this._bytes, {
    required this.filename,
    this.contentType,
  }) : _path = null;

  const new path(
    this.field,
    String this._path, {
    required this.filename,
    this.contentType,
  }) : _bytes = null;

  final String field;
  final String filename;

  /// For example `image/jpeg`. Left out, the server guesses from [filename].
  final String? contentType;

  final List<int>? _bytes;
  final String? _path;

  Future<MultipartFile> toMultipart() async {
    final type = contentType == null ? null : DioMediaType.parse(contentType!);
    final bytes = _bytes;
    if (bytes != null) {
      return MultipartFile.fromBytes(
        bytes,
        filename: filename,
        contentType: type,
      );
    }
    return await MultipartFile.fromFile(
      _path!,
      filename: filename,
      contentType: type,
    );
  }
}
