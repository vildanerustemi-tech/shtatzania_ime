import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/models/reminder.dart';
import 'package:shtatzania_ime_new/services/notification_service.dart';

class ReminderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  CollectionReference get _remindersRef {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw StateError('Sign-in required.');
    }
    return _firestore.collection('users').doc(uid).collection('reminders');
  }

  // Stream reminders for a specific user
  Stream<List<Reminder>> getReminders(String userId) {
    return _remindersRef.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return Reminder.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  // Add a new reminder
  Future<void> addReminder(Reminder reminder) async {
    final doc = await _remindersRef.add(reminder.toMap());
    if (reminder.isEnabled && reminder.dateTime.isAfter(DateTime.now())) {
      await _scheduleNotification(reminder.copyWith(id: doc.id));
    }
  }

  // Update a reminder
  Future<void> updateReminder(Reminder reminder) async {
    await _remindersRef.doc(reminder.id).update(reminder.toMap());

    // Always cancel first to avoid duplicates
    await _notificationService.cancelNotification(reminder.id.hashCode);

    if (reminder.isEnabled && reminder.dateTime.isAfter(DateTime.now())) {
      await _scheduleNotification(reminder);
    }
  }

  // Delete a reminder
  Future<void> deleteReminder(String reminderId) async {
    await _remindersRef.doc(reminderId).delete();
    await _notificationService.cancelNotification(reminderId.hashCode);
  }

  // Toggle enable/disable
  Future<void> toggleReminder(Reminder reminder) async {
    final updated = reminder.copyWith(isEnabled: !reminder.isEnabled);
    await updateReminder(updated);
  }

  Future<void> _scheduleNotification(Reminder reminder) async {
    await _notificationService.scheduleNotification(
      id: reminder.id.hashCode,
      title: reminder.type == ReminderType.medication
          ? 'Koha e barit'
          : 'Takim mjekësor',
      body: '${reminder.title}: ${reminder.description}',
      scheduledDate: reminder.dateTime,
    );
  }
}
