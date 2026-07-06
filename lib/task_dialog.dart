import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'theme.dart';

class TaskDialog extends StatefulWidget {
  final DatabaseReference taskRef;
  const TaskDialog({Key? key, required this.taskRef}) : super(key: key);

  @override
  State<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  final _titleController = TextEditingController();
  String _selectedPriority = 'Low';
  DateTime _selectedDate = DateTime.now();
  bool _setAlarm = false;

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: FlatColors.primary),
          ),
          child: child!,
        );
      },
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() => _selectedDate = pickedDate);
    });
  }

  void _submitData() {
    if (_titleController.text.isEmpty) return;

    widget.taskRef.push().set({
      'title': _titleController.text,
      'priority': _selectedPriority,
      'deadline': DateFormat('yyyy-MM-dd').format(_selectedDate),
      'hasAlarm': _setAlarm,
      'isDone': false,
    });
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      backgroundColor: FlatColors.surface,
      title: const Text('Add New Task', style: TextStyle(fontWeight: FontWeight.bold, color: FlatColors.primary)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(borderRadius: BorderRadius.zero),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedPriority,
              items: ['Low', 'Medium', 'High'].map((priority) {
                return DropdownMenuItem(value: priority, child: Text('$priority Priority'));
              }).toList(),
              onChanged: (val) => setState(() => _selectedPriority = val!),
              decoration: const InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.zero)),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text('Deadline: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}')),
                TextButton(
                  onPressed: _presentDatePicker,
                  child: const Text('Choose Date', style: TextStyle(color: FlatColors.accent, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            SwitchListTile(
              title: const Text('Set Alarm / Reminder'),
              value: _setAlarm,
              activeColor: FlatColors.accent,
              contentPadding: EdgeInsets.zero,
              onChanged: (val) => setState(() => _setAlarm = val),
            )
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: FlatColors.primary,
            elevation: 0,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          ),
          onPressed: _submitData,
          child: const Text('Save Task', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}