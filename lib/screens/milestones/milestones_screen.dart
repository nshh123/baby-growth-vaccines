import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/pdf_generator.dart';
import '../../providers/child_provider.dart';
import '../../providers/vaccine_provider.dart';
import '../../providers/growth_provider.dart';
import '../../providers/milestone_provider.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';

class MilestonesScreen extends StatefulWidget {
  const MilestonesScreen({super.key});

  @override
  State<MilestonesScreen> createState() => _MilestonesScreenState();
}

class _MilestonesScreenState extends State<MilestonesScreen> {
  int _selectedAgeFilter = 2; // 2, 4, 6, 9, 12 months
  bool _isExportingPdf = false;

  final List<int> _ageMonths = [2, 4, 6, 9, 12];

  void _exportClinicPdf() async {
    final child = context.read<ChildProvider>().activeChild;
    if (child == null) return;

    setState(() => _isExportingPdf = true);

    try {
      final vaccines = context.read<VaccineProvider>().vaccines;
      final measurements = context.read<GrowthProvider>().measurements;

      await ClinicPdfGenerator.printOrShareSummary(
        child: child,
        vaccines: vaccines,
        measurements: measurements,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e'),
            backgroundColor: AppColors.lateRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExportingPdf = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final childProvider = context.watch<ChildProvider>();
    final milestoneProvider = context.watch<MilestoneProvider>();
    final activeChild = childProvider.activeChild;

    if (activeChild == null) {
      return const Scaffold(
        body: EmptyStateWidget(
          icon: Icons.star_border_rounded,
          title: 'No Child Profile',
          description: 'Set up a child profile to track developmental milestones.',
        ),
      );
    }

    if (milestoneProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Milestones & Clinic PDF')),
        body: const Padding(
          padding: EdgeInsets.all(16.0),
          child: ShimmerListPlaceholder(count: 5),
        ),
      );
    }

    if (milestoneProvider.errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Milestones & Clinic PDF')),
        body: ErrorStateWidget(
          message: milestoneProvider.errorMessage!,
          onRetry: () => milestoneProvider.loadMilestones(activeChild.id),
        ),
      );
    }

    final milestones = milestoneProvider.milestones;
    final filtered = milestones.where((m) => m.expectedAgeMonths == _selectedAgeFilter).toList();
    final completedTotal = milestoneProvider.completedCount;
    final totalCount = milestoneProvider.totalCount;
    final progressPct = totalCount > 0 ? completedTotal / totalCount : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Milestones & Clinic Export',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Export Clinic PDF Banner Card
            Card(
              color: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rwanda EPI Clinic Summary PDF',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Official pediatrician report with growth & vaccines',
                                style: TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isExportingPdf ? null : _exportClinicPdf,
                        icon: _isExportingPdf
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                              )
                            : const Icon(Icons.print_rounded, size: 18),
                        label: Text(
                          _isExportingPdf ? 'Preparing Certificate...' : 'Print / Export Clinic Summary',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Milestones Progress Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Milestones Progression',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Text(
                          '$completedTotal of $totalCount achieved',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progressPct,
                        minHeight: 8,
                        backgroundColor: AppColors.background,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Age Filter Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _ageMonths.map((m) {
                  final isSelected = _selectedAgeFilter == m;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text('$m Months'),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedAgeFilter = m);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            // Milestones Checklist
            if (filtered.isEmpty)
              const EmptyStateWidget(
                icon: Icons.star_half_rounded,
                title: 'No Milestones in this Category',
                description: 'No developmental stages tracked for this age interval.',
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  final dateFormat = DateFormat('dd MMM yyyy');

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: item.isCompleted ? AppColors.primarySoft : AppColors.cardBorder,
                      ),
                    ),
                    color: item.isCompleted ? const Color(0xFFF0FDF4) : Colors.white,
                    child: CheckboxListTile(
                      value: item.isCompleted,
                      activeColor: AppColors.primary,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                          color: item.isCompleted ? AppColors.textSecondary : AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.secondarySoft,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.category,
                                style: const TextStyle(fontSize: 10, color: AppColors.secondary, fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (item.completedDate != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                'Achieved: ${dateFormat.format(item.completedDate!)}',
                                style: const TextStyle(fontSize: 11, color: AppColors.doneGreen),
                              ),
                            ],
                          ],
                        ),
                      ),
                      onChanged: (val) {
                        milestoneProvider.toggleMilestone(item.id, activeChild.id);
                      },
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
