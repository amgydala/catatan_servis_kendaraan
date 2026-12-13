import 'package:intl/intl.dart';

const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
  'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String formatDate(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

final _rupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
String formatRupiah(int v) => _rupiah.format(v);

final _angka = NumberFormat.decimalPattern('id_ID');
String formatKm(int km) => '${_angka.format(km)} km';
