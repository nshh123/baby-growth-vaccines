import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../models/vaccine_dose.dart';
import '../state/baby_state.dart';

class VaccineScheduleScreen extends StatelessWidget {
  const VaccineScheduleScreen({super.key});

  void _openMarkGivenSheet(
    BuildContext context,
    BabyState state,
    VaccineDose dose,
  ) {
    DateTime givenDate = DateTime.now();
    final clinicCtrl = TextEditingController(
      text: 'CHUK Maternity & Pediatric Clinic',
    );
    final batchCtrl = TextEditingController(text: 'LOT-RW-2026');
    final notesCtrl = TextEditingController();
    final fmt = DateFormat('dd MMM yyyy');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Record Vaccine Dose',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                dose.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.primary,
                ),
              ),
              Text(
                '${dose.diseaseTarget} • ${dose.route}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const Divider(height: 22),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: givenDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setSheet(() => givenDate = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.cardBorder),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Date Administered: ${fmt.format(givenDate)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: clinicCtrl,
                decoration: const InputDecoration(
                  labelText: 'Clinic / Health Center',
                  prefixIcon: Icon(Icons.local_hospital_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: batchCtrl,
                decoration: const InputDecoration(
                  labelText: 'Batch / Lot Number',
                  prefixIcon: Icon(Icons.qr_code_2_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Clinical Notes (Optional)',
                  prefixIcon: Icon(Icons.edit_note),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () async {
                  await state.markVaccineGiven(
                    vaccineId: dose.id,
                    dateAdministered: givenDate,
                    clinicName: clinicCtrl.text.trim().isEmpty
                        ? 'CHUK Pediatric Clinic'
                        : clinicCtrl.text.trim(),
                    batchNumber: batchCtrl.text.trim(),
                    notes: notesCtrl.text.trim(),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${dose.name} marked as DONE!'),
                        backgroundColor: AppColors.doneGreen,
                      ),
                    );
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.doneGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Confirm Vaccine Given',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAddCustomSheet(BuildContext context, BabyState state) {
    final nameCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final weeksCtrl = TextEditingController(text: '24');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Add Custom Vaccine',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Vaccine Name *',
                hintText: 'e.g. Influenza / Typhoid / Vitamin A',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: targetCtrl,
              decoration: const InputDecoration(
                labelText: 'Target Disease *',
                hintText: 'e.g. Seasonal Influenza',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: weeksCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Due Age (Weeks)',
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final target = targetCtrl.text.trim();
                final weeks = int.tryParse(weeksCtrl.text.trim()) ?? 24;
                if (name.isEmpty) return;
                await state.addCustomVaccine(
                  name: name,
                  diseaseTarget: target.isEmpty ? 'Supplemental' : target,
                  dueAgeDays: weeks * 7,
                  ageLabel: '$weeks Weeks',
                  route: 'Intramuscular',
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                'Add to Child Schedule',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BabyState>();
    final child = state.activeChild!;
    final dob = child.dateOfBirth;
    final list = state.filteredVaccines;

    final grouped = <String, List<VaccineDose>>{};
    for (final v in list) {
      grouped.putIfAbsent(v.ageLabel, () => []).add(v);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rwanda EPI Vaccines',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ActionChip(
              avatar: const Icon(Icons.add, size: 16, color: AppColors.primary),
              label: const Text(
                'Custom',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: AppColors.primarySoft,
              side: BorderSide.none,
              onPressed: () => _openAddCustomSheet(context, state),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChipPill(
                    label: 'All (${state.vaccines.length})',
                    selected: state.vaccineFilter == 'All',
                    color: AppColors.primary,
                    onTap: () => state.setVaccineFilter('All'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: '✓ Done (${state.doneVaccinesCount})',
                    selected: state.vaccineFilter == 'Done',
                    color: AppColors.doneGreen,
                    onTap: () => state.setVaccineFilter('Done'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: '⏰ Due (${state.dueVaccinesCount})',
                    selected: state.vaccineFilter == 'Due',
                    color: AppColors.dueSoonAmber,
                    onTap: () => state.setVaccineFilter('Due'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: '⚠ Late (${state.lateVaccinesCount})',
                    selected: state.vaccineFilter == 'Late',
                    color: AppColors.lateRed,
                    onTap: () => state.setVaccineFilter('Late'),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.cardBorder),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text(
                      'No vaccines match this filter.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount: grouped.keys.length,
                    itemBuilder: (context, index) {
                      final ageLabel = grouped.keys.elementAt(index);
                      final doses = grouped[ageLabel]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 4,
                            ),
                            child: Text(
                              ageLabel.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textSecondary,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          ...doses.map(
                            (dose) => _VaccineCard(
                              dose: dose,
                              dob: dob,
                              onMarkGiven: () =>
                                  _openMarkGivenSheet(context, state, dose),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : AppColors.cardBorder),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _VaccineCard extends StatelessWidget {
  const _VaccineCard({
    required this.dose,
    required this.dob,
    required this.onMarkGiven,
  });

  final VaccineDose dose;
  final DateTime dob;
  final VoidCallback onMarkGiven;

  @override
  Widget build(BuildContext context) {
    final status = dose.statusFor(dob);
    final targetDate = dose.targetDate(dob);
    final fmt = DateFormat('dd MMM yyyy');

    Color borderCol = AppColors.cardBorder;
    Color iconBg = AppColors.pendingSoft;
    Color iconFg = AppColors.pendingGray;
    IconData icon = Icons.schedule_rounded;

    if (status == VaccineStatus.done) {
      iconBg = AppColors.doneSoft;
      iconFg = AppColors.doneGreen;
      icon = Icons.check_circle_rounded;
    } else if (status == VaccineStatus.dueSoon) {
      borderCol = AppColors.dueSoonAmber;
      iconBg = AppColors.dueSoonSoft;
      iconFg = AppColors.dueSoonAmber;
      icon = Icons.access_time_filled_rounded;
    } else if (status == VaccineStatus.late) {
      borderCol = AppColors.lateRed;
      iconBg = AppColors.lateSoft;
      iconFg = AppColors.lateRed;
      icon = Icons.warning_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderCol,
          width:
              (status == VaccineStatus.dueSoon || status == VaccineStatus.late)
                  ? 1.5
                  : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: iconFg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dose.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  dose.diseaseTarget,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  status == VaccineStatus.done
                      ? 'Given: ${fmt.format(dose.dateAdministered ?? targetDate)} • ${dose.clinicName ?? 'CHUK'}'
                      : 'Target Date: ${fmt.format(targetDate)}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: status == VaccineStatus.dueSoon
                        ? const Color(0xFFB45309)
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (status == VaccineStatus.done)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.doneSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'DONE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.doneGreen,
                ),
              ),
            )
          else if (status == VaccineStatus.dueSoon ||
              status == VaccineStatus.late)
            FilledButton(
              onPressed: onMarkGiven,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                minimumSize: const Size(82, 34),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Mark Given',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.pendingSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'PENDING',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.pendingGray,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
