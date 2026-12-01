import 'package:flutter/foundation.dart';

import '../models/vehicle.dart';
import '../services/database_service.dart';

class VehicleProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<Vehicle> vehicles = [];
  bool isLoading = true;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      vehicles = await _db.getVehicles();
    } catch (e) {
      error = 'Gagal memuat data: $e';
    }
    isLoading = false;
    notifyListeners();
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