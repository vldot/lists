import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hive/hive.dart';
import 'package:lists/variables.dart';

typedef SaveBackup = Future<void> Function(String content);

const _channel = MethodChannel('lists/backup');

Future<void> _saveToDocuments(String content) =>
    _channel.invokeMethod('save', {'content': content});

/// Saves a backup to Documents/Lists whenever the app goes to the background
/// with unsaved changes. Only the newest file of each day is kept.
class AutoBackup extends ChangeNotifier with WidgetsBindingObserver {
  final MyLists _lists;
  final SaveBackup _save;
  final Box _box = Hive.box('backup_settings');
  bool _saving = false;
  bool lastFailed = false;

  AutoBackup(this._lists, {SaveBackup save = _saveToDocuments}) : _save = save {
    _lists.addListener(_markChanged);
    WidgetsBinding.instance.addObserver(this);
  }

  DateTime? get lastBackup => _box.get('lastBackup') as DateTime?;

  // Kept in storage, so that changes are still backed up after a crash
  bool get _changed => _box.get('changed', defaultValue: true) as bool;

  void _markChanged() {
    if (!_changed) _box.put('changed', true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _changed) backUp();
  }

  /// Returns whether a backup was saved. An empty app is never backed up, so
  /// that it can't push out backups that hold something.
  Future<bool> backUp() async {
    if (_saving) return false;
    if (_lists.severalLists.isEmpty && _lists.deletedLists.isEmpty) return false;

    _saving = true;
    try {
      final content = _lists.exportBackup();
      // Cleared first: a change made while saving has to mark it again
      await _box.put('changed', false);
      await _save(content);
      await _box.put('lastBackup', DateTime.now());
      lastFailed = false;
      return true;
    } catch (e) {
      await _box.put('changed', true);
      lastFailed = true;
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _lists.removeListener(_markChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
