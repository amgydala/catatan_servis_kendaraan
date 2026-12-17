import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/service_calculator.dart';
import '../providers/vehicle_detail_provider.dart';
import '../widgets/app_theme.dart';
import '../widgets/dashboard_widgets.dart';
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
  void initState() {
    super.initState();
    _kmCtrl.addListener(() => setState(() {}));
  }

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
    final scheme = Theme.of(context).colorScheme;
    final lastKm = context.read<VehicleDetailProvider>().lastOdometerKm;
    final entered = int.tryParse(_kmCtrl.text.trim());
    final valid = entered != null &&
        ServiceCalculator.validateOdometer(lastKm: lastKm, newKm: entered) ==
            null;

    return Scaffold(
      appBar: buildAppBar(context, 'Catat Odometer'),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              child: Row(
                children: [
                  Icon(Icons.speed, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Odometer terakhir',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant)),
                        Text(
                          lastKm == null
                              ? 'Belum ada catatan'
                              : formatKm(lastKm),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            DateField(
              label: 'Tanggal',
              value: _date,
              onChanged: (d) => setState(() => _date = d),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _kmCtrl,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(7),
              ],
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              decoration:
                  fieldDecoration(context, label: 'Kilometer', suffix: 'km'),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Kilometer wajib diisi';
                final km = int.tryParse(text);
                if (km == null) return 'Masukkan angka bulat';
                return ServiceCalculator.validateOdometer(
                    lastKm: lastKm, newKm: km);
              },
            ),
            if (valid && lastKm != null)
              Padding(
                padding: const EdgeInsets.only(top: 10, left: 4),
                child: Text(
                  entered == lastKm
                      ? 'Sama dengan catatan sebelumnya.'
                      : 'Naik ${formatKm(entered - lastKm)} dari catatan sebelumnya.',
                  style: TextStyle(
                      color: scheme.primary, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton(
          style: bigButton(),
          onPressed: (_saving || !valid) ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Simpan odometer'),
        ),
      ),
    );
  }
}
