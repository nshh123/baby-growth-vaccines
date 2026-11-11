import 'package:flutter/material.dart';

class AddCustomVaccineDialog extends StatefulWidget {
  final Function({
    required String name,
    required String diseaseTarget,
    required int dueAgeDays,
    required String ageLabel,
    required String route,
    String? notes,
  }) onAdd;

  const AddCustomVaccineDialog({super.key, required this.onAdd});

  @override
  State<AddCustomVaccineDialog> createState() => _AddCustomVaccineDialogState();
}

class _AddCustomVaccineDialogState extends State<AddCustomVaccineDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _ageController = TextEditingController(text: '6');
  final _notesController = TextEditingController();

  String _ageUnit = 'Months'; // 'Weeks' or 'Months'
  String _route = 'Intramuscular';

  final List<String> _routes = ['Intramuscular', 'Subcutaneous', 'Oral drops', 'Intradermal'];

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _ageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                  'Add Custom Vaccine',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Vaccine Name *',
                hintText: 'e.g. Influenza / Typhoid / Hep A',
              ),
              validator: (val) =>
                  (val == null || val.trim().isEmpty) ? 'Enter vaccine name' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _targetController,
              decoration: const InputDecoration(
                labelText: 'Target Disease *',
                hintText: 'e.g. Seasonal Flu',
              ),
              validator: (val) =>
                  (val == null || val.trim().isEmpty) ? 'Enter disease target' : null,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Due Age',
                    ),
                    validator: (val) {
                      final n = int.tryParse(val ?? '');
                      if (n == null || n < 0) return 'Invalid age';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _ageUnit,
                    items: const [
                      DropdownMenuItem(value: 'Weeks', child: Text('Weeks')),
                      DropdownMenuItem(value: 'Months', child: Text('Months')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _ageUnit = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: _route,
              decoration: const InputDecoration(labelText: 'Administration Route'),
              items: _routes.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _route = val);
              },
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                final ageNum = int.parse(_ageController.text);
                final dueDays = _ageUnit == 'Weeks' ? ageNum * 7 : ageNum * 30;
                final ageLabel = '$ageNum $_ageUnit';

                widget.onAdd(
                  name: _nameController.text.trim(),
                  diseaseTarget: _targetController.text.trim(),
                  dueAgeDays: dueDays,
                  ageLabel: ageLabel,
                  route: _route,
                  notes: _notesController.text.trim(),
                );
                Navigator.pop(context);
              },
              child: const Text('Add to Child Schedule'),
            ),
          ],
        ),
      ),
    );
  }
}
