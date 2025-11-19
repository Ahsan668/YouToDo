import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/task_model.dart';
import '../logic/task_provider.dart';

class TaskEditorScreen extends StatefulWidget {
  final Task? task;

  const TaskEditorScreen({super.key, this.task});

  @override
  State<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends State<TaskEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  DateTime? _dueAt;
  TaskPriority _priority = TaskPriority.focus;
  bool _hasReminder = false;
  RepeatRule _repeatRule = RepeatRule.none;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descriptionController = TextEditingController(text: t?.description ?? '');
    _dueAt = t?.dueAt;
    _priority = t?.priority ?? TaskPriority.focus;
    _hasReminder = t?.hasReminder ?? false;
    _repeatRule = t?.repeatRule ?? RepeatRule.none;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.6),
      body: GestureDetector(
        onTap: () => Navigator.of(context).maybePop(),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: const Color(0xFF0B1020),
                  border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.task == null ? 'New Task' : 'Edit Task',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _titleController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDueButton(context),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PrioritySelector(
                            value: _priority,
                            onChanged: (p) => setState(() => _priority = p),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Reminder'),
                            value: _hasReminder,
                            onChanged: (v) {
                              setState(() => _hasReminder = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<RepeatRule>(
                            initialValue: _repeatRule,
                            decoration: const InputDecoration(
                              labelText: 'Repeat',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: RepeatRule.none,
                                child: Text('No repeat'),
                              ),
                              DropdownMenuItem(
                                value: RepeatRule.daily,
                                child: Text('Daily'),
                              ),
                              DropdownMenuItem(
                                value: RepeatRule.weekly,
                                child: Text('Weekly'),
                              ),
                              DropdownMenuItem(
                                value: RepeatRule.weekdays,
                                child: Text('Weekdays'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _repeatRule = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final title = _titleController.text.trim();
                          if (title.isEmpty) return;

                          final provider =
                              context.read<TaskProvider>();

                          final task = (widget.task ??
                                  Task(title: title))
                              .copyWith(
                            title: title,
                            description:
                                _descriptionController.text.trim(),
                            dueAt: _dueAt,
                            priority: _priority,
                            hasReminder: _hasReminder,
                            repeatRule: _repeatRule,
                          );

                          if (widget.task == null) {
                            await provider.addTask(task);
                          } else {
                            await provider.updateTask(task);
                          }

                          if (mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        icon: const Icon(Icons.check),
                        label: Text(widget.task == null
                            ? 'Save Task'
                            : 'Update Task'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDueButton(BuildContext context) {
    final text = _dueAt == null
        ? 'Set due date & time'
        : '${_dueAt!.day.toString().padLeft(2, '0')}/${_dueAt!.month.toString().padLeft(2, '0')} ${_dueAt!.hour.toString().padLeft(2, '0')}:${_dueAt!.minute.toString().padLeft(2, '0')}'
            '';

    return OutlinedButton.icon(
      onPressed: () async {
        final now = DateTime.now();
        final date = await showDatePicker(
          context: context,
          initialDate: _dueAt ?? now,
          firstDate: now.subtract(const Duration(days: 365)),
          lastDate: now.add(const Duration(days: 365 * 5)),
        );
        if (date == null || !mounted) return;
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(_dueAt ?? now),
        );
        if (time == null || !mounted) return;
        setState(() {
          _dueAt = DateTime(date.year, date.month, date.day, time.hour,
              time.minute);
        });
      },
      icon: const Icon(Icons.schedule),
      label: Text(text),
    );
  }
}

class _PrioritySelector extends StatelessWidget {
  final TaskPriority value;
  final ValueChanged<TaskPriority> onChanged;

  const _PrioritySelector({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<TaskPriority>(
      initialValue: value,
      decoration: const InputDecoration(
        labelText: 'Priority',
        border: OutlineInputBorder(),
      ),
      items: const [
        DropdownMenuItem(
          value: TaskPriority.chill,
          child: Text('Chill'),
        ),
        DropdownMenuItem(
          value: TaskPriority.focus,
          child: Text('Focus'),
        ),
        DropdownMenuItem(
          value: TaskPriority.critical,
          child: Text('Critical'),
        ),
      ],
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}
