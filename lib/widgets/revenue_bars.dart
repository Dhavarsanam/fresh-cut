import 'package:flutter/material.dart';

/// Single-hue 7-bar revenue chart shared by the owner and staff-admin
/// Insights screens. Headline stat tiles carry the primary content; this is
/// a lightweight trend indicator, not a full charting widget.
class RevenueBars extends StatelessWidget {
  const RevenueBars({super.key, required this.values, required this.dayLabels});

  /// Oldest → newest.
  final List<double> values;
  final List<String> dayLabels;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxValue = values.fold<double>(0, (m, v) => v > m ? v : m);
    return Semantics(
      label:
          'Revenue for the last 7 days: ${values.map((v) => '₹${v.toStringAsFixed(0)}').join(', ')}',
      child: SizedBox(
        height: 132,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        values[i] > 0 ? '₹${values[i].toStringAsFixed(0)}' : '',
                        style: Theme.of(
                          context,
                        ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                      ),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: maxValue == 0 ? 4 : 8 + (values[i] / maxValue) * 72,
                        decoration: BoxDecoration(
                          color: i == values.length - 1
                              ? scheme.primary
                              : scheme.primary.withValues(alpha: 0.55),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(dayLabels[i], style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Day-of-week initials for the last 7 days (today last) — shared label
/// helper for [RevenueBars] callers.
List<String> last7DayLabels() {
  final today = DateTime.now();
  return [
    for (int i = 6; i >= 0; i--)
      _weekdayInitial(today.subtract(Duration(days: i))),
  ];
}

const _weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

String _weekdayInitial(DateTime date) => _weekdayInitials[date.weekday - 1];
