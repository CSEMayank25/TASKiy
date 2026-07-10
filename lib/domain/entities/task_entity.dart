class TaskEntity {
  final String id;
  final String title;
  final String description;
  final String energyRequired;
  final int allocatedXP;
  final bool isCompleted;
  final DateTime deadline;
  final DateTime createdAt;

  TaskEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.energyRequired,
    required this.allocatedXP,
    this.isCompleted = false,
    required this.deadline,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'energyRequired': energyRequired,
      'allocatedXP': allocatedXP,
      'isCompleted': isCompleted,
      'deadline': deadline.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TaskEntity.fromMap(String id, Map<dynamic, dynamic> map) {
    return TaskEntity(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      energyRequired: map['energyRequired'] ?? 'Medium',
      allocatedXP: map['allocatedXP'] ?? 10,
      isCompleted: map['isCompleted'] ?? false,
      deadline: DateTime.parse(map['deadline'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  // Business Logic: Check if the task past its expiration limit
  bool get shouldBeRemoved => isCompleted && DateTime.now().isAfter(deadline);
}