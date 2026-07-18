import 'package:hive_flutter/hive_flutter.dart';
import '../../features/todo/model/todo_model.dart';
import '../../features/todo/model/settings_model.dart';

class HiveService {
  static const String todoBoxName = 'todos';
  static const String settingsBoxName = 'settings';
  static const String backupBoxName = 'todos_backup';

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(TodoModelAdapter());
    Hive.registerAdapter(SettingsModelAdapter());

    await Hive.openBox<TodoModel>(todoBoxName);
    await Hive.openBox<SettingsModel>(settingsBoxName);
  }

  Box<TodoModel> get todoBox => Hive.box<TodoModel>(todoBoxName);
  Box<SettingsModel> get settingsBox => Hive.box<SettingsModel>(settingsBoxName);

  List<TodoModel> getAllTodos() {
    return todoBox.values.toList();
  }

  Future<void> addTodo(TodoModel todo) async {
    await todoBox.put(todo.id, todo);
  }

  Future<void> updateTodo(TodoModel todo) async {
    await todoBox.put(todo.id, todo);
  }

  Future<void> deleteTodo(String id) async {
    await todoBox.delete(id);
  }

  Future<void> toggleComplete(String id) async {
    final todo = todoBox.get(id);
    if (todo != null) {
      todo.isCompleted = !todo.isCompleted;
      todo.completedAt = todo.isCompleted ? DateTime.now() : null;
      await todo.save();
    }
  }

  Future<void> toggleFavorite(String id) async {
    final todo = todoBox.get(id);
    if (todo != null) {
      todo.isFavorite = !todo.isFavorite;
      await todo.save();
    }
  }

  Future<void> togglePin(String id) async {
    final todo = todoBox.get(id);
    if (todo != null) {
      todo.isPinned = !todo.isPinned;
      await todo.save();
    }
  }

  SettingsModel getSettings() {
    return settingsBox.get('settings') ?? SettingsModel();
  }

  Future<void> saveSettings(SettingsModel settings) async {
    await settingsBox.put('settings', settings);
  }

  Future<void> backupTodos() async {
    final backupBox = await Hive.openBox<TodoModel>(backupBoxName);
    await backupBox.clear();
    for (final todo in todoBox.values) {
      await backupBox.put(todo.id, todo);
    }
  }

  Future<List<TodoModel>?> restoreTodos() async {
    try {
      final backupBox = await Hive.openBox<TodoModel>(backupBoxName);
      return backupBox.values.toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> clearCompleted() async {
    final completedIds = todoBox.values
        .where((todo) => todo.isCompleted)
        .map((todo) => todo.id)
        .toList();
    for (final id in completedIds) {
      await todoBox.delete(id);
    }
  }
}
