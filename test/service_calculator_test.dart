import 'package:flutter_test/flutter_test.dart';
import 'package:catatan_servis_kendaraan/logic/service_calculator.dart';
import 'package:catatan_servis_kendaraan/models/odometer_record.dart';
import 'package:catatan_servis_kendaraan/models/service_record.dart';
import 'package:catatan_servis_kendaraan/models/vehicle_type.dart';

void main() {
  final lastService = DateTime(2026, 3, 1);

  group('Tanggal servis berikutnya', () {
    test('Motor, 40 km/hari: menurut km 20 April, menurut waktu 1 Mei -> 20 April',
        () {
      final byKm = ServiceCalculator.dateByKm(
        lastServiceDate: lastService,
        intervalKm: 2000,
        avgKmPerDay: 40,
      );
      final byTime =
          ServiceCalculator.dateByTime(lastServiceDate: lastService, months: 2);
      expect(byKm, DateTime(2026, 4, 20));
      expect(byTime, DateTime(2026, 5, 1));

      final next = ServiceCalculator.nextServiceDate(
        type: VehicleType.motor,
        lastServiceDate: lastService,
        avgKmPerDay: 40,
      );
      expect(next, DateTime(2026, 4, 20));
    });

    test('Motor, 20 km/hari: menurut km 9 Juni, menurut waktu 1 Mei -> 1 Mei',
        () {
      final byKm = ServiceCalculator.dateByKm(
        lastServiceDate: lastService,
        intervalKm: 2000,
        avgKmPerDay: 20,
      );
      expect(byKm, DateTime(2026, 6, 9));

      final next = ServiceCalculator.nextServiceDate(
        type: VehicleType.motor,
        lastServiceDate: lastService,
        avgKmPerDay: 20,
      );
      expect(next, DateTime(2026, 5, 1));
    });

    test('Mobil, 100 km/hari: menurut km 11 April, menurut waktu 1 Juli -> 11 April',
        () {
      final next = ServiceCalculator.nextServiceDate(
        type: VehicleType.mobil,
        lastServiceDate: DateTime(2026, 1, 1),
        avgKmPerDay: 100,
      );
      expect(next, DateTime(2026, 4, 11));
    });

    test('Rata-rata belum bisa dihitung -> pakai batas waktu saja', () {
      final next = ServiceCalculator.nextServiceDate(
        type: VehicleType.motor,
        lastServiceDate: lastService,
        avgKmPerDay: null,
      );
      expect(next, DateTime(2026, 5, 1));
    });

    test('Penambahan bulan di akhir bulan: 31 Januari + 1 bulan -> 28 Februari',
        () {
      final result = ServiceCalculator.dateByTime(
        lastServiceDate: DateTime(2026, 1, 31),
        months: 1,
      );
      expect(result, DateTime(2026, 2, 28));
    });
  });

  group('Rata-rata km per hari', () {
    test('Dihitung dari odometer pertama dan terakhir', () {
      final records = [
        OdometerRecord(vehicleId: 1, date: DateTime(2026, 3, 11), km: 10400),
        OdometerRecord(vehicleId: 1, date: DateTime(2026, 3, 1), km: 10000),
        OdometerRecord(vehicleId: 1, date: DateTime(2026, 3, 6), km: 10150),
      ];
      expect(ServiceCalculator.averageKmPerDay(records), 40);
    });

    test('Kurang dari 2 catatan -> null', () {
      final records = [
        OdometerRecord(vehicleId: 1, date: DateTime(2026, 3, 1), km: 10000),
      ];
      expect(ServiceCalculator.averageKmPerDay(records), isNull);
    });
  });

  group('Validasi odometer', () {
    test('Odometer terakhir 15.000, input 14.900 -> ditolak', () {
      expect(
        ServiceCalculator.validateOdometer(lastKm: 15000, newKm: 14900),
        isNotNull,
      );
    });

    test('Input sama atau lebih besar -> diterima', () {
      expect(ServiceCalculator.validateOdometer(lastKm: 15000, newKm: 15000),
          isNull);
      expect(ServiceCalculator.validateOdometer(lastKm: 15000, newKm: 15100),
          isNull);
    });

    test('Odometer pertama (belum ada data sebelumnya) -> diterima', () {
      expect(ServiceCalculator.validateOdometer(lastKm: null, newKm: 500), isNull);
    });
  });

  group('Total biaya per tahun', () {
    test('Hanya menjumlahkan servis di tahun yang diminta', () {
      final services = [
        ServiceRecord(vehicleId: 1, date: DateTime(2025, 12, 20), km: 9000,
            serviceType: 'Ganti oli', cost: 80000, workshop: 'A'),
        ServiceRecord(vehicleId: 1, date: DateTime(2026, 3, 1), km: 11000,
            serviceType: 'Ganti oli', cost: 90000, workshop: 'A'),
        ServiceRecord(vehicleId: 1, date: DateTime(2026, 6, 9), km: 13000,
            serviceType: 'Service rutin', cost: 150000, workshop: 'B'),
      ];
      expect(ServiceCalculator.totalCostForYear(services, 2026), 240000);
      expect(ServiceCalculator.totalCostForYear(services, 2025), 80000);
    });
  });
}