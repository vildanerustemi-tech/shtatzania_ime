import 'package:flutter/material.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final List<Map<String, dynamic>> _tasks = [
    {'title': 'Посета кај гинеколог', 'completed': false},
    {'title': 'Земете фолна киселина', 'completed': true},
    {'title': 'Пијте 2 литри вода', 'completed': false},
    {'title': 'Лесна прошетка од 30 мин', 'completed': false},
    {'title': 'Подгответе ја болничката торба', 'completed': false},
    {'title': 'Проверете го крвниот притисок', 'completed': false},
    {'title': 'Земете витамини', 'completed': false},
    {'title': 'Масажа на нозете', 'completed': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: const Text('Моја Чек-листа'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF4E342E),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE8A0BF), Color(0xFFF4C2D7)],
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.fact_check_rounded, size: 40, color: Colors.white),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Вашиот напредок',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${_tasks.where((t) => t['completed']).length} од ${_tasks.length} завршени задачи',
                          style: TextStyle(color: Colors.white.withOpacity(0.9)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _tasks.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                      ],
                    ),
                    child: CheckboxListTile(
                      value: _tasks[index]['completed'],
                      onChanged: (bool? value) {
                        setState(() {
                          _tasks[index]['completed'] = value;
                        });
                      },
                      title: Text(
                        _tasks[index]['title'],
                        style: TextStyle(
                          decoration: _tasks[index]['completed'] ? TextDecoration.lineThrough : null,
                          color: _tasks[index]['completed'] ? Colors.grey : const Color(0xFF4E342E),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      activeColor: const Color(0xFFE8A0BF),
                      checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  );
                },
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }
}
