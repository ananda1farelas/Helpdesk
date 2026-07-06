import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../providers/ticket_provider.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(ticketStatsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.successColor, AppTheme.primaryColor],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Statistik & Laporan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Analisis tiket helpdesk',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: stats.when(
                data: (data) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ringkasan Cards
                    _buildSummaryCards(data),
                    const SizedBox(height: 24),

                    // Status Distribution
                    const Text(
                      'Distribusi Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStatusDistribution(data),
                    const SizedBox(height: 24),

                    // Priority Distribution
                    const Text(
                      'Distribusi Prioritas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPriorityDistribution(data),
                    const SizedBox(height: 24),

                    // Performance Metrics
                    const Text(
                      'Metrik Performa',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPerformanceMetrics(data),
                    const SizedBox(height: 24),

                    // Monthly Trend
                    const Text(
                      'Tren Bulanan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildMonthlyTrend(data),
                    const SizedBox(height: 32),
                  ],
                ),
                loading: () => const SizedBox(
                  height: 400,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Text('Gagal memuat statistik'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(Map<String, dynamic> data) {
    final total = data['total'] ?? 0;
    final open = data['open'] ?? 0;
    final inProgress = data['in_progress'] ?? 0;
    final closed = data['closed'] ?? 0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _SummaryCard(
              title: 'Total Tiket',
              value: total.toString(),
              icon: Icons.confirmation_number,
              color: AppTheme.primaryColor,
            )),
            const SizedBox(width: 12),
            Expanded(child: _SummaryCard(
              title: 'Open',
              value: open.toString(),
              icon: Icons.pending_actions,
              color: AppTheme.infoColor,
            )),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _SummaryCard(
              title: 'In Progress',
              value: inProgress.toString(),
              icon: Icons.work,
              color: AppTheme.warningColor,
            )),
            const SizedBox(width: 12),
            Expanded(child: _SummaryCard(
              title: 'Closed',
              value: closed.toString(),
              icon: Icons.check_circle,
              color: AppTheme.successColor,
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusDistribution(Map<String, dynamic> data) {
    final total = (data['total'] ?? 0) as int;
    if (total == 0) return const Text('Belum ada data');

    final open = (data['open'] ?? 0) as int;
    final inProgress = (data['in_progress'] ?? 0) as int;
    final closed = (data['closed'] ?? 0) as int;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _ProgressBar(label: 'Open', value: open, total: total, color: AppTheme.infoColor),
            const SizedBox(height: 12),
            _ProgressBar(label: 'In Progress', value: inProgress, total: total, color: AppTheme.warningColor),
            const SizedBox(height: 12),
            _ProgressBar(label: 'Closed', value: closed, total: total, color: AppTheme.successColor),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityDistribution(Map<String, dynamic> data) {
    final high = data['high_priority'] ?? 0;
    final medium = data['medium_priority'] ?? 0;
    final low = data['low_priority'] ?? 0;
    final total = (high + medium + low) as int;

    if (total == 0) return const Text('Belum ada data');

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _ProgressBar(label: 'High', value: high, total: total, color: AppTheme.errorColor),
            const SizedBox(height: 12),
            _ProgressBar(label: 'Medium', value: medium, total: total, color: AppTheme.warningColor),
            const SizedBox(height: 12),
            _ProgressBar(label: 'Low', value: low, total: total, color: AppTheme.successColor),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceMetrics(Map<String, dynamic> data) {
    final avgResponse = data['avg_response_time'] ?? '-';
    final avgResolution = data['avg_resolution_time'] ?? '-';
    final satisfaction = data['satisfaction_rate'] ?? '-';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _MetricRow(
              icon: Icons.timer,
              label: 'Rata-rata Response Time',
              value: avgResponse.toString(),
              color: AppTheme.infoColor,
            ),
            const Divider(height: 24),
            _MetricRow(
              icon: Icons.schedule,
              label: 'Rata-rata Resolution Time',
              value: avgResolution.toString(),
              color: AppTheme.warningColor,
            ),
            const Divider(height: 24),
            _MetricRow(
              icon: Icons.sentiment_satisfied,
              label: 'Tingkat Kepuasan',
              value: satisfaction.toString(),
              color: AppTheme.successColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyTrend(Map<String, dynamic> data) {
    final monthly = data['monthly'] as Map<String, dynamic>? ?? {};

    if (monthly.isEmpty) {
      return const Card(
        elevation: 0,
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('Belum ada data tren')),
        ),
      );
    }

    final sortedKeys = monthly.keys.toList()..sort();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: sortedKeys.map((month) {
            final count = monthly[month] ?? 0;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      month,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: count / 100,
                        minHeight: 8,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation(AppTheme.primaryColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    count.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ─── WIDGET BANTUAN ───

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final String label;
  final int value;
  final int total;
  final Color color;

  const _ProgressBar({
    required this.label,
    required this.value,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total > 0 ? (value / total) : 0.0;

    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '$value (${(percentage * 100).toStringAsFixed(0)}%)',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}