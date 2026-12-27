import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Заменяет только чтение и запись на диск. JSON обрабатывает реальный Store.
class MemoryPreferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};
  final failWrites = ValueNotifier(false);

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async {
    if (failWrites.value) throw Exception('Запись недоступна');
    values[key] = value;
  }
}
