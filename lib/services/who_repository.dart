import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/health_event.dart';
import '../data/daily_health_events_data.dart';

class WhoRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _cacheKey = 'cached_health_event';
  static const String _cacheDateKey = 'cached_health_event_date';

  Future<HealthEvent> getTodayHealthEvent() async {
    final String todayStr = DateFormat('MM-dd').format(DateTime.now());

    // 1. Provo Cache lokale
    final cachedEvent = await _getCachedEvent(todayStr);
    if (cachedEvent != null) {
      return cachedEvent;
    }

    // 2. Provo Firebase (Remote)
    try {
      final doc = await _firestore
          .collection('health_events')
          .doc(todayStr)
          .get()
          .timeout(const Duration(seconds: 5));

      if (doc.exists && doc.data() != null) {
        final event = HealthEvent.fromJson({...doc.data()!, 'id': doc.id});
        await _cacheEvent(event);
        return event;
      }
    } catch (e) {
      print('Firebase fetch failed: $e');
    }

    // 3. Fallback: Të dhëna lokale
    return _getLocalFallbackEvent(todayStr);
  }

  Future<HealthEvent?> _getCachedEvent(String todayStr) async {
    final prefs = await SharedPreferences.getInstance();
    final cachedDate = prefs.getString(_cacheDateKey);

    if (cachedDate == todayStr) {
      final jsonStr = prefs.getString(_cacheKey);
      if (jsonStr != null) {
        return HealthEvent.fromJson(json.decode(jsonStr));
      }
    }
    return null;
  }

  Future<void> _cacheEvent(HealthEvent event) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, json.encode(event.toJson()));
    await prefs.setString(_cacheDateKey, event.date);
  }

  HealthEvent _getLocalFallbackEvent(String date) {
    // Marrë nga skedari i të dhënave
    final String targetDate = DailyHealthEventsData.events.containsKey(date) ? date : "01-01";
    final data = DailyHealthEventsData.events[targetDate]!;

    // Këtu do të kishim nevojë për vlerat statike Sq/En për fallback-un lokal
    // pasi Repository nuk ka BuildContext.
    // Për momentin po i kthejmë çelësat si placeholder ose vlerat e paracaktuara.
    // Një mënyrë më e mirë është të kemi një map të dytë me përkthime statike
    // ose t'i lëmë si keys dhe t'i përkthejmë në UI/ViewModel.

    return HealthEvent(
      id: 'local_$date',
      date: date,
      titleSq: _getStaticTranslation(data['title']!, 'sq'),
      titleEn: _getStaticTranslation(data['title']!, 'en'),
      descriptionSq: _getStaticTranslation(data['description']!, 'sq'),
      descriptionEn: _getStaticTranslation(data['description']!, 'en'),
      contentSq: _getStaticTranslation(data['content']!, 'sq'),
      contentEn: _getStaticTranslation(data['content']!, 'en'),
      category: data['category']!,
      source: 'OBSH / WHO Guidelines',
    );
  }

  String _getStaticTranslation(String key, String lang) {
    // Kjo është një zgjidhje e përkohshme për fallback lokal pa BuildContext
    final translations = {
      'en': {
        'event_0101_title': 'A Healthy and Happy Start',
        'event_0101_desc': 'Today we start a new year with a focus on mother and baby health.',
        'event_0101_content': 'According to WHO, starting pregnancy at a healthy weight and taking folic acid are the most important first steps.',
        'event_0522_title': 'Importance of Hydration',
        'event_0522_desc': 'Water is vital for amniotic fluid circulation.',
        'event_0522_content': 'WHO recommends drinking at least 2-3 liters of water per day to prevent urinary tract infections and maintain proper amniotic fluid levels.',
        'event_0523_title': 'Moderate Physical Activity',
        'event_0523_desc': 'Movement helps prepare the body for birth.',
        'event_0523_content': 'Light walking for 30 minutes a day reduces the risk of gestational diabetes and preeclampsia, according to recent WHO guidelines.',
        'event_0524_title': 'Blood Pressure Monitoring',
        'event_0524_desc': 'Preeclampsia can be prevented with regular monitoring.',
        'event_0524_content': 'Checking blood pressure at every antenatal visit is a WHO standard to guarantee the safety of mother and baby.',
        'event_1231_title': 'Reflection and Gratitude',
        'event_1231_desc': 'Ending the year with care for mental health.',
        'event_1231_content': "A mother's mental health directly affects the baby's development. Take time to relax and talk to your loved ones."
      },
      'sq': {
        'event_0101_title': 'Fillim i Mbarë dhe i Shëndetshëm',
        'event_0101_desc': 'Sot nisim një vit të ri me fokus te shëndeti i nënës dhe foshnjës.',
        'event_0101_content': 'Sipas OBSH, fillimi i shtatzënisë me një peshë të shëndetshme dhe marrja e acidit folik janë hapat e parë më të rëndësishëm.',
        'event_0522_title': 'Rëndësia e Hidratimit',
        'event_0522_desc': 'Uji është jetik për qarkullimin e lëngut amniotik.',
        'event_0522_content': 'OBSH rekomandon pirjen e të paktën 2-3 litra ujë në ditë për të parandaluar infeksionet urinare dhe për të mbajtur nivelet e duhura të lëngut amniotik.',
        'event_0523_title': 'Aktiviteti Fizik i Moderuar',
        'event_0523_desc': 'Lëvizja ndihmon në përgatitjen e trupit për lindje.',
        'event_0523_content': 'Ecja e lehtë për 30 minuta në ditë redukton rrezikun e diabetit gestacional dhe preeklampsisë, sipas udhëzimeve të fundit të OBSH.',
        'event_0524_title': 'Monitorimi i Tensionit',
        'event_0524_desc': 'Preeklampsia mund të parandalohet me kontroll të rregullt.',
        'event_0524_content': 'Kontrolli i tensionit të gjakut në çdo vizitë antenatale është një standard i OBSH-së për të garantuar sigurinë e nënës dhe bebit.',
        'event_1231_title': 'Reflektimi dhe Mirënjohja',
        'event_1231_desc': 'Mbyllja e vitit me kujdes për shëndetin mendor.',
        'event_1231_content': 'Shëndeti mendor i nënës ndikon drejtpërdrejt në zhvillimin e foshnjës. Merrni kohë për t\'u çlodhur dhe për të biseduar me të dashurit tuaj.'
      }
    };
    final normalizedKey = key
        .replaceAllMapped(
      RegExp(r'^event(\d{4})(Title|Desc|Content)$'),
          (match) =>
      'event_${match.group(1)}_${match.group(2)!.toLowerCase()}',
    );

    return translations[lang]?[normalizedKey] ?? key;
  }
}
