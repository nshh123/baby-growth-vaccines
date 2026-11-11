import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/child_model.dart';
import '../../providers/child_provider.dart';
import '../../providers/vaccine_provider.dart';
import '../../providers/growth_provider.dart';

class ChildProfileScreen extends StatefulWidget {
  final ChildModel? initialChild;

  const ChildProfileScreen({super.key, this.initialChild});

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _weightController;
  late TextEditingController _heightController;
  late TextEditingController _allergiesController;

  late String _selectedGender;
  late DateTime _selectedDob;
  late String _selectedBloodGroup;

  final List<String> _bloodGroups = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

  @override
  void initState() {
    super.initState();
    final child = widget.initialChild;
    _nameController = TextEditingController(text: child?.name ?? 'Liam Mugisha');
    _weightController = TextEditingController(text: child?.birthWeight.toString() ?? '3.4');
    _heightController = TextEditingController(text: child?.birthHeight.toString() ?? '50.0');
    _allergiesController = TextEditingController(text: child?.allergies ?? 'None known');

    _selectedGender = child?.gender ?? 'Male';
    _selectedDob = child?.dateOfBirth ?? DateTime.now().subtract(const Duration(days: 70));
    _selectedBloodGroup = child?.bloodGroup ?? 'O+';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDob = picked);
    }
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final childProvider = context.read<ChildProvider>();
    final weight = double.tryParse(_weightController.text) ?? 3.4;
    final height = double.tryParse(_heightController.text) ?? 50.0;

    if (widget.initialChild != null) {
      final updated = widget.initialChild!.copyWith(
        name: _nameController.text.trim(),
        gender: _selectedGender,
        dateOfBirth: _selectedDob,
        birthWeight: weight,
        birthHeight: height,
        bloodGroup: _selectedBloodGroup,
        allergies: _allergiesController.text.trim(),
      );
      await childProvider.updateChild(updated);
    } else {
      final newChild = await childProvider.addChild(
        name: _nameController.text.trim(),
        gender: _selectedGender,
        dateOfBirth: _selectedDob,
        birthWeight: weight,
        birthHeight: height,
        bloodGroup: _selectedBloodGroup,
        allergies: _allergiesController.text.trim(),
      );
      if (mounted) {
        context.read<VaccineProvider>().loadVaccines(newChild.id);
        context.read<GrowthProvider>().loadMeasurements(newChild.id);
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.initialChild != null ? 'Profile updated!' : 'Baby profile created!'),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMMM yyyy');
    final ageDays = DateTime.now().difference(_selectedDob).inDays;
    final ageWeeks = (ageDays / 7).floor();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialChild != null ? 'Edit Baby Profile' : 'Add Child Profile',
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
              // Avatar preview
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 46,
                      backgroundColor: AppColors.primarySoft,
                      child: Icon(
                        _selectedGender == 'Female' ? Icons.face_3_rounded : Icons.face_rounded,
                        size: 52,
                        color: AppColors.primary,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Full Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Baby Full Name *',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Please enter baby\'s name' : null,
              ),
              const SizedBox(height: 16),

              // Gender Selector
              const Text(
                'Gender',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _selectedGender = 'Male'),
                      icon: Icon(
                        Icons.male_rounded,
                        color: _selectedGender == 'Male' ? Colors.white : AppColors.secondary,
                      ),
                      label: Text('Boy',
                          style: TextStyle(
                            color: _selectedGender == 'Male' ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          )),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _selectedGender == 'Male' ? AppColors.secondary : Colors.white,
                        side: BorderSide(
                          color: _selectedGender == 'Male' ? AppColors.secondary : AppColors.cardBorder,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _selectedGender = 'Female'),
                      icon: Icon(
                        Icons.female_rounded,
                        color: _selectedGender == 'Female' ? Colors.white : const Color(0xFFEC4899),
                      ),
                      label: Text('Girl',
                          style: TextStyle(
                            color: _selectedGender == 'Female' ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          )),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _selectedGender == 'Female' ? const Color(0xFFEC4899) : Colors.white,
                        side: BorderSide(
                          color: _selectedGender == 'Female' ? const Color(0xFFEC4899) : AppColors.cardBorder,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Date of Birth
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: pwBetween(context),
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Date of Birth',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dateFormat.format(_selectedDob),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$ageWeeks Weeks Old',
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

              // Birth Weight & Height
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Birth Weight (kg)',
                        suffixText: 'kg',
                      ),
                      validator: (val) {
                        final parsed = double.tryParse(val ?? '');
                        if (parsed == null || parsed <= 0 || parsed > 10) {
                          return 'Enter valid weight';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _heightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Birth Length (cm)',
                        suffixText: 'cm',
                      ),
                      validator: (val) {
                        final parsed = double.tryParse(val ?? '');
                        if (parsed == null || parsed <= 0 || parsed > 80) {
                          return 'Enter valid length';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Blood Group & Allergies
              DropdownButtonFormField<String>(
                initialValue: _selectedBloodGroup,
                decoration: const InputDecoration(
                  labelText: 'Blood Group',
                  prefixIcon: Icon(Icons.bloodtype_outlined),
                ),
                items: _bloodGroups.map((bg) {
                  return DropdownMenuItem(value: bg, child: Text(bg));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedBloodGroup = val);
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _allergiesController,
                decoration: const InputDecoration(
                  labelText: 'Known Allergies or Pediatric Notes',
                  prefixIcon: Icon(Icons.medical_information_outlined),
                ),
              ),
              const SizedBox(height: 28),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  child: Text(
                    widget.initialChild != null ? 'Update Profile' : 'Save & Continue',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  MainAxisAlignment pwBetween(BuildContext context) => MainAxisAlignment.spaceBetween;
}
