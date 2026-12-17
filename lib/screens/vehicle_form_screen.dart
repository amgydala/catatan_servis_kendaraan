import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/vehicle.dart';
import '../models/vehicle_type.dart';
import '../providers/vehicle_provider.dart';
import '../widgets/app_theme.dart';
import '../widgets/dashboard_widgets.dart';

class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key, this.vehicle});

  /// Null = tambah baru, terisi = ubah.
  final Vehicle? vehicle;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _plateCtrl;
  late VehicleType _type;
  bool _saving = false;

  bool get _isEdit => widget.vehicle != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.vehicle?.name ?? '');
    _plateCtrl = TextEditingController(text: widget.vehicle?.plateNumber ?? '');
    _type = widget.vehicle?.type ?? VehicleType.motor;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _plateCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final provider = context.read<VehicleProvider>();
    final navigator = Navigator.of(context);
    final vehicle = Vehicle(
      id: widget.vehicle?.id,
      name: _nameCtrl.text.trim(),
      type: _type,
      plateNumber: _plateCtrl.text.trim().toUpperCase(),
    );

    if (_isEdit) {
      await provider.update(vehicle);
    } else {
      await provider.add(vehicle);
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          buildAppBar(context, _isEdit ? 'Ubah Kendaraan' : 'Tambah Kendaraan'),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Jenis kendaraan',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _TypeCard(
                    icon: Icons.two_wheeler,
                    label: 'Motor',
                    subtitle: '2.000 km / 2 bulan',
                    selected: _type == VehicleType.motor,
                    onTap: () => setState(() => _type = VehicleType.motor),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TypeCard(
                    icon: Icons.directions_car,
                    label: 'Mobil',
                    subtitle: '10.000 km / 6 bulan',
                    selected: _type == VehicleType.mobil,
                    onTap: () => setState(() => _type = VehicleType.mobil),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: fieldDecoration(context,
                  label: 'Nama kendaraan', hint: 'Contoh: Honda Beat'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama kendaraan wajib diisi';
                }
                if (value.trim().length < 2) {
                  return 'Nama kendaraan terlalu pendek';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _plateCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: fieldDecoration(context,
                  label: 'Plat nomor', hint: 'Contoh: DK 1234 AB'),
              validator: (value) {
                final v = value?.trim() ?? '';
                if (v.isEmpty) return 'Plat nomor wajib diisi';
                if (v.length < 3) return 'Plat nomor tidak valid';
                return null;
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton(
          style: bigButton(),
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(_isEdit ? 'Simpan perubahan' : 'Simpan kendaraan'),
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: onTap,
      color: selected ? scheme.primary.withValues(alpha: 0.10) : null,
      borderColor: selected ? scheme.primary : null,
      child: Column(
        children: [
          Icon(icon,
              size: 32,
              color: selected ? scheme.primary : scheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface)),
          const SizedBox(height: 2),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
