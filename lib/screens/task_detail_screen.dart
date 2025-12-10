import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/task_controller.dart';
import '../models/task.dart';
import '../routes/app_routes.dart';
import '../utils/responsive.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key});

  TaskController get controller => Get.find();

  @override
  Widget build(BuildContext context) {
    final String? taskId = Get.arguments as String?;
    final baseGap = Responsive.height(context, 0.012).clamp(8.0, 14.0);
    final smallGap = Responsive.height(context, 0.009).clamp(6.0, 12.0);
    final screenPaddingH =
        Responsive.width(context, 0.045).clamp(12.0, 20.0);
    final screenPaddingV =
        Responsive.height(context, 0.012).clamp(10.0, 18.0);

    return Obx(() {
      final task = taskId == null ? null : controller.findById(taskId);
      if (task == null) {
        return Scaffold(
          appBar: AppBar(title: Text('task_details'.tr)),
          body: Center(child: Text('task_not_found'.tr)),
        );
      }

      final color = _priorityColor(task.priority, Theme.of(context).colorScheme);
      final isOverdue =
          !task.isCompleted && task.dueDate.isBefore(DateTime.now());
      return Scaffold(
        appBar: AppBar(
          title: Text('task_details'.tr),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Get.toNamed(Routes.addTask, arguments: task.id),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(task),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: screenPaddingH,
            vertical: screenPaddingV,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(
                      Responsive.width(context, 0.025).clamp(8.0, 14.0),
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.flag, color: color),
                  ),
                  SizedBox(
                    width: Responsive.width(context, 0.03).clamp(10.0, 16.0),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        SizedBox(
                          height:
                              Responsive.height(context, 0.006).clamp(4.0, 8.0),
                        ),
                        Text(
                          '${task.category} • ${_priorityLabel(task.priority)}',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: Theme.of(context).hintColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: Responsive.height(context, 0.02).clamp(12.0, 20.0),
              ),
              _InfoTile(
                icon: Icons.calendar_today_outlined,
                label: 'due_date_label'.tr,
                value: DateFormat('MMM d, yyyy • h:mm a').format(task.dueDate),
              ),
              _InfoTile(
                icon: Icons.schedule_outlined,
                label: 'time_remaining'.tr,
                value: controller.remainingLabel(task),
                valueColor: isOverdue ? Colors.redAccent : null,
              ),
              SizedBox(height: smallGap),
              Text(
                'remind_me'.tr,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: smallGap),
              Wrap(
                spacing: Responsive.width(context, 0.025).clamp(8.0, 14.0),
                runSpacing: Responsive.height(context, 0.01).clamp(6.0, 12.0),
                children: [
                  _ReminderChip(
                    label: 'remind_10m'.tr,
                    onTap: () =>
                        _scheduleReminder(task, const Duration(minutes: 10)),
                  ),
                  _ReminderChip(
                    label: 'remind_1h'.tr,
                    onTap: () => _scheduleReminder(task, const Duration(hours: 1)),
                  ),
                  _ReminderChip(
                    label: 'remind_tomorrow'.tr,
                    onTap: () =>
                        _scheduleReminder(task, const Duration(hours: 24)),
                  ),
                ],
              ),
                  SizedBox(height: baseGap),
              _InfoTile(
                icon: Icons.info_outline,
                label: 'status'.tr,
                value: task.isCompleted
                    ? 'completed'.tr
                    : isOverdue
                        ? 'overdue'.tr
                        : 'active'.tr,
                valueColor: task.isCompleted
                    ? Colors.green
                    : isOverdue
                        ? Colors.redAccent
                        : Colors.orange,
              ),
              _InfoTile(
                icon: Icons.category_outlined,
                label: 'category'.tr,
                value: task.category,
              ),
              SizedBox(height: baseGap),
              Text(
                'description'.tr,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: smallGap),
              Text(
                task.description.isEmpty
                    ? 'no_description'.tr
                    : task.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              SizedBox(
                height: Responsive.height(context, 0.018).clamp(12.0, 18.0),
              ),
              Card(
                child: SwitchListTile(
                  title: Text('mark_completed'.tr),
                  value: task.isCompleted,
                  onChanged: (_) => controller.toggleCompletion(task.id),
                ),
              ),
              SizedBox(height: baseGap),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.edit_calendar_outlined),
                  onPressed: () => Get.toNamed(Routes.addTask, arguments: task.id),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          Responsive.width(context, 0.06).clamp(18.0, 28.0),
                      vertical:
                          Responsive.height(context, 0.012).clamp(10.0, 14.0),
                    ),
                  ),
                  label: Text(
                    'edit_task'.tr,
                    style: TextStyle(
                      fontSize:
                          Responsive.width(context, 0.04).clamp(14.0, 18.0),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _confirmDelete(Task task) {
    Get.defaultDialog(
      title: 'delete_task'.tr,
      middleText: 'delete_warning'.tr,
      textCancel: 'cancel'.tr,
      textConfirm: 'delete'.tr,
      confirmTextColor: Colors.white,
      onConfirm: () {
        controller.removeTask(task.id);
        Get.back(); // close dialog
        Get.back(); // back to list
        Get.snackbar('task_removed'.tr, 'task_removed_desc'.tr);
      },
    );
  }

  Future<void> _scheduleReminder(Task task, Duration duration) async {
    await controller.scheduleQuickReminder(task, duration);
    final at =
        DateFormat('MMM d, h:mm a').format(DateTime.now().add(duration));
    Get.snackbar('reminder_set'.tr, 'reminder_set_desc'.trParams({'time': at}));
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

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: Responsive.height(context, 0.012).clamp(8.0, 14.0),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: Responsive.width(context, 0.05).clamp(16.0, 22.0),
            color: Theme.of(context).colorScheme.primary,
          ),
          SizedBox(
            width: Responsive.width(context, 0.03).clamp(10.0, 16.0),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: valueColor ?? Theme.of(context).colorScheme.onSurface),
          ),
        ],
      ),
    );
  }
}

class _ReminderChip extends StatelessWidget {
  const _ReminderChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      avatar: Icon(
        Icons.notifications_active_outlined,
        size: Responsive.width(context, 0.045).clamp(14.0, 18.0),
      ),
      onPressed: onTap,
    );
  }
}
