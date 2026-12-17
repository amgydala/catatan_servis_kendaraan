import 'package:material_ui/material_ui.dart';

import '../logic/service_status.dart';
import 'app_theme.dart';
import 'dashboard_widgets.dart';
import 'formatters.dart';

class ServiceHealthCard extends StatelessWidget {
  const ServiceHealthCard({
    super.key,
    required this.nextDate,
    required this.lastServiceDate,
    this.hint,
  });

  final DateTime? nextDate;
  final DateTime? lastServiceDate;
  final String? hint;

  String _countdown(ServiceStatusInfo info) {
    final d = info.daysLeft ?? 0;
    if (info.status == ServiceStatus.overdue) return 'Terlambat ${-d} hari';
    if (d == 0) return 'Hari ini';
    return '$d hari lagi';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final next = nextDate;
    final last = lastServiceDate;

    final info = ServiceStatusCalculator.evaluate(nextDate: next, today: now);
    final style = statusStyle(context, info.status);
    final progress = ServiceStatusCalculator.progress(
        lastServiceDate: last, nextDate: next, today: now);

    return AppCard(
      color: style.color.withValues(alpha: 0.08),
      borderColor: style.color.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(style.icon, color: style.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Servis berikutnya',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                    Text(style.title,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: style.color)),
                  ],
                ),
              ),
            ],
          ),
          if (next != null) ...[
            const SizedBox(height: 16),
            Text(formatDate(next),
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface)),
            const SizedBox(height: 2),
            Text(_countdown(info),
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: style.color)),
          ],
          if (progress != null && last != null) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: style.color,
                backgroundColor: style.color.withValues(alpha: 0.15),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text('Terakhir ${formatDate(last)}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ),
                const SizedBox(width: 8),
                Text('${(progress * 100).round()}% menuju jadwal',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ],
          if (hint != null) ...[
            const SizedBox(height: 12),
            Text(hint!,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}
