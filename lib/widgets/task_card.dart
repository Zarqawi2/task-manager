import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../utils/responsive.dart';

import '../controllers/task_controller.dart';
import '../models/task.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggleComplete,
    required this.onDelete,
  });

  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final taskController = Get.find<TaskController>();
    final isOverdue = !task.isCompleted && task.dueDate.isBefore(DateTime.now());
    final color = _priorityColor(task.priority, Theme.of(context).colorScheme);
    final dueLabel = DateFormat('MMM d, h:mm a').format(task.dueDate);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        padding: EdgeInsets.all(
          Responsive.width(context, 0.04).clamp(12.0, 18.0),
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: task.isCompleted
                ? Colors.transparent
                : isOverdue
                    ? Colors.redAccent.withOpacity(0.6)
                    : color.withOpacity(0.3),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: task.isCompleted,
              onChanged: (_) => onToggleComplete(),
              activeColor: color,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            SizedBox(width: Responsive.width(context, 0.02).clamp(6.0, 10.0)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: Responsive.width(context, 0.02).clamp(6.0, 10.0),
                          runSpacing: Responsive.height(context, 0.008).clamp(4.0, 10.0),
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.sizeOf(context).width * 0.55,
                              ),
                              child: Text(
                                task.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      decoration: task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                            PriorityPill(priority: task.priority),
                          ],
                        ),
                      ),
                      SizedBox(width: Responsive.width(context, 0.02).clamp(6.0, 10.0)),
                      _CountdownPill(
                        task: task,
                        controller: taskController,
                        baseColor: color,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: Responsive.height(context, 0.01).clamp(6.0, 10.0),
                  ),
                  Text(
                    task.description.isEmpty
                        ? 'no_description'.tr
                        : task.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Theme.of(context).hintColor),
                  ),
                  SizedBox(
                    height: Responsive.height(context, 0.012).clamp(8.0, 12.0),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: Responsive.width(context, 0.02).clamp(6.0, 10.0),
                          runSpacing: Responsive.height(context, 0.008).clamp(4.0, 10.0),
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _Tag(
                              icon: Icons.category_outlined,
                              label: task.category,
                              color: color,
                            ),
                            _Tag(
                              icon: Icons.schedule_outlined,
                              label: dueLabel,
                              color: isOverdue
                                  ? Colors.redAccent
                                  : Theme.of(context).colorScheme.secondary,
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            color: Colors.redAccent,
                            onPressed: onDelete,
                            tooltip: 'delete'.tr,
                            constraints: const BoxConstraints(),
                            padding: EdgeInsets.zero,
                          ),
                          SizedBox(width: Responsive.width(context, 0.015).clamp(4.0, 8.0)),
                          AnimatedOpacity(
                            opacity: task.isCompleted ? 1 : 0.7,
                            duration: const Duration(milliseconds: 300),
                            child: Icon(
                              task.isCompleted
                                  ? Icons.check_circle
                                  : Icons.timelapse_outlined,
                              color: task.isCompleted ? Colors.green : color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _priorityColor(TaskPriority priority, ColorScheme scheme) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.redAccent;
      case TaskPriority.medium:
        return scheme.primary;
      case TaskPriority.low:
        return Colors.teal;
    }
  }
}

class PriorityPill extends StatelessWidget {
  const PriorityPill({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor(priority, Theme.of(context).colorScheme);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _priorityLabel(priority),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _priorityColor(TaskPriority priority, ColorScheme scheme) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.redAccent;
      case TaskPriority.medium:
        return scheme.primary;
      case TaskPriority.low:
        return Colors.teal;
    }
  }

  String _priorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return 'priority_high'.tr;
      case TaskPriority.medium:
        return 'priority_medium'.tr;
      case TaskPriority.low:
        return 'priority_low'.tr;
    }
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * 0.4;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.width(context, 0.025).clamp(8.0, 12.0),
          vertical: Responsive.height(context, 0.008).clamp(5.0, 9.0),
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: Responsive.width(context, 0.04).clamp(12.0, 16.0),
              color: color,
            ),
            SizedBox(width: Responsive.width(context, 0.01).clamp(3.0, 6.0)),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: Responsive.width(context, 0.032).clamp(11.0, 13.0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountdownPill extends StatefulWidget {
  const _CountdownPill({
    required this.task,
    required this.controller,
    required this.baseColor,
  });

  final Task task;
  final TaskController controller;
  final Color baseColor;

  @override
  State<_CountdownPill> createState() => _CountdownPillState();
}

class _CountdownPillState extends State<_CountdownPill> {
  late Timer _timer;
  late String _label;
  late bool _isOverdue;

  @override
  void initState() {
    super.initState();
    _update();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _update());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _update() {
    final now = DateTime.now();
    final overdue =
        !widget.task.isCompleted && widget.task.dueDate.isBefore(now);
    final label = widget.controller.remainingLabel(widget.task);
    if (!mounted) return;
    setState(() {
      _isOverdue = overdue;
      _label = label;
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = _isOverdue ? Colors.redAccent : widget.baseColor;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.5;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.width(context, 0.02).clamp(6.0, 10.0),
          vertical: Responsive.height(context, 0.007).clamp(4.0, 8.0),
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isOverdue ? Icons.error_outline : Icons.schedule_outlined,
              color: color,
              size: Responsive.width(context, 0.038).clamp(12.0, 16.0),
            ),
            SizedBox(
              width: Responsive.width(context, 0.01).clamp(3.0, 6.0),
            ),
            Flexible(
              child: Text(
                _label,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: Responsive.width(context, 0.03).clamp(10.0, 12.0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
