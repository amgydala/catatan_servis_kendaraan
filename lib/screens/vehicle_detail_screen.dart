import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/service_record.dart';
import '../models/vehicle.dart';
import '../models/vehicle_type.dart';
import '../providers/vehicle_detail_provider.dart';
import '../widgets/app_theme.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/formatters.dart';
import '../widgets/service_health_card.dart';
import '../widgets/state_views.dart';
import 'odometer_form_screen.dart';
import 'service_form_screen.dart';

class VehicleDetailScreen extends StatelessWidget {
  const VehicleDetailScreen({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VehicleDetailProvider(vehicle)..load(),
      child: const _DetailBody(),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody();

  void _openOdometerForm(BuildContext context) {
    final provider = context.read<VehicleDetailProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
            value: provider, child: const OdometerFormScreen()),
      ),
    );
  }

  void _openServiceForm(BuildContext context, [ServiceRecord? record]) {
    final provider = context.read<VehicleDetailProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
            value: provider, child: ServiceFormScreen(record: record)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<VehicleDetailProvider>();

    Widget body;
    if (p.isLoading && p.services.isEmpty && p.odometers.isEmpty) {
      body = const LoadingView();
    } else if (p.error != null) {
      body = ErrorView(message: p.error!, onRetry: p.load);
    } else {
      body = _content(context, p);
    }

    return Scaffold(appBar: buildAppBar(context, p.vehicle.name), body: body);
  }

  Widget _content(BuildContext context, VehicleDetailProvider p) {
    final scheme = Theme.of(context).colorScheme;
    final next = p.nextServiceDate;
    final avg = p.avgKmPerDay;
    final lastKm = p.lastOdometerKm;
    final years = p.services.map((s) => s.date.year).toSet().toList()
      ..sort((a, b) => b.compareTo(a));

    String? hint;
    if (next == null) {
      hint =
          'Tambahkan catatan servis pertama untuk melihat perkiraan servis berikutnya.';
    } else if (avg == null) {
      hint =
          'Perkiraan memakai batas waktu karena data odometer belum cukup (butuh minimal 2 catatan).';
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        _VehicleHeader(vehicle: p.vehicle),
        const SizedBox(height: 12),
        ServiceHealthCard(
          nextDate: next,
          lastServiceDate: p.lastService?.date,
          hint: hint,
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: MetricTile(
                  icon: Icons.speed,
                  label: 'Odometer terakhir',
                  value: lastKm == null ? '–' : formatKm(lastKm),
                  caption: lastKm == null ? 'Belum dicatat' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  icon: Icons.trending_up,
                  label: 'Rata-rata per hari',
                  value: avg == null
                      ? '–'
                      : '${avg.toStringAsFixed(1).replaceAll('.', ',')} km',
                  caption: avg == null ? 'Butuh 2 catatan odometer' : null,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: bigButton(
                  background: scheme.secondary,
                  foreground: scheme.onSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: () => _openServiceForm(context),
                icon: const Icon(Icons.build, size: 18),
                label: const Text('Tambah servis'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: outlinedBig(
                    padding: const EdgeInsets.symmetric(horizontal: 12)),
                onPressed: () => _openOdometerForm(context),
                icon: const Icon(Icons.speed, size: 18),
                label: const Text('Catat odometer'),
              ),
            ),
          ],
        ),
        const SectionHeader('Biaya servis per tahun'),
        AppCard(
          child: years.isEmpty
              ? Text('Belum ada data biaya servis.',
                  style: TextStyle(color: scheme.onSurfaceVariant))
              : Column(
                  children: [
                    for (final y in years)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('$y'),
                            Text(formatRupiah(p.totalCostForYear(y)),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        const SectionHeader('Riwayat servis'),
        if (p.services.isEmpty)
          const _EmptyNote(
            icon: Icons.build_circle_outlined,
            text:
                'Belum ada catatan servis. Tekan "Tambah servis" untuk mencatat yang pertama.',
          )
        else
          for (var i = 0; i < p.services.length; i++)
            _serviceItem(context, p, i),
        const SectionHeader('Riwayat odometer'),
        if (p.odometers.isEmpty)
          const _EmptyNote(
            icon: Icons.speed,
            text:
                'Belum ada catatan odometer. Catat minimal 2 kali untuk menghitung rata-rata per hari.',
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              title: Text('${p.odometers.length} catatan',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Ketuk untuk melihat'),
              children: [
                for (final o in p.odometers)
                  ListTile(
                    dense: true,
                    title: Text(formatKm(o.km),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(formatDate(o.date)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final ok = await confirmDialog(
                            context,
                            'Hapus catatan odometer?',
                            '${formatKm(o.km)} pada ${formatDate(o.date)} akan dihapus.');
                        if (ok) await p.deleteOdometer(o.id!);
                      },
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _serviceItem(BuildContext context, VehicleDetailProvider p, int i) {
    final s = p.services[i];
    final scheme = Theme.of(context).colorScheme;
    final muted = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: scheme.onSurfaceVariant);

    return TimelineItem(
      isFirst: i == 0,
      isLast: i == p.services.length - 1,
      color: scheme.secondary,
      child: AppCard(
        onTap: () => _openServiceForm(context, s),
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.serviceType,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(formatDate(s.date), style: muted),
                  Text('${formatKm(s.km)} • ${s.workshop}', style: muted),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4, right: 12),
                  child: Text(formatRupiah(s.cost),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final ok = await confirmDialog(context, 'Hapus servis?',
                        '${s.serviceType} pada ${formatDate(s.date)} akan dihapus.');
                    if (ok) await p.deleteService(s.id!);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VehicleHeader extends StatelessWidget {
  const _VehicleHeader({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          vehicle.type == VehicleType.motor
              ? Icons.two_wheeler
              : Icons.directions_car,
          color: scheme.primary,
        ),
        const SizedBox(width: 8),
        Text('${vehicle.type.label} • ${vehicle.plateNumber}',
            style: TextStyle(
                color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Row(
        children: [
          Icon(icon, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}
