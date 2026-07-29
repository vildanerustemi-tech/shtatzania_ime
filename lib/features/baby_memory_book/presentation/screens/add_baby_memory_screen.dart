import 'dart:io';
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
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 28.0;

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
            _titleController.text = 'Moment i çmuar';
          }
        });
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
      _aiStatusMessage = 'AI po pasuron tregimin...';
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
    if (context.read<MemoryBookController>().isLoading || _isGeneratingAI) return;
    if (!_formKey.currentState!.validate()) return;

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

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
          SnackBar(content: Text('Gabim: ${controller.error}'), backgroundColor: Colors.redAccent),
        );
      } else {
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
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Kujtim i ri',
            style: TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5),
          ),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImagePicker(),
                    const SizedBox(height: 32),
                    _buildSectionLabel('KATEGORIA'),
                    const SizedBox(height: 16),
                    _buildCategorySelector(),
                    const SizedBox(height: 32),
                    _buildSectionLabel('DETALET E KUJTIMIT'),
                    const SizedBox(height: 16),
                    _buildDescriptionField(),
                    _buildAIActionRow(),
                    const SizedBox(height: 24),
                    _buildTitleField(),
                    const SizedBox(height: 24),
                    _buildDatePicker(),
                    const SizedBox(height: 48),
                    _buildSaveButton(),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
            if (_isGeneratingAI)
              _buildAIOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 240,
        width: double.infinity,
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10)),
          ],
          border: Border.all(color: kPrimary.withOpacity(0.1), width: 2),
        ),
        child: _imageFile != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: Image.file(_imageFile!, fit: BoxFit.cover),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: kPrimary.withOpacity(0.08), shape: BoxShape.circle),
                    child: const Icon(Icons.add_a_photo_rounded, size: 40, color: kPrimary),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Shto një foto të mrekullueshme',
                    style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: MemoryCategory.values.map((cat) {
          bool isSelected = _selectedCategory == cat;
          String label = cat.toString().split('.').last.toUpperCase();
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (val) => setState(() => _selectedCategory = cat),
              backgroundColor: kWhite,
              selectedColor: kPrimary,
              labelStyle: TextStyle(
                color: isSelected ? kWhite : kTextGrey,
                fontWeight: FontWeight.w900,
                fontSize: 10,
                letterSpacing: 1,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100), side: BorderSide.none),
              elevation: isSelected ? 4 : 0,
              pressElevation: 0,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDescriptionField() {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: TextFormField(
        controller: _descriptionController,
        maxLines: 5,
        style: const TextStyle(fontWeight: FontWeight.w600, color: kTextDark, fontSize: 16),
        decoration: InputDecoration(
          hintText: 'Përshkruani këtë moment të veçantë...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
          filled: true,
          fillColor: kWhite,
          contentPadding: const EdgeInsets.all(24),
        ),
        validator: (val) => val == null || val.isEmpty ? 'Ju lutem shkruani diçka' : null,
      ),
    );
  }

  Widget _buildAIActionRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, right: 4),
      child: Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: _isGeneratingAI ? null : _generateAIContent,
          icon: const Icon(Icons.auto_awesome_rounded, size: 18, color: kPrimary),
          label: const Text(
            'PËRMIRËSO ME AI',
            style: TextStyle(color: kPrimary, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1),
          ),
          style: TextButton.styleFrom(
            backgroundColor: kPrimary.withOpacity(0.08),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: TextFormField(
        controller: _titleController,
        style: const TextStyle(fontWeight: FontWeight.w800, color: kTextDark),
        decoration: InputDecoration(
          labelText: 'Titulli i Kujtimit',
          labelStyle: TextStyle(color: kTextGrey, fontWeight: FontWeight.w700),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          filled: true,
          fillColor: kWhite,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        title: const Text('Data', style: TextStyle(fontWeight: FontWeight.w900, color: kTextDark)),
        subtitle: Text(DateFormat('dd MMMM yyyy', 'sq').format(_selectedDate), style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w600)),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: kPrimary.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.calendar_today_rounded, color: kPrimary, size: 20),
        ),
        onTap: () async {
          final date = await showDatePicker(
            context: context,
            initialDate: _selectedDate,
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
          );
          if (date != null) setState(() => _selectedDate = date);
        },
      ),
    );
  }

  Widget _buildSaveButton() {
    return Consumer<MemoryBookController>(
      builder: (context, controller, child) {
        final bool isBusy = controller.isLoading || _isGeneratingAI;
        return Container(
          width: double.infinity,
          height: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
            ],
          ),
          child: ElevatedButton(
            onPressed: isBusy ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimary,
              foregroundColor: kWhite,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            ),
            child: isBusy
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(color: kWhite, strokeWidth: 3),
                  )
                : const Text('RUAJ KUJTIMIN', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)),
          ),
        );
      },
    );
  }

  Widget _buildAIOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.4),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: kPrimary, strokeWidth: 3),
              const SizedBox(height: 24),
              Text(
                _aiStatusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark),
              ),
              const SizedBox(height: 12),
              Text(
                'Inteligjenca Artificiale po krijon magji...',
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextGrey, fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
