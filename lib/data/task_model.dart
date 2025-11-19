import 'package:flutter/material.dart';

enum TaskPriority { chill, focus, critical }

enum RepeatRule { none, daily, weekly, weekdays }

class Task {
  final int? id;
  final String title;
  final String? description;
  final DateTime? dueAt;
  final TaskPriority priority;
  final bool isCompleted;
  final bool hasReminder;
  final RepeatRule repeatRule;
  final DateTime createdAt;

  Task({
    this.id,
    required this.title,
    this.description,
    this.dueAt,
    this.priority = TaskPriority.focus,
    this.isCompleted = false,
    this.hasReminder = false,
    this.repeatRule = RepeatRule.none,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? dueAt,
    TaskPriority? priority,
    bool? isCompleted,
    bool? hasReminder,
    RepeatRule? repeatRule,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueAt: dueAt ?? this.dueAt,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      hasReminder: hasReminder ?? this.hasReminder,
      repeatRule: repeatRule ?? this.repeatRule,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Color get priorityColor {
    switch (priority) {
      case TaskPriority.chill:
        return const Color(0xFF00F6FF);
      case TaskPriority.focus:
        return const Color(0xFFFF3FD0);
      case TaskPriority.critical:
        return const Color(0xFFB6FF3F);
    }
  }

  static TaskPriority priorityFromInt(int value) {
    return TaskPriority.values[value.clamp(0, TaskPriority.values.length - 1)];
  }

  static RepeatRule repeatFromInt(int value) {
    return RepeatRule.values[value.clamp(0, RepeatRule.values.length - 1)];
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueAt': dueAt?.millisecondsSinceEpoch,
      'priority': priority.index,
      'isCompleted': isCompleted ? 1 : 0,
      'hasReminder': hasReminder ? 1 : 0,
      'repeatRule': repeatRule.index,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      dueAt:
          map['dueAt'] != null ? DateTime.fromMillisecondsSinceEpoch(map['dueAt'] as int) : null,
      priority: priorityFromInt(map['priority'] as int? ?? 1),
      isCompleted: (map['isCompleted'] as int? ?? 0) == 1,
      hasReminder: (map['hasReminder'] as int? ?? 0) == 1,
      repeatRule: repeatFromInt(map['repeatRule'] as int? ?? 0),
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch),
    );
  }
}
