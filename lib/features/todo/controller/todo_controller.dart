import 'package:get/get.dart';
import '../model/todo_model.dart';
import '../../../data/repositories/hive_service.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../app/services/notification_service.dart';

class TodoController extends GetxController {
  final HiveService _hiveService;

  TodoController({required HiveService hiveService}) : _hiveService = hiveService;

  final RxList<TodoModel> _allTodos = <TodoModel>[].obs;
  final RxList<TodoModel> _filteredTodos = <TodoModel>[].obs;

  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = 'all'.obs;
  final RxString selectedPriority = 'all'.obs;
  final RxBool showCompleted = true.obs;
  final Rx<SortOption> sortOption = SortOption.dateCreated.obs;
  final RxBool isLoading = false.obs;

  List<TodoModel> get allTodos => _allTodos;
  List<TodoModel> get filteredTodos => _filteredTodos;

  int get totalTasks => _allTodos.length;
  int get completedTasks => _allTodos.where((t) => t.isCompleted).length;
  int get pendingTasks => totalTasks - completedTasks;
  double get progress =>
      totalTasks == 0 ? 0 : completedTasks / totalTasks;

  @override
  void onInit() {
    super.onInit();
    loadTodos();
    ever(searchQuery, (_) => _applyFilters());
    ever(selectedCategory, (_) => _applyFilters());
    ever(selectedPriority, (_) => _applyFilters());
    ever(showCompleted, (_) => _applyFilters());
    ever(sortOption, (_) => _applyFilters());
  }

  Future<void> loadTodos() async {
    isLoading.value = true;
    try {
      final todos = _hiveService.getAllTodos();
      _allTodos.assignAll(todos);
      _applyFilters();
    } finally {
      isLoading.value = false;
    }
  }

  void _applyFilters() {
    var result = List<TodoModel>.from(_allTodos);

    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      result = result.where((t) {
        return t.title.toLowerCase().contains(query) ||
            (t.notes?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    if (selectedCategory.value != 'all') {
      result = result
          .where((t) =>
              t.category.toLowerCase() ==
              selectedCategory.value.toLowerCase())
          .toList();
    }

    if (selectedPriority.value != 'all') {
      result = result
          .where((t) =>
              t.priority.toLowerCase() ==
              selectedPriority.value.toLowerCase())
          .toList();
    }

    if (!showCompleted.value) {
      result = result.where((t) => !t.isCompleted).toList();
    }

    switch (sortOption.value) {
      case SortOption.dateCreated:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortOption.dueDate:
        result.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case SortOption.priority:
        const priorityOrder = {'high': 0, 'medium': 1, 'low': 2};
        result.sort((a, b) =>
            (priorityOrder[a.priority] ?? 1)
                .compareTo(priorityOrder[b.priority] ?? 1));
        break;
      case SortOption.alphabetical:
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
    }

    final pinned = result.where((t) => t.isPinned && !t.isCompleted).toList();
    final unpinned = result.where((t) => !t.isPinned).toList();
    result = [...pinned, ...unpinned];

    _filteredTodos.assignAll(result);
  }

  Future<void> addTodo(TodoModel todo) async {
    await _hiveService.addTodo(todo);
    _allTodos.add(todo);
    _applyFilters();

    if (todo.dueDate != null) {
      final settings = _hiveService.getSettings();
      if (settings.notificationsEnabled) {
        await NotificationService.scheduleTodoNotification(
          id: AppDateUtils.generateNotificationId(todo.id),
          title: todo.title,
          scheduledDate: todo.dueDate!,
        );
      }
    }

    SnackbarUtils.showSuccess('Task created successfully');
  }

  Future<void> updateTodo(TodoModel todo) async {
    await _hiveService.updateTodo(todo);
    final index = _allTodos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      _allTodos[index] = todo;
    }
    _applyFilters();

    await NotificationService.cancelNotification(
        AppDateUtils.generateNotificationId(todo.id));
    if (todo.dueDate != null && !todo.isCompleted) {
      final settings = _hiveService.getSettings();
      if (settings.notificationsEnabled) {
        await NotificationService.scheduleTodoNotification(
          id: AppDateUtils.generateNotificationId(todo.id),
          title: todo.title,
          scheduledDate: todo.dueDate!,
        );
      }
    }

    SnackbarUtils.showSuccess('Task updated successfully');
  }

  Future<void> deleteTodo(String id) async {
    final todo = _allTodos.firstWhereOrNull((t) => t.id == id);
    if (todo == null) return;

    await _hiveService.deleteTodo(id);
    _allTodos.removeWhere((t) => t.id == id);
    _applyFilters();

    await NotificationService.cancelNotification(
        AppDateUtils.generateNotificationId(id));

    SnackbarUtils.showUndo(
      message: '"${todo.title}" deleted',
      onUndo: () async {
        await _hiveService.addTodo(todo);
        _allTodos.add(todo);
        _applyFilters();
      },
    );
  }

  Future<void> toggleComplete(String id) async {
    await _hiveService.toggleComplete(id);
    final index = _allTodos.indexWhere((t) => t.id == id);
    if (index != -1) {
      final todo = _allTodos[index];
      _allTodos[index] = todo.copyWith(
        isCompleted: todo.isCompleted,
        completedAt: todo.isCompleted ? DateTime.now() : null,
      );
    }
    _applyFilters();
  }

  Future<void> toggleFavorite(String id) async {
    await _hiveService.toggleFavorite(id);
    final index = _allTodos.indexWhere((t) => t.id == id);
    if (index != -1) {
      final todo = _allTodos[index];
      _allTodos[index] = todo.copyWith(isFavorite: !todo.isFavorite);
    }
    _applyFilters();
  }

  Future<void> togglePin(String id) async {
    await _hiveService.togglePin(id);
    final index = _allTodos.indexWhere((t) => t.id == id);
    if (index != -1) {
      final todo = _allTodos[index];
      _allTodos[index] = todo.copyWith(isPinned: !todo.isPinned);
    }
    _applyFilters();
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void setCategory(String category) {
    selectedCategory.value = category;
  }

  void setPriority(String priority) {
    selectedPriority.value = priority;
  }

  void toggleShowCompleted() {
    showCompleted.value = !showCompleted.value;
  }

  void setSortOption(SortOption option) {
    sortOption.value = option;
  }
}

enum SortOption { dateCreated, dueDate, priority, alphabetical }
