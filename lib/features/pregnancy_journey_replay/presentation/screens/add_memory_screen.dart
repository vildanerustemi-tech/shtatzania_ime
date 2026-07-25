import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/pregnancy_memory.dart';
import '../controllers/journey_controller.dart';

class AddMemoryScreen extends StatefulWidget {
  const AddMemoryScreen({super.key});

  @override
  State<AddMemoryScreen> createState() => _AddMemoryScreenState();
}

class _AddMemoryScreenState extends State<AddMemoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  int _selectedWeek = 20;
  MemoryType _selectedType = MemoryType.photo;
  File? _mediaFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickMedia() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _mediaFile = File(image.path);
      });
    }
  }

  void _saveMemory() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    await context.read<JourneyController>().addMemory(
      week: _selectedWeek,
      type: _selectedType,
      description: _descriptionController.text,
      mediaFile: _mediaFile,
      userId: userId,
    );

    if (mounted) {
      final controller = context.read<JourneyController>();
      if (controller.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gabim: ${controller.error}')),
        );
      } else {
        Navigator.pop(context);
      }
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shto Kujtim')),
      body: Consumer<JourneyController>(
        builder: (context, controller, child) {
          if (controller.isBusy) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWeekSelector(),
                  const SizedBox(height: 24),
                  _buildTypeSelector(),
                  const SizedBox(height: 24),
                  _buildMediaSection(),
                  const SizedBox(height: 24),
                  _buildDescriptionInput(),
                  const SizedBox(height: 48),
                  _buildSaveButton(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWeekSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Java e Shtatzënisë', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          value: _selectedWeek,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          items: List.generate(42, (index) => index + 1)
              .map((w) => DropdownMenuItem(value: w, child: Text('Java $w')))
              .toList(),
          onChanged: (val) => setState(() => _selectedWeek = val!),
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Lloji i Kujtimit', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildTypeChip('Foto', MemoryType.photo, Icons.camera_alt_rounded),
            const SizedBox(width: 8),
            _buildTypeChip('Shënim', MemoryType.note, Icons.edit_note_rounded),
            const SizedBox(width: 8),
            _buildTypeChip('Moment', MemoryType.moment, Icons.favorite_rounded),
          ],
        ),
      ],
    );
  }

  Widget _buildTypeChip(String label, MemoryType type, IconData icon) {
    bool isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? BabyTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? BabyTheme.primary : Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.grey),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaSection() {
    if (_selectedType != MemoryType.photo && _selectedType != MemoryType.document) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Media', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _pickMedia,
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
            ),
            child: _mediaFile != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.file(_mediaFile!, fit: BoxFit.cover),
                  )
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_rounded, size: 48, color: Colors.grey),
                      SizedBox(height: 8),
                      Text('Prek për të shtuar foto', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Përshkrimi / Shënimi', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        TextFormField(
          controller: _descriptionController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Shkruani diçka rreth këtij momenti...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
          validator: (val) => val == null || val.isEmpty ? 'Ju lutem shkruani një përshkrim' : null,
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _saveMemory,
      style: ElevatedButton.styleFrom(
        backgroundColor: BabyTheme.primary,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: const Text('RUAJ KUJTIMIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }
}
