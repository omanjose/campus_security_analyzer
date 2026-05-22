import 'package:hive/hive.dart';

class LocalDataSource {
  static Future<void> saveData(String boxName, String key, dynamic value) async {
    try {
      final box = Hive.box(boxName);
      await box.put(key, value);
    } catch (e) {
      throw Exception('Failed to save data: \$e');
    }
  }

  static T? getData<T>(String boxName, String key, {T? defaultValue}) {
    try {
      final box = Hive.box(boxName);
      return box.get(key, defaultValue: defaultValue) as T?;
    } catch (e) {
      return defaultValue;
    }
  }

  static Future<void> deleteData(String boxName, String key) async {
    try {
      final box = Hive.box(boxName);
      await box.delete(key);
    } catch (e) {
      throw Exception('Failed to delete data: \$e');
    }
  }

  static Future<void> clearBox(String boxName) async {
    try {
      final box = Hive.box(boxName);
      await box.clear();
    } catch (e) {
      throw Exception('Failed to clear box: \$e');
    }
  }
}