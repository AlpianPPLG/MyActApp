import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../config/theme.dart';
import '../../providers/analytics_provider.dart';
import '../../constants/app_constants.dart';
import 'package:animate_do/animate_do.dart';

class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key});

  @override
  ConsumerState<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends ConsumerState<AnalyticsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(analyticsProvider.notifier).loadAllAnalytics();
    });
  }

  @override
  Widget build(BuildContext context) {
    final analyticsState = ref.watch(analyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Analytics',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(analyticsProvider.notifier).loadAllAnalytics();
            },
          ),
        ],
      ),
      body: analyticsState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await ref.read(analyticsProvider.notifier).loadAllAnalytics();
              },
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.spacingMd),
                children: [
                  FadeInUp(
                    delay: const Duration(milliseconds: 100),
                    child: _MoodTrendChart(data: analyticsState.moodTrend),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: _CategoryDistributionChart(
                        data: analyticsState.categoryDistribution),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),
                  FadeInUp(
                    delay: const Duration(milliseconds: 300),
                    child: _ActivityHeatmap(data: analyticsState.activityHeatmap),
                  ),
                ],
              ),
            ),
    );
  }
}

class _MoodTrendChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const _MoodTrendChart({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return _buildEmptyCard('No mood data available');
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.mood, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Mood Trend (Last 30 Days)',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingMd),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey[200],
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          if (value >= 1 && value <= 5) {
                            return Text(
                              AppConstants.moodEmojis[value.toInt()] ?? '',
                              style: const TextStyle(fontSize: 16),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: data.length > 10 ? (data.length / 5).ceilToDouble() : 1,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < data.length) {
                            final date = DateTime.parse(data[value.toInt()]['date']);
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '${date.day}/${date.month}',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  color: AppTheme.textTertiary,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minY: 1,
                  maxY: 5,
                  lineBarsData: [
                    LineChartBarData(
                      spots: data.asMap().entries.map((entry) {
                        final avgMood = entry.value['avg_mood'] is String
                            ? double.parse(entry.value['avg_mood'])
                            : (entry.value['avg_mood'] as num).toDouble();
                        return FlSpot(entry.key.toDouble(), avgMood);
                      }).toList(),
                      isCurved: true,
                      color: AppTheme.primaryColor,
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: AppTheme.primaryColor,
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.primaryColor.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCard(String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Center(
          child: Text(
            message,
            style: GoogleFonts.inter(color: AppTheme.textTertiary),
          ),
        ),
      ),
    );
  }
}

class _CategoryDistributionChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const _CategoryDistributionChart({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return _buildEmptyCard('No category data available');
    }

    final total = data.fold<int>(0, (sum, item) => sum + (item['count'] as int));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pie_chart, color: AppTheme.secondaryColor),
                const SizedBox(width: 8),
                Text(
                  'Category Distribution',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingMd),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: data.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          final count = item['count'] as int;
                          final percentage = (count / total * 100);
                          final color = Color(int.parse(item['color']));

                          return PieChartSectionData(
                            value: count.toDouble(),
                            title: '${percentage.toStringAsFixed(0)}%',
                            color: color,
                            radius: 50,
                            titleStyle: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingMd),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: data.map((item) {
                      final count = item['count'] as int;
                      final percentage = (count / total * 100);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Color(int.parse(item['color'])),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['name'],
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '$count (${percentage.toStringAsFixed(0)}%)',
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      color: AppTheme.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCard(String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Center(
          child: Text(
            message,
            style: GoogleFonts.inter(color: AppTheme.textTertiary),
          ),
        ),
      ),
    );
  }
}

class _ActivityHeatmap extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const _ActivityHeatmap({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return _buildEmptyCard('No activity data available');
    }

    // Group by month
    final Map<String, List<Map<String, dynamic>>> monthlyData = {};
    for (var item in data) {
      final date = DateTime.parse(item['date']);
      final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      monthlyData.putIfAbsent(monthKey, () => []);
      monthlyData[monthKey]!.add(item);
    }

    final maxCount = data.fold<int>(
      0,
      (max, item) => (item['count'] as int) > max ? item['count'] as int : max,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_month, color: AppTheme.accentColor),
                const SizedBox(width: 8),
                Text(
                  'Activity Heatmap',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingSm),
            Text(
              'Last 365 days',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppTheme.textTertiary,
              ),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: monthlyData.entries.map((monthEntry) {
                  return _buildMonthColumn(monthEntry.key, monthEntry.value, maxCount);
                }).toList(),
              ),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            _buildLegend(maxCount),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthColumn(String monthKey, List<Map<String, dynamic>> days, int maxCount) {
    final parts = monthKey.split('-');
    final month = int.parse(parts[1]);
    final monthNames = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Column(
        children: [
          Text(
            monthNames[month],
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppTheme.textTertiary,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            direction: Axis.vertical,
            spacing: 2,
            runSpacing: 2,
            children: days.map((day) {
              final count = day['count'] as int;
              return _buildHeatmapCell(count, maxCount);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmapCell(int count, int maxCount) {
    Color color;
    if (count == 0) {
      color = Colors.grey[200]!;
    } else {
      final intensity = (count / maxCount * 4).ceil();
      switch (intensity) {
        case 1:
          color = AppTheme.primaryColor.withOpacity(0.2);
          break;
        case 2:
          color = AppTheme.primaryColor.withOpacity(0.4);
          break;
        case 3:
          color = AppTheme.primaryColor.withOpacity(0.6);
          break;
        default:
          color = AppTheme.primaryColor;
      }
    }

    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildLegend(int maxCount) {
    return Row(
      children: [
        Text(
          'Less',
          style: GoogleFonts.inter(
            fontSize: 10,
            color: AppTheme.textTertiary,
          ),
        ),
        const SizedBox(width: 8),
        _buildHeatmapCell(0, maxCount),
        const SizedBox(width: 2),
        _buildHeatmapCell(maxCount ~/ 4, maxCount),
        const SizedBox(width: 2),
        _buildHeatmapCell(maxCount ~/ 2, maxCount),
        const SizedBox(width: 2),
        _buildHeatmapCell(maxCount * 3 ~/ 4, maxCount),
        const SizedBox(width: 2),
        _buildHeatmapCell(maxCount, maxCount),
        const SizedBox(width: 8),
        Text(
          'More',
          style: GoogleFonts.inter(
            fontSize: 10,
            color: AppTheme.textTertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyCard(String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Center(
          child: Text(
            message,
            style: GoogleFonts.inter(color: AppTheme.textTertiary),
          ),
        ),
      ),
    );
  }
}
