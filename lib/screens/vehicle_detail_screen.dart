import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/service_record.dart';
import '../models/vehicle.dart';
import '../providers/vehicle_detail_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/formatters.dart';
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
    if (p.isLoading) {
      body = const LoadingView();
    } else if (p.error != null) {
      body = ErrorView(message: p.error!, onRetry: p.load);
    } else {
      body = _content(context, p);
    }

    return Scaffold(
      appBar: AppBar(title: Text(p.vehicle.name)),
      body: body,
    );
  }

  Widget _content(BuildContext context, VehicleDetailProvider p) {
    final next = p.nextServiceDate;
    final years = p.services.map((s) => s.date.year).toSet().toList()
      ..sort((a, b) => b.compareTo(a));
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${p.vehicle.type.label} • ${p.vehicle.plateNumber}',
                    style: textTheme.titleMedium),
                const SizedBox(height: 12),
                _InfoRow(
                  'Odometer terakhir',
                  p.lastOdometerKm == null
                      ? 'Belum dicatat'
                      : formatKm(p.lastOdometerKm!),
                ),
                _InfoRow(
                  'Rata-rata per hari',
                  p.avgKmPerDay == null
                      ? 'Butuh minimal 2 catatan odometer'
                      : '${p.avgKmPerDay!.toStringAsFixed(1)} km',
                ),
                _InfoRow(
                  'Servis berikutnya',
                  next == null
                      ? 'Belum ada riwayat servis'
                      : formatDate(next),
                ),
                if (next != null && p.avgKmPerDay == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Perkiraan memakai batas waktu saja karena data odometer belum cukup.',
                      style: textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => _openOdometerForm(context),
                icon: const Icon(Icons.speed),
                label: const Text('Catat odometer'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _openServiceForm(context),
                icon: const Icon(Icons.build),
                label: const Text('Tambah servis'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Total biaya servis per tahun', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        if (years.isEmpty)
          const Text('Belum ada data.')
        else
          for (final y in years)
            _InfoRow('$y', formatRupiah(p.totalCostForYear(y))),
        const SizedBox(height: 24),
        Text('Riwayat servis', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        if (p.services.isEmpty)
          const EmptyListNote('Belum ada catatan servis.')
        else
          for (final s in p.services)
            Card(
              child: ListTile(
                title: Text('${s.serviceType} • ${formatRupiah(s.cost)}'),
                subtitle: Text(
                    '${formatDate(s.date)} • ${formatKm(s.km)}\n${s.workshop}'),
                isThreeLine: true,
                onTap: () => _openServiceForm(context, s),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final ok = await confirmDialog(context, 'Hapus servis?',
                        '${s.serviceType} pada ${formatDate(s.date)} akan dihapus.');
                    if (ok) await p.deleteService(s.id!);
                  },
                ),
              ),
            ),
        const SizedBox(height: 24),
        Text('Riwayat odometer', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        if (p.odometers.isEmpty)
          const EmptyListNote('Belum ada catatan odometer.')
        else
          for (final o in p.odometers)
            Card(
              child: ListTile(
                title: Text(formatKm(o.km)),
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
            ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.end,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class EmptyListNote extends StatelessWidget {
  const EmptyListNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
      );
}
