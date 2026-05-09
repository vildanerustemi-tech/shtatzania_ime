import 'package:flutter/material.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalendari & Timeline'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTrimesterHeader(context, 'Trimetri 1', 'Java 1 - 12', true),
            _buildTimelineNode(context, 'Java 4', 'Zbulimi i shtatzanisë', true),
            _buildTimelineNode(context, 'Java 8', 'Dëgjimi i parë i zemrës', true),
            _buildTimelineNode(context, 'Java 12', 'Skanimi i parë i rëndësishëm', false),
            
            const SizedBox(height: 24),
            _buildTrimesterHeader(context, 'Trimetri 2', 'Java 13 - 26', false),
            _buildTimelineNode(context, 'Java 20', 'Skanimi i anomalisë / Gjinia', false),
            _buildTimelineNode(context, 'Java 24', 'Lëvizjet e para', false),
            
            const SizedBox(height: 24),
            _buildTrimesterHeader(context, 'Trimetri 3', 'Java 27 - 40', false),
            _buildTimelineNode(context, 'Java 32', 'Përgatitja e çantës', false),
            _buildTimelineNode(context, 'Java 40', 'Data e pritshme e lindjes', false),
          ],
        ),
      ),
    );
  }

  Widget _buildTrimesterHeader(BuildContext context, String title, String weeks, bool isCompleted) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: isCompleted ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          Text(
            weeks,
            style: TextStyle(color: Colors.grey[600]),
          ),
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
                Container(
                  width: 2,
                  height: 20,
                  color: Colors.grey[300],
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDone ? Theme.of(context).colorScheme.primary : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDone ? Theme.of(context).colorScheme.primary : Colors.grey[300]!,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    isDone ? Icons.check : Icons.radio_button_unchecked,
                    size: 12,
                    color: isDone ? Colors.white : Colors.grey[300],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.grey[300],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      week,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDone ? Theme.of(context).colorScheme.primary : Colors.grey[700],
                      ),
                    ),
                    Text(
                      event,
                      style: TextStyle(
                        color: isDone ? Colors.black87 : Colors.grey[500],
                      ),
                    ),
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
