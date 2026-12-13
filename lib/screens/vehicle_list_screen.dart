import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/vehicle.dart';
import '../models/vehicle_type.dart';
import '../providers/vehicle_provider.dart';
import '../widgets/state_views.dart';
import 'vehicle_detail_screen.dart';
import 'vehicle_form_screen.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, Vehicle v) async {
    final provider = context.read<VehicleProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus kendaraan?'),
        content: Text(
          '${v.name} (${v.plateNumber}) beserta seluruh odometer dan riwayat servisnya akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) await provider.remove(v.id!);
  }

  void _openForm(BuildContext context, [Vehicle? vehicle]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VehicleFormScreen(vehicle: vehicle)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VehicleProvider>();

    Widget body;
    if (provider.isLoading) {
      body = const LoadingView();
    } else if (provider.error != null) {
      body = ErrorView(message: provider.error!, onRetry: provider.load);
    } else if (provider.vehicles.isEmpty) {
      body = const EmptyView(
        icon: Icons.directions_car_outlined,
        message: 'Belum ada kendaraan.\nTekan tombol + untuk menambahkan.',
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: provider.vehicles.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final v = provider.vehicles[i];
          return ListTile(
            leading: Icon(
              v.type == VehicleType.motor
                  ? Icons.two_wheeler
                  : Icons.directions_car,
            ),
            title: Text(v.name),
            subtitle: Text('${v.type.label} • ${v.plateNumber}'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VehicleDetailScreen(vehicle: v),
              ),
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') _openForm(context, v);
                if (value == 'delete') _confirmDelete(context, v);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Ubah')),
                PopupMenuItem(value: 'delete', child: Text('Hapus')),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Catatan Servis Kendaraan')),
      body: body,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        tooltip: 'Tambah kendaraan',
        child: const Icon(Icons.add),
      ),
    );
  }
}
