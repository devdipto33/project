import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../controller/todo_controller.dart';
import '../model/todo_model.dart';

class AddEditTodoScreen extends StatefulWidget {
  const AddEditTodoScreen({super.key});

  @override
  State<AddEditTodoScreen> createState() => _AddEditTodoScreenState();
}

class _AddEditTodoScreenState extends State<AddEditTodoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _controller = Get.find<TodoController>();

  late TodoModel? _existingTodo;
  bool get _isEditing => _existingTodo != null;

  String _selectedPriority = 'medium';
  String _selectedCategory = 'personal';
  DateTime? _selectedDate;
  String? _selectedTime;
  String _repeatOption = 'none';
  int? _colorLabel;

  static const _categories = [
    'personal',
    'work',
    'health',
    'shopping',
    'education',
    'finance',
    'other',
  ];

  static const _priorities = ['low', 'medium', 'high'];
  static const _repeatOptions = ['none', 'daily', 'weekly', 'monthly', 'yearly'];
  static const _colorLabels = [
    0xFF6C63FF,
    0xFFFF6584,
    0xFF77DD77,
    0xFFFFB347,
    0xFF4ECDC4,
    0xFF45B7D1,
    0xFF96CEB4,
  ];

  @override
  void initState() {
    super.initState();
    _existingTodo = Get.arguments as TodoModel?;
    if (_isEditing) {
      _titleController.text = _existingTodo!.title;
      _notesController.text = _existingTodo!.notes ?? '';
      _selectedPriority = _existingTodo!.priority;
      _selectedCategory = _existingTodo!.category;
      _selectedDate = _existingTodo!.dueDate;
      _selectedTime = _existingTodo!.dueTime;
      _repeatOption = _existingTodo!.repeatOption;
      _colorLabel = _existingTodo!.colorLabel;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FE),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: isDark ? Colors.white : const Color(0xFF2D3142),
            ),
          ),
        ),
        title: Text(
          _isEditing ? 'Edit Task' : 'New Task',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF2D3142),
          ),
        ),
        actions: [
          if (_isEditing)
            IconButton(
              onPressed: _deleteTask,
              icon: const Icon(
                Icons.delete_rounded,
                color: Color(0xFFFF6B6B),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              _buildSectionLabel(context, 'Task Title'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                style: GoogleFonts.poppins(
                  color: isDark ? Colors.white : const Color(0xFF2D3142),
                  fontSize: 16,
                ),
                decoration: _inputDecoration(context, 'What needs to be done?'),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a task title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Notes
              _buildSectionLabel(context, 'Notes'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                style: GoogleFonts.poppins(
                  color: isDark ? Colors.white : const Color(0xFF2D3142),
                  fontSize: 14,
                ),
                decoration: _inputDecoration(context, 'Add any notes...'),
              ),
              const SizedBox(height: 24),

              // Priority
              _buildSectionLabel(context, 'Priority'),
              const SizedBox(height: 10),
              Row(
                children: _priorities.map((p) {
                  final isSelected = _selectedPriority == p;
                  final color = _getPriorityColor(p);
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedPriority = p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? color.withValues(alpha: 0.15)
                              : isDark
                                  ? const Color(0xFF2A2A2A)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? color : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              _getPriorityIcon(p),
                              color: color,
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _capitalize(p),
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? color
                                    : isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Category
              _buildSectionLabel(context, 'Category'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((c) {
                  final isSelected = _selectedCategory == c;
                  final color = _getCategoryColor(c);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withValues(alpha: 0.15)
                            : isDark
                                ? const Color(0xFF2A2A2A)
                                : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? color : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        _capitalize(c),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? color
                              : isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Due Date & Time
              Row(
                children: [
                  Expanded(
                    child: _buildDateField(context, isDark),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTimeField(context, isDark),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Repeat
              _buildSectionLabel(context, 'Repeat'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _repeatOptions.map((r) {
                  final isSelected = _repeatOption == r;
                  return GestureDetector(
                    onTap: () => setState(() => _repeatOption = r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? primary.withValues(alpha: 0.15)
                            : isDark
                                ? const Color(0xFF2A2A2A)
                                : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? primary : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        _capitalize(r),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? primary
                              : isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Color Label
              _buildSectionLabel(context, 'Color Label'),
              const SizedBox(height: 10),
              Row(
                children: [
                  // None option
                  GestureDetector(
                    onTap: () => setState(() => _colorLabel = null),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _colorLabel == null
                              ? primary
                              : isDark
                                  ? const Color(0xFF3A3A3A)
                                  : const Color(0xFFE8ECF4),
                          width: 2,
                        ),
                      ),
                      child: _colorLabel == null
                          ? Icon(Icons.check, size: 16, color: primary)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ..._colorLabels.map((color) {
                    final isSelected = _colorLabel == color;
                    return GestureDetector(
                      onTap: () => setState(() => _colorLabel = color),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 36,
                        height: 36,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Color(color),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? Colors.white
                                : Colors.transparent,
                            width: 2,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Color(color).withValues(alpha: 0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check,
                                size: 16, color: Colors.white)
                            : null,
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 40),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _saveTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                    shadowColor: primary.withValues(alpha: 0.3),
                  ),
                  child: Text(
                    _isEditing ? 'Update Task' : 'Create Task',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.grey[300] : const Color(0xFF2D3142),
      ),
    );
  }

  Widget _buildDateField(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: _pickDate,
      child: InputDecorator(
        decoration: _inputDecoration(context, 'Due Date').copyWith(
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 12, right: 8),
            child: Icon(Icons.calendar_today_rounded, size: 18),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 40),
          suffixIcon: _selectedDate != null
              ? IconButton(
                  onPressed: () => setState(() => _selectedDate = null),
                  icon: const Icon(Icons.clear, size: 18),
                )
              : null,
        ),
        child: Text(
          _selectedDate != null
              ? DateFormat('MMM dd, yyyy').format(_selectedDate!)
              : 'Pick date',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: _selectedDate != null
                ? (isDark ? Colors.white : const Color(0xFF2D3142))
                : (isDark ? Colors.grey[500] : Colors.grey[400]),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeField(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: _pickTime,
      child: InputDecorator(
        decoration: _inputDecoration(context, 'Due Time').copyWith(
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 12, right: 8),
            child: Icon(Icons.access_time_rounded, size: 18),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 40),
          suffixIcon: _selectedTime != null
              ? IconButton(
                  onPressed: () => setState(() => _selectedTime = null),
                  icon: const Icon(Icons.clear, size: 18),
                )
              : null,
        ),
        child: Text(
          _selectedTime != null ? _formatTime(_selectedTime!) : 'Pick time',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: _selectedTime != null
                ? (isDark ? Colors.white : const Color(0xFF2D3142))
                : (isDark ? Colors.grey[500] : Colors.grey[400]),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(BuildContext context, String hint) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE8ECF4),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 2,
        ),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: GoogleFonts.poppins(
        color: isDark ? Colors.grey[500] : Colors.grey[400],
        fontSize: 14,
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  String _formatTime(String time24) {
    try {
      final parts = time24.split(':');
      final hour = int.parse(parts[0]);
      final minute = parts[1];
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
      return '$displayHour:$minute $period';
    } catch (_) {
      return time24;
    }
  }

  DateTime? _buildDueDateTime() {
    if (_selectedDate == null) return null;
    if (_selectedTime != null) {
      final parts = _selectedTime!.split(':');
      return DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
    }
    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      23,
      59,
    );
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;

    final dueDateTime = _buildDueDateTime();

    if (_isEditing) {
      final updated = _existingTodo!.copyWith(
        title: _titleController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        priority: _selectedPriority,
        category: _selectedCategory,
        dueDate: dueDateTime,
        dueTime: _selectedTime,
        repeatOption: _repeatOption,
        colorLabel: _colorLabel,
      );
      _controller.updateTodo(updated);
    } else {
      final todo = TodoModel(
        id: const Uuid().v4(),
        title: _titleController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        priority: _selectedPriority,
        category: _selectedCategory,
        createdAt: DateTime.now(),
        dueDate: dueDateTime,
        dueTime: _selectedTime,
        repeatOption: _repeatOption,
        colorLabel: _colorLabel,
      );
      _controller.addTodo(todo);
    }

    Get.back();
  }

  void _deleteTask() {
    if (!_isEditing) return;

    Get.defaultDialog(
      title: 'Delete Task',
      middleText: 'Are you sure you want to delete this task?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: const Color(0xFFFF6B6B),
      onConfirm: () {
        _controller.deleteTodo(_existingTodo!.id);
        Get.back();
        Get.back();
      },
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return const Color(0xFFFF6B6B);
      case 'medium':
        return const Color(0xFFFFB347);
      case 'low':
        return const Color(0xFF77DD77);
      default:
        return const Color(0xFFFFB347);
    }
  }

  IconData _getPriorityIcon(String priority) {
    switch (priority) {
      case 'high':
        return Icons.keyboard_double_arrow_up_rounded;
      case 'medium':
        return Icons.remove_rounded;
      case 'low':
        return Icons.keyboard_double_arrow_down_rounded;
      default:
        return Icons.remove_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'personal':
        return const Color(0xFF6C63FF);
      case 'work':
        return const Color(0xFFFF6584);
      case 'health':
        return const Color(0xFF77DD77);
      case 'shopping':
        return const Color(0xFFFFB347);
      case 'education':
        return const Color(0xFF4ECDC4);
      case 'finance':
        return const Color(0xFF45B7D1);
      default:
        return const Color(0xFF96CEB4);
    }
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
