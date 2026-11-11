import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/vaccine_model.dart';
import '../../providers/child_provider.dart';
import '../../providers/vaccine_provider.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/status_badge.dart';
import 'mark_vaccine_dialog.dart';
import 'add_custom_vaccine_dialog.dart';

class VaccineScheduleScreen extends StatelessWidget {
  const VaccineScheduleScreen({super.key});

  void _showMarkGivenSheet(BuildContext context, VaccineModel vaccine, String childId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => MarkVaccineDialog(
        vaccine: vaccine,
        onMarkGiven: (date, clinic, batch, notes) {
          context.read<VaccineProvider>().markVaccineGiven(
                vaccineId: vaccine.id,
                childId: childId,
                dateAdministered: date,
                clinicName: clinic,
                batchNumber: batch,
                notes: notes,
              );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${vaccine.name} marked as administered!'),
              backgroundColor: AppColors.doneGreen,
            ),
          );
        },
      ),
    );
  }

  void _showAddCustomSheet(BuildContext context, String childId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddCustomVaccineDialog(
        onAdd: ({
          required String name,
          required String diseaseTarget,
          required int dueAgeDays,
          required String ageLabel,
          required String route,
          String? notes,
        }) {
          context.read<VaccineProvider>().addCustomVaccine(
                childId: childId,
                name: name,
                diseaseTarget: diseaseTarget,
                dueAgeDays: dueAgeDays,
                ageLabel: ageLabel,
                route: route,
                notes: notes,
              );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$name added to schedule!'),
              backgroundColor: AppColors.primary,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final childProvider = context.watch<ChildProvider>();
    final vaccineProvider = context.watch<VaccineProvider>();
    final activeChild = childProvider.activeChild;

    if (activeChild == null) {
      return const Scaffold(
        body: EmptyStateWidget(
          icon: Icons.child_care_rounded,
          title: 'No Child Profile',
          description: 'Please add a child profile first.',
        ),
      );
    }

    final childDob = activeChild.dateOfBirth;

    if (vaccineProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rwanda EPI Vaccines')),
        body: const Padding(
          padding: EdgeInsets.all(16.0),
          child: ShimmerListPlaceholder(count: 6),
        ),
      );
    }

    if (vaccineProvider.errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rwanda EPI Vaccines')),
        body: ErrorStateWidget(
          message: vaccineProvider.errorMessage!,
          onRetry: () => vaccineProvider.loadVaccines(activeChild.id),
        ),
      );
    }

    final filteredList = vaccineProvider.getFilteredVaccines(childDob);
    final allCount = vaccineProvider.vaccines.length;
    final doneCount = vaccineProvider.getDoneCount(childDob);
    final dueCount = vaccineProvider.getDueCount(childDob);
    final lateCount = vaccineProvider.getLateCount(childDob);

    // Group filtered vaccines by age milestone
    final Map<String, List<VaccineModel>> grouped = {};
    for (var v in filteredList) {
      grouped.putIfAbsent(v.ageLabel, () => []).add(v);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rwanda EPI Vaccines',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ActionChip(
              avatar: const Icon(Icons.add, size: 16, color: AppColors.primary),
              label: const Text(
                'Custom',
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
              backgroundColor: AppColors.primarySoft,
              side: BorderSide.none,
              onPressed: () => _showAddCustomSheet(context, activeChild.id),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All ($allCount)',
                    isSelected: vaccineProvider.selectedFilter == 'All',
                    selectedBg: AppColors.primary,
                    selectedFg: Colors.white,
                    onTap: () => vaccineProvider.setFilter('All'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: '✓ Done ($doneCount)',
                    isSelected: vaccineProvider.selectedFilter == 'Done',
                    selectedBg: AppColors.doneGreen,
                    selectedFg: Colors.white,
                    onTap: () => vaccineProvider.setFilter('Done'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: '⏰ Due ($dueCount)',
                    isSelected: vaccineProvider.selectedFilter == 'Due',
                    selectedBg: AppColors.dueSoonAmber,
                    selectedFg: Colors.white,
                    onTap: () => vaccineProvider.setFilter('Due'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: '⚠️ Late ($lateCount)',
                    isSelected: vaccineProvider.selectedFilter == 'Late',
                    selectedBg: AppColors.lateRed,
                    selectedFg: Colors.white,
                    onTap: () => vaccineProvider.setFilter('Late'),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.cardBorder),

          // Vaccine List
          Expanded(
            child: filteredList.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'No Vaccines in this Category',
                    description: 'No scheduled doses match the current filter selection.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: grouped.keys.length,
                    itemBuilder: (context, index) {
                      final ageLabel = grouped.keys.elementAt(index);
                      final items = grouped[ageLabel]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4),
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
                          ...items.map((vaccine) {
                            return _VaccineItemCard(
                              vaccine: vaccine,
                              childDob: childDob,
                              onMarkGiven: () =>
                                  _showMarkGivenSheet(context, vaccine, activeChild.id),
                            );
                          }),
                          const SizedBox(height: 8),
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color selectedBg;
  final Color selectedFg;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.selectedBg,
    required this.selectedFg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? selectedBg : AppColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? selectedFg : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _VaccineItemCard extends StatelessWidget {
  final VaccineModel vaccine;
  final DateTime childDob;
  final VoidCallback onMarkGiven;

  const _VaccineItemCard({
    required this.vaccine,
    required this.childDob,
    required this.onMarkGiven,
  });

  @override
  Widget build(BuildContext context) {
    final status = vaccine.computeStatus(childDob);
    final targetDate = vaccine.calculateTargetDate(childDob);
    final dateFormat = DateFormat('dd MMM yyyy');

    Color borderColor;
    Color iconBg;
    IconData iconData;

    switch (status) {
      case VaccineStatus.done:
        borderColor = AppColors.cardBorder;
        iconBg = AppColors.doneSoft;
        iconData = Icons.check_circle_rounded;
        break;
      case VaccineStatus.dueSoon:
        borderColor = AppColors.dueSoonAmber;
        iconBg = AppColors.dueSoonSoft;
        iconData = Icons.access_time_filled_rounded;
        break;
      case VaccineStatus.late:
        borderColor = AppColors.lateRed;
        iconBg = AppColors.lateSoft;
        iconData = Icons.warning_rounded;
        break;
      case VaccineStatus.pending:
        borderColor = AppColors.cardBorder;
        iconBg = AppColors.pendingSoft;
        iconData = Icons.schedule_rounded;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: borderColor,
          width: status == VaccineStatus.dueSoon || status == VaccineStatus.late ? 1.5 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Status Icon circle
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                iconData,
                size: 20,
                color: status == VaccineStatus.done
                    ? AppColors.doneGreen
                    : status == VaccineStatus.dueSoon
                        ? AppColors.dueSoonAmber
                        : status == VaccineStatus.late
                            ? AppColors.lateRed
                            : AppColors.pendingGray,
              ),
            ),
            const SizedBox(width: 12),

            // Middle: Name, description, date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vaccine.name,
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
                    vaccine.diseaseTarget,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    status == VaccineStatus.done
                        ? 'Given: ${dateFormat.format(vaccine.dateAdministered ?? targetDate)} • ${vaccine.clinicName ?? "CHUK"}'
                        : 'Target Date: ${dateFormat.format(targetDate)}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: status == VaccineStatus.done
                          ? AppColors.textMuted
                          : status == VaccineStatus.dueSoon
                              ? AppColors.dueSoonAmber
                              : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Right Action / Status Badge
            if (status == VaccineStatus.done)
              const StatusBadge(status: VaccineStatus.done, compact: true)
            else if (status == VaccineStatus.dueSoon || status == VaccineStatus.late)
              ElevatedButton(
                onPressed: onMarkGiven,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  minimumSize: const Size(82, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Mark Given',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              )
            else
              const StatusBadge(status: VaccineStatus.pending, compact: true),
          ],
        ),
      ),
    );
  }
}
