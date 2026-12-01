import 'dart:math';

import 'package:flutter/foundation.dart';

import '../logic/service_calculator.dart';
import '../models/odometer_record.dart';
import '../models/service_record.dart';
import '../models/vehicle.dart';
import '../services/database_service.dart';

class VehicleDetailProvider extends ChangeNotifier {
  VehicleDetailProvider(this.vehicle);

  final Vehicle vehicle;
  final DatabaseService _db = DatabaseService.instance;

  List<OdometerRecord> odometers = [];
  List<ServiceRecord> services = [];
  bool isLoading = true;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      odometers = await _db.getOdometers(vehicle.id!);
      services = await _db.getServices(vehicle.id!);
    } catch (e) {
      error = 'Gagal memuat data: $e';
    }
    isLoading = false;
    notifyListeners();
  }

  // ---------- Nilai turunan ----------
  int? get lastOdometerKm =>
      odometers.isEmpty ? null : odometers.map((o) => o.km).reduce(max);

  ServiceRecord? get lastService => services.isEmpty
      ? null
      : services.reduce((a, b) => a.date.isAfter(b.date) ? a : b);

  double? get avgKmPerDay => ServiceCalculator.averageKmPerDay(odometers);

  /// Null jika belum ada riwayat servis.
  DateTime? get nextServiceDate {
    final last = lastService;
    if (last == null) return null;
    return ServiceCalculator.nextServiceDate(
      type: vehicle.type,
      lastServiceDate: last.date,
      avgKmPerDay: avgKmPerDay,
    );
  }

  int totalCostForYear(int year) =>
      ServiceCalculator.totalCostForYear(services, year);

  // ---------- Odometer ----------
  /// Mengembalikan pesan error jika ditolak, atau null jika berhasil.
  Future<String?> addOdometer(DateTime date, int km) async {
    final error =
        ServiceCalculator.validateOdometer(lastKm: lastOdometerKm, newKm: km);
    if (error != null) return error;
    await _db.insertOdometer(
        OdometerRecord(vehicleId: vehicle.id!, date: date, km: km));
    await load();
    return null;
  }

  Future<void> deleteOdometer(int id) async {
    await _db.deleteOdometer(id);
    await load();
  }

  // ---------- Servis ----------
  Future<void> saveService(ServiceRecord s) async {
    if (s.id == null) {
      await _db.insertService(s);
    } else {
      await _db.updateService(s);
    }
    await load();
  }

  Future<void> deleteService(int id) async {
    await _db.deleteService(id);
    await load();
  }
}