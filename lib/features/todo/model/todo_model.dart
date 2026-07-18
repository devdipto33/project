import 'package:hive/hive.dart';

part 'todo_model.g.dart';

@HiveType(typeId: 0)
class TodoModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? notes;

  @HiveField(3)
  bool isCompleted;

  @HiveField(4)
  bool isFavorite;

  @HiveField(5)
  bool isPinned;

  @HiveField(6)
  String priority;

  @HiveField(7)
  String category;

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  DateTime? dueDate;

  @HiveField(10)
  String? dueTime;

  @HiveField(11)
  String repeatOption;

  @HiveField(12)
  int? colorLabel;

  @HiveField(13)
  DateTime? completedAt;

  TodoModel({
    required this.id,
    required this.title,
    this.notes,
    this.isCompleted = false,
    this.isFavorite = false,
    this.isPinned = false,
    this.priority = 'medium',
    this.category = 'personal',
    required this.createdAt,
    this.dueDate,
    this.dueTime,
    this.repeatOption = 'none',
    this.colorLabel,
    this.completedAt,
  });

  TodoModel copyWith({
    String? title,
    String? notes,
    bool? isCompleted,
    bool? isFavorite,
    bool? isPinned,
    String? priority,
    String? category,
    DateTime? dueDate,
    String? dueTime,
    String? repeatOption,
    int? colorLabel,
    DateTime? completedAt,
  }) {
    return TodoModel(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      isFavorite: isFavorite ?? this.isFavorite,
      isPinned: isPinned ?? this.isPinned,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      createdAt: createdAt,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      repeatOption: repeatOption ?? this.repeatOption,
      colorLabel: colorLabel ?? this.colorLabel,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
