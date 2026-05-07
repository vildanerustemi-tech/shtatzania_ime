import 'package:flutter/material.dart';
import 'package:moja_bremenost/models/reminder.dart';
import 'package:moja_bremenost/services/auth_service.dart';
import 'package:moja_bremenost/services/reminder_service.dart';
import 'package:moja_bremenost/services/notification_service.dart';
import 'package:intl/intl.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final ReminderService _reminderService = ReminderService();
  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _initPermissions();
  }

  Future<void> _initPermissions() async {
    await _notificationService.requestPermissions();
  }

  @override
  Widget build(BuildContext context) {
    final userId = _authService.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Потсетници'),
      ),
      body: StreamBuilder<List<Reminder>>(
        stream: _reminderService.getReminders(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }

          final reminders = snapshot.data!;
          reminders.sort((a, b) => a.dateTime.compareTo(b.dateTime));
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reminders.length + 1,
            itemBuilder: (context, index) {
              if (index == reminders.length) {
                return const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: BannerAdWidget(),
                );
              }
              return _buildReminderCard(reminders[index]);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showReminderDialog(context),
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'Немате ниту еден потсетник',
            style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          const Text('Додајте потсетници за лекови или прегледи.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 32),
          const BannerAdWidget(),
        ],
      ),
    );
  }

  Widget _buildReminderCard(Reminder reminder) {
    final isMed = reminder.type == ReminderType.medication;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      child: ListTile(
        onTap: () => _showReminderDialog(context, reminder: reminder),
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (isMed ? Colors.blue : Colors.orange).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(isMed ? Icons.medication : Icons.event, color: isMed ? Colors.blue : Colors.orange),
        ),
        title: Text(reminder.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (reminder.description.isNotEmpty) Text(reminder.description),
            const SizedBox(height: 4),
            Text(
              DateFormat('dd/MM/yyyy HH:mm').format(reminder.dateTime),
              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w500, fontSize: 13),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: reminder.isEnabled,
              activeColor: Theme.of(context).colorScheme.primary,
              onChanged: (value) => _reminderService.toggleReminder(reminder),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
              onPressed: () => _showDeleteConfirmation(reminder),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Reminder reminder) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Избриши потсетник'),
        content: const Text('Дали сте сигурни дека сакате да го избришете овој потсетник?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Откажи'),
          ),
          TextButton(
            onPressed: () {
              _reminderService.deleteReminder(reminder.id);
              Navigator.pop(context);
            },
            child: const Text('Избриши', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _showReminderDialog(BuildContext context, {Reminder? reminder}) {
    final titleController = TextEditingController(text: reminder?.title ?? '');
    final descController = TextEditingController(text: reminder?.description ?? '');
    DateTime selectedDate = reminder?.dateTime ?? DateTime.now().add(const Duration(minutes: 10));
    ReminderType selectedType = reminder?.type ?? ReminderType.medication;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reminder == null ? 'Додај нов потсетник' : 'Уреди потсетник',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Лекови'),
                    selected: selectedType == ReminderType.medication,
                    onSelected: (val) => setModalState(() => selectedType = ReminderType.medication),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Преглед'),
                    selected: selectedType == ReminderType.appointment,
                    onSelected: (val) => setModalState(() => selectedType = ReminderType.appointment),
                  ),
                ],
              ),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Наслов (пр. Фолна киселина)'),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Опис (опционално)'),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Датум и време'),
                subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(selectedDate)),
                trailing: const Icon(Icons.calendar_today, size: 20),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 1)),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(selectedDate),
                    );
                    if (time != null) {
                      setModalState(() => selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute));
                    }
                  }
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.isNotEmpty) {
                    final newReminder = Reminder(
                      id: reminder?.id ?? '',
                      title: titleController.text,
                      description: descController.text,
                      dateTime: selectedDate,
                      isEnabled: reminder?.isEnabled ?? true,
                      type: selectedType,
                      userId: _authService.currentUser?.uid ?? '',
                    );
                    
                    if (reminder == null) {
                      _reminderService.addReminder(newReminder);
                    } else {
                      _reminderService.updateReminder(newReminder);
                    }
                    Navigator.pop(context);
                  }
                },
                child: Text(reminder == null ? 'Зачувај' : 'Ажурирај'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
