import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/pregnancy_scan.dart';
import '../../domain/repositories/pregnancy_scan_repository.dart';
import '../models/pregnancy_scan_model.dart';
import '../services/ai_scan_service.dart';

class PregnancyScanRepositoryImpl implements PregnancyScanRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AIScanService _aiScanService;

  PregnancyScanRepositoryImpl(this._aiScanService);

  @override
  Future<PregnancyScan> analyzeDocument({
    required File file,
    required int pregnancyWeek,
    required String language,
    required String userId,
    String? userAge,
  }) async {
    final String scanId = const Uuid().v4();
    final String extension = file.path.split('.').last;
    final String storagePath = 'ai_scans/$userId/$scanId.$extension';

    // 1. Upload to Firebase Storage
    final TaskSnapshot uploadTask = await _storage.ref(storagePath).putFile(file);
    final String fileUrl = await uploadTask.ref.getDownloadURL();

    // 2. Analyze with Gemini
    final ScanAnalysisModel analysis = await _aiScanService.analyzeDocument(
      file: file,
      pregnancyWeek: pregnancyWeek,
      language: language,
      userAge: userAge,
    );

    // 3. Save to Firestore
    final PregnancyScanModel scanModel = PregnancyScanModel(
      id: scanId,
      userId: userId,
      fileUrl: fileUrl,
      fileType: extension == 'pdf' ? 'pdf' : 'image',
      pregnancyWeek: pregnancyWeek,
      analysis: analysis,
      language: language,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('ai_pregnancy_scans')
        .doc(scanId)
        .set(scanModel.toMap());

    return scanModel;
  }

  @override
  Stream<List<PregnancyScan>> getScanHistory(String userId) {
    return _firestore
        .collection('ai_pregnancy_scans')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PregnancyScanModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<void> deleteScan(String scanId) async {
    // Note: In a full implementation, you should also delete the file from Storage
    final doc = await _firestore.collection('ai_pregnancy_scans').doc(scanId).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final fileUrl = data['fileUrl'] as String;
      try {
        await _storage.refFromURL(fileUrl).delete();
      } catch (e) {
        // Log error or ignore if file already gone
      }
    }
    await _firestore.collection('ai_pregnancy_scans').doc(scanId).delete();
  }
}
