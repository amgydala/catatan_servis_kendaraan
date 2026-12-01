import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/odometer_record.dart';
import '../models/service_record.dart';
import '../models/vehicle.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'servis_kendaraan.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE vehicles (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            type TEXT NOT NULL,
            plate_number TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE odometer_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            vehicle_id INTEGER NOT NULL,
            date TEXT NOT NULL,
            km INTEGER NOT NULL,
            FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
          )''');
        await db.execute('''
          CREATE TABLE service_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            vehicle_id INTEGER NOT NULL,
            date TEXT NOT NULL,
            km INTEGER NOT NULL,
            service_type TEXT NOT NULL,
            cost INTEGER NOT NULL,
            workshop TEXT NOT NULL,
            FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
          )''');
      },
    );
  }

  // ---------- Kendaraan ----------
  Future<List<Vehicle>> getVehicles() async {
    final db = await _database;
    final rows = await db.query('vehicles', orderBy: 'name COLLATE NOCASE');
    return rows.map(Vehicle.fromMap).toList();
  }

  Future<int> insertVehicle(Vehicle v) async {
    final db = await _database;
    final map = v.toMap()..remove('id');
    return db.insert('vehicles', map);
  }

  Future<void> updateVehicle(Vehicle v) async {
    final db = await _database;
    await db.update('vehicles', v.toMap(), where: 'id = ?', whereArgs: [v.id]);
  }

  Future<void> deleteVehicle(int id) async {
    final db = await _database;
    await db.delete('vehicles', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Odometer ----------
  Future<List<OdometerRecord>> getOdometers(int vehicleId) async {
    final db = await _database;
    final rows = await db.query('odometer_records',
        where: 'vehicle_id = ?', whereArgs: [vehicleId], orderBy: 'date DESC');
    return rows.map(OdometerRecord.fromMap).toList();
  }

  Future<int> insertOdometer(OdometerRecord r) async {
    final db = await _database;
    final map = r.toMap()..remove('id');
    return db.insert('odometer_records', map);
  }

  Future<void> deleteOdometer(int id) async {
    final db = await _database;
    await db.delete('odometer_records', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Servis ----------
  Future<List<ServiceRecord>> getServices(int vehicleId) async {
    final db = await _database;
    final rows = await db.query('service_records',
        where: 'vehicle_id = ?', whereArgs: [vehicleId], orderBy: 'date DESC');
    return rows.map(ServiceRecord.fromMap).toList();
  }

  Future<int> insertService(ServiceRecord s) async {
    final db = await _database;
    final map = s.toMap()..remove('id');
    return db.insert('service_records', map);
  }

  Future<void> updateService(ServiceRecord s) async {
    final db = await _database;
    await db.update('service_records', s.toMap(),
        where: 'id = ?', whereArgs: [s.id]);
  }

  Future<void> deleteService(int id) async {
    final db = await _database;
    await db.delete('service_records', where: 'id = ?', whereArgs: [id]);
  }
}