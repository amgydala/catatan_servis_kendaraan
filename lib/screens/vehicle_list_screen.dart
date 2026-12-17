import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/service_status.dart';
import '../models/vehicle.dart';
import '../models/vehicle_type.dart';
import '../providers/vehicle_provider.dart';
import '../widgets/app_theme.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/state_views.dart';
import 'vehicle_detail_screen.dart';
import 'vehicle_form_screen.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, Vehicle v) async {
    final provider = context.read<VehicleProvider>();
    final ok = await confirmDialog(
      context,
      'Hapus kendaraan?',
      '${v.name} (${v.plateNumber}) beserta seluruh odometer dan riwayat servisnya akan dihapus.',
    );
    if (ok) await provider.remove(v.id!);
  }

  void _openForm(BuildContext context, [Vehicle? vehicle]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VehicleFormScreen(vehicle: vehicle)),
    );
  }

  Future<void> _openDetail(BuildContext context, Vehicle v) async {
    final provider = context.read<VehicleProvider>();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VehicleDetailScreen(vehicle: v)),
    );
    await provider.refreshStatuses();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VehicleProvider>();
    final scheme = Theme.of(context).colorScheme;

    Widget body;
    if (provider.isLoading && provider.vehicles.isEmpty) {
      body = const LoadingView();
    } else if (provider.error != null) {
      body = ErrorView(message: provider.error!, onRetry: provider.load);
    } else if (provider.vehicles.isEmpty) {
      body = const EmptyView(
        icon: Icons.directions_car_outlined,
        message:
            'Belum ada kendaraan.\nTekan "Tambah kendaraan" untuk mulai mencatat servis.',
      );
    } else {
      final now = DateTime.now();
      var attention = 0;
      for (final v in provider.vehicles) {
        final s = ServiceStatusCalculator.evaluate(
          nextDate: provider.nextServiceDates[v.id],
          today: now,
        ).status;
        if (s == ServiceStatus.soon || s == ServiceStatus.overdue) attention++;
      }
      final summary = '${provider.vehicles.length} kendaraan'
          '${attention > 0 ? ' • $attention perlu perhatian' : ''}';

      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 14, left: 4),
            child: Text(summary,
                style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500)),
          ),
          for (final v in provider.vehicles)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _VehicleCard(
                vehicle: v,
                nextDate: provider.nextServiceDates[v.id],
                onTap: () => _openDetail(context, v),
                onEdit: () => _openForm(context, v),
                onDelete: () => _confirmDelete(context, v),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: buildAppBar(context, 'Kendaraan Saya'),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
        icon: const Icon(Icons.add),
        label: const Text('Tambah kendaraan'),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.vehicle,
    required this.nextDate,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Vehicle vehicle;
  final DateTime? nextDate;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final info = ServiceStatusCalculator.evaluate(
        nextDate: nextDate, today: DateTime.now());
    final style = statusStyle(context, info.status);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              vehicle.type == VehicleType.motor
                  ? Icons.two_wheeler
                  : Icons.directions_car,
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vehicle.name,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('${vehicle.type.label} • ${vehicle.plateNumber}',
                    style: TextStyle(color: scheme.onSurfaceVariant)),
                const SizedBox(height: 10),
                StatusBadge(
                  text: describeStatus(info),
                  color: style.color,
                  icon: style.icon,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Opsi',
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(children: [
                  Icon(Icons.edit_outlined, size: 20),
                  SizedBox(width: 12),
                  Text('Ubah'),
                ]),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(children: [
                  Icon(Icons.delete_outline, size: 20),
                  SizedBox(width: 12),
                  Text('Hapus'),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
