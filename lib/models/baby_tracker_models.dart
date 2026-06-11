import 'package:cloud_firestore/cloud_firestore.dart';

enum AppMode { pregnancy, baby }

class MilestoneEntry {
  final String id;
  final String title;
  final String category; // 'motor', 'language', 'social', 'cognitive'
  final DateTime? date;
  final bool isCompleted;
  final String? notes;
  final String? aiStory; // Cached AI narrative for social sharing

  MilestoneEntry({
    required this.id,
    required this.title,
    required this.category,
    this.date,
    this.isCompleted = false,
    this.notes,
    this.aiStory,
  });

  factory MilestoneEntry.fromMap(Map<String, dynamic> map, String id) {
    return MilestoneEntry(
      id: id,
      title: map['title'] ?? '',
      category: map['category'] ?? 'motor',
      date: map['date'] != null ? (map['date'] as Timestamp).toDate() : null,
      isCompleted: map['isCompleted'] ?? false,
      notes: map['notes'],
      aiStory: map['aiStory'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'date': date,
      'isCompleted': isCompleted,
      'notes': notes,
      'aiStory': aiStory,
    };
  }
}

// Keeping other models unchanged
class FeedingEntry {
  final String id;
  final String type; 
  final DateTime startTime;
  final DateTime? endTime;
  final String? side; 
  final double? amount; 
  final String? foodName;
  final String? reaction;
  final String? notes;
  final Duration? duration;
  FeedingEntry({required this.id, required this.type, required this.startTime, this.endTime, this.side, this.amount, this.foodName, this.reaction, this.notes, this.duration});
  factory FeedingEntry.fromMap(Map<String, dynamic> map, String id) => FeedingEntry(id: id, type: map['type'] ?? '', startTime: (map['startTime'] as Timestamp).toDate(), endTime: map['endTime'] != null ? (map['endTime'] as Timestamp).toDate() : null, side: map['side'], amount: (map['amount'] as num?)?.toDouble(), foodName: map['foodName'], reaction: map['reaction'], notes: map['notes'], duration: map['durationSeconds'] != null ? Duration(seconds: map['durationSeconds'] as int) : null);
  Map<String, dynamic> toMap() => {'type': type, 'startTime': startTime, 'endTime': endTime, 'side': side, 'amount': amount, 'foodName': foodName, 'reaction': reaction, 'notes': notes, 'durationSeconds': duration?.inSeconds};
}

class PumpingEntry {
  final String id;
  final DateTime time;
  final double amount;
  final String side; 
  final String? notes;
  PumpingEntry({required this.id, required this.time, required this.amount, required this.side, this.notes});
  factory PumpingEntry.fromMap(Map<String, dynamic> map, String id) => PumpingEntry(id: id, time: (map['time'] as Timestamp).toDate(), amount: (map['amount'] as num).toDouble(), side: map['side'] ?? 'both', notes: map['notes']);
  Map<String, dynamic> toMap() => {'time': time, 'amount': amount, 'side': side, 'notes': notes};
}

class SleepEntry {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final bool isNightSleep;
  final int wakeUps;
  SleepEntry({required this.id, required this.startTime, required this.endTime, required this.isNightSleep, this.wakeUps = 0});
  factory SleepEntry.fromMap(Map<String, dynamic> map, String id) => SleepEntry(id: id, startTime: (map['startTime'] as Timestamp).toDate(), endTime: (map['endTime'] as Timestamp).toDate(), isNightSleep: map['isNightSleep'] ?? false, wakeUps: map['wakeUps'] ?? 0);
  Map<String, dynamic> toMap() => {'startTime': startTime, 'endTime': endTime, 'isNightSleep': isNightSleep, 'wakeUps': wakeUps};
  Duration get duration => endTime.difference(startTime);
}

class DiaperEntry {
  final String id;
  final DateTime time;
  final String type; 
  final String? notes;
  DiaperEntry({required this.id, required this.time, required this.type, this.notes});
  factory DiaperEntry.fromMap(Map<String, dynamic> map, String id) => DiaperEntry(id: id, time: (map['time'] as Timestamp).toDate(), type: map['type'] ?? 'wet', notes: map['notes']);
  Map<String, dynamic> toMap() => {'time': time, 'type': type, 'notes': notes};
}

class MenstrualEntry {
  final String id;
  final DateTime startDate;
  final DateTime? endDate;
  final int cycleLength;
  MenstrualEntry({required this.id, required this.startDate, this.endDate, this.cycleLength = 28});
  factory MenstrualEntry.fromMap(Map<String, dynamic> map, String id) => MenstrualEntry(id: id, startDate: (map['startDate'] as Timestamp).toDate(), endDate: map['endDate'] != null ? (map['endDate'] as Timestamp).toDate() : null, cycleLength: map['cycleLength'] ?? 28);
  Map<String, dynamic> toMap() => {'startDate': startDate, 'endDate': endDate, 'cycleLength': cycleLength};
}

class GrowthEntry {
  final String id;
  final DateTime date;
  final double weight; 
  final double height; 
  final double? headCircumference; 
  GrowthEntry({required this.id, required this.date, required this.weight, required this.height, this.headCircumference});
  factory GrowthEntry.fromMap(Map<String, dynamic> map, String id) => GrowthEntry(id: id, date: (map['date'] as Timestamp).toDate(), weight: (map['weight'] as num).toDouble(), height: (map['height'] as num).toDouble(), headCircumference: (map['headCircumference'] as num?)?.toDouble());
  Map<String, dynamic> toMap() => {'date': date, 'weight': weight, 'height': height, 'headCircumference': headCircumference};
}

class VaccineEntry {
  final String id;
  final String name;
  final DateTime date;
  final bool isCompleted;
  final String? notes;
  VaccineEntry({required this.id, required this.name, required this.date, this.isCompleted = false, this.notes});
  factory VaccineEntry.fromMap(Map<String, dynamic> map, String id) => VaccineEntry(id: id, name: map['name'] ?? '', date: (map['date'] as Timestamp).toDate(), isCompleted: map['isCompleted'] ?? false, notes: map['notes']);
  Map<String, dynamic> toMap() => {'name': name, 'date': date, 'isCompleted': isCompleted, 'notes': notes};
}

class MemoryEntry {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String? imageUrl;
  final String? category; 
  MemoryEntry({required this.id, required this.title, required this.description, required this.date, this.imageUrl, this.category = 'custom'});
  factory MemoryEntry.fromMap(Map<String, dynamic> map, String id) => MemoryEntry(id: id, title: map['title'] ?? '', description: map['description'] ?? '', date: (map['date'] as Timestamp).toDate(), imageUrl: map['imageUrl'], category: map['category'] ?? 'custom');
  Map<String, dynamic> toMap() => {'title': title, 'description': description, 'date': date, 'imageUrl': imageUrl, 'category': category};
}

class BabyHealthEntry {
  final String id;
  final DateTime date;
  final double temperature;
  final String? symptoms;
  final String? medications;
  final String? notes;
  BabyHealthEntry({required this.id, required this.date, required this.temperature, this.symptoms, this.medications, this.notes});
  factory BabyHealthEntry.fromMap(Map<String, dynamic> map, String id) => BabyHealthEntry(id: id, date: (map['date'] as Timestamp).toDate(), temperature: (map['temperature'] as num).toDouble(), symptoms: map['symptoms'], medications: map['medications'], notes: map['notes']);
  Map<String, dynamic> toMap() => {'date': date, 'temperature': temperature, 'symptoms': symptoms, 'medications': medications, 'notes': notes};
}

class EPDSEntry {
  final String id;
  final DateTime date;
  final List<int> scores;
  final int totalScore;
  EPDSEntry({required this.id, required this.date, required this.scores, required this.totalScore});
  factory EPDSEntry.fromMap(Map<String, dynamic> map, String id) => EPDSEntry(id: id, date: (map['date'] as Timestamp).toDate(), scores: List<int>.from(map['scores'] ?? []), totalScore: map['totalScore'] ?? 0);
  Map<String, dynamic> toMap() => {'date': date, 'scores': scores, 'totalScore': totalScore};
}

class RecoveryEntry {
  final String id;
  final DateTime date;
  final String bleedingLevel; 
  final int painLevel; 
  final String? notes;
  final String? cSectionStatus;
  RecoveryEntry({required this.id, required this.date, required this.bleedingLevel, required this.painLevel, this.notes, this.cSectionStatus});
  factory RecoveryEntry.fromMap(Map<String, dynamic> map, String id) => RecoveryEntry(id: id, date: (map['date'] as Timestamp).toDate(), bleedingLevel: map['bleedingLevel'] ?? 'none', painLevel: map['painLevel'] ?? 0, notes: map['notes'], cSectionStatus: map['cSectionStatus']);
  Map<String, dynamic> toMap() => {'date': date, 'bleedingLevel': bleedingLevel, 'painLevel': painLevel, 'notes': notes, 'cSectionStatus': cSectionStatus};
}

class MilkEntry {
  final String id;
  final DateTime date;
  final double amount;
  final String status; 
  final DateTime expirationDate;
  MilkEntry({required this.id, required this.date, required this.amount, required this.status, required this.expirationDate});
  factory MilkEntry.fromMap(Map<String, dynamic> map, String id) => MilkEntry(id: id, date: (map['date'] as Timestamp).toDate(), amount: (map['amount'] as num).toDouble(), status: map['status'] ?? 'stored', expirationDate: (map['expirationDate'] as Timestamp).toDate());
  Map<String, dynamic> toMap() => {'date': date, 'amount': amount, 'status': status, 'expirationDate': expirationDate};
}

class RoutineEntry {
  final String id;
  final String title;
  final String time; 
  final String category; 
  final bool isCompleted;
  final List<int> days; 
  final int notificationId;
  RoutineEntry({required this.id, required this.title, required this.time, required this.category, this.isCompleted = false, this.days = const [1,2,3,4,5,6,7], required this.notificationId});
  factory RoutineEntry.fromMap(Map<String, dynamic> map, String id) => RoutineEntry(id: id, title: map['title'] ?? '', time: map['time'] ?? '08:00', category: map['category'] ?? 'other', isCompleted: map['isCompleted'] ?? false, days: List<int>.from(map['days'] ?? [1,2,3,4,5,6,7]), notificationId: map['notificationId'] ?? DateTime.now().millisecondsSinceEpoch.remainder(100000));
  Map<String, dynamic> toMap() => {'title': title, 'time': time, 'category': category, 'isCompleted': isCompleted, 'days': days, 'notificationId': notificationId};
}
