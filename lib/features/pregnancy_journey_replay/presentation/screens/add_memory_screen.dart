import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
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
  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 28.0;

  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  int _selectedWeek = 20;
  MemoryType _selectedType = MemoryType.photo;
  File? _mediaFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickMedia() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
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
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.memorySaveError(controller.error!)),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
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
    final l10n = AppLocalizations.of(context)!;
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
          title: Text(
            l10n.addMemoryTitle,
            style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5),
          ),
          centerTitle: true,
        ),
        body: Consumer<JourneyController>(
          builder: (context, controller, child) {
            if (controller.isBusy) {
              return _buildLoadingState(l10n);
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMediaPicker(l10n),
                    const SizedBox(height: 32),
                    _buildSectionLabel(l10n.memoryTypeLabel),
                    const SizedBox(height: 16),
                    _buildTypeSelector(l10n),
                    const SizedBox(height: 32),
                    _buildSectionLabel(l10n.detailsLabel),
                    const SizedBox(height: 16),
                    _buildWeekSelector(l10n),
                    const SizedBox(height: 24),
                    _buildDescriptionInput(l10n),
                    const SizedBox(height: 48),
                    _buildSaveButton(l10n),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            );
          },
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

  Widget _buildMediaPicker(AppLocalizations l10n) {
    if (_selectedType != MemoryType.photo && _selectedType != MemoryType.document) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: _pickMedia,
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
        child: _mediaFile != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: Image.file(_mediaFile!, fit: BoxFit.cover),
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
                  Text(
                    l10n.addMediaPlaceholder,
                    style: const TextStyle(color: kTextGrey, fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildTypeSelector(AppLocalizations l10n) {
    return Row(
      children: [
        _buildTypeOption(l10n.memoryTypePhoto, MemoryType.photo, Icons.camera_alt_rounded, const Color(0xFF42A5F5)),
        const SizedBox(width: 12),
        _buildTypeOption(l10n.memoryTypeNote, MemoryType.note, Icons.edit_note_rounded, const Color(0xFFFFA726)),
        const SizedBox(width: 12),
        _buildTypeOption(l10n.memoryTypeMoment, MemoryType.moment, Icons.favorite_rounded, kPrimary),
      ],
    );
  }

  Widget _buildTypeOption(String label, MemoryType type, IconData icon, Color color) {
    bool isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedType = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : kWhite,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected ? color : Colors.black.withOpacity(0.05),
              width: 2,
            ),
            boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 8))] : [],
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? color : kTextGrey.withOpacity(0.5), size: 28),
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: isSelected ? color : kTextGrey,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeekSelector(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: DropdownButtonFormField<int>(
        value: _selectedWeek,
        dropdownColor: kWhite,
        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: kPrimary),
        style: const TextStyle(fontWeight: FontWeight.w800, color: kTextDark, fontSize: 16),
        decoration: InputDecoration(
          labelText: l10n.pregnancyWeekLabel,
          labelStyle: const TextStyle(color: kTextGrey, fontWeight: FontWeight.w700),
          prefixIcon: const Icon(Icons.calendar_today_rounded, color: kPrimary, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          filled: true,
          fillColor: kWhite,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        ),
        items: List.generate(42, (index) => index + 1)
            .map((w) => DropdownMenuItem(value: w, child: Text(l10n.memoryWeekNumber(w))))
            .toList(),
        onChanged: (val) => setState(() => _selectedWeek = val!),
      ),
    );
  }

  Widget _buildDescriptionInput(AppLocalizations l10n) {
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
          hintText: l10n.memoryDescriptionHint,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
          filled: true,
          fillColor: kWhite,
          contentPadding: const EdgeInsets.all(24),
        ),
        validator: (val) => val == null || val.isEmpty ? l10n.descriptionRequiredError : null,
      ),
    );
  }

  Widget _buildSaveButton(AppLocalizations l10n) {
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
        onPressed: _saveMemory,
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: kWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        ),
        child: Text(l10n.saveMemoryBtn, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)),
      ),
    );
  }

  Widget _buildLoadingState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: kPrimary, strokeWidth: 3),
          const SizedBox(height: 32),
          Text(
            l10n.savingMemoryTitle,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.savingMemorySubtitle,
            style: const TextStyle(color: kTextGrey, fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
