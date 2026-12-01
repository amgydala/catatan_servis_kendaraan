import '../models/vehicle_type.dart';

class ServiceInterval {
  final int km;
  final int months;
  const ServiceInterval({required this.km, required this.months});
}

/// Satu-satunya tempat angka aturan servis. Ubah di sini jika aturan berubah.
class ServiceRules {
  static const motor = ServiceInterval(km: 2000, months: 2);
  static const mobil = ServiceInterval(km: 10000, months: 6);

  static ServiceInterval intervalFor(VehicleType type) =>
      type == VehicleType.motor ? motor : mobil;
}