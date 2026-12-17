import 'package:flutter/foundation.dart';

import '../logic/service_calculator.dart';
import '../models/vehicle.dart';
import '../services/database_service.dart';

class VehicleProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<Vehicle> vehicles = [];

  /// Perkiraan tanggal servis berikutnya per id kendaraan (null = belum ada jadwal).
  Map<int, DateTime?> nextServiceDates = {};

  bool isLoading = true;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      vehicles = await _db.getVehicles();
      nextServiceDates = await _computeNextDates();
    } catch (e) {
      error = 'Gagal memuat data: $e';
    }
    isLoading = false;
    notifyListeners();
  }

  /// Hitung ulang status servis tanpa menampilkan loading (dipanggil setelah kembali dari detail).
  Future<void> refreshStatuses() async {
    try {
      nextServiceDates = await _computeNextDates();
      notifyListeners();
    } catch (_) {
      // Status lama tetap ditampilkan jika gagal.
    }
  }

  Future<Map<int, DateTime?>> _computeNextDates() async {
    final result = <int, DateTime?>{};
    for (final v in vehicles) {
      final id = v.id!;
      final odometers = await _db.getOdometers(id);
      final services = await _db.getServices(id);
      if (services.isEmpty) {
        result[id] = null;
        continue;
      }
      final last = services.reduce((a, b) => a.date.isAfter(b.date) ? a : b);
      result[id] = ServiceCalculator.nextServiceDate(
        type: v.type,
        lastServiceDate: last.date,
        avgKmPerDay: ServiceCalculator.averageKmPerDay(odometers),
      );
    }
    return result;
  }

  Future<void> add(Vehicle v) async {
    await _db.insertVehicle(v);
    await load();
  }

  Future<void> update(Vehicle v) async {
    await _db.updateVehicle(v);
    await load();
  }

  Future<void> remove(int id) async {
    await _db.deleteVehicle(id);
    await load();
  }
}
