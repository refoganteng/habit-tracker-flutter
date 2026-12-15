import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Editorial focal point on the home screen: displays today's date,
/// a large tabular completion counter, and a crisp hairline progress rule.
class DailySummary extends StatelessWidget {
  final DateTime today;
  final int completed;
  final int total;

  const DailySummary({
    super.key,
    required this.today,
    required this.completed,
    required this.total,
  });

  static const _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  String _formatDate(DateTime date) {
    final dayName = _days[date.weekday - 1];
    final monthName = _months[date.month - 1];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  String _statusLine() {
    if (total == 0) {
      return 'Mulai catat kebiasaan pertamamu hari ini.';
    }
    if (completed == total) {
      return 'Semua kebiasaan hari ini sudah tuntas.';
    }
    if (completed == 0) {
      return '$total kebiasaan menunggu dikerjakan hari ini.';
    }
    return '${total - completed} kebiasaan lagi untuk menuntaskan hari ini.';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.journal;
    final ratio = total == 0 ? 0.0 : completed / total;
    final percent = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formatDate(today),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: palette.inkSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '$completed',
              style: TextStyle(
                fontFamily: AppTheme.editorialSerif,
                fontSize: 48,
                fontWeight: FontWeight.w700,
                height: 1.0,
                color: palette.inkPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              ' / $total',
              style: TextStyle(
                fontFamily: AppTheme.editorialSerif,
                fontSize: 26,
                fontWeight: FontWeight.w400,
                height: 1.0,
                color: palette.inkSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const Spacer(),
            if (total > 0)
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: completed == total
                      ? palette.accent
                      : palette.inkSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        // Thin editorial progress rule (6px height, deliberate terracotta accent)
        Container(
          height: 6,
          width: double.infinity,
          decoration: BoxDecoration(
            color: palette.subtleSurface,
            borderRadius: BorderRadius.circular(3),
          ),
          alignment: Alignment.centerLeft,
          child: AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            widthFactor: ratio.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: palette.accent,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _statusLine(),
          style: TextStyle(
            fontSize: 14,
            height: 1.4,
            color: palette.inkSecondary,
          ),
        ),
      ],
    );
  }
}
