import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:lists/variables.dart';

const String _backupFormat = 'lists-backup';
const int _backupVersion = 1;

/// The lists read from a backup file.
class BackupData {
  final List<OneList> lists;
  final List<OneList> deletedLists;

  BackupData(this.lists, this.deletedLists);
}

/// Serializes every list, including the recently deleted ones.
String encodeBackup(List<dynamic> lists, List<dynamic> deletedLists) {
  return const JsonEncoder.withIndent('  ').convert({
    'format': _backupFormat,
    'version': _backupVersion,
    'exportedAt': DateTime.now().toIso8601String(),
    'lists': lists.map((l) => _encodeList(l as OneList)).toList(),
    'deletedLists': deletedLists.map((l) => _encodeList(l as OneList)).toList(),
  });
}

/// Reads a picked file. [XFile.readAsString] isn't used because it ignores the
/// encoding of files picked on Android, which garbles characters like é.
Future<String> readBackupFile(XFile file) async =>
    utf8.decode(await file.readAsBytes());

/// Reads a full backup, or a file made by the single-list export.
/// Throws a [FormatException] if anything in it is invalid, so that a damaged
/// file is never partly imported.
BackupData decodeBackup(String source) {
  final data = jsonDecode(source);
  if (data is! Map<String, dynamic>) {
    throw const FormatException('Not a Lists backup');
  }

  if (data['format'] == _backupFormat) {
    if (data['version'] != _backupVersion) {
      throw const FormatException('Unsupported backup version');
    }
    return BackupData(
      _decodeLists(data['lists']),
      _decodeLists(data['deletedLists']),
    );
  }

  if (data.containsKey('title') && data.containsKey('items')) {
    return BackupData([_decodeList(data)], []);
  }
  throw const FormatException('Not a Lists backup');
}

Map<String, dynamic> _encodeList(OneList list) {
  return {
    'title': list.title,
    'created': list.created.toIso8601String(),
    if (list.deletedAt != null) 'deletedAt': list.deletedAt!.toIso8601String(),
    'items': List.generate(list.items.length, (i) => {
      'text': list.items[i],
      'checked': list.checks[i],
    }),
  };
}

List<OneList> _decodeLists(dynamic data) {
  if (data is! List) throw const FormatException('Invalid lists');
  return data.map(_decodeList).toList();
}

OneList _decodeList(dynamic data) {
  if (data is! Map<String, dynamic>) {
    throw const FormatException('Invalid list');
  }
  final title = data['title'];
  final created = data['created'];
  final deletedAt = data['deletedAt'];
  final items = data['items'];
  if (title is! String ||
      created is! String ||
      (deletedAt != null && deletedAt is! String) ||
      items is! List) {
    throw const FormatException('Invalid list');
  }

  final texts = <dynamic>[];
  final checks = <dynamic>[];
  for (final item in items) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Invalid item');
    }
    final text = item['text'];
    final checked = item['checked'];
    if (text is! String || checked is! bool) {
      throw const FormatException('Invalid item');
    }
    texts.add(text);
    checks.add(checked);
  }

  return OneList(title, texts)
    ..created = DateTime.parse(created)
    ..checks = checks
    ..deletedAt = deletedAt == null ? null : DateTime.parse(deletedAt as String);
}
