import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../models/child_profile.dart';
import '../state/baby_state.dart';

class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({super.key, this.initialChild});

  final ChildProfile? initialChild;

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _allergiesCtrl;

  late String _gender;
  late DateTime _dob;
  late String _bloodGroup;
  File? _pickedFile;
  String? _existingPhotoUrl;
  bool _saving = false;

  static const _bloodGroups = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

  @override
  void initState() {
    super.initState();
    final c = widget.initialChild;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _weightCtrl =
        TextEditingController(text: c?.birthWeight.toString() ?? '3.4');
    _heightCtrl =
        TextEditingController(text: c?.birthHeight.toString() ?? '50.0');
    _allergiesCtrl =
        TextEditingController(text: c?.allergies ?? 'None known');
    _gender = c?.gender ?? 'Male';
    _dob = c?.dateOfBirth ?? DateTime.now().subtract(const Duration(days: 30));
    _bloodGroup = c?.bloodGroup ?? 'O+';
    _existingPhotoUrl = c?.photoUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _allergiesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final xfile = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 82,
    );
    if (xfile != null && mounted) {
      setState(() => _pickedFile = File(xfile.path));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final state = context.read<BabyState>();
      String? photoUrl = _existingPhotoUrl;
      if (_pickedFile != null) {
        photoUrl = await state.uploadPhoto(_pickedFile!);
      }

      final weight = double.parse(_weightCtrl.text.trim());
      final height = double.parse(_heightCtrl.text.trim());

      if (widget.initialChild != null) {
        await state.updateChild(
          widget.initialChild!.copyWith(
            name: _nameCtrl.text.trim(),
            gender: _gender,
            dateOfBirth: _dob,
            birthWeight: weight,
            birthHeight: height,
            bloodGroup: _bloodGroup,
            allergies: _allergiesCtrl.text.trim(),
            photoUrl: photoUrl,
          ),
        );
      } else {
        await state.addChild(
          name: _nameCtrl.text.trim(),
          gender: _gender,
          dob: _dob,
          birthWeight: weight,
          birthHeight: height,
          bloodGroup: _bloodGroup,
          allergies: _allergiesCtrl.text.trim(),
          photoUrl: photoUrl,
        );
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save profile: $e'),
            backgroundColor: AppColors.lateRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd MMMM yyyy');
    final weeks = (DateTime.now().difference(_dob).inDays / 7).floor();

    ImageProvider? avatarProvider;
    if (_pickedFile != null) {
      avatarProvider = FileImage(_pickedFile!);
    } else if (_existingPhotoUrl != null) {
      avatarProvider = NetworkImage(_existingPhotoUrl!);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialChild != null ? 'Edit Baby Profile' : 'Add Baby Profile',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 46,
                  backgroundColor: AppColors.primarySoft,
                  backgroundImage: avatarProvider,
                  child: avatarProvider == null
                      ? Icon(
                          _gender == 'Female'
                              ? Icons.face_3_rounded
                              : Icons.face_rounded,
                          size: 50,
                          color: AppColors.primary,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _saving
                        ? null
                        : () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined, size: 17),
                    label: const Text('Camera'),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: _saving
                        ? null
                        : () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined, size: 17),
                    label: const Text('Gallery'),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Baby Full Name *',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter baby\'s name' : null,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _gender = 'Male'),
                      icon: Icon(
                        Icons.male_rounded,
                        color: _gender == 'Male'
                            ? Colors.white
                            : AppColors.secondary,
                      ),
                      label: Text(
                        'Boy',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _gender == 'Male'
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _gender == 'Male'
                            ? AppColors.secondary
                            : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _gender = 'Female'),
                      icon: Icon(
                        Icons.female_rounded,
                        color: _gender == 'Female'
                            ? Colors.white
                            : const Color(0xFFEC4899),
                      ),
                      label: Text(
                        'Girl',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _gender == 'Female'
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _gender == 'Female'
                            ? const Color(0xFFEC4899)
                            : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dob,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => _dob = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Date of Birth',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dateFmt.format(_dob),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$weeks Weeks Old',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Birth Weight (kg)',
                        suffixText: 'kg',
                      ),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n <= 0.5 || n > 10) {
                          return 'Enter valid weight';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _heightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Birth Length (cm)',
                        suffixText: 'cm',
                      ),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n <= 25 || n > 80) {
                          return 'Enter valid length';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const Text(
                'Blood Group',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _bloodGroups.map((bg) {
                  final sel = _bloodGroup == bg;
                  return ChoiceChip(
                    label: Text(bg),
                    selected: sel,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : AppColors.textPrimary,
                    ),
                    onSelected: (_) => setState(() => _bloodGroup = bg),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _allergiesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Known Allergies or Pediatric Notes',
                  prefixIcon: Icon(Icons.medical_information_outlined),
                ),
              ),
              const SizedBox(height: 24),

              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _saving
                      ? 'Saving...'
                      : (widget.initialChild != null
                          ? 'Update Profile'
                          : 'Save & Continue'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
