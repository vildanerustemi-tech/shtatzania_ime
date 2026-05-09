import 'package:cloud_firestore/cloud_firestore.dart';

enum ReminderType { medication, appointment }

class Reminder {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final bool isEnabled;
  final ReminderType type;
  final String userId;

  Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.isEnabled,
    required this.type,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'dateTime': Timestamp.fromDate(dateTime),
      'isEnabled': isEnabled,
      'type': type.name,
      'userId': userId,
    };
  }

  factory Reminder.fromMap(String id, Map<String, dynamic> map) {
    return Reminder(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      dateTime: (map['dateTime'] as Timestamp).toDate(),
      isEnabled: map['isEnabled'] ?? true,
      type: ReminderType.values.firstWhere((e) => e.name == map['type']),
      userId: map['userId'] ?? '',
    );
  }

  Reminder copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    DateTime? dateTime,
    bool? isEnabled,
    ReminderType? type,
  }) {
    return Reminder(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      isEnabled: isEnabled ?? this.isEnabled,
      type: type ?? this.type,
    );
  }
}
