import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';

class BabyTrackerService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  String? get _uid => _auth.currentUser?.uid;

  // Mode Management
  Future<void> updateAppMode(AppMode mode) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).set({
      'appMode': mode.index,
    }, SetOptions(merge: true));
  }

  // Improved: Activate Baby Mode with a specific birth date
  Future<void> activateBabyMode(DateTime birthDate) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).set({
      'appMode': AppMode.baby.index,
      'babyBorn': true,
      'birthDate': Timestamp.fromDate(birthDate),
    }, SetOptions(merge: true));
  }

  Future<void> switchToPregnancyMode() async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).set({
      'appMode': AppMode.pregnancy.index,
    }, SetOptions(merge: true));
  }

  Stream<AppMode> watchAppMode() {
    if (_uid == null) return Stream.value(AppMode.pregnancy);
    return _db.collection('users').doc(_uid).snapshots().map((doc) {
      if (!doc.exists) return AppMode.pregnancy;
      final data = doc.data() as Map<String, dynamic>?;
      if (data == null) return AppMode.pregnancy;
      final modeIndex = data['appMode'] as int?;
      return modeIndex == 1 ? AppMode.baby : AppMode.pregnancy;
    });
  }

  // Watch the entire user document for real-time updates (mode, birthDate, name)
  Stream<DocumentSnapshot?> watchUserDoc() {
    if (_uid == null) return Stream.value(null);
    return _db.collection('users').doc(_uid).snapshots();
  }

  // Update birth date separately if needed
  Future<void> updateBirthDate(DateTime birthDate) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).update({
      'birthDate': Timestamp.fromDate(birthDate),
    });
  }

  // Generic methods
  Future<void> _addEntry(String collection, Map<String, dynamic> data) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).collection(collection).add(data);
  }

  Future<void> _updateEntry(String collection, String docId, Map<String, dynamic> data) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).collection(collection).doc(docId).update(data);
  }

  Future<void> _deleteEntry(String collection, String docId) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).collection(collection).doc(docId).delete();
  }

  Stream<List<T>> _getEntries<T>(String collection, T Function(Map<String, dynamic> map, String id) fromMap, {String? orderBy}) {
    if (_uid == null) return Stream.value([]);
    var query = _db.collection('users').doc(_uid).collection(collection);
    Query finalQuery = query;
    if (orderBy != null) {
      finalQuery = query.orderBy(orderBy, descending: true);
    }
    return finalQuery.snapshots().map((s) => s.docs.map((d) {
      final data = d.data() as Map<String, dynamic>?;
      return fromMap(data ?? {}, d.id);
    }).toList());
  }

  // Feedings
  Future<void> addFeeding(FeedingEntry entry) => _addEntry('feedings', entry.toMap());
  Stream<List<FeedingEntry>> getFeedings() => _getEntries('feedings', FeedingEntry.fromMap, orderBy: 'startTime');

  // Sleep
  Future<void> addSleep(SleepEntry entry) => _addEntry('sleep', entry.toMap());
  Stream<List<SleepEntry>> getSleepLogs() => _getEntries('sleep', SleepEntry.fromMap, orderBy: 'startTime');

  // Diapers
  Future<void> addDiaper(DiaperEntry entry) => _addEntry('diapers', entry.toMap());
  Stream<List<DiaperEntry>> getDiaperLogs() => _getEntries('diapers', DiaperEntry.fromMap, orderBy: 'time');

  // Growth
  Future<void> addGrowth(GrowthEntry entry) => _addEntry('growth', entry.toMap());
  Stream<List<GrowthEntry>> getGrowthLogs() => _getEntries('growth', GrowthEntry.fromMap, orderBy: 'date');

  // Vaccines
  Future<void> addVaccine(VaccineEntry entry) => _addEntry('vaccines', entry.toMap());
  Stream<List<VaccineEntry>> getVaccines() => _getEntries('vaccines', VaccineEntry.fromMap, orderBy: 'date');

  // Memories & Storage
  Future<String?> uploadMemoryImage(File file) async {
    if (_uid == null) return null;
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('users/$_uid/memories/$fileName');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<void> addMemory(MemoryEntry entry) => _addEntry('memories', entry.toMap());
  Stream<List<MemoryEntry>> getMemories() => _getEntries('memories', MemoryEntry.fromMap, orderBy: 'date');
  Future<void> deleteMemory(String docId) => _deleteEntry('memories', docId);

  // Health
  Future<void> addHealthEntry(BabyHealthEntry entry) => _addEntry('baby_health', entry.toMap());
  Stream<List<BabyHealthEntry>> getHealthLogs() => _getEntries('baby_health', BabyHealthEntry.fromMap, orderBy: 'date');

  // Milestones
  Future<void> addMilestone(MilestoneEntry entry) => _addEntry('milestones', entry.toMap());
  Future<void> updateMilestone(MilestoneEntry entry) => _updateEntry('milestones', entry.id, entry.toMap());
  Stream<List<MilestoneEntry>> getMilestones() => _getEntries('milestones', MilestoneEntry.fromMap);

  // EPDS
  Future<void> addEPDS(EPDSEntry entry) => _addEntry('epds', entry.toMap());
  Stream<List<EPDSEntry>> getEPDSLogs() => _getEntries('epds', EPDSEntry.fromMap, orderBy: 'date');

  // Recovery
  Future<void> addRecoveryEntry(RecoveryEntry entry) => _addEntry('recovery', entry.toMap());
  Stream<List<RecoveryEntry>> getRecoveryLogs() => _getEntries('recovery', RecoveryEntry.fromMap, orderBy: 'date');

  // Milk Inventory
  Future<void> addMilkEntry(MilkEntry entry) => _addEntry('milk_inventory', entry.toMap());
  Future<void> updateMilkEntry(MilkEntry entry) => _updateEntry('milk_inventory', entry.id, entry.toMap());
  Stream<List<MilkEntry>> getMilkInventory() => _getEntries('milk_inventory', MilkEntry.fromMap, orderBy: 'date');

  // Routine
  Future<void> addRoutine(RoutineEntry entry) => _addEntry('routines', entry.toMap());
  Future<void> updateRoutine(RoutineEntry entry) => _updateEntry('routines', entry.id, entry.toMap());
  Future<void> deleteRoutine(String docId) => _deleteEntry('routines', docId);
  Stream<List<RoutineEntry>> getRoutines() => _getEntries('routines', RoutineEntry.fromMap);

  // Menstrual
  Future<void> addMenstrualEntry(MenstrualEntry entry) => _addEntry('menstrual_cycle', entry.toMap());
  Stream<List<MenstrualEntry>> getMenstrualLogs() => _getEntries('menstrual_cycle', MenstrualEntry.fromMap, orderBy: 'startDate');
}
