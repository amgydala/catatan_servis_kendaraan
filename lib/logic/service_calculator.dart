import '../models/odometer_record.dart';
import '../models/service_record.dart';
import '../models/vehicle_type.dart';
import 'service_rules.dart';

class ServiceCalculator {
  /// Rata-rata km/hari dari odometer pertama dan terakhir (berdasarkan tanggal).
  /// Mengembalikan null jika data belum cukup untuk dihitung.
  static double? averageKmPerDay(List<OdometerRecord> records) {
    if (records.length < 2) return null;
    final sorted = [...records]..sort((a, b) => a.date.compareTo(b.date));
    final first = sorted.first;
    final last = sorted.last;

    final days = DateTime.utc(last.date.year, last.date.month, last.date.day)
        .difference(
            DateTime.utc(first.date.year, first.date.month, first.date.day))
        .inDays;
    final km = last.km - first.km;
    if (days <= 0 || km <= 0) return null;
    return km / days;
  }

  /// Tanggal servis menurut km = tanggal servis terakhir + floor(interval_km / rata-rata).
  static DateTime dateByKm({
    required DateTime lastServiceDate,
    required int intervalKm,
    required double avgKmPerDay,
  }) {
    if (avgKmPerDay <= 0) {
      throw ArgumentError('Rata-rata km per hari harus lebih dari 0');
    }
    final days = (intervalKm / avgKmPerDay).floor();
    return DateTime(
      lastServiceDate.year,
      lastServiceDate.month,
      lastServiceDate.day + days,
    );
  }

  /// Tanggal servis menurut waktu = tanggal servis terakhir + [months] bulan.
  /// Jika hari tidak ada di bulan tujuan (mis. 31 Jan + 1 bulan), pakai hari terakhir bulan itu.
  static DateTime dateByTime({
    required DateTime lastServiceDate,
    required int months,
  }) {
    final total = lastServiceDate.month - 1 + months;
    final year = lastServiceDate.year + total ~/ 12;
    final month = total % 12 + 1;
    final lastDayOfMonth = DateTime(year, month + 1, 0).day;
    final day =
        lastServiceDate.day > lastDayOfMonth ? lastDayOfMonth : lastServiceDate.day;
    return DateTime(year, month, day);
  }

  /// Servis berikutnya = yang lebih dulu tercapai antara batas km dan batas waktu.
  /// Jika rata-rata km/hari belum bisa dihitung, hanya batas waktu yang dipakai.
  static DateTime nextServiceDate({
    required VehicleType type,
    required DateTime lastServiceDate,
    required double? avgKmPerDay,
  }) {
    final interval = ServiceRules.intervalFor(type);
    final byTime = dateByTime(
      lastServiceDate: lastServiceDate,
      months: interval.months,
    );
    if (avgKmPerDay == null || avgKmPerDay <= 0) return byTime;

    final byKm = dateByKm(
      lastServiceDate: lastServiceDate,
      intervalKm: interval.km,
      avgKmPerDay: avgKmPerDay,
    );
    return byKm.isBefore(byTime) ? byKm : byTime;
  }

  /// Mengembalikan pesan error, atau null jika valid.
  /// Odometer yang sama dengan sebelumnya diperbolehkan.
  static String? validateOdometer({int? lastKm, required int newKm}) {
    if (newKm < 0) return 'Odometer tidak boleh negatif';
    if (lastKm != null && newKm < lastKm) {
      return 'Odometer tidak boleh lebih kecil dari sebelumnya ($lastKm km)';
    }
    return null;
  }

  /// Total biaya servis pada tahun tertentu (untuk satu kendaraan).
  static int totalCostForYear(List<ServiceRecord> services, int year) {
    return services
        .where((s) => s.date.year == year)
        .fold(0, (sum, s) => sum + s.cost);
  }
}