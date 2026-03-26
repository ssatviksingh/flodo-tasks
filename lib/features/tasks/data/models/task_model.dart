class TaskModel {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final String status;
  final String? blockedByTaskId;
  final int customOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    this.blockedByTaskId,
    required this.customOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskModel.create({
    required String title,
    required String description,
    required DateTime dueDate,
    String status = 'To-Do',
    String? blockedByTaskId,
  }) {
    final now = DateTime.now();
    return TaskModel(
      id: now.millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      dueDate: dueDate,
      status: status,
      blockedByTaskId: blockedByTaskId,
      customOrder: 0,
      createdAt: now,
      updatedAt: now,
    );
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    String? status,
    String? blockedByTaskId,
    int? customOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      blockedByTaskId: blockedByTaskId ?? this.blockedByTaskId,
      customOrder: customOrder ?? this.customOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'dueDate': dueDate.millisecondsSinceEpoch,
        'status': status,
        'blockedByTaskId': blockedByTaskId,
        'customOrder': customOrder,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
      };

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        dueDate: DateTime.fromMillisecondsSinceEpoch(json['dueDate'] as int),
        status: json['status'] as String,
        blockedByTaskId: json['blockedByTaskId'] as String?,
        customOrder: json['customOrder'] as int,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
        updatedAt:
            DateTime.fromMillisecondsSinceEpoch(json['updatedAt'] as int),
      );

  bool get isDone => status == 'Done';

  bool get isBlockedByAnother => blockedByTaskId != null;
}
