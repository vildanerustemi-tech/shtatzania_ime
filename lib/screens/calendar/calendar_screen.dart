import 'package:flutter/material.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: const Text('Календар и прегледи'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF4E342E),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTrimesterHeader(context, 'Триместар 1', 'Недела 1 - 12', true),
                    _buildTimelineNode(context, 'Недела 4', 'Откривање на бременоста', true),
                    _buildTimelineNode(context, 'Недела 8', 'Прво слушање на срцето', true),
                    _buildTimelineNode(context, 'Недела 12', 'Прв важен скрининг', false),
                    
                    const SizedBox(height: 24),
                    _buildTrimesterHeader(context, 'Триместар 2', 'Недела 13 - 26', false),
                    _buildTimelineNode(context, 'Недела 20', 'Аномали скрининг / Пол', false),
                    _buildTimelineNode(context, 'Недела 24', 'Први движења', false),
                    
                    const SizedBox(height: 24),
                    _buildTrimesterHeader(context, 'Триместар 3', 'Недела 27 - 40', false),
                    _buildTimelineNode(context, 'Недела 32', 'Подготовка на торбата', false),
                    _buildTimelineNode(context, 'Недела 40', 'Очекуван датум на породување', false),
                  ],
                ),
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildTrimesterHeader(BuildContext context, String title, String weeks, bool isCompleted) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFFE8A0BF).withOpacity(0.1) : Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF4E342E))),
          Text(weeks, style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildTimelineNode(BuildContext context, String week, String event, bool isDone) {
    return Padding(
      padding: const EdgeInsets.only(left: 24.0),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Column(
              children: [
                Container(width: 2, height: 20, color: Colors.grey[300]),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDone ? const Color(0xFFE8A0BF) : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: isDone ? const Color(0xFFE8A0BF) : Colors.grey[300]!, width: 2),
                  ),
                  child: Icon(isDone ? Icons.check : Icons.radio_button_unchecked, size: 12, color: isDone ? Colors.white : Colors.grey[300]),
                ),
                Expanded(child: Container(width: 2, color: Colors.grey[300])),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(week, style: TextStyle(fontWeight: FontWeight.bold, color: isDone ? const Color(0xFFE8A0BF) : Colors.grey[700])),
                    Text(event, style: TextStyle(color: isDone ? Colors.black87 : Colors.grey[500])),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
