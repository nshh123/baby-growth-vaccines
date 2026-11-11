import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';

class AddMeasurementDialog extends StatefulWidget {
  final Function({
    required DateTime date,
    required double weight,
    required double height,
    double? headCircumference,
    String? notes,
  }) onAdd;

  const AddMeasurementDialog({super.key, required this.onAdd});

  @override
  State<AddMeasurementDialog> createState() => _AddMeasurementDialogState();
}

class _AddMeasurementDialogState extends State<AddMeasurementDialog> {
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();

  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _headController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _headController.dispose();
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
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Log Growth Measurement',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Date Picker
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _selectedDate = picked);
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
                      'Checkup Date: ${dateFormat.format(_selectedDate)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Weight & Height
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg) *',
                      hintText: 'e.g. 5.8',
                      suffixText: 'kg',
                    ),
                    validator: (val) {
                      final n = double.tryParse(val ?? '');
                      if (n == null || n <= 0 || n > 25) return 'Invalid kg';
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
                      labelText: 'Height (cm) *',
                      hintText: 'e.g. 59.5',
                      suffixText: 'cm',
                    ),
                    validator: (val) {
                      final n = double.tryParse(val ?? '');
                      if (n == null || n <= 0 || n > 120) return 'Invalid cm';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Head Circumference
            TextFormField(
              controller: _headController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Head Circumference (cm, optional)',
                hintText: 'e.g. 39.5',
                suffixText: 'cm',
              ),
            ),
            const SizedBox(height: 14),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Clinical / Checkup Notes',
                hintText: 'e.g. Routine pediatrician checkup at CHUK',
              ),
            ),
            const SizedBox(height: 22),

            ElevatedButton(
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                final weight = double.parse(_weightController.text);
                final height = double.parse(_heightController.text);
                final head = double.tryParse(_headController.text);

                widget.onAdd(
                  date: _selectedDate,
                  weight: weight,
                  height: height,
                  headCircumference: head,
                  notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
                );
                Navigator.pop(context);
              },
              child: const Text('Save Measurement'),
            ),
          ],
        ),
      ),
    );
  }
}
