import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/service_record.dart';
import '../providers/vehicle_detail_provider.dart';
import '../widgets/app_theme.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/date_field.dart';
import '../widgets/formatters.dart';
import '../widgets/input_formatters.dart';

class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({super.key, this.record});

  /// Null = tambah baru, terisi = ubah.
  final ServiceRecord? record;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  static const _presetTypes = [
    'Servis rutin',
    'Ganti oli',
    'Ban',
    'Rem',
    'Perbaikan',
  ];
  static const _other = 'Lainnya';

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kmCtrl;
  late final TextEditingController _customCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _workshopCtrl;
  late DateTime _date;
  late String _selected;
  bool _saving = false;

  bool get _isEdit => widget.record != null;

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    _kmCtrl = TextEditingController(text: r?.km.toString() ?? '');
    _costCtrl =
        TextEditingController(text: r == null ? '' : groupThousands(r.cost));
    _workshopCtrl = TextEditingController(text: r?.workshop ?? '');
    _date = r?.date ?? DateTime.now();

    final existing = r?.serviceType;
    if (existing == null) {
      _selected = _presetTypes.first;
      _customCtrl = TextEditingController();
    } else if (_presetTypes.contains(existing)) {
      _selected = existing;
      _customCtrl = TextEditingController();
    } else {
      _selected = _other;
      _customCtrl = TextEditingController(text: existing);
    }

    for (final c in [_kmCtrl, _costCtrl, _customCtrl]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _kmCtrl.dispose();
    _customCtrl.dispose();
    _costCtrl.dispose();
    _workshopCtrl.dispose();
    super.dispose();
  }

  String get _typeName =>
      _selected == _other ? _customCtrl.text.trim() : _selected;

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
      serviceType: _typeName,
      cost: parseGrouped(_costCtrl.text) ?? 0,
      workshop: _workshopCtrl.text.trim(),
    ));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final km = int.tryParse(_kmCtrl.text.trim());
    final cost = parseGrouped(_costCtrl.text);

    return Scaffold(
      appBar: buildAppBar(context, _isEdit ? 'Ubah Servis' : 'Tambah Servis'),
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
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(7),
              ],
              decoration: fieldDecoration(context,
                  label: 'Kilometer saat servis', suffix: 'km'),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'Kilometer wajib diisi';
                if (int.tryParse(t) == null) return 'Masukkan angka bulat';
                return null;
              },
            ),
            const SectionHeader('Jenis servis'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in [..._presetTypes, _other])
                  ChoiceChip(
                    label: Text(t),
                    selected: _selected == t,
                    onSelected: (_) => setState(() => _selected = t),
                  ),
              ],
            ),
            if (_selected == _other) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _customCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: fieldDecoration(context,
                    label: 'Tulis jenis servis', hint: 'Contoh: Ganti aki'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Jenis servis wajib diisi'
                    : null,
              ),
            ],
            const SectionHeader('Biaya dan bengkel'),
            TextFormField(
              controller: _costCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsInputFormatter()],
              decoration: fieldDecoration(context, label: 'Biaya', prefix: 'Rp '),
              validator: (v) =>
                  parseGrouped(v ?? '') == null ? 'Biaya wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _workshopCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: fieldDecoration(context, label: 'Bengkel'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama bengkel wajib diisi'
                  : null,
            ),
            const SectionHeader('Ringkasan'),
            AppCard(
              child: Column(
                children: [
                  _SummaryRow('Tanggal', formatDate(_date)),
                  _SummaryRow('Kilometer', km == null ? '–' : formatKm(km)),
                  _SummaryRow('Jenis', _typeName.isEmpty ? '–' : _typeName),
                  _SummaryRow(
                      'Biaya', cost == null ? '–' : formatRupiah(cost),
                      color: scheme.secondary == scheme.surface
                          ? null
                          : scheme.onSurface),
                ],
              ),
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
              : Text(_isEdit ? 'Simpan perubahan' : 'Simpan servis'),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.end,
                style: TextStyle(fontWeight: FontWeight.w700, color: color)),
          ),
        ],
      ),
    );
  }
}
