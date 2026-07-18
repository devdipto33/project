import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/todo_controller.dart';

class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({super.key});

  static void show() {
    final controller = Get.find<TodoController>();
    final isDark = Get.isDarkMode;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Filter & Sort',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF2D3142),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Priority',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            _buildFilterRow(
              options: const ['all', 'low', 'medium', 'high'],
              selected: controller.selectedPriority.value,
              isDark: isDark,
              onSelected: (val) => controller.setPriority(val),
              labelBuilder: (val) => val == 'all' ? 'All' : _capitalize(val),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Show Completed',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
                Switch(
                  value: controller.showCompleted.value,
                  onChanged: (_) => controller.toggleShowCompleted(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Sort By',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            _buildSortRow(
              selected: controller.sortOption.value,
              isDark: isDark,
              onSelected: (val) => controller.setSortOption(val),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(Get.context!).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Apply',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }

  static Widget _buildFilterRow({
    required List<String> options,
    required String selected,
    required bool isDark,
    required ValueChanged<String> onSelected,
    required String Function(String) labelBuilder,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = option == selected;
        return GestureDetector(
          onTap: () => onSelected(option),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(Get.context!).colorScheme.primary
                  : isDark
                      ? const Color(0xFF2A2A2A)
                      : const Color(0xFFF0F0F5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              labelBuilder(option),
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : isDark
                        ? Colors.grey[300]
                        : Colors.grey[600],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  static Widget _buildSortRow({
    required SortOption selected,
    required bool isDark,
    required ValueChanged<SortOption> onSelected,
  }) {
    final List<MapEntry<SortOption, String>> options = [
      const MapEntry(SortOption.dateCreated, 'Date Created'),
      const MapEntry(SortOption.dueDate, 'Due Date'),
      const MapEntry(SortOption.priority, 'Priority'),
      const MapEntry(SortOption.alphabetical, 'A-Z'),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = option.key == selected;
        return GestureDetector(
          onTap: () => onSelected(option.key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(Get.context!).colorScheme.primary
                  : isDark
                      ? const Color(0xFF2A2A2A)
                      : const Color(0xFFF0F0F5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              option.value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : isDark
                        ? Colors.grey[300]
                        : Colors.grey[600],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
