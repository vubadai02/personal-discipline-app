import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/habit_provider.dart';
import '../utils/stats_calculator.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  static const _teal = Color(0xFF0F766E);
  static const _muted = Color(0xFF71807D);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Thống kê'),
          bottom: TabBar(
            labelColor: _teal,
            unselectedLabelColor: _muted,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700),
            indicatorColor: _teal,
            tabs: const [
              Tab(text: 'Ngày'),
              Tab(text: 'Tuần'),
              Tab(text: 'Tháng'),
            ],
          ),
        ),
        body: Consumer<HabitProvider>(
          builder: (context, provider, _) {
            final calculator = StatsCalculator(
              habits: provider.habits,
              completions: provider.completions,
            );
            final today = DateTime.now();
            final periods = [
              calculator.dailyData(today),
              calculator.weeklyData(today),
              calculator.monthlyData(today),
            ];

            return TabBarView(
              children: periods
                  .map((data) => _StatsPeriodView(data: data))
                  .toList(),
            );
          },
        ),
      ),
    );
  }
}

class _StatsPeriodView extends StatelessWidget {
  const _StatsPeriodView({required this.data});

  static const _teal = Color(0xFF0F766E);
  static const _mint = Color(0xFF14B8A6);

  final List<StatsPeriodData> data;

  @override
  Widget build(BuildContext context) {
    final total =
        StatsCalculator(
          habits: context.read<HabitProvider>().habits,
          completions: context.read<HabitProvider>().completions,
        ).calculateRange(
          label: '',
          fromDate: data.first.fromDate,
          toDate: data.last.toDate,
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [_teal, _mint]),
            ),
            child: Column(
              children: [
                const Text(
                  'Tỷ lệ tổng',
                  style: TextStyle(color: Colors.white, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatRate(total.rate),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${total.completionCount}/${total.dueCount} lần hoàn thành',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Tỷ lệ theo kỳ',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.05),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: _StatsBarChart(data: data),
          ),
        ],
      ),
    );
  }
}

class _StatsBarChart extends StatelessWidget {
  const _StatsBarChart({required this.data});

  static const _teal = Color(0xFF0F766E);
  static const _mint = Color(0xFF14B8A6);
  static const _muted = Color(0xFF71807D);
  static const _grid = Color(0xFFE9EFED);

  final List<StatsPeriodData> data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 40, right: 4),
            child: Row(
              children: data
                  .map(
                    (period) => Expanded(
                      child: Text(
                        _formatRate(period.rate),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: BarChart(
              BarChartData(
                minY: 0,
                maxY: 100,
                barGroups: [
                  for (var index = 0; index < data.length; index++)
                    BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: (data[index].rate ?? 0) * 100,
                          gradient: const LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [_teal, _mint],
                          ),
                          width: 18,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ],
                    ),
                ],
                gridData: const FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 25,
                  getDrawingHorizontalLine: _horizontalGridLine,
                ),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: 25,
                      getTitlesWidget: (value, _) => Text(
                        '${value.toInt()}%',
                        style: const TextStyle(color: _muted, fontSize: 11),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 34,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index < 0 || index >= data.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            data[index].label,
                            style: const TextStyle(color: _muted, fontSize: 11),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static FlLine _horizontalGridLine(double value) =>
      const FlLine(color: _grid, strokeWidth: 1);
}

String _formatRate(double? rate) =>
    rate == null ? '—' : '${(rate * 100).round()}%';
