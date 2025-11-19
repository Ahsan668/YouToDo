import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/task_provider.dart';
import '../widgets/task_card.dart';
import 'task_editor_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(scheme: scheme),
            const SizedBox(height: 8),
            const _FilterTabs(),
            const SizedBox(height: 12),
            const Expanded(child: _TaskList()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            PageRouteBuilder(
              opaque: false,
              pageBuilder: (_, __, ___) => const TaskEditorScreen(),
            ),
          );
        },
        label: const Text('New Task'),
        icon: const Icon(Icons.add),
      ),
      bottomNavigationBar: _BottomBar(
        onSettingsTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final ColorScheme scheme;

  const _Header({required this.scheme});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final provider = context.watch<TaskProvider>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [
              scheme.primary.withValues(alpha: 0.2),
              scheme.secondary.withValues(alpha: 0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hey, creator',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Let\'s make today doable.',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}',
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _StatChip(
                  label: 'Today',
                  value: provider.todayCount,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
                _StatChip(
                  label: 'Overdue',
                  value: provider.overdueCount,
                  color: scheme.secondary,
                ),
                const SizedBox(width: 8),
                _StatChip(
                  label: 'Done',
                  value: provider.completedCount,
                  color: scheme.tertiary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _EnergyBar(percentage: _completionRatio(provider)),
          ],
        ),
      ),
    );
  }

  double _completionRatio(TaskProvider provider) {
    if (provider.tasks.isEmpty) return 0;
    return provider.completedCount / math.max(provider.tasks.length, 1);
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$label · $value',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _EnergyBar extends StatelessWidget {
  final double percentage;

  const _EnergyBar({required this.percentage});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      height: 16,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withValues(alpha: 0.06),
      ),
      clipBehavior: Clip.antiAlias,
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: percentage.clamp(0, 1),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [scheme.primary, scheme.tertiary],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterTabs extends StatelessWidget {
  const _FilterTabs();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _FilterChip(
            label: 'Today',
            selected: provider.currentTab == TaskFilterTab.today,
            onTap: () => provider.setTab(TaskFilterTab.today),
          ),
          _FilterChip(
            label: 'Upcoming',
            selected: provider.currentTab == TaskFilterTab.upcoming,
            onTap: () => provider.setTab(TaskFilterTab.upcoming),
          ),
          _FilterChip(
            label: 'All',
            selected: provider.currentTab == TaskFilterTab.all,
            onTap: () => provider.setTab(TaskFilterTab.all),
          ),
          _FilterChip(
            label: 'Done',
            selected: provider.currentTab == TaskFilterTab.completed,
            onTap: () => provider.setTab(TaskFilterTab.completed),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color:
              selected ? scheme.primary.withValues(alpha: 0.2) : Colors.transparent,
          border: Border.all(
            color: selected
                ? scheme.primary
                : Colors.white.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
        ),
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final tasks = provider.filteredTasks;

    if (tasks.isEmpty) {
      return const Center(
        child: Text(
          'No tasks yet. Tap \'New Task\' to create your first one.',
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
      child: ListView.separated(
        itemCount: tasks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final task = tasks[index];
          return TaskCard(
            task: task,
            onToggleComplete: () => provider.toggleComplete(task),
            onDelete: () => provider.deleteTask(task),
            onTap: () async {
              await Navigator.of(context).push(
                PageRouteBuilder(
                  opaque: false,
                  pageBuilder: (_, __, ___) => TaskEditorScreen(task: task),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final VoidCallback onSettingsTap;

  const _BottomBar({required this.onSettingsTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
      decoration: BoxDecoration(
        color: const Color(0xFF050816).withValues(alpha: 0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavIcon(
            icon: Icons.home_rounded,
            label: 'Tasks',
            isActive: true,
            color: scheme.primary,
            onTap: () {},
          ),
          _NavIcon(
            icon: Icons.calendar_today,
            label: 'Soon',
            isActive: false,
            color: scheme.secondary,
            onTap: () {},
          ),
          _NavIcon(
            icon: Icons.settings_rounded,
            label: 'Settings',
            isActive: false,
            color: scheme.tertiary,
            onTap: onSettingsTap,
          ),
        ],
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;

  const _NavIcon({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? color.withValues(alpha: 0.25) : Colors.transparent,
              border: Border.all(
                color: isActive
                    ? color
                    : Colors.white.withValues(alpha: 0.3),
              ),
            ),
            child: Icon(
              icon,
              color: isActive ? color : Colors.white70,
              size: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isActive ? color : Colors.white70,
                ),
          ),
        ],
      ),
    );
  }
}
