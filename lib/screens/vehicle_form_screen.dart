import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/vehicle.dart';
import '../models/vehicle_type.dart';
import '../providers/vehicle_provider.dart';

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
      appBar: AppBar(
          title: Text(_isEdit ? 'Ubah Kendaraan' : 'Tambah Kendaraan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama kendaraan',
                hintText: 'Contoh: Honda Beat',
                border: OutlineInputBorder(),
              ),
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
            SegmentedButton<VehicleType>(
              segments: const [
                ButtonSegment(
                    value: VehicleType.motor,
                    label: Text('Motor'),
                    icon: Icon(Icons.two_wheeler)),
                ButtonSegment(
                    value: VehicleType.mobil,
                    label: Text('Mobil'),
                    icon: Icon(Icons.directions_car)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _plateCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Plat nomor',
                hintText: 'Contoh: DK 1234 AB',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final v = value?.trim() ?? '';
                if (v.isEmpty) return 'Plat nomor wajib diisi';
                if (v.length < 3) return 'Plat nomor tidak valid';
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}