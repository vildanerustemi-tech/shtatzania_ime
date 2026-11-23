import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class PhotoGalleryScreen extends StatefulWidget {
  const PhotoGalleryScreen({super.key});

  @override
  State<PhotoGalleryScreen> createState() => _PhotoGalleryScreenState();
}

class _PhotoGalleryScreenState extends State<PhotoGalleryScreen> {
  final ImagePicker _picker = ImagePicker();
  final _db = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  Future<void> _addPhoto(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      _showAddDetailsDialog(File(image.path));
    }
  }

  void _showAddDetailsDialog(File imageFile) {
    final noteController = TextEditingController();
    int week = 12;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context)!.addPhotoDetails, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.file(imageFile, height: 150, width: double.infinity, fit: BoxFit.cover),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: noteController,
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.photoNoteOptional),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final userId = _authService.currentUser?.uid;
                if (userId != null) {
                  final userRef = _db.collection('users').doc(userId);
                  await userRef.set({'lastActive': FieldValue.serverTimestamp()}, SetOptions(merge: true));
                  await userRef.collection('pregnancy_photos').add({
                    'imageUrl': imageFile.path,
                    'note': noteController.text,
                    'week': week,
                    'timestamp': FieldValue.serverTimestamp(),
                  });
                  if (mounted) Navigator.pop(context);
                }
              },
              child: Text(AppLocalizations.of(context)!.save),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Stream<QuerySnapshot> _getTrackingStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('pregnancy_photos')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> _deleteEntry(String userId, String docId) async {
    await _db.collection('users').doc(userId).collection('pregnancy_photos').doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    final userId = _authService.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.pregnancyPhotosTitle),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getTrackingStream(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          final docs = snapshot.data!.docs;
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              return _buildPhotoCard(docs[index].id, data);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPickerOptions(),
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.add_a_photo, color: Colors.white),
      ),
    );
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(AppLocalizations.of(context)!.photoGallery),
              onTap: () {
                Navigator.pop(context);
                _addPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: Text(AppLocalizations.of(context)!.camera),
              onTap: () {
                Navigator.pop(context);
                _addPhoto(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_album_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(AppLocalizations.of(context)!.noPregnancyPhotos, style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildPhotoCard(String id, Map<String, dynamic> data) {
    final DateTime date = (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
    final String path = data['imageUrl'];
    final bool isLocal = !path.startsWith('http');

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: isLocal
                    ? Image.file(File(path), width: double.infinity, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)))
                    : Image.network(path, width: double.infinity, fit: BoxFit.cover),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${AppLocalizations.of(context)!.week} ${data['week']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    Text(DateFormat('dd/MM/yyyy').format(date), style: const TextStyle(color: Colors.grey, fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            right: 0,
            top: 0,
            child: IconButton(
              icon: const Icon(Icons.delete, color: Colors.white70, size: 20),
              onPressed: () => _deleteEntry(_authService.currentUser!.uid, id),
            ),
          ),
        ],
      ),
    );
  }
}
