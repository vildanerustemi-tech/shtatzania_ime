import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../../theme/baby_theme.dart';
import '../../domain/entities/baby_memory.dart';
import '../controllers/memory_book_controller.dart';
import '../../data/services/ai_memory_service.dart';
import '../../../../widgets/premium_widgets.dart';

class AddBabyMemoryScreen extends StatefulWidget {
  const AddBabyMemoryScreen({super.key});

  @override
  State<AddBabyMemoryScreen> createState() => _AddBabyMemoryScreenState();
}

class _AddBabyMemoryScreenState extends State<AddBabyMemoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  MemoryCategory _selectedCategory = MemoryCategory.growth;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isGeneratingAI = false;
  String _aiStatusMessage = 'AI po mendon...';

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });
      // Trigger automatic AI analysis of the photo
      _analyzeSelectedPhoto(image);
    }
  }

  Future<void> _analyzeSelectedPhoto(XFile image) async {
    setState(() {
      _isGeneratingAI = true;
      _aiStatusMessage = 'AI po analizon foton...';
    });

    try {
      final aiService = AIMemoryService();
      final bytes = await image.readAsBytes();
      final extension = image.path.split('.').last.toLowerCase();
      final mimeType = extension == 'png' ? 'image/png' : 'image/jpeg';

      final result = await aiService.analyzeMemoryPhoto(
        imageBytes: bytes,
        mimeType: mimeType,
        language: 'sq',
      );

      if (mounted) {
        setState(() {
          _descriptionController.text = result;
          if (_titleController.text.isEmpty) {
            _titleController.text = 'Kujtim nga fotoja';
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('AI sugjeroi një përshkrim për foton! ✨'),
            backgroundColor: BabyTheme.primary,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error analyzing photo: $e');
    } finally {
      if (mounted) setState(() => _isGeneratingAI = false);
    }
  }

  Future<void> _generateAIContent() async {
    if (_descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ju lutem shkruani diçka që AI ta përpunojë')),
      );
      return;
    }

    setState(() {
      _isGeneratingAI = true;
      _aiStatusMessage = 'AI po përpunon tekstin...';
    });

    try {
      final aiService = AIMemoryService();
      final result = await aiService.generateMemoryContent(
        input: _descriptionController.text,
        language: 'sq',
      );

      if (mounted) {
        setState(() {
          _descriptionController.text = result;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kujtimi u përmirësua me sukses! ✨'), backgroundColor: BabyTheme.primary),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gabim AI: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingAI = false);
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Duhet të jeni të kyçur për të ruajtur një kujtim')),
      );
      return;
    }

    final memory = BabyMemory(
      id: '',
      userId: userId,
      title: _titleController.text.isEmpty ? 'Kujtim i ri' : _titleController.text,
      description: _descriptionController.text,
      category: _selectedCategory,
      date: _selectedDate,
      createdAt: DateTime.now(),
    );

    final controller = context.read<MemoryBookController>();
    await controller.addMemory(memory, _imageFile);

    if (mounted) {
      if (controller.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gabim gjatë ruajtjes: ${controller.error}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kujtimi u ruajt me sukses!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shto Kujtim')),
      body: Consumer<MemoryBookController>(
        builder: (context, controller, child) {
          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildImagePicker(),
                      const SizedBox(height: 24),
                      _buildCategorySelector(),
                      const SizedBox(height: 24),
                      _buildDescriptionField(),
                      const SizedBox(height: 12),
                      _buildAIButton(),
                      const SizedBox(height: 24),
                      _buildTitleField(),
                      const SizedBox(height: 24),
                      _buildDatePicker(),
                      const SizedBox(height: 40),
                      _buildSaveButton(controller),
                    ],
                  ),
                ),
              ),
              if (controller.isLoading || _isGeneratingAI)
                _buildModernLoadingOverlay(controller.isLoading ? 'Duke ruajtur kujtimin...' : _aiStatusMessage),
            ],
          );
        },
      ),
    );
  }

  Widget _buildModernLoadingOverlay(String message) {
    return Container(
      color: Colors.black.withOpacity(0.3),
      child: Center(
        child: GlassCard(
          borderRadius: 32,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                color: BabyTheme.primary,
                strokeWidth: 5,
              ),
              const SizedBox(height: 24),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: BabyTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ju lutem prisni pak...',
                style: TextStyle(
                  fontSize: 13,
                  color: BabyTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: _imageFile != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.file(_imageFile!, fit: BoxFit.cover),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_rounded, size: 40, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('Shto një foto', style: TextStyle(color: Colors.grey)),
                ],
              ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Kategoria', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: MemoryCategory.values.map((cat) {
            bool isSelected = _selectedCategory == cat;
            return ChoiceChip(
              label: Text(cat.toString().split('.').last.toUpperCase()),
              selected: isSelected,
              onSelected: (val) => setState(() => _selectedCategory = cat),
              selectedColor: BabyTheme.primary.withOpacity(0.2),
              labelStyle: TextStyle(
                color: isSelected ? BabyTheme.primary : Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      maxLines: 4,
      decoration: const InputDecoration(
        labelText: 'Çfarë ndodhi?',
        hintText: 'Përshkruani këtë moment të veçantë...',
        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
        alignLabelWithHint: true,
      ),
      validator: (val) => val == null || val.isEmpty ? 'Ju lutem shkruani diçka' : null,
    );
  }

  Widget _buildAIButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: _isGeneratingAI ? null : _generateAIContent,
        icon: _isGeneratingAI 
            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.auto_awesome, size: 18),
        label: const Text('PËRMIRËSO ME AI'),
        style: TextButton.styleFrom(foregroundColor: BabyTheme.primary),
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      decoration: const InputDecoration(
        labelText: 'Titulli i Kujtimit',
        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      ),
    );
  }

  Widget _buildDatePicker() {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Data', style: TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(DateFormat('dd MMMM yyyy', 'sq').format(_selectedDate)),
      trailing: const Icon(Icons.calendar_today_rounded, color: BabyTheme.primary),
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (date != null) setState(() => _selectedDate = date);
      },
    );
  }

  Widget _buildSaveButton(MemoryBookController controller) {
    return ElevatedButton(
      onPressed: controller.isLoading ? null : _save,
      style: ElevatedButton.styleFrom(
        backgroundColor: BabyTheme.primary,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
      ),
      child: const Text('RUAJ KUJTIMIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }
}
