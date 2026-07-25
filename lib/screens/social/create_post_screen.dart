import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shtatzania_ime_new/services/ai_service.dart';
import 'package:shtatzania_ime_new/services/social_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:firebase_auth/firebase_auth.dart';
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _captionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final AIService _aiService = AIService();
  final SocialService _socialService = SocialService();
  
  File? _selectedFile;
  bool _isLoading = false;
  bool _isGeneratingAI = false;
  bool _isExpanded = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() => _selectedFile = File(pickedFile.path));
    }
  }

  Future<void> _generateAICaption() async {
    setState(() => _isGeneratingAI = true);
    final suggestion = await _aiService.getResponse(
      "Krijo një mbishkrim (caption) emocional dhe të shkurtër për një foto të bebit tim në Instagram. Vetëm 2 fjali.",
    );
    setState(() {
      _captionController.text = suggestion;
      _isGeneratingAI = false;
      _isExpanded = false; // Initial view is collapsed if long
    });
  }

  Future<void> _uploadPost() async {
    final user = FirebaseAuth.instance.currentUser;

    if (_selectedFile == null || _captionController.text.isEmpty || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Plotëso të gjitha fushat")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _socialService.createPost(
        caption: _captionController.text.trim(),
        image: _selectedFile,
        type: 'image',
        userId: user.uid, // 👈 SHUMË E RËNDËSISHME
      );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gabim: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Postim i Ri'),
          actions: [
            if (!_isLoading)
              TextButton(
                onPressed: _uploadPost,
                child: const Text('POSTO', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageSelector(),
              const SizedBox(height: 32),
              _buildCaptionInput(),
              const SizedBox(height: 16),
              _buildAIAssistantBtn(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSelector() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 300,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade100, width: 2),
        ),
        child: _selectedFile != null
            ? ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.file(_selectedFile!, fit: BoxFit.cover))
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Zgjidhni një foto', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ],
              ),
      ),
    );
  }

  Widget _buildCaptionInput() {
    final String text = _captionController.text;
    final bool isLongText = text.length > 120 || '\n'.allMatches(text).length >= 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              TextField(
                controller: _captionController,
                minLines: 4,
                maxLines: _isExpanded ? null : 4,
                style: const TextStyle(fontSize: 16, height: 1.5, color: BabyTheme.textPrimary),
                onTap: () {
                  if (!_isExpanded && isLongText) {
                    setState(() => _isExpanded = true);
                  }
                },
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Shkruani diçka për këtë moment...',
                  hintStyle: TextStyle(color: BabyTheme.textSecondary.withOpacity(0.5)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  contentPadding: const EdgeInsets.all(20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: BabyTheme.primary, width: 1.5),
                  ),
                ),
              ),
              if (isLongText && !_isExpanded)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () => setState(() => _isExpanded = true),
                    child: Container(
                      height: 70,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.grey.shade50.withOpacity(0),
                            Colors.grey.shade50.withOpacity(0.9),
                            Colors.grey.shade50,
                          ],
                        ),
                      ),
                      child: const Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Shiko më shumë',
                              style: TextStyle(
                                color: BabyTheme.primary,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.keyboard_arrow_down_rounded, color: BabyTheme.primary, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (_isExpanded && isLongText)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => setState(() => _isExpanded = false),
              icon: const Icon(Icons.keyboard_arrow_up_rounded, size: 18),
              label: const Text(
                'Mbyll',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              style: TextButton.styleFrom(foregroundColor: BabyTheme.textSecondary),
            ),
          ),
      ],
    );
  }

  Widget _buildAIAssistantBtn() {
    return OutlinedButton.icon(
      onPressed: _isGeneratingAI ? null : _generateAICaption,
      icon: _isGeneratingAI 
        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
        : const Icon(Icons.auto_awesome_rounded, size: 18),
      label: Text(_isGeneratingAI ? 'Duke menduar...' : 'Gjenero Mbishkrim me AI'),
      style: OutlinedButton.styleFrom(
        foregroundColor: BabyTheme.primary,
        side: const BorderSide(color: BabyTheme.primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
