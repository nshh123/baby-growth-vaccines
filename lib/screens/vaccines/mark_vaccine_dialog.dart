import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/vaccine_model.dart';

class MarkVaccineDialog extends StatefulWidget {
  final VaccineModel vaccine;
  final Function(DateTime date, String clinic, String? batch, String? notes) onMarkGiven;

  const MarkVaccineDialog({
    super.key,
    required this.vaccine,
    required this.onMarkGiven,
  });

  @override
  State<MarkVaccineDialog> createState() => _MarkVaccineDialogState();
}

class _MarkVaccineDialogState extends State<MarkVaccineDialog> {
  DateTime _administeredDate = DateTime.now();
  final _clinicController = TextEditingController(text: 'CHUK Maternity & Pediatric Clinic');
  final _batchController = TextEditingController(text: 'LOT-RW-2026');
  final _notesController = TextEditingController();

  final List<String> _suggestedClinics = [
    'CHUK Maternity & Pediatric Clinic',
    'Kibagabaga District Hospital',
    'Muhima Hospital Health Center',
    'Kacyiru Health Center',
    'Remera Health Center',
    'King Faisal Hospital Kigali',
  ];

  @override
  void dispose() {
    _clinicController.dispose();
    _batchController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Record Vaccine Dose',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.vaccine.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          Text(
            widget.vaccine.diseaseTarget,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const Divider(height: 24),

          // Administration Date
          const Text(
            'Date Administered',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _administeredDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null) setState(() => _administeredDate = picked);
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.cardBorder),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Text(
                    dateFormat.format(_administeredDate),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Health Center / Clinic
          const Text(
            'Clinic / Health Center',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _clinicController,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.local_hospital_outlined, size: 20),
              hintText: 'Enter clinic name',
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _suggestedClinics.take(3).map((clinic) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: ActionChip(
                    label: Text(clinic.split(' ').first),
                    onPressed: () => setState(() => _clinicController.text = clinic),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Batch Number
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Batch / Lot No.',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _batchController,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.qr_code_2_rounded, size: 20),
                        hintText: 'LOT-RW-...',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Notes
          const Text(
            'Clinical Notes (Optional)',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _notesController,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.edit_note, size: 20),
              hintText: 'e.g. Mild fussiness, cold compress applied',
            ),
          ),
          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () {
              widget.onMarkGiven(
                _administeredDate,
                _clinicController.text.trim().isNotEmpty
                    ? _clinicController.text.trim()
                    : 'CHUK Pediatric Clinic',
                _batchController.text.trim(),
                _notesController.text.trim(),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.doneGreen,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Confirm Vaccine Given', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
