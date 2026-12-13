import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/service_record.dart';
import '../providers/vehicle_detail_provider.dart';
import '../widgets/date_field.dart';

class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({super.key, this.record});

  /// Null = tambah baru, terisi = ubah.
  final ServiceRecord? record;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kmCtrl;
  late final TextEditingController _typeCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _workshopCtrl;
  late DateTime _date;
  bool _saving = false;

  bool get _isEdit => widget.record != null;

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    _kmCtrl = TextEditingController(text: r?.km.toString() ?? '');
    _typeCtrl = TextEditingController(text: r?.serviceType ?? '');
    _costCtrl = TextEditingController(text: r?.cost.toString() ?? '');
    _workshopCtrl = TextEditingController(text: r?.workshop ?? '');
    _date = r?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _kmCtrl.dispose();
    _typeCtrl.dispose();
    _costCtrl.dispose();
    _workshopCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final provider = context.read<VehicleDetailProvider>();
    final navigator = Navigator.of(context);

    await provider.saveService(ServiceRecord(
      id: widget.record?.id,
      vehicleId: provider.vehicle.id!,
      date: _date,
      km: int.parse(_kmCtrl.text.trim()),
      serviceType: _typeCtrl.text.trim(),
      cost: int.parse(_costCtrl.text.trim()),
      workshop: _workshopCtrl.text.trim(),
    ));
    navigator.pop();
  }

  String? _requiredNumber(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label wajib diisi';
    if (int.tryParse(text) == null) return '$label harus berupa angka bulat';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Servis' : 'Tambah Servis')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DateField(
              label: 'Tanggal servis',
              value: _date,
              onChanged: (d) => setState(() => _date = d),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _kmCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Kilometer saat servis',
                suffixText: 'km',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _requiredNumber(v, 'Kilometer'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _typeCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Jenis servis',
                hintText: 'Contoh: Ganti oli',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Jenis servis wajib diisi'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _costCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Biaya',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _requiredNumber(v, 'Biaya'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _workshopCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Bengkel',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama bengkel wajib diisi'
                  : null,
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
