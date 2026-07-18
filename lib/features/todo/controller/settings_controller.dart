import 'package:get/get.dart';
import '../model/settings_model.dart';
import '../../../data/repositories/hive_service.dart';
import '../../../core/utils/snackbar_utils.dart';

class SettingsController extends GetxController {
  final HiveService _hiveService;

  SettingsController({required HiveService hiveService})
      : _hiveService = hiveService;

  final RxBool _isDarkMode = false.obs;
  final RxString _sortBy = 'dateCreated'.obs;
  final RxBool _notificationsEnabled = true.obs;

  bool get isDarkMode => _isDarkMode.value;
  String get sortBy => _sortBy.value;
  bool get notificationsEnabled => _notificationsEnabled.value;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  void _loadSettings() {
    final settings = _hiveService.getSettings();
    _isDarkMode.value = settings.isDarkMode;
    _sortBy.value = settings.sortBy;
    _notificationsEnabled.value = settings.notificationsEnabled;
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode.value = !_isDarkMode.value;
    await _saveSettings();
    Get.forceAppUpdate();
  }

  Future<void> setSortBy(String value) async {
    _sortBy.value = value;
    await _saveSettings();
  }

  Future<void> toggleNotifications() async {
    _notificationsEnabled.value = !_notificationsEnabled.value;
    await _saveSettings();
  }

  Future<void> _saveSettings() async {
    final settings = SettingsModel(
      isDarkMode: _isDarkMode.value,
      sortBy: _sortBy.value,
      notificationsEnabled: _notificationsEnabled.value,
    );
    await _hiveService.saveSettings(settings);
  }

  Future<void> clearCompletedTasks() async {
    await _hiveService.clearCompleted();
    SnackbarUtils.showSuccess('Completed tasks cleared');
  }

  Future<void> backupDatabase() async {
    try {
      await _hiveService.backupTodos();
      SnackbarUtils.showSuccess('Backup created successfully');
    } catch (e) {
      SnackbarUtils.showError('Backup failed: $e');
    }
  }

  Future<void> restoreDatabase() async {
    try {
      final todos = await _hiveService.restoreTodos();
      if (todos != null && todos.isNotEmpty) {
        for (final todo in todos) {
          await _hiveService.addTodo(todo);
        }
        SnackbarUtils.showSuccess('Restored ${todos.length} tasks');
      } else {
        SnackbarUtils.showError('No backup found');
      }
    } catch (e) {
      SnackbarUtils.showError('Restore failed: $e');
    }
  }
}
