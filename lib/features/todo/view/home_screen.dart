import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/todo_controller.dart';
import '../widgets/greeting_header.dart';
import '../widgets/stats_card.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/filter_chips.dart';
import '../widgets/todo_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../../../app/routes/app_routes.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _categories = [
    'all',
    'personal',
    'work',
    'health',
    'shopping',
    'education',
    'finance',
    'other',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TodoController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FE),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAppBar(context),
                    const GreetingHeader(),
                    Obx(() => StatsCards(
                          totalTasks: controller.totalTasks,
                          completedTasks: controller.completedTasks,
                          pendingTasks: controller.pendingTasks,
                          progress: controller.progress,
                        )),
                    const SizedBox(height: 8),
                    SearchBarWidget(
                      onChanged: controller.setSearchQuery,
                      onFilterTap: () => FilterBottomSheet.show(),
                    ),
                    const SizedBox(height: 16),
                    Obx(() => FilterChipRow(
                          categories: _categories,
                          selectedCategory: controller.selectedCategory.value,
                          onSelected: controller.setCategory,
                        )),
                    const SizedBox(height: 16),
                    _buildTaskList(controller, isDark),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFab(context),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'TaskFlow',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF2D3142),
            ),
          ),
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.settings),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Icon(
                Icons.settings_rounded,
                size: 20,
                color: isDark ? Colors.grey[300] : Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(TodoController controller, bool isDark) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: CircularProgressIndicator(),
          ),
        );
      }

      final todos = controller.filteredTodos;

      if (todos.isEmpty) {
        if (controller.searchQuery.value.isNotEmpty) {
          return const EmptyState(
            title: 'No results found',
            subtitle: 'Try a different search term',
          );
        }
        return const EmptyState();
      }

      return ListView.builder(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: todos.length,
        itemBuilder: (context, index) {
          final todo = todos[index];
          return TodoCard(
            todo: todo,
            index: index,
            onTap: () => Get.toNamed(
              AppRoutes.addEditTodo,
              arguments: todo,
            ),
            onToggleComplete: () => controller.toggleComplete(todo.id),
            onToggleFavorite: () => controller.toggleFavorite(todo.id),
            onTogglePin: () => controller.togglePin(todo.id),
            onDelete: () => controller.deleteTodo(todo.id),
          );
        },
      );
    });
  }

  Widget _buildFab(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.addEditTodo),
        icon: const Icon(Icons.add_rounded, size: 22),
        label: Text(
          'New Task',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
