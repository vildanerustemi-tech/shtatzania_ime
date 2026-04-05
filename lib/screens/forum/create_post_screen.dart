import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/services/firestore_service.dart';
import 'package:shtatzania_ime_new/widgets/custom_button.dart';
import 'package:shtatzania_ime_new/widgets/custom_text_field.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/main.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _firestoreService = FirestoreService();
  final _authService = AuthService();
  String _selectedCategory = 'Simptomat';
  bool _isLoading = false;

  final List<String> _categories = [
    'Simptomat',
    'Ushqimi',
    'Takimet',
    'Lëvizjet e bebes',
    'Përgatitja për lindje',
    'Mbështetje'
  ];

  @override
  void initState() {
    super.initState();
    analyticsService.logScreenView('Create Post Screen');
  }

  void _submitPost() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ju lutem plotësoni titullin dhe përmbajtjen')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        final userData = userDoc.data();
        
        final userName = userData?['fullName'] ?? userData?['displayName'] ?? 'Përdorues';
        final userPhotoUrl = userData?['photoUrl'];

        await _firestoreService.createPost(
          userId: user.uid,
          userName: userName,
          userPhotoUrl: userPhotoUrl,
          title: title,
          content: content,
          category: _selectedCategory,
        );
        
        // Track Forum Post Creation
        analyticsService.logForumPostCreated(_selectedCategory);

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Postimi u krijua me sukses!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gabim: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Krijo Postim'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Zgjidh Kategorinë',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) => ChoiceChip(
                label: Text(cat),
                selected: _selectedCategory == cat,
                selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                labelStyle: TextStyle(
                  color: _selectedCategory == cat 
                      ? Theme.of(context).colorScheme.primary 
                      : Colors.black87,
                ),
                onSelected: (selected) {
                  if (selected) setState(() => _selectedCategory = cat);
                },
              )).toList(),
            ),
            const SizedBox(height: 24),
            CustomTextField(
              controller: _titleController,
              label: 'Titulli',
              prefixIcon: Icons.title,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _contentController,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: 'Çfarë keni në mendje?',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
              ),
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Posto',
              isLoading: _isLoading,
              onPressed: _submitPost,
            ),
          ],
        ),
      ),
    );
  }
}
