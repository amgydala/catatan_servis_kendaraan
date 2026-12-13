import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/service_calculator.dart';
import '../providers/vehicle_detail_provider.dart';
import '../widgets/date_field.dart';
import '../widgets/formatters.dart';

class OdometerFormScreen extends StatefulWidget {
  const OdometerFormScreen({super.key});

  @override
  State<OdometerFormScreen> createState() => _OdometerFormScreenState();
}

class _OdometerFormScreenState extends State<OdometerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kmCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _kmCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final provider = context.read<VehicleDetailProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final error =
        await provider.addOdometer(_date, int.parse(_kmCtrl.text.trim()));
    if (error != null) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final lastKm = context.read<VehicleDetailProvider>().lastOdometerKm;

    return Scaffold(
      appBar: AppBar(title: const Text('Catat Odometer')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DateField(
              label: 'Tanggal',
              value: _date,
              onChanged: (d) => setState(() => _date = d),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _kmCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Kilometer',
                suffixText: 'km',
                helperText: lastKm == null
                    ? null
                    : 'Odometer terakhir: ${formatKm(lastKm)}',
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Kilometer wajib diisi';
                final km = int.tryParse(text);
                if (km == null) return 'Masukkan angka bulat';
                return ServiceCalculator.validateOdometer(
                    lastKm: lastKm, newKm: km);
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
