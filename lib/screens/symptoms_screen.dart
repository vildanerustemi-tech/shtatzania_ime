import 'package:flutter/material.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';

class SymptomsScreen extends StatelessWidget {
  const SymptomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> symptoms = [
      {'title': 'Гадење', 'desc': 'Најчесто се појавува во првиот триместар.'},
      {'title': 'Замор', 'desc': 'Вашето тело работи напорно за да го поддржи бебето.'},
      {'title': 'Болки во грбот', 'desc': 'Чести во подоцнежните фази на бременоста.'},
      {'title': 'Отекување', 'desc': 'Особено во нозете и зглобовите.'},
      {'title': 'Киселини', 'desc': 'Избегнувајте зачинета храна пред спиење.'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: const Text('Симптоми'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: symptoms.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFBBCCB),
                      child: Icon(Icons.warning_amber_rounded, color: Colors.white),
                    ),
                    title: Text(symptoms[index]['title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(symptoms[index]['desc']!),
                  ),
                );
              },
            ),
          ),
          const BannerAdWidget(),
        ],
      ),
    );
  }
}
