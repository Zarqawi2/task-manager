import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../utils/responsive.dart';

import '../controllers/task_controller.dart';
import '../models/task.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _categoryController;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  TaskPriority _selectedPriority = TaskPriority.medium;
  Task? _editing;

  TaskController get controller => Get.find();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _categoryController = TextEditingController();
    final now = DateTime.now();
    _selectedDate = now.add(const Duration(days: 1));
    _selectedTime = TimeOfDay(hour: now.hour, minute: now.minute);
    final String? taskId = Get.arguments as String?;
    if (taskId != null) {
      _editing = controller.findById(taskId);
      if (_editing != null) {
        _titleController.text = _editing!.title;
        _descriptionController.text = _editing!.description;
        _categoryController.text = _editing!.category;
        _selectedPriority = _editing!.priority;
        _selectedDate = _editing!.dueDate;
        _selectedTime = TimeOfDay.fromDateTime(_editing!.dueDate);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(now) ? now : _selectedDate,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  DateTime _combinedDateTime() {
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final task = Task(
      id: _editing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _categoryController.text.trim().isEmpty
          ? 'general'.tr
          : _categoryController.text.trim(),
      priority: _selectedPriority,
      dueDate: _combinedDateTime(),
      isCompleted: _editing?.isCompleted ?? false,
    );

    if (_editing != null) {
      controller.updateTask(task);
      Get.back();
      Get.snackbar('task_updated'.tr, 'changes_saved'.tr);
    } else {
      controller.addTask(task);
      Get.back();
      Get.snackbar('task_added'.tr, 'task_created'.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editing != null;
    final paddingH = Responsive.width(context, 0.05).clamp(12.0, 20.0);
    final paddingV = Responsive.height(context, 0.012).clamp(10.0, 16.0);
    final baseGap = Responsive.height(context, 0.015).clamp(10.0, 18.0);
    final smallGap = Responsive.height(context, 0.012).clamp(8.0, 14.0);
    final iconSize = Responsive.width(context, 0.045).clamp(16.0, 20.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'edit_task'.tr : 'add_task'.tr),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: paddingH, vertical: paddingV),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(labelText: 'title_label'.tr),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'please_enter_title'.tr;
                  }
                  return null;
                },
              ),
              SizedBox(height: baseGap),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(labelText: 'description_label'.tr),
              ),
              SizedBox(height: baseGap),
              TextFormField(
                controller: _categoryController,
                decoration: InputDecoration(labelText: 'category_label'.tr),
              ),
              SizedBox(height: baseGap),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<TaskPriority>(
                      value: _selectedPriority,
                      decoration: InputDecoration(labelText: 'priority_label'.tr),
                      items: TaskPriority.values
                          .map(
                            (priority) => DropdownMenuItem(
                              value: priority,
                              child: Text(_priorityLabel(priority)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedPriority = value);
                        }
                      },
                    ),
                  ),
                  SizedBox(width: Responsive.width(context, 0.03).clamp(10.0, 16.0)),
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(context),
                      child: InputDecorator(
                        decoration: InputDecoration(labelText: 'due_date_label'.tr),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(DateFormat('MMM d, yyyy').format(_selectedDate)),
                            Icon(Icons.calendar_today_outlined, size: iconSize),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: baseGap),
              InkWell(
                onTap: () => _pickTime(context),
                child: InputDecorator(
                  decoration: InputDecoration(labelText: 'time_label'.tr),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_selectedTime.format(context)),
                      Icon(Icons.schedule_outlined, size: iconSize),
                    ],
                  ),
                ),
              ),
              SizedBox(height: smallGap * 2),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          Responsive.width(context, 0.06).clamp(18.0, 30.0),
                      vertical:
                          Responsive.height(context, 0.012).clamp(10.0, 14.0),
                    ),
                  ),
                  child: Text(
                    isEditing ? 'save_changes'.tr : 'create_task'.tr,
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
      ),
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
