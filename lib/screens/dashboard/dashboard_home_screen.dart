import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/child_provider.dart';
import '../../providers/vaccine_provider.dart';
import '../../providers/growth_provider.dart';
import '../../providers/milestone_provider.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/empty_state_widget.dart';
import '../profile/child_profile_screen.dart';

class DashboardHomeScreen extends StatelessWidget {
  final Function(int tabIndex) onNavigateTab;

  const DashboardHomeScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final childProvider = context.watch<ChildProvider>();
    final vaccineProvider = context.watch<VaccineProvider>();
    final growthProvider = context.watch<GrowthProvider>();
    final milestoneProvider = context.watch<MilestoneProvider>();

    final activeChild = childProvider.activeChild;

    if (childProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('BabyCare EPI Rwanda')),
        body: const Padding(
          padding: EdgeInsets.all(16.0),
          child: ShimmerListPlaceholder(count: 4),
        ),
      );
    }

    if (activeChild == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('BabyCare EPI Rwanda')),
        body: EmptyStateWidget(
          icon: Icons.child_care_rounded,
          title: 'Welcome to BabyCare!',
          description: 'Start tracking child vaccines, WHO growth curves, and health milestones.',
          buttonText: 'Add Baby Profile',
          onAction: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ChildProfileScreen()),
            );
          },
        ),
      );
    }

    final childDob = activeChild.dateOfBirth;
    final nextVaccine = vaccineProvider.getNextUpcomingVaccine(childDob);
    final latestGrowth = growthProvider.latestMeasurement;
    final doneVaccines = vaccineProvider.getDoneCount(childDob);
    final totalVaccines = vaccineProvider.vaccines.length;
    final dateFormat = DateFormat('dd MMM yyyy');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.child_care, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 8),
            const Text(
              'BabyCare EPI',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded, size: 24),
            tooltip: 'Edit Child Profile',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChildProfileScreen(initialChild: activeChild),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded, size: 26),
            tooltip: 'Add Sibling / Profile',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChildProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Child Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.primarySoft,
                          child: Icon(
                            activeChild.gender == 'Female' ? Icons.face_3 : Icons.face,
                            size: 34,
                            color: AppColors.primary,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AppColors.doneGreen,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                activeChild.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  activeChild.bloodGroup,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${activeChild.formattedAge} • Born ${dateFormat.format(activeChild.dateOfBirth)}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Card: ${activeChild.clinicCardNumber}',
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Vaccine Alert Banner
            if (nextVaccine != null) ...[
              Builder(
                builder: (context) {
                  final target = nextVaccine.calculateTargetDate(childDob);
                  final daysLeft = target.difference(DateTime.now()).inDays;
                  final isDueNow = daysLeft <= 14;

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDueNow ? AppColors.dueSoonSoft : AppColors.secondarySoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDueNow ? AppColors.dueSoonAmber : AppColors.secondary,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDueNow ? AppColors.dueSoonAmber : AppColors.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.vaccines_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isDueNow
                                    ? 'Next: ${nextVaccine.name} (Due in $daysLeft days)'
                                    : 'Upcoming: ${nextVaccine.name}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: isDueNow ? const Color(0xFF92400E) : const Color(0xFF1E40AF),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Scheduled for ${dateFormat.format(target)} (${nextVaccine.ageLabel})',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => onNavigateTab(1), // Vaccines tab
                          style: TextButton.styleFrom(
                            foregroundColor: isDueNow ? const Color(0xFF92400E) : const Color(0xFF1E40AF),
                          ),
                          child: const Text('View', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
            ],

            // Health Summary Cards 2x2 Grid
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    title: 'Current Weight',
                    value: latestGrowth != null ? '${latestGrowth.weight} kg' : '${activeChild.birthWeight} kg',
                    subtitle: 'WHO 50th Percentile',
                    subtitleColor: AppColors.doneGreen,
                    icon: Icons.monitor_weight_outlined,
                    iconColor: AppColors.primary,
                    onTap: () => onNavigateTab(2), // Growth tab
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricCard(
                    title: 'Current Height',
                    value: latestGrowth != null ? '${latestGrowth.height} cm' : '${activeChild.birthHeight} cm',
                    subtitle: 'Normal growth rate',
                    subtitleColor: AppColors.doneGreen,
                    icon: Icons.height_rounded,
                    iconColor: AppColors.secondary,
                    onTap: () => onNavigateTab(2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    title: 'EPI Vaccines',
                    value: '$doneVaccines / $totalVaccines',
                    subtitle: 'Doses completed',
                    subtitleColor: AppColors.primary,
                    icon: Icons.healing_rounded,
                    iconColor: AppColors.doneGreen,
                    onTap: () => onNavigateTab(1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricCard(
                    title: 'Milestones',
                    value: '${milestoneProvider.completedCount} / ${milestoneProvider.totalCount}',
                    subtitle: 'Stages reached',
                    subtitleColor: AppColors.secondary,
                    icon: Icons.star_outline_rounded,
                    iconColor: AppColors.dueSoonAmber,
                    onTap: () => onNavigateTab(3), // Milestones tab
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Quick Actions Title
            const Text(
              'Quick Actions',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: Icons.add_circle_outline,
                    label: 'Log Checkup',
                    color: AppColors.primary,
                    onTap: () => onNavigateTab(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.calendar_month_outlined,
                    label: 'Schedule',
                    color: AppColors.secondary,
                    onTap: () => onNavigateTab(1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.print_outlined,
                    label: 'Clinic PDF',
                    color: const Color(0xFF8B5CF6),
                    onTap: () => onNavigateTab(3),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.share_outlined,
                    label: 'Co-Parents',
                    color: const Color(0xFFF59E0B),
                    onTap: () => onNavigateTab(4), // Share tab
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color subtitleColor;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.subtitleColor,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  Icon(icon, size: 18, color: iconColor),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: subtitleColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
