import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/language_controller.dart';
import '../controllers/task_controller.dart';
import '../controllers/theme_controller.dart';
import '../models/task.dart';
import '../routes/app_routes.dart';
import '../utils/responsive.dart';
import '../widgets/task_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TaskController controller = Get.find();
    final ThemeController themeController = Get.find();
    final languageController = Get.find<LanguageController>();
    final colorScheme = Theme.of(context).colorScheme;
    final baseGap = Responsive.height(context, 0.012).clamp(8.0, 14.0);
    final smallGap = Responsive.height(context, 0.008).clamp(6.0, 12.0);

    return Scaffold(
      appBar: AppBar(
        title: Text('taskflow'.tr),
        actions: [
          IconButton(
            tooltip: 'toggle_theme'.tr,
            icon: Obx(
              () => Icon(
                themeController.mode.value == ThemeMode.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
            ),
            onPressed: themeController.toggleTheme,
          ),
          IconButton(
            tooltip: 'toggle_language'.tr,
            icon: Obx(() {
              final code = languageController.locale.value.languageCode;
              return CircleAvatar(
                radius: 14,
                backgroundColor: colorScheme.primary.withOpacity(0.12),
                child: Text(
                  code == 'ckb' ? 'KU' : 'EN',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              );
            }),
            onPressed: languageController.toggleLocale,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(Routes.addTask),
        icon: Icon(
          Icons.add,
          size: Responsive.width(context, 0.045).clamp(14.0, 20.0),
        ),
        label: Text(
          'add_task'.tr,
          style: TextStyle(
            fontSize: Responsive.width(context, 0.035).clamp(12.0, 16.0),
          ),
        ),
        extendedPadding: EdgeInsets.symmetric(
          horizontal: Responsive.width(context, 0.035).clamp(12.0, 18.0),
          vertical: Responsive.height(context, 0.008).clamp(8.0, 12.0),
        ),
      ),
      body: Obx(
        () {
          final filtered = controller.filteredTasks;
          final total = controller.tasks.length;
          final completed =
              controller.tasks.where((task) => task.isCompleted).length;
          final active = total - completed;
          final overdue = controller.overdueCount;

          final bodyHorizontal =
              Responsive.width(context, 0.05).clamp(12.0, 24.0);
          final bodyVertical =
              Responsive.height(context, 0.01).clamp(6.0, 14.0);
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: bodyHorizontal,
              vertical: bodyVertical,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                _SummaryRow(
                  active: active,
                  completed: completed,
                  overdue: overdue,
                  colorScheme: colorScheme,
                ),
                SizedBox(height: baseGap),
                _SearchField(
                  onChanged: controller.updateSearch,
                  onClear: controller.clearFilters,
                  value: controller.searchQuery.value,
                ),
                SizedBox(height: baseGap),
                _FilterChips(controller: controller),
                SizedBox(height: smallGap),
                _CategoryChips(controller: controller),
                SizedBox(height: smallGap),
                _PriorityAndSortRow(controller: controller),
                SizedBox(height: smallGap),
                Expanded(
                  child: filtered.isEmpty
                      ? _EmptyState(onAdd: () => Get.toNamed(Routes.addTask))
                      : ListView.separated(
                          itemBuilder: (context, index) {
                            final task = filtered[index];
                            return TaskCard(
                              task: task,
                              onTap: () => Get.toNamed(
                                Routes.details,
                                arguments: task.id,
                              ),
                              onToggleComplete: () =>
                                  controller.toggleCompletion(task.id),
                              onDelete: () => controller.removeTask(task.id),
                            );
                          },
                          separatorBuilder: (_, __) =>
                              SizedBox(height: smallGap),
                          itemCount: filtered.length,
                        ),
                ),
                SizedBox(
                  height: Responsive.height(context, 0.03).clamp(16.0, 32.0),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.active,
    required this.completed,
    required this.overdue,
    required this.colorScheme,
  });

  final int active;
  final int completed;
  final int overdue;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final children = [
      _SummaryCard(
        title: 'active'.tr,
        value: active,
        color: colorScheme.primary,
        icon: Icons.playlist_add_check,
      ),
      _SummaryCard(
        title: 'completed'.tr,
        value: completed,
        color: colorScheme.secondary,
        icon: Icons.check_circle,
      ),
      _SummaryCard(
        title: 'overdue'.tr,
        value: overdue,
        color: Colors.redAccent,
        icon: Icons.alarm_on,
      ),
    ];

    final screenWidth = Responsive.width(context, 1);
    final horizontalPad = Responsive.width(context, 0.04);
    final verticalPad = Responsive.height(context, 0.015);
    final gap = Responsive.width(context, 0.1);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPad, vertical: verticalPad),
        child: Row(
          children: [
            for (int i = 0; i < children.length; i++) ...[
              SizedBox(
                width: Responsive.width(context, screenWidth < 420 ? 0.3 : 0.2),
                child: children[i],
              ),
              if (i != children.length - 1) SizedBox(width: gap),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

    final String title;
    final int value;
    final Color color;
    final IconData icon;

    @override
    Widget build(BuildContext context) {
      final textTheme = Theme.of(context).textTheme;
      final screenWidth = Responsive.width(context, 1);
      final isSmall = screenWidth < 420;
      final iconSize =
          Responsive.width(context, isSmall ? 0.07 : 0.06).clamp(14.0, 24.0);
      final paddingV =
          Responsive.height(context, 0.015).clamp(16.0, 18.0).toDouble();
      final paddingH =
          Responsive.width(context, 0.04).clamp(30.0, 50.0).toDouble();
      final gap =
          Responsive.height(context, 0.01).clamp(4.0, 10.0).toDouble();
      final titleSize =
          Responsive.width(context, 0.035).clamp(12.0, 16.0).toDouble();
      final countSize =
          Responsive.width(context, 0.035).clamp(12.0, 16.0).toDouble();

      final content = Container(
        padding: EdgeInsets.symmetric(
          vertical: paddingV,
          horizontal: paddingH,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(
                Responsive.width(context, 0.15).clamp(4.0, 10.0),
              ),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: iconSize.toDouble()),
            ),
            SizedBox(height: gap),
            Text(
              title,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                fontSize: titleSize,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'task_count'.trParams({'count': '$value'}),
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: countSize,
              ),
            ),
          ],
        ),
      );

      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: content,
      );
    }
  }

class _SearchField extends StatefulWidget {
  const _SearchField({
    required this.onChanged,
    required this.onClear,
    required this.value,
  });

  final void Function(String) onChanged;
  final VoidCallback onClear;
  final String value;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      decoration: InputDecoration(
        hintText: 'search_hint'.tr,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _controller.clear();
                  widget.onChanged('');
                  widget.onClear();
                  setState(() {});
                },
              ),
      ),
      onChanged: (value) {
        widget.onChanged(value);
        setState(() {});
      },
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.controller});

  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    final filters = {
      'all'.tr: CompletionFilter.all,
      'active'.tr: CompletionFilter.active,
      'done'.tr: CompletionFilter.completed,
      'overdue'.tr: CompletionFilter.overdue,
    };

    return Wrap(
      spacing: Responsive.width(context, 0.025).clamp(8.0, 14.0),
      runSpacing: Responsive.height(context, 0.01).clamp(6.0, 12.0),
      children: filters.entries.map((entry) {
        final selected = controller.completionFilter.value == entry.value;
        return ChoiceChip(
          label: Text(entry.key),
          selected: selected,
          onSelected: (_) => controller.updateCompletionFilter(entry.value),
        );
      }).toList(),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.controller});

  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    final categories = controller.categories;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: Text('all_categories'.tr),
            selected: controller.selectedCategory.value == null,
            onSelected: (_) => controller.updateCategory(null),
          ),
          SizedBox(width: Responsive.width(context, 0.02).clamp(6.0, 12.0)),
          ...categories.map(
            (category) => Padding(
              padding: EdgeInsets.only(
                right: Responsive.width(context, 0.02).clamp(6.0, 12.0),
              ),
              child: ChoiceChip(
                label: Text(category),
                selected: controller.selectedCategory.value == category,
                onSelected: (_) => controller.updateCategory(category),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriorityAndSortRow extends StatelessWidget {
  const _PriorityAndSortRow({required this.controller});

  final TaskController controller;

    @override
    Widget build(BuildContext context) {
      return Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: Responsive.width(context, 0.02).clamp(6.0, 12.0),
              children: TaskPriority.values.map((priority) {
                final selected = controller.priorityFilter.value == priority;
                return FilterChip(
                  label: Text(_priorityLabel(priority)),
                  selected: selected,
                onSelected: (value) =>
                    controller.updatePriority(value ? priority : null),
              );
            }).toList(),
          ),
        ),
          SizedBox(width: Responsive.width(context, 0.03).clamp(8.0, 14.0)),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.width(context, 0.025).clamp(8.0, 14.0),
              vertical: Responsive.height(context, 0.008).clamp(4.0, 10.0),
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButton<SortOption>(
            value: controller.sortOption.value,
            underline: const SizedBox(),
            onChanged: (sort) {
              if (sort != null) controller.updateSort(sort);
            },
            items: [
              DropdownMenuItem(
                value: SortOption.dueDate,
                child: Text('sort_due'.tr),
              ),
              DropdownMenuItem(
                value: SortOption.priority,
                child: Text('sort_priority'.tr),
              ),
            ],
          ),
        ),
          if (controller.hasFilters) ...[
            SizedBox(width: Responsive.width(context, 0.02).clamp(6.0, 12.0)),
            TextButton(
              onPressed: controller.clearFilters,
              child: Text('reset'.tr),
            ),
          ],
      ],
    );
  }

  String _priorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return 'priority_low'.tr;
      case TaskPriority.medium:
        return 'priority_medium'.tr;
      case TaskPriority.high:
        return 'priority_high'.tr;
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(
              Responsive.width(context, 0.04).clamp(14.0, 22.0),
            ),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.hourglass_empty,
              size: Responsive.width(context, 0.1).clamp(34.0, 46.0),
              color: colorScheme.primary,
            ),
          ),
          SizedBox(
            height: Responsive.height(context, 0.015).clamp(10.0, 18.0),
          ),
            Text(
              'no_tasks'.tr,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: Responsive.width(context, 0.045).clamp(16.0, 20.0),
              ),
            ),
          SizedBox(
            height: Responsive.height(context, 0.01).clamp(6.0, 12.0),
          ),
          Text('create_first_task'.tr),
          SizedBox(
            height: Responsive.height(context, 0.015).clamp(10.0, 18.0),
          ),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: Icon(
                Icons.add,
                size: Responsive.width(context, 0.06).clamp(18.0, 22.0),
              ),
              label: Text(
                'add_task_button'.tr,
                style: TextStyle(
                  fontSize:
                      Responsive.width(context, 0.04).clamp(14.0, 18.0),
                ),
              ),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.width(context, 0.06).clamp(18.0, 28.0),
                  vertical: Responsive.height(context, 0.012).clamp(10.0, 14.0),
                ),
              ),
            ),
            SizedBox(
              height: Responsive.height(context, 0.02).clamp(12.0, 24.0),
            ),
        ],
      ),
    );
  }
}
