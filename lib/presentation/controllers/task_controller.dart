import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../data/datasources/firebase_datasource.dart';
import '../../domain/entities/task_entity.dart';

class TaskController extends ChangeNotifier {
  final FirebaseDataSource _dataSource = FirebaseDataSource();
  List<TaskEntity> _tasks = [];
  StreamSubscription<DatabaseEvent>? _subscription;

  List<TaskEntity> get tasks {
    // Structural Filter: Keep elements away if they have passed their deadline validation checkpoint
    return _tasks.where((task) => !task.shouldBeRemoved).toList();
  }

  void startListeningToTasks() {
    _subscription?.cancel();
    _subscription = _dataSource.getUserTasksRef().onValue.listen((event) {
      final Map<dynamic, dynamic>? data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        _tasks = data.entries.map((e) => TaskEntity.fromMap(e.key.toString(), e.value)).toList();
      } else {
        _tasks = [];
      }
      notifyListeners();
    });
  }

  Future<void> addNewTask(String title, String description, String energy, DateTime deadline) async {
    String id = DateTime.now().millisecondsSinceEpoch.toString();
    int xp = energy == "High" ? 50 : (energy == "Medium" ? 30 : 15);

    TaskEntity task = TaskEntity(
      id: id,
      title: title,
      description: description,
      energyRequired: energy,
      allocatedXP: xp,
      deadline: deadline,
      createdAt: DateTime.now(),
    );
    await _dataSource.saveTask(task);
  }

  Future<void> completeTask(String taskId, int xp) async {
    await _dataSource.updateTaskStatus(taskId, true, xp);
  }

  // --- Analytics Engine Metrics Processing Framework ---
  Map<String, int> getProgressStats() {
    final now = DateTime.now();
    int daily = 0; int weekly = 0; int monthly = 0;

    for (var task in _tasks.where((t) => t.isCompleted)) {
      final difference = now.difference(task.createdAt).inDays;
      if (difference == 0) daily++;
      if (difference <= 7) weekly++;
      if (difference <= 30) monthly++;
    }
    return {'daily': daily, 'weekly': weekly, 'monthly': monthly};
  }
}