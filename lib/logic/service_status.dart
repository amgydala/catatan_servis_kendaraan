enum ServiceStatus { unknown, ok, soon, overdue }

class ServiceStatusInfo {
  final ServiceStatus status;

  /// Sisa hari ke tanggal servis. Negatif jika sudah lewat. Null jika belum ada jadwal.
  final int? daysLeft;

  const ServiceStatusInfo(this.status, this.daysLeft);
}

class ServiceStatusCalculator {
  /// Servis dianggap "segera" jika tinggal sekian hari atau kurang.
  static const soonThresholdDays = 7;

  static DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  static ServiceStatusInfo evaluate({
    required DateTime? nextDate,
    required DateTime today,
  }) {
    if (nextDate == null) {
      return const ServiceStatusInfo(ServiceStatus.unknown, null);
    }
    final days = _day(nextDate).difference(_day(today)).inDays;
    if (days < 0) return ServiceStatusInfo(ServiceStatus.overdue, days);
    if (days <= soonThresholdDays) {
      return ServiceStatusInfo(ServiceStatus.soon, days);
    }
    return ServiceStatusInfo(ServiceStatus.ok, days);
  }

  /// Seberapa jauh waktu berjalan dari servis terakhir menuju jadwal berikutnya (0.0 - 1.0).
  /// Null jika salah satu tanggal belum ada.
  static double? progress({
    required DateTime? lastServiceDate,
    required DateTime? nextDate,
    required DateTime today,
  }) {
    if (lastServiceDate == null || nextDate == null) return null;
    final total = _day(nextDate).difference(_day(lastServiceDate)).inDays;
    if (total <= 0) return 1.0;
    final elapsed = _day(today).difference(_day(lastServiceDate)).inDays;
    return (elapsed / total).clamp(0.0, 1.0).toDouble();
  }
}
