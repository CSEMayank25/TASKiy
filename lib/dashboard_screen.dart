import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'theme.dart';
import 'task_dialog.dart';
import 'report_screen.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({Key? key}) : super(key: key);

  final User? user = FirebaseAuth.instance.currentUser;

  // Reference to user's tasks in Firebase Realtime Database
  DatabaseReference get _taskRef =>
      FirebaseDatabase.instance.ref().child('users/${user?.uid}/tasks');

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High': return FlatColors.priorityHigh;
      case 'Medium': return FlatColors.priorityMedium;
      case 'Low': return FlatColors.priorityLow;
      default: return FlatColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FlatColors.background,
      appBar: AppBar(
        title: const Text('My Daily Tasks', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: FlatColors.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart, color: Colors.white),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: _taskRef.onValue,
        builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(FlatColors.accent)));
          }

          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text('No tasks today. Add one below!', style: TextStyle(color: Colors.grey)));
          }

          Map<dynamic, dynamic> tasksMap = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
          List<Map<dynamic, dynamic>> taskList = [];
          tasksMap.forEach((key, value) {
            taskList.add({'key': key, ...value});
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: taskList.length,
            itemBuilder: (context, index) {
              final task = taskList[index];
              final bool isDone = task['isDone'] ?? false;

              final Color priorityColor = _getPriorityColor(task['priority'] ?? 'Low');

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: FlatColors.surface,
                  border: Border(left: BorderSide(width: 6, color: priorityColor)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(
                    task['title'] ?? '',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      color: isDone ? Colors.grey : FlatColors.primary,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Deadline: ${task['deadline']}'),
                      if (task['hasAlarm'] == true)
                        Row(
                          children: const [
                            Icon(Icons.alarm, size: 14, color: FlatColors.accent),
                            SizedBox(width: 4),
                            Text('Alarm set', style: TextStyle(color: FlatColors.accent, fontSize: 12)),
                          ],
                        )
                    ],
                  ),
                  trailing: Checkbox(
                    value: isDone,
                    activeColor: FlatColors.accent,
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                    onChanged: (bool? value) {
                      _taskRef.child(task['key']).update({'isDone': value});
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: FlatColors.accent,
        elevation: 0, // Flat Design
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => showDialog(context: context, builder: (_) => TaskDialog(taskRef: _taskRef)),
      ),
    );
  }
}