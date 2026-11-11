import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/who_growth_standards.dart';
import '../../providers/child_provider.dart';
import '../../providers/growth_provider.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import 'add_measurement_dialog.dart';

class GrowthTrackerScreen extends StatelessWidget {
  const GrowthTrackerScreen({super.key});

  void _showAddDialog(BuildContext context, String childId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddMeasurementDialog(
        onAdd: ({
          required DateTime date,
          required double weight,
          required double height,
          double? headCircumference,
          String? notes,
        }) {
          context.read<GrowthProvider>().addMeasurement(
                childId: childId,
                date: date,
                weight: weight,
                height: height,
                headCircumference: headCircumference,
                notes: notes,
              );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Growth measurement logged successfully!'),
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
    final growthProvider = context.watch<GrowthProvider>();
    final activeChild = childProvider.activeChild;

    if (activeChild == null) {
      return const Scaffold(
        body: EmptyStateWidget(
          icon: Icons.child_care_rounded,
          title: 'No Child Selected',
          description: 'Please set up a child profile to track growth.',
        ),
      );
    }

    if (growthProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Growth & WHO Percentiles')),
        body: const Padding(
          padding: EdgeInsets.all(16.0),
          child: ShimmerListPlaceholder(count: 4),
        ),
      );
    }

    if (growthProvider.errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Growth & WHO Percentiles')),
        body: ErrorStateWidget(
          message: growthProvider.errorMessage!,
          onRetry: () => growthProvider.loadMeasurements(activeChild.id),
        ),
      );
    }

    final measurements = growthProvider.measurements;
    final latest = growthProvider.latestMeasurement;
    final isWeight = growthProvider.activeMetric == 'Weight';

    // WHO Curve data points
    final whoCurves = isWeight
        ? WhoGrowthStandards.getWeightCurve(activeChild.gender)
        : WhoGrowthStandards.getHeightCurve(activeChild.gender);

    final whoP50Spots = whoCurves.map((p) => FlSpot(p.month, p.p50)).toList();
    final whoP3Spots = whoCurves.map((p) => FlSpot(p.month, p.p3)).toList();
    final whoP97Spots = whoCurves.map((p) => FlSpot(p.month, p.p97)).toList();

    // Actual spots
    final actualSpots = measurements.map((m) {
      final daysDiff = m.date.difference(activeChild.dateOfBirth).inDays;
      final months = (daysDiff / 30.4375).clamp(0.0, 24.0);
      final value = isWeight ? m.weight : m.height;
      return FlSpot(months, value);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Growth & WHO Curves',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: AppColors.primary, size: 28),
            onPressed: () => _showAddDialog(context, activeChild.id),
            tooltip: 'Log Measurement',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Metric Switcher Tabs (Weight kg vs Height cm)
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(
                    child: _MetricTab(
                      label: 'Weight (kg)',
                      isSelected: isWeight,
                      onTap: () => growthProvider.setActiveMetric('Weight'),
                    ),
                  ),
                  Expanded(
                    child: _MetricTab(
                      label: 'Height (cm)',
                      isSelected: !isWeight,
                      onTap: () => growthProvider.setActiveMetric('Height'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Summary Card
            if (latest != null) ...[
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.cardBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isWeight ? 'Current Weight' : 'Current Height',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isWeight ? '${latest.weight} kg' : '${latest.height} cm',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.trending_up, color: AppColors.doneGreen, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                isWeight
                                    ? '+${growthProvider.weightDelta.toStringAsFixed(1)} kg since last checkup'
                                    : '+${growthProvider.heightDelta.toStringAsFixed(1)} cm since last checkup',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.doneGreen,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.doneSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Column(
                          children: [
                            Text(
                              '50th %ile',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.doneGreen,
                              ),
                            ),
                            Text(
                              'Normal Growth',
                              style: TextStyle(fontSize: 10, color: AppColors.doneGreen),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // WHO Chart Card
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
                        Text(
                          isWeight ? 'WHO Weight Curves (0-24 Mo)' : 'WHO Height Curves (0-24 Mo)',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        Row(
                          children: [
                            _LegendItem(color: AppColors.actualMeasurement, label: 'Liam'),
                            const SizedBox(width: 8),
                            const _LegendItem(color: AppColors.whoCurveP50, label: 'P50 (Median)'),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 220,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: true,
                            horizontalInterval: isWeight ? 2 : 10,
                            verticalInterval: 2,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: AppColors.cardBorder.withValues(alpha: 0.6),
                              strokeWidth: 1,
                            ),
                            getDrawingVerticalLine: (value) => FlLine(
                              color: AppColors.cardBorder.withValues(alpha: 0.6),
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              axisNameWidget: const Text('Age in Months', style: TextStyle(fontSize: 10)),
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 2,
                                reservedSize: 24,
                                getTitlesWidget: (val, meta) => Text(
                                  '${val.toInt()}m',
                                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                ),
                              ),
                            ),
                            leftTitles: AxisTitles(
                              axisNameWidget: Text(isWeight ? 'kg' : 'cm',
                                  style: const TextStyle(fontSize: 10)),
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: isWeight ? 2 : 10,
                                reservedSize: 28,
                                getTitlesWidget: (val, meta) => Text(
                                  '${val.toInt()}',
                                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                ),
                              ),
                            ),
                          ),
                          borderData: FlBorderData(
                            show: true,
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          minX: 0,
                          maxX: 12,
                          minY: isWeight ? 2 : 45,
                          maxY: isWeight ? 13 : 85,
                          lineBarsData: [
                            // 97th percentile upper bound
                            LineChartBarData(
                              spots: whoP97Spots,
                              isCurved: true,
                              color: AppColors.whoCurveP97,
                              barWidth: 1.5,
                              dashArray: [4, 4],
                              dotData: const FlDotData(show: false),
                            ),
                            // 50th percentile Median
                            LineChartBarData(
                              spots: whoP50Spots,
                              isCurved: true,
                              color: AppColors.primary,
                              barWidth: 2.2,
                              dotData: const FlDotData(show: false),
                            ),
                            // 3rd percentile lower bound
                            LineChartBarData(
                              spots: whoP3Spots,
                              isCurved: true,
                              color: AppColors.whoCurveP3,
                              barWidth: 1.5,
                              dashArray: [4, 4],
                              dotData: const FlDotData(show: false),
                            ),
                            // Actual Baby Measurements
                            LineChartBarData(
                              spots: actualSpots,
                              isCurved: true,
                              color: AppColors.actualMeasurement,
                              barWidth: 3.0,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: 5,
                                    color: AppColors.actualMeasurement,
                                    strokeWidth: 2,
                                    strokeColor: Colors.white,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Measurement History List Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Measurement History',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${measurements.length} logged visits',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // History List
            if (measurements.isEmpty)
              const EmptyStateWidget(
                icon: Icons.monitor_weight_outlined,
                title: 'No Measurements Logged',
                description: 'Tap the + button to record baby\'s first checkup.',
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: measurements.length,
                reverse: true, // Show most recent on top
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = measurements[measurements.length - 1 - index];
                  final dateFormat = DateFormat('dd MMM yyyy');

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.cardBorder),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.scale_rounded, color: AppColors.primary, size: 20),
                      ),
                      title: Text(
                        '${item.weight} kg  •  ${item.height} cm',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      subtitle: Text(
                        '${dateFormat.format(item.date)}${item.notes != null ? ' • ${item.notes}' : ''}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.textMuted),
                        onPressed: () {
                          growthProvider.deleteMeasurement(item.id, activeChild.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Measurement entry removed')),
                          );
                        },
                      ),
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

class _MetricTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _MetricTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}
