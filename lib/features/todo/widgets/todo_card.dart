import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import '../model/todo_model.dart';
import '../../../core/utils/date_utils.dart';
import '../../../app/themes/app_colors.dart';

class TodoCard extends StatelessWidget {
  final TodoModel todo;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;
  final int index;

  const TodoCard({
    super.key,
    required this.todo,
    required this.onTap,
    required this.onToggleComplete,
    required this.onToggleFavorite,
    required this.onTogglePin,
    required this.onDelete,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Slidable(
        key: ValueKey(todo.id),
        endActionPane: ActionPane(
          motion: const StretchMotion(),
          extentRatio: 0.55,
          children: [
            SlidableAction(
              onPressed: (_) => onTogglePin,
              backgroundColor: const Color(0xFF45B7D1),
              foregroundColor: Colors.white,
              icon: todo.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              label: todo.isPinned ? 'Unpin' : 'Pin',
              borderRadius: BorderRadius.circular(12),
            ),
            SlidableAction(
              onPressed: (_) => onToggleFavorite,
              backgroundColor: const Color(0xFFFF6584),
              foregroundColor: Colors.white,
              icon: todo.isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border_rounded,
              label: 'Fav',
              borderRadius: BorderRadius.circular(12),
            ),
            SlidableAction(
              onPressed: (_) => onDelete,
              backgroundColor: const Color(0xFFFF6B6B),
              foregroundColor: Colors.white,
              icon: Icons.delete_rounded,
              label: 'Delete',
              borderRadius: BorderRadius.circular(12),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: todo.isPinned
                  ? Border.all(
                      color: primary.withValues(alpha: 0.4),
                      width: 1.5,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Checkbox
                GestureDetector(
                  onTap: onToggleComplete,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 26,
                    height: 26,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(
                      color: todo.isCompleted
                          ? AppColors.success
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: todo.isCompleted
                            ? AppColors.success
                            : isDark
                                ? Colors.grey[600]!
                                : Colors.grey[300]!,
                        width: 2,
                      ),
                    ),
                    child: todo.isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (todo.isPinned) ...[
                            Icon(
                              Icons.push_pin_rounded,
                              size: 14,
                              color: primary,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Expanded(
                            child: Text(
                              todo.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                decoration: todo.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: todo.isCompleted
                                    ? (isDark
                                        ? Colors.grey[500]
                                        : Colors.grey[400])
                                    : (isDark
                                        ? Colors.white
                                        : const Color(0xFF2D3142)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (todo.notes != null && todo.notes!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          todo.notes!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: isDark
                                ? Colors.grey[500]
                                : Colors.grey[500],
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildTag(
                            context,
                            todo.priority.toUpperCase(),
                            AppColors.getPriorityColor(todo.priority),
                          ),
                          const SizedBox(width: 6),
                          _buildTag(
                            context,
                            _capitalize(todo.category),
                            AppColors.getCategoryColor(todo.category),
                          ),
                          if (todo.dueDate != null) ...[
                            const SizedBox(width: 6),
                            _buildTag(
                              context,
                              AppDateUtils.formatRelativeDate(todo.dueDate!),
                              AppDateUtils.isOverdue(todo.dueDate)
                                  ? AppColors.error
                                  : isDark
                                      ? Colors.grey[400]!
                                      : Colors.grey[600]!,
                            ),
                          ],
                          const Spacer(),
                          if (todo.isFavorite)
                            const Icon(
                              Icons.favorite,
                              size: 16,
                              color: AppColors.secondaryLight,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(
          delay: Duration(milliseconds: 50 * (index.clamp(0, 10))),
          duration: 350.ms,
        ).slideX(begin: 0.05);
  }

  Widget _buildTag(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
