import 'package:flutter/material.dart';

class DistanceChip extends StatelessWidget {
  const DistanceChip({super.key, this.distanceKm, required this.etaMinutes});

  final double? distanceKm;
  final int etaMinutes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final distanceLabel = distanceKm == null
        ? '—'
        : distanceKm! < 1
            ? '${(distanceKm! * 1000).round()} m'
            : '${distanceKm!.toStringAsFixed(1)} km';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.place_outlined, size: 14, color: scheme.onSurfaceVariant),
        const SizedBox(width: 2),
        Text(distanceLabel, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(width: 8),
        Icon(Icons.access_time, size: 14, color: scheme.onSurfaceVariant),
        const SizedBox(width: 2),
        Text('$etaMinutes min', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
