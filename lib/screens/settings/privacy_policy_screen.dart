import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Приватност'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Приватност'),
            _buildSectionText(
                'Ја почитуваме вашата приватност. Оваа апликација е создадена за да обезбеди информации и корисни алатки за време на бременоста.'),
            const SizedBox(height: 20),
            _buildSectionTitle('Кои податоци може да се зачуваат'),
            _buildSectionText('• Недела на бременост'),
            _buildSectionText('• Датум на последната менструација'),
            _buildSectionText(
                '• Податоци внесени од корисничката како тежина, белешки и потсетници'),
            const SizedBox(height: 20),
            _buildSectionTitle('Како се користат овие податоци'),
            _buildSectionText(
                'Овие податоци се користат само за функционирање на апликацијата и за подобрување на корисничкото искуство.'),
            const SizedBox(height: 20),
            _buildSectionTitle('Споделување на податоци'),
            _buildSectionText(
                'Ние не ги продаваме ниту ги споделуваме вашите лични податоци со трети страни, освен кога тоа е побарано со закон или е потребно за технички услуги за функционирање на апликацијата.'),
            const SizedBox(height: 20),
            _buildSectionTitle('Безбедност'),
            _buildSectionText(
                'Преземаме разумни мерки за заштита на вашите информации.'),
            const SizedBox(height: 20),
            _buildSectionTitle('Внимание'),
            _buildSectionText(
                'Оваа апликација не ја заменува консултацијата со лекар. За секоја здравствена грижа, консултирајте се со професионалец.'),
            const SizedBox(height: 20),
            _buildSectionTitle('Контакт'),
            _buildSectionText(
                'За прашања поврзани со приватноста, корисничката може да го контактира развивачот.'),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildSectionText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15,
        color: Colors.grey[800],
        height: 1.5,
      ),
    );
  }
}
