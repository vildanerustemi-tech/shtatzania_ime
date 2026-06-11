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

    // 3. Fallback: Të dhëna lokale (366 ditë)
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
    // Marrë nga skedari i të dhënave që do krijojmë
    final localData = DailyHealthEventsData.events;
    final data = localData[date] ?? localData['01-01']!;
    
    return HealthEvent(
      id: 'local_$date',
      date: date,
      title: data['title']!,
      description: data['description']!,
      content: data['content']!,
      category: data['category']!,
      source: 'OBSH / WHO Guidelines',
    );
  }
}
