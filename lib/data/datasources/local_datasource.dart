import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../models/task_model.dart';

class LocalDataSource {
  final SharedPreferences _prefs;

  LocalDataSource(this._prefs);

  Future<List<TaskModel>> getTasks() async {
    final jsonString = _prefs.getString(AppConstants.tasksKey);
    if (jsonString == null || jsonString.isEmpty) return [];
    try {
      return TaskModel.fromJsonList(jsonString);
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTasks(List<TaskModel> tasks) async {
    await _prefs.setString(
      AppConstants.tasksKey,
      TaskModel.toJsonListString(tasks),
    );
  }

  Future<bool> isDarkMode() async {
    return _prefs.getBool(AppConstants.themeKey) ?? true;
  }

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(AppConstants.themeKey, value);
  }
}
