import 'package:flutter_test/flutter_test.dart';
import 'package:catatan_servis_kendaraan/logic/service_status.dart';

void main() {
  final today = DateTime(2026, 12, 17);

  group('Status servis', () {
    test('Belum ada jadwal -> unknown', () {
      final r = ServiceStatusCalculator.evaluate(nextDate: null, today: today);
      expect(r.status, ServiceStatus.unknown);
      expect(r.daysLeft, isNull);
    });

    test('8 hari lagi -> ok', () {
      final r = ServiceStatusCalculator.evaluate(
          nextDate: DateTime(2026, 12, 25), today: today);
      expect(r.status, ServiceStatus.ok);
      expect(r.daysLeft, 8);
    });

    test('Tepat 7 hari lagi -> soon', () {
      final r = ServiceStatusCalculator.evaluate(
          nextDate: DateTime(2026, 12, 24), today: today);
      expect(r.status, ServiceStatus.soon);
      expect(r.daysLeft, 7);
    });

    test('Hari ini -> soon, 0 hari', () {
      final r = ServiceStatusCalculator.evaluate(
          nextDate: DateTime(2026, 12, 17), today: today);
      expect(r.status, ServiceStatus.soon);
      expect(r.daysLeft, 0);
    });

    test('Kemarin -> overdue', () {
      final r = ServiceStatusCalculator.evaluate(
          nextDate: DateTime(2026, 12, 16), today: today);
      expect(r.status, ServiceStatus.overdue);
      expect(r.daysLeft, -1);
    });
  });

  group('Progress menuju servis', () {
    test('Belum ada data -> null', () {
      expect(
        ServiceStatusCalculator.progress(
            lastServiceDate: null, nextDate: DateTime(2026, 12, 31), today: today),
        isNull,
      );
    });

    test('Setengah jalan -> 0.5', () {
      final r = ServiceStatusCalculator.progress(
        lastServiceDate: DateTime(2026, 12, 1),
        nextDate: DateTime(2026, 12, 31),
        today: DateTime(2026, 12, 16),
      );
      expect(r, 0.5);
    });

    test('Sudah lewat jadwal -> 1.0', () {
      final r = ServiceStatusCalculator.progress(
        lastServiceDate: DateTime(2026, 12, 1),
        nextDate: DateTime(2026, 12, 31),
        today: DateTime(2027, 1, 10),
      );
      expect(r, 1.0);
    });

    test('Sebelum tanggal servis terakhir -> 0.0', () {
      final r = ServiceStatusCalculator.progress(
        lastServiceDate: DateTime(2026, 12, 1),
        nextDate: DateTime(2026, 12, 31),
        today: DateTime(2026, 11, 20),
      );
      expect(r, 0.0);
    });
  });
}
